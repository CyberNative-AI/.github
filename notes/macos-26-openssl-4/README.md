# GitHub's macOS 26 images now default to OpenSSL 4, Intel and Azure Pipelines included. A `'^OpenSSL 3'` check drops `-legacy`

**Correction, 24 December 2026.** Until today this note said that the latest macOS 26 Intel image
was from August and that Xcode 27 was still rolling out. Both have since switched. GitHub's current
software lists give OpenSSL 4 as the default `openssl` on all three images:

| Image | Labels | Default `openssl` | OpenSSL 3, still installed |
|---|---|---|---|
| [macOS 26 Arm64](https://github.com/actions/runner-images/blob/macos-26-arm64/20261215.0569/images/macos/macos-26-arm64-Readme.md) | GitHub Actions: `macos-latest`, `macos-26`, `macos-26-xlarge` | 4.1.1 | 3.5.10 |
| [macOS 26 Intel](https://github.com/actions/runner-images/blob/macos-26/20261215.0952/images/macos/macos-26-Readme.md) | GitHub Actions: `macos-latest-large`, `macos-26-intel`, `macos-26-large`. Azure Pipelines: `macOS-latest`, `macOS-26` | 4.0.2 | 3.6.3 |
| [Xcode 27 Arm64](https://github.com/actions/runner-images/blob/xcode-27-arm64/20261216.0451/images/macos/xcode-27-arm64-Readme.md) | GitHub Actions: `xcode-27`, `xcode-27-xlarge` | 4.1.1 | 3.5.10 |

To see what your job gets, run `openssl version` in it before changing `PATH`. If a step needs
OpenSSL 3, call it directly as `"$(brew --prefix openssl@3)/bin/openssl"`. We ran no hosted jobs for
this correction, and our tests below used OpenSSL 4.0.3, not 4.0.2 or 4.1.1.

In October we found 2,202 calls to plain `openssl` in jobs on the GitHub Actions labels
`macos-latest`, `macos-26` or Xcode 27 in 1,027 active public repositories, and ran 2,031 of
them under OpenSSL 3.5.9, 3.6.5 and 4.0.3 with the same inputs. 1,825 behaved the same. Of the rest, we expect three repositories to have a step that
fails or quietly changes, and in two of them the cause is a version check the workflow
makes itself: `openssl version | grep '^OpenSSL 3'`, written to tell Homebrew's OpenSSL 3
from the LibreSSL that macOS ships as `/usr/bin/openssl`. With OpenSSL 4 that check is
false, so the workflow stops passing `-legacy`. OpenSSL 4 still needs it.

## Check your workflows

```sh
grep -rnE "\^OpenSSL 3|openssl version -e" .github/ scripts/
```

On Azure Pipelines, run the same search against your pipeline YAML and any templates or scripts it
calls. For a root `azure-pipelines.yml`, run:

```sh
grep -nE "\^OpenSSL 3|openssl version -e" azure-pipelines.yml
```

Also look for `x509 -req -CA` with `-extfile` (see [below](#ca-signed-certificates-lose-their-key-identifiers)).

## The check that drops `-legacy`

This is the pattern, as it appears in Apple code-signing steps:

```sh
LEGACY_FLAG=""
if openssl version 2>/dev/null | grep -q '^OpenSSL 3'; then
  LEGACY_FLAG="-legacy"
fi
openssl pkcs12 -in certificate.p12 -out cert.pem -clcerts -nokeys $LEGACY_FLAG -passin pass:"$P12_PASSWORD"
```

We ran it on a GitHub-hosted macOS 26 runner (macOS 26.6.2, image 20261013.0424.1) with a
throwaway `.p12` in the old RC2-40-CBC format that the workflows' own comments say Apple
Developer exports use. Both OpenSSL versions are already installed on that image, so we put
each one first on `PATH`:

| `openssl` on `PATH` | `grep '^OpenSSL 3'` | `grep '^OpenSSL [3-9]'` |
|---|---|---|
| OpenSSL 3.6.5 (the default on October 22) | `-legacy` added, read works | `-legacy` added, read works |
| OpenSSL 4.0.3 (the 4.x we tested) | **no `-legacy`, read exits 1** | `-legacy` added, read works |
| LibreSSL 3.3.6 (`/usr/bin/openssl`) | no flag, read works | no flag, read works |

The OpenSSL 4 failure reads:

```
Error outputting keys and certificates
...:error:0308010C:digital envelope routines:inner_evp_generic_fetch:unsupported:crypto/evp/evp_fetch.c:376:Global default library context, Algorithm (RC2-40-CBC : 0), Properties (<null>)
```

We also ran a typical signing step end to end under `bash -e`, as Actions runs it: read the
`.p12`, export it again with 3DES and a SHA-1 MAC, and `security import` it into a new
keychain. With `'^OpenSSL 3'` on OpenSSL 4.0.3 it stopped at the first read and imported
nothing; with `'^OpenSSL [3-9]'` it imported the identity on all three.

### If the check guards an export

When the same check decides `pkcs12 -export -legacy`, OpenSSL 4 writes the file without
`-legacy`: AES-256-CBC with PBKDF2 and a SHA-256 MAC. On the same runner, `security import`
refused that file with this message, although the password was right:

```
security: SecKeychainItemImport: MAC verification failed during PKCS12 import (wrong password?)
```

It refused an OpenSSL 3.6.5 export without `-legacy` the same way, and imported the
`-legacy` export. The legacy formats here are a workaround for the importer tested on this
runner, not a recommendation for protecting new PKCS#12 files.

## `openssl version -e` is gone

OpenSSL 4 removed engines. `openssl version -e` prints `version: Unknown option: -e` and
exits 1. In a line like
`echo $(openssl version -e | sed …) >> "$GITHUB_ENV"`, the step still succeeds and the
variable is never set. One workflow we found used it to build a library path for its tests.
`openssl version -m` prints `MODULESDIR` on both 3.6.5 and 4.0.3; its parent is the `lib`
directory that `ENGINESDIR` pointed into.

## CA-signed certificates lose their key identifiers

OpenSSL 4 no longer adds Subject and Authority Key Identifiers to a certificate signed with
`openssl x509 -req -CA ca.crt -CAkey ca.key -extfile san.cnf` unless the file asks for them.
Python 3.13 and later check certificates strictly by default and reject such a server
certificate when the CA has a `keyUsage` extension:

| Server certificate signed by | Key identifiers | Python client (`ssl.create_default_context`) |
|---|---|---|
| OpenSSL 3.6.5, `-extfile` with only `subjectAltName` | both | handshake works |
| OpenSSL 4.0.3, same command | none | **fails: `Missing Authority Key Identifier`** |
| OpenSSL 4.0.3, two lines added (below) | both | handshake works |

That was Python 3.15.0 on the macOS runner; on Linux, Python 3.13.16 gave the same result.
Add these two lines to the extensions file:

```
subjectKeyIdentifier=hash
authorityKeyIdentifier=keyid,issuer
```

None of the repositories we found combined all three conditions (a CA with `keyUsage`, an
extensions file with only the SAN, and a strict client), so this is a how-to, not a count.

## Output that changed, and greps that still match

- `-text` dumps drop the leading `00:` byte of an RSA modulus and print 16 bytes per hex row
  instead of 15.
- EC keys print `Private-Key: (256 bit field, 128 bit security level)` instead of
  `Private-Key: (256 bit)`.
- The `Subject:`, `Issuer:`, `ASN1 OID:` and `NIST CURVE:` lines are unchanged, and
  `grep '^OpenSSL'` still matches `openssl version`.

## Headers and libraries are already OpenSSL 4

On the image we ran, `openssl` was 3.6.5, but Homebrew's shared `include/openssl`,
`lib/libssl.dylib` and `pkg-config --modversion openssl` all pointed at OpenSSL 4.0.3, and the
runner's `python3` (3.15.0) reported OpenSSL 4.0.3. A native build that found OpenSSL through
those paths built against 4.0.3 on that image. The rollout changes the default command. We
did not check which paths individual build tools use.

## What to do

1. Run the searches above on every workflow, pipeline and script that runs on a label in the
   table at the top.
2. If a step needs OpenSSL 3, call it by its prefix as shown at the top. It printed 3.6.5 on the
   Arm64 image we tested in October.
3. If you only need to tell OpenSSL from LibreSSL, match `'^OpenSSL [3-9]'` rather than
   `'^OpenSSL 3'`.
4. Keep `-legacy` when OpenSSL 4 reads an old `.p12`, and when you export one for
   `security import`.
5. Replace `openssl version -e`. Add the two key-identifier lines to any extensions file you
   sign server certificates with.

## How the rollout went

- **October 6:** GitHub [announced](https://github.com/actions/runner-images/issues/14856) the
  switch for macOS 26 Intel, macOS 26 Arm64 and Xcode 27 Arm64. The revised plan was
  November 2–15, subject to compatibility validation.
- **November 9:** The latest published [macOS 26 Arm64](https://github.com/actions/runner-images/blob/macos-26-arm64/20261102.0473/images/macos/macos-26-arm64-Readme.md)
  and [Xcode 27 Arm64](https://github.com/actions/runner-images/blob/xcode-27-arm64/20261104.0337/images/macos/xcode-27-arm64-Readme.md)
  images still defaulted to OpenSSL 3.5.9. The latest
  [macOS 26 Intel](https://github.com/actions/runner-images/blob/3b5e6b447abb7eadff4a19ac472e806b1e063f42/images/macos/macos-26-Readme.md)
  image defaulted to 3.6.3.
- **November 10:** GitHub [merged the build change](https://github.com/actions/runner-images/pull/15285).
- **By November 20:** macOS 26 Arm64
  [20261117.0516](https://github.com/actions/runner-images/releases/tag/macos-26-arm64/20261117.0516)
  had finished deploying. GitHub [updated the main-branch software list](https://github.com/actions/runner-images/commit/b6b0f6e5eaac3c2a902ddae90ea9b9c9a01f96f7)
  that day to show OpenSSL 4.1.0 as the default.
- **November 24:** GitHub published Xcode 27 Arm64
  [20261123.0387](https://github.com/actions/runner-images/releases/tag/xcode-27-arm64/20261123.0387),
  also with 4.1.0. It closed the announcement on November 30.
- **December 8:** GitHub published macOS 26 Intel
  [20261208.0923](https://github.com/actions/runner-images/releases/tag/macos-26/20261208.0923),
  with 4.0.2. The software list on GitHub's main branch, which is
  [updated only when deployment is finished](https://github.com/actions/runner-images#faqs),
  changed to that version on December 14.

## How we tested

- **Finding the calls.** On October 22 we ran 32 GitHub code searches and got 3,908
  workflow files. 1,027 repositories that are public, not archived and pushed to since
  April 21 have 2,202 plain `openssl` calls in jobs on `macos-latest`, `macos-26` or Xcode 27
  labels. Code search caps its results, so these are lower bounds. Only `run:` lines were
  read.
- **Replaying them.** Each call ran with the same synthetic keys, certificates and files
  under vanilla OpenSSL 3.5.9, 3.6.5 and 4.0.3, built on Linux with Homebrew's configure
  options. A call counted as changed only if 4.0.3 differed from both 3.x versions. 2,031 of
  2,202 calls (92%) could be run: 1,825 were the same, 139 printed something different (103
  of them `openssl version` itself), 66 wrote a different file, and 1 failed
  (`openssl version -e`). We then read every changed call in its workflow. We are not naming
  the three repositories here.
- **On macOS.** The tables above come from GitHub-hosted `macos-latest` and `macos-26`
  runners on October 22 (both macOS 26.6.2, image 20261013.0424.1, Apple silicon), with
  Homebrew's openssl@3 3.6.5 and openssl@4 4.0.3 and the system LibreSSL 3.3.6. Both labels
  gave the same results. All certificates and passwords were made up for the test.
- Each test ran once, by us. This is not an independent reproduction.

[`reproduce/`](reproduce/) has the macOS workflow and scripts, their raw output, the
replay totals, and `check.py`, which checks the raw output against the results in this
note's tables and the replay totals. It does not read this page; we compared the page with
the raw output separately.

## Limits

- The replay ran Linux builds of OpenSSL, not Homebrew's macOS bottles. The macOS runs cover
  the claims in the tables, not all 2,031 calls.
- Only workflow `run:` lines: not the scripts they call, composite actions, private
  repositories or self-hosted runners.
- We used a synthetic RC2-40 `.p12`, not an Apple Developer export, and stopped at
  `security import`: no `codesign` or notarization.
- We tested the image on October 22. What we
  say about later images comes from GitHub's software lists and release notes, read on December 24.

Corrections can be sent to hello@cybernative.ai. We will publish dated corrections here.
