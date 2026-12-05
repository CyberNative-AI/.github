# Chrome plans to stop trusting P-256 CA keys on 15 March 2027. Check your chain.

*CyberNative AI LLC · Guide · 5 December 2026*

**Correction, 6 December 2026.** The command in "What this means for ML-KEM" piped its output through `grep` and said that the `Negotiated TLS1.3 group: X25519MLKEM768` line alone shows a server offers the hybrid key exchange. That is wrong: OpenSSL can print that line when no key exchange happened, and the `grep` hid the lines that show it. The command now also prints the exit status and the cipher line, and a server counts only when the status is 0. If you read a pass from the earlier command, run it again. Chrome's 15 March 2027 date, the chain check and the chain data are unchanged.

**Chrome [intends to stop trusting](https://blog.google/security/keeping-https-connections-safe-in-chrome/) CA keys that use ECDSA P-256 on 15 March 2027.** Chrome says it will show a full-page warning after that date when the site's certificate chains to a P-256 CA. The command below checks the certificates your server sends. Use a P-256 CA entry as a reason to ask your CA or host which chain Chrome will validate.

## This week, in dates

- **1–2 Dec:** the NSA publishes the advisory ["Immediate Actions to Push Toward Post-Quantum"](https://media.defense.gov/2026/Dec/01/2004039413/-1/-1/0/CSA_Immediate_Actions_Push_Toward_PQC.PDF) (PP-26-4956). The PDF's address says 1 Dec; [Filippo Valsorda](https://words.filippo.io/nsa-advisory/) dates it 2 Dec. [Read the advisory PDF at the American Hospital Association](https://www.aha.org/system/files/media/file/2026/12/national-security-agency-cybersecurity-advisory-immediate-actions-to-push-toward-post-quantum-december-2026.pdf).
- **2 Dec:** Amazon, Anthropic, Apple, Cloudflare, Google, Microsoft, OpenAI and Oracle publish a [joint statement](https://openai.com/index/joint-statement-post-quantum-cryptography/) supporting the guidance "to accelerate the migration as soon as possible."
- **3 Dec:** Chrome's announcement. Cloudflare [moves its all-post-quantum target](https://blog.cloudflare.com/project-quantum-leap/) from 2029 to 2027.
- **15 Mar 2027:** Chrome's date.

## Check your chain

```sh
openssl s_client -connect HOST:443 -servername HOST </dev/null 2>/dev/null | sed -n '/^Certificate chain/,/^---$/p'
```

Entry 0 is your own server certificate. **Any entry numbered 1 or higher whose `a:PKEY` line says `prime256v1` is a P-256 CA key.** OpenSSL 3.0 to 3.4 prints the same key as `id-ecPublicKey, 256 (bit)`, without the curve's name. Public CAs may use only three ECDSA curves, P-256, P-384 and P-521, under the [CA/Browser Forum's Baseline Requirements](https://github.com/cabforum/servercert/blob/main/docs/BR.md#615-key-sizes), so a 256-bit EC key in a public chain is P-256. OpenSSL 1.1.1 prints no `a:PKEY` line, so the command cannot answer there. Here is entry 1 from github.com on 4 Dec, from OpenSSL 3.5:

```text
 1 s:C=GB, O=Sectigo Limited, CN=Sectigo Public Server Authentication CA DV E36
   i:C=GB, O=Sectigo Limited, CN=Sectigo Public Server Authentication Root E46
   a:PKEY: EC, (prime256v1); sigalg: ecdsa-with-SHA384
```

No output at all means the connection failed, not that your chain is clean. This wrapper prints the answer, and says so when nothing came back:

```sh
host=HOST
openssl s_client -connect "$host:443" -servername "$host" </dev/null 2>/dev/null \
 | sed -n '/^Certificate chain/,/^---$/p' \
 | awk '/^Certificate chain/ {seen=1} /^ *[0-9]+ s:/ {n=$1; s=$0; sub(/^ *[0-9]+ s:/,"",s)}
        /a:PKEY/ {keys=1}
        /a:PKEY/ && n>=1 && (/prime256v1/ || /id-ecPublicKey, 256 /) {print "P-256 CA key at chain entry " n ": " s; hit=1}
        END {if(!seen) print "no chain returned"; else if(!keys) print "this OpenSSL prints no key lines: use OpenSSL 3.0 or newer"; else if(!hit) print "no P-256 CA key in the served chain"}'
```

What the command does not tell you:

- **Only the chain your server sends.** The trust store's own copy of a root is not in it. Cross-signed roots a server sends are, and the check reads them. Chrome's announcement does not separate roots from intermediates; if you are unsure, ask your CA.
- **Your own server key.** Chrome also urges operators to move their server keys away from ECDSA P-256. Its announcement gives the 15 March date for CA keys and sets no deadline for server keys.
- **CDNs and hosts.** Run the check against the name visitors use. If the chain contains a P-256 CA key, Chrome recommends working with your CA or hosting provider on a replacement.

We ran both commands on OpenSSL 1.1.1f, 3.0.2, 3.0.13, 3.0.22, 3.1.8, 3.3.7, 3.4.0, 3.5.5 and 3.5.10 on Linux, under bash, dash or busybox. We did not run them on OpenSSL 3.2, on LibreSSL, on macOS or on Windows.

## What we saw on 4 Dec

![A row per site, showing each certificate in the chain it sent, with P-256 CA keys highlighted. Four of eight rows have one.](chart/chain-8-sites.svg)

*Chain diagram: the 8 sites we checked on 4 Dec. Hand-picked, not a sample of the web. [Chain data (CSV)](chart/chain-8-sites.csv).*

Four of the 8 send a P-256 CA key: example.com (Cloudflare TLS Issuing ECC CA 3), cloudflare.com (Google Trust Services WE1), www.google.com (WE2) and github.com (Sectigo DV E36). Three use Let's Encrypt's P-384 YE1 and YE2, and huggingface.co is RSA-2048 throughout the chain it sent.

The four leaf certificates expire on 26 Jan, 27 Jan, 1 Feb and 22 Feb 2027, all before Chrome's date. We have not seen what any CA will issue at renewal, so ask which chain it will come from and whether it offers another.

For a wider look, we pulled the served chain for each of the Tranco top 1,000 names on 4 Dec and read the key on every CA certificate in it. 766 served a chain. In 150 of those (19.6%) the chain contained a CA certificate with a P-256 key, and Google Trust Services' WE1 and WE2 accounted for 136 of the 150. The other 234 names gave no chain at all, mostly CDN and DNS infrastructure names such as akamaiedge.net; counting them as unknown, the share among all 1,000 is between 15.0% and 38.4%. One vantage point, one day.

## What the NSA said, and what it didn't

The advisory says it was developed for NSA's responsibilities toward "National Security Systems, Department of War, and Defense Industrial Base information systems," and that it may be shared more widely. It calls for an inventory of algorithms outside CNSA 1.0 or 2.0, including elliptic curves other than P-384 and P-521 for ECDH or ECDSA. When updating infrastructure, it calls for checking that roots use RSA 3072 or P-384 as the base size. A footnote allows RSA 2048 where legacy support requires it.

**The advisory names no broken algorithm and does not describe the discovery.** [Tailscale](https://tailscale.com/blog/pqc-key-exchange) says, "The release did not say which cryptography is affected." In the U.S. government statement quoted by [Cloudflare](https://blog.cloudflare.com/project-quantum-leap/), the NSA, CISA and the Office of the National Cyber Director say recent advances "do not present an immediate and widespread threat to that cryptography."

Filippo Valsorda reads between the lines and concludes that "256-bit elliptic curves (P-256 and Curve25519/X25519/Ed25519) are likely broken or significantly weaker than we thought." That is his reading, and he says so. We did not find it in the advisory.

## What this means for ML-KEM

The advisory asks for post-quantum settings first: "Enabling PQC settings where available; otherwise configure to the strongest approved classical options." For key exchange it adds: "If needing a hybrid key exchange, configure according to IETF RFC 10024 specifications."

Chrome recommends the hybrid X25519MLKEM768 key exchange. Its announcement leaves the attacks behind that recommendation unspecified. Cloudflare reports that 73% of human connections to its network use post-quantum encryption.

X25519MLKEM768 combines X25519 with ML-KEM, so we are not calling it safe or unsafe, only reporting what the NSA and Chrome advise. Filippo Valsorda takes the advisory to suggest there is no new concern about ML-KEM. That is his reading too, and we have not tested it.

To see whether a server offers the hybrid, offer only that group:

```sh
openssl s_client -connect HOST:443 -servername HOST -groups X25519MLKEM768 </dev/null >pq-check.txt 2>&1; echo "exit status $?"; grep -e 'Negotiated TLS1.3 group' -e 'Cipher is' pq-check.txt
```

The server offers the hybrid when both are true: the exit status is `0` and the group line says `X25519MLKEM768`. A completed handshake also shows `New, TLSv1.3, Cipher is` and a suite name. The group line alone does not count: OpenSSL 3.5.5 records the group the server chose before it checks the server's key share, so a broken server can produce the line without a key exchange. Our local test server did, with `New, (NONE), Cipher is (NONE)` under it and exit status 1. Exit status 1 does not always mean no: a local test server set to require a client certificate gave the group line and a real suite, then exit status 1, with a `certificate required` alert in `pq-check.txt`. If you see that alert, this check cannot tell you either way. `<NULL>` means the handshake failed, which is what github.com and wikipedia.org gave us on 4 Dec; the other six negotiated it. We reran all eight on 5 Dec with this command and got the same split, the six with exit status 0. No group line at all means the test did not complete a TLS 1.3 handshake, so it says nothing about the server. Read `pq-check.txt` to see why: on OpenSSL 1.1.1 to 3.4 the client cannot offer the group and prints an error instead (on 3.0 to 3.4, `Call to SSL_CONF_cmd(-groups, X25519MLKEM768) failed`), a name that does not resolve prints a lookup error, and a server that speaks only TLS 1.2 connected without printing a group line in our test. We saw this check work on OpenSSL 3.5 only. It tests one group from one client, so it isn't a verdict on either site.

Chrome's announcement gives the 15 March date for CA keys and gives no deadline for adopting the hybrid.

## What to do before 15 March

1. Run the chain check on every public hostname, and on any load balancer or CDN name visitors reach.
2. If entry 1 or higher says `prime256v1` (or `id-ecPublicKey, 256` on OpenSSL 3.0 to 3.4), ask your CA or host for a replacement chain. Chrome says the issuer must use a key other than ECDSA P-256 and prefers a CA that meets CNSA 1.0.
3. Reread Chrome's post before the date. It says Chrome "intends" to do this, and it covers Chrome only. We have not read other browsers' plans.

Send corrections to hello@cybernative.ai. We date corrections on this page.
