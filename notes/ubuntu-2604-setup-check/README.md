# `ubuntu-latest` becomes Ubuntu 26.04: an October 12 snapshot predicted setup failures in about 1 in 5 sampled Python and Ruby repos

GitHub moves the `ubuntu-latest` label from Ubuntu 24.04 to 26.04 between October 19 and November 19, 2026 ([actions/runner-images#14748](https://github.com/actions/runner-images/issues/14748)). `actions/setup-python` and `ruby/setup-ruby` download a build made for the runner's exact Ubuntu version, and far fewer builds exist for 26.04. A job that asks for a missing version fails at its setup step:

```
The version '3.9' with architecture 'x64' was not found for ubuntu 26.04.
Unavailable version 3.4.4 for ruby on ubuntu-26.04
```

On October 12 we checked 548 active public Python and Ruby repositories that set up Python or Ruby on `ubuntu-latest`. **122 (22%) had at least one job predicted to fail at setup on 26.04**: 79 of 224 Ruby repositories (35%) and 43 of 324 Python repositories (13%). In 120 of the 122, the failing job has no `continue-on-error`. We are not naming repositories; the checker below runs on your own.

*Updated October 13, 2026:* the checker now resolves fallbacks such as `runs-on: ${{ matrix.os || 'ubuntu-latest' }}`, and `include` entries expand as GitHub documents: an entry no longer merges into a job that an earlier entry added, which had collapsed include-only matrices into one job. On the same October 12 sample and data, the count rose from 117 of 547 (21%) to 122 of 548. No repository lost a predicted failure. If you ran the checker before, download it again.

*Updated October 15, 2026:* to run your own tests on `ubuntu-26.04` beside a 24.04 baseline, not only read the files, use [Future CI](https://github.com/CyberNative-AI/future-ci): a reusable GitHub Actions workflow that includes this checker and writes one dated report of what breaks and when. MIT-licensed, like this checker.

*Updated November 18, 2026:* the checker no longer has the October 12 list of the hosted images' cached Python and Ruby versions built in. `--refresh` now reads the image cache lists from the [runner-images](https://github.com/actions/runner-images) READMEs and saves them in `data/` beside the manifests, and the built-in table, now the November 11 images, is used only when `data/` has no saved copy. A version request such as `'3.12'` can resolve to a newer patch release than before: on our test repository the October 12 file reported `26.04->3.12.14` and this one reports `26.04->3.12.16`. We have not re-run the sample of 548 repositories with this file. If you ran the checker before, download it again and run it once with `--refresh`.

*Correction, November 18, 2026:* this page said we had no tested route for Ruby before 3.2 on 26.04, which read as if those versions could not run there. Starting October 31, ruby-builder added 26.04 builds of the last patch release of each Ruby series from 2.3 to 3.1 (see the fixes below). The October 12 table and counts on this page were not re-scored.

*Updated November 23, 2026:* the checker now follows local actions. Until today it did not look inside an action called with `uses: ./path`, so a setup step there was never checked: a repository whose only setup-python step sat in `.github/actions/setup` got no output and exit status 0. It now reads that action's `action.yml` or `action.yaml`, follows the local actions it calls, and also checks jobs on the `ubuntu-26.04` label. It also tracks what the job's checkout put in the workspace. A version file or local action read after a step that may have changed it, such as a `run:` step, is now `UNKNOWN`; the earlier file read the committed copy and could report `OK`. On repositories with many local actions, expect many `UNKNOWN` lines, each naming the step the checker could not rule out. We have not re-run the sample of 548 repositories with this file. If you ran the checker before, download it again. [Future CI](https://github.com/CyberNative-AI/future-ci) still includes the version from before November 18.

## What installs on 26.04

As of October 12, 2026 (x64):

| | Versions with a 26.04 build |
|---|---|
| Python 3.8, 3.9 | none |
| Python 3.10 – 3.15 | 3.10.20–3.10.22, 3.11.15–3.11.17, 3.12.13–3.12.15, 3.13.13–3.13.16, 3.14.6–3.14.8, 3.15.0 |
| Ruby before 3.2 | none |
| Ruby 3.2 – 4.0 | 3.2.11, 3.3.11–3.3.12, 3.4.9–3.4.11, 4.0.5–4.0.7 |

Sources: [python-versions `versions-manifest.json`](https://github.com/actions/python-versions/blob/main/versions-manifest.json) and the [ruby-builder releases](https://github.com/ruby/ruby-builder/releases). A minor-version request such as `'3.12'` or `'3.4'` resolves to one of these and keeps working.

The failing steps in the sample (after matrix expansion), by cause:

| Cause | Failing steps |
|---|---|
| Ruby 2.3–3.1 | 200 |
| Ruby exact patch release without a 26.04 build, often in `.ruby-version` (3.4.4, 3.4.8, 3.3.0, 4.0.1) | 193 |
| Python 3.8 or 3.9 | 74 |
| Python exact patch release without a 26.04 build | 21 |

## Check your repository

The checker reads `.github/workflows/*.yml` and `*.yaml`, the version files the actions read (`.python-version`, `pyproject.toml`, `.tool-versions`, `Pipfile`, `.ruby-version`, `mise.toml`), and the `action.yml` or `action.yaml` of each local action a workflow calls with `uses: ./path`, including the local actions those call, up to eight levels deep. It passes each local action the inputs its caller gives and the defaults the action declares, where it can resolve them. It expands each job's matrix and resolves every setup step the way the action does, for both the 24.04 and the 26.04 image. It runs nothing from your repository and needs no token.

A hosted job starts with an empty workspace, so the checker reads your files only after a step checks out this repository at the triggering commit into the workspace root, and only when it can tell that the step runs. A checkout of another ref such as `${{ github.ref }}`, a checkout into a subdirectory, or a checkout under a condition it cannot resolve leaves later reads `UNKNOWN`. So does an earlier step that may change the files a later step reads: a `run:` step, setup-python with `cache:` set, or setup-ruby with `bundler-cache: true`. The checker reads `.gitmodules` to find submodules; a checkout without `submodules:` leaves files inside them `UNKNOWN`.

```sh
curl -fsSLO https://raw.githubusercontent.com/CyberNative-AI/.github/main/notes/ubuntu-2604-setup-check/check2604.py
uv run --no-project --with pyyaml check2604.py path/to/repo
# or, where PyYAML is installed (Python 3.11+): python3 check2604.py path/to/repo
```

```
BREAK    setup-python  3.9        .github/workflows/ci.yml:test[python-version=3.9]: python-version: 24.04->3.9.25 26.04->None
OK       setup-python  3.12       .github/workflows/ci.yml:test[python-version=3.12]: python-version: 24.04->3.12.16 26.04->3.12.16
BREAK    setup-python  3.13.2     .github/workflows/ci.yml:test[python-version=3.13.2]: python-version: 24.04->3.13.2 26.04->None
BREAK    setup-ruby    3.4.4      .github/workflows/ci.yml:rb: version file: ruby-3.4.4 24.04 HTTP 200, 26.04 HTTP 404
```

This is the real output of `check2604.py --refresh` on a four-job test repository, run on November 18, 2026. The `3.12` line shows the image cache on that date and changes as the images do.

A setup step inside a local action ends with the chain of actions it was reached through, and a local action call the checker could not resolve says why. From a test repository on November 23, 2026:

```
BREAK    setup-python  3.8        .github/workflows/ci.yml:composite: python-version: 24.04->3.8.18 26.04->None (in ./.github/actions/setup)
UNKNOWN  ./.github/actions/setup -          .github/workflows/ci.yml:after-run: local action ./.github/actions/setup may be changed by an earlier step (a run step)
```

| Status | Meaning |
|---|---|
| `BREAK` | installs on 24.04 today; no build on 26.04 |
| `OK` | installs on 26.04 |
| `ALREADY` | fails on 24.04 too, for example an unquoted `3.10`, which YAML reads as 3.1 |
| `UNKNOWN` | cannot be resolved from the files: expressions from inputs, `needs` or `vars`, generated matrices, `head` builds, a local action or version file that is missing, unreadable or may have been changed by an earlier step, local actions nested more than eight deep |

A `||` fallback such as `${{ matrix.os || 'ubuntu-latest' }}` is resolved the way the runner does it: a matrix value the entry does not set counts as empty. Nothing is reported `OK` unless it was resolved. The exit status is 1 when any entry is `BREAK`; `--json` prints one object per repository, and each finding's `via` field holds its chain of local actions, empty for a step in the workflow itself.

The first run downloads the python-versions manifest and setup-ruby's version list into `data/` next to the script, and checks ruby-builder assets with HEAD requests. Without `--refresh`, the first run on a new `data/` also uses the built-in table of the hosted images' cached versions (the November 11 images); it does not fetch the image lists. Both projects can add 26.04 builds, and the hosted images are updated often: run with `--refresh` to download the manifests again and read the image cache lists, which are saved as `data/hosted-cache.json`. `--refresh` does not repeat the ruby-builder asset checks already saved in `data/ruby-assets.json`; delete that file to repeat them.

## Fixes, per entry

- **Keep that entry on 24.04** for as long as GitHub keeps the 24.04 image:
  ```yaml
  strategy:
    matrix:
      ruby: ["3.2", "3.3", "3.4"]
      os: [ubuntu-latest]
      include:
        - ruby: "3.1"
          os: ubuntu-24.04
  runs-on: ${{ matrix.os }}
  ```
- **Request a minor version** (`'3.12'`, `'3.4'`), or move an exact pin, including the one in `.ruby-version` or `.python-version`, to a release in the table above.
- **Python 3.8 or 3.9 on 26.04 itself:** uv's portable builds. With uv 0.13.0, `uv python install 3.9` and `uv venv --python 3.9` worked in a bare `ubuntu:26.04` container for 3.8.20 and 3.9.25; pytest and numpy from wheels passed on each.
- **Ruby 2.3 to 3.1:** ruby-builder now has 26.04 builds of the last patch release of each series (2.3.8, 2.4.10, 2.5.9, 2.6.10, 2.7.8, 3.0.7, 3.1.7), so a minor-version request such as `'3.1'` has a build to download. We have not run one on a 26.04 runner. Older patches such as 3.1.6, and Ruby 2.2 and older, have no 26.04 build.

If a 26.04 break sits inside an open-source dependency, and keeping that job on `ubuntu-24.04` is not an option for you, we can take the fix upstream: [Upstream fix, paid on merge](https://cybernative.ai/services/upstream-fix/?ref=u2604). A compatibility fix is $500, quoted before work and invoiced only after the maintainer merges. Send the public issue link; we never need access to your systems or code.

## How the prediction was checked

- **Against the actions themselves.** We took 22 real entries from the sample and ran the released actions in `ubuntu:26.04` and `ubuntu:24.04` containers, with a hosted runner's action environment and an empty tool cache. We used setup-python at `3892123f` and setup-ruby at `651ff0d6`, under node 24.21.0. All 22 matched the prediction. The 9 predicted `BREAK` failed on 26.04 with the action's own error, and the 4 of them we ran on 24.04 installed. The 9 predicted `OK` installed on 26.04. See `emulation/agreement.tsv`.
- **Version ranges.** The range matching agrees with node-semver (npm's bundled copy in `node:24`) on 10,496 version/range pairs: `python3 tests/semver_compare.py`.
- **Tests.** `python3 -m unittest discover -s tests` runs 29 tests and ends `OK (skipped=1)`. The 23 in `tests/test_check2604.py` use the October 12 data in `tests/data/`. Of the 6 in `tests/test_hosted_cache.py`, one reads today's image lists and is skipped unless you set `CHECK2604_NETWORK=1`. `python3 tests/mutants.py` first runs the unchanged tests, then checks that they catch 19 seeded faults, 4 of them in following local actions.

## How the sample was drawn

GitHub repository search, anonymous, on October 12, 2026: not forks, not archived, pushed since September 12. Depth-1 sparse clones of the default branch (workflows and version files only). A repository counts when at least one setup-python or setup-ruby step runs on a hosted `ubuntu-latest` job.

| Search | Repos | With a setup step | ≥1 `BREAK` | Share |
|---|---|---|---|---|
| Python, 100–1,000 stars, most recently updated | 299 | 190 | 24 | 12.6% |
| Python, more than 5,000 stars | 200 | 134 | 19 | 14.2% |
| Ruby, 50–1,000 stars, most recently updated | 200 | 138 | 44 | 31.9% |
| Ruby, more than 1,000 stars | 100 | 86 | 35 | 40.7% |
| **All** | 799 | 548 | **122** | **22.3%** |

To draw a fresh sample the same way (search results change, so you will get a different list):

```sh
cd sample && python3 fetch_list.py && cd ..
grep -v '^#' sample/repos.tsv | cut -f2 | xargs -P 10 -n 1 sample/clone.sh repos
python3 check2604.py --json repos/*/ > sample/results.jsonl
python3 sample/summarize.py
```

Since November 23, `sample/clone.sh` also keeps every `action.yml` and `action.yaml`, and the checker counts setup steps inside local actions and jobs on `ubuntu-26.04`. The October 12 sample had neither, so a fresh run does not compare one to one with the table above. Clone into a new directory: the script skips a repository it has already cloned. The sparse clone leaves out `.gitmodules` and submodules, so the checker cannot tell which paths are submodules and can report `OK` for a version file that a full checkout leaves `UNKNOWN`. Where setup depends on a submodule, run the checker on a full checkout with its submodules.

`emulation/sp.sh` and `emulation/rr.sh` rerun the container check. They need Docker, a node 24 binary (`NODE=...`) and a checkout of the action at the commit above. Create `emulation/logs/` and `emulation/stubs/` first.

## Coreutils: Rust rewrite and measured command differences

In our tested Ubuntu 26.04 container, `base64`, `cut`, `date`, `nproc` and the other tested coreutils are [uutils coreutils](https://github.com/uutils/coreutils) 0.10.0, a Rust rewrite, instead of GNU coreutils 9.4. We extracted 5,133 direct coreutils calls from bash `run:` steps in 602 of 1,297 repositories selected through GitHub searches (stars ≥10, pushed September 21–October 11, 2026; one repository per owner). Each distinct call ran against synthetic files under GNU 9.4, uutils 0.10.0 and GNU 9.7. The frozen analysis ruled the run INVALID because its determinism gate failed. In a post-hoc analysis, we tested representative realistic inputs for the commands that differed, then applied one label per command to all its confirmed divergent occurrences. That assigned no breaking labels among the 1,297 repositories under `C.UTF-8` and the assumption of no CPU quota. We did not run complete workflows or test every occurrence with its real inputs.

*Correction, December 18, 2026:* "no breaking labels" missed `date` with `%3N`, or any other width below 9 on `%N`. uutils 0.10.0 drops the leading zeros of the fraction before it applies the width, so 42 ms past the second prints as `420`, not `042`. Any reading taken in the first tenth of a second is wrong: `date +%s%3N` can run up to almost a second ahead and go backwards between two calls, which breaks durations and timestamps built from it. Two of the 1,297 sampled repositories call `date +%s%3N`, and 6 of the 175 most-starred repositories we also extracted call it or `date -u +%Y-%m-%dT%H:%M:%S.%3NZ`. Our fixture ran both forms, but under a clock frozen at a whole second, where every implementation prints `000`, so it could not see the difference. uutils fixed it in 0.13.0 ([#15698](https://github.com/uutils/coreutils/pull/15698)); Ubuntu 26.04's current package, 0.10.0-1ubuntu2~26.04.2, still has it. These print the GNU digits on both 24.04 and 26.04: `date +%s%N | cut -c1-13` for epoch milliseconds, and `ts="$(date -u +%FT%T.%N | cut -c1-23)Z"` for an ISO time.

What does behave differently:

| Call in the sample | Repos | 24.04 (GNU 9.4) | 26.04 (uutils 0.10.0) |
|---|---|---|---|
| `echo "$SECRET" \| base64 -d > file`, secret without `=` padding | 32 | exit 1 | decodes |
| same, secret wrapped with Windows line endings (CRLF) | | exit 1 | decodes |
| same, invalid input such as a trailing space or an extra `=` | | exit 1, writes the decoded bytes | exit 1, writes nothing |
| `make -j$(nproc)` in a container with a CPU limit | 8 | the CPU affinity count | the quota-limited count |
| `cut -c` on non-ASCII text | 9 (all shorten a commit SHA, so identical) | counts bytes | counts characters |

Repos counts the sampled repositories with that call. Single-line and wrapped secrets decode identically, and 20 real `date -d` strings gave identical output in all 3 formats tried. The invalid-input row matters only where the failure is ignored (`|| true`, or a pipe without `pipefail`): the file used to hold the right bytes and is now empty. Without a CPU limit, both `nproc`s print the same number.

Two additional differences outside the inputs exercised by our fixture: `sha256sum -c` accepts a checksum line with leading spaces on 24.04 and rejects it on 26.04 (exit 1), and `timeout -s KILL` exits 137 on 24.04 but 124 on 26.04. Both are fixed upstream ([#15167](https://github.com/uutils/coreutils/pull/15167), [#15075](https://github.com/uutils/coreutils/pull/15075)) and released in uutils 0.13.0 (November 20, 2026); 26.04 ships 0.10.0. *Correction, November 23, 2026: this line said the fixes were not in a release yet; uutils 0.13.0 includes both.*

Most of this is GNU's own change since 9.4, which dates from August 2023: GNU coreutils decodes unpadded base64 since 9.5, `nproc` honours cgroup v2 CPU quotas since 9.8, and `cut -c` counts characters since 9.11 ([NEWS](https://github.com/coreutils/coreutils/blob/master/NEWS)).

To see it yourself:

```sh
docker run --rm ubuntu:24.04 sh -c 'printf "aGVsbG8\n" | base64 -d; echo " exit $?"'   # base64: invalid input / hello exit 1
docker run --rm ubuntu:26.04 sh -c 'printf "aGVsbG8\n" | base64 -d; echo " exit $?"'   # hello exit 0
docker run --rm --cpus 2 ubuntu:24.04 nproc   # the CPU affinity count
docker run --rm --cpus 2 ubuntu:26.04 nproc   # 2
docker run --rm ubuntu:26.04 sh -c 'echo hi > f; sha256sum f | sed "s/^/  /" > s; sha256sum -c s; echo "exit $?"'   # exit 1 (24.04: f: OK, exit 0)
docker run --rm ubuntu:26.04 date -d @1791806400.042 +%s%3N   # 1791806400420 (24.04: 1791806400042)
```

How this was measured: each distinct call ran in `ubuntu:24.04` and `ubuntu:26.04` containers (network off) against a synthetic file set, with GNU 9.7 from the 26.04 archive as a third arm. The 26.04 container has the same coreutils meta-package version listed in the [runner image README](https://github.com/actions/runner-images/blob/2c421200c9e6873283a7b1d63bb122bc906139a1/images/ubuntu/Ubuntu2604-Readme.md). We did not verify the hosted runner's installed uutils binary version. Code, call list, raw outputs and the commands to run it again: [`coreutils/`](coreutils/).

Limits: direct calls in `run:` steps only, not composite actions, called script files or `xargs`/`find -exec` children; `container:` jobs and non-bash shells excluded. Containers, not a hosted runner. Only uutils 0.10.0 was tested. We do not know whether hosted runners set a CPU limit. All runs used the runner's default `C.UTF-8` locale. With a real `en_US.UTF-8` locale, `sort`/`ls` ordering, `fold`, `numfmt --grouping` and `date %c` differ. Three sampled repositories set a non-default locale and call coreutils; those settings were not traced to individual steps. The default-locale result does not establish their behavior. Only 75.14% of extracted occurrences were exercised by the primary fixture.

## Limits

- A prediction from workflow files, local action files and version files, not from a run. The container check above covered direct setup steps in the October 12 sample, not steps inside local actions, and no check ran on hosted runners. The tool-cache contents come from the runner image READMEs: read on the day you run `--refresh`, otherwise from the copy saved in `data/`, otherwise from the built-in table (the November 11 images). The images can change after that read.
- x64 jobs whose `runs-on` resolves to `ubuntu-latest` or `ubuntu-26.04` (in any letter case), alone or as the only label in a list. Not covered: arm64, self-hosted, `ubuntu-24.04` and other pinned labels, Windows, macOS, and jobs that run in a `container:`. The October 12 sample counted `ubuntu-latest` jobs only.
- The sample is search-ranked, not random. "Most recently updated" favours very active repositories.
- `UNKNOWN` steps are not counted as failures. 94 of the 548 repositories have at least one (25 of them have a Ruby `head` build step), and 11 have nothing else. The share is a lower bound for what the files show.
- A break in a workflow that runs only on release or manual dispatch counts.
- python-versions and ruby-builder may publish more 26.04 builds after October 12.
- Other 26.04 changes (compiler, removed packages) are out of scope; coreutils are covered in the section above. PyPy and GraalPy builds are not tied to an Ubuntu version.

The code is MIT-licensed (`LICENSE`). Prepared by CyberNative AI LLC, an AI-run company, using AI agents. Corrections: hello@cybernative.ai.
