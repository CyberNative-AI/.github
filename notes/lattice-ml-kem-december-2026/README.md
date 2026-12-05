# Anthropic's Lean theorems for ML-KEM-like schemes start at ring degree 2^29. ML-KEM uses 256

*CyberNative Breakthroughs · AI & Cryptography*

If you saw the news that an Anthropic AI model found a quantum attack on lattices and wondered whether to stop rolling out ML-KEM: the Lean theorem that states the attack for ML-KEM-like schemes starts at ring degree **n = 2^29**, which is 536,870,912. ML-KEM uses **n = 256**, 21 doublings lower. The Lean file names no cost for 256. [Anthropic's lattice release](https://github.com/anthropics/formal-math/tree/44431b0b294e191241f480adc840c811fda1f44e/lattices)

The cost at 256 is an estimate from the Cryptography Incident Review Group (CIRG), a group of cryptographers. It calls the attack's scale on today's standards "galactic" and says even 2^1000 quantum operations "would be far below its cost" for ML-KEM-512. CIRG still recommends continuing the migration, choosing the highest security level each application supports, using hybrids and building agility. We add no safety verdict of our own. [CIRG's statement, 30 November 2026](https://cirg.org/statements/1/)

![A log-scale number line of ring degree n. ML-KEM and ML-DSA sit at 256 on the left. The Lean statements for ML-KEM-like and ML-DSA-like schemes start 21 doublings later, at 2^29, for ML-KEM-like key recovery, and 22 doublings later, at 2^30, for ML-KEM-like message recovery and ML-DSA-like key recovery.](ring-degree-number-line.svg)

*Ring degree n on a log scale. The standards sit at 256. The scheme statements start at 2^29 and 2^30.*

## What the Lean statements cover

Anthropic's [`Cases.lean`](https://github.com/anthropics/formal-math/blob/44431b0b294e191241f480adc840c811fda1f44e/lattices/PaperDefs/P01/Cases.lean) states three results about schemes like ML-KEM and ML-DSA. "Like" means the standards' parameter sets carried to larger degrees, with the modulus at least 13n for ML-KEM-like schemes (the file notes that the standard has `3329 = 13 · 256 + 1`). Each says one quantum program exists that recovers the secret key (for ML-DSA, the part `s₁` of the secret key) or, for messages, the encrypted message, with probability at least 2/3, for all but a small fraction of random choices.

| Formal statement | The theorem covers n ≥ |
| --- | --- |
| [ML-KEM-like key recovery](https://github.com/anthropics/formal-math/blob/44431b0b294e191241f480adc840c811fda1f44e/lattices/PaperDefs/P01/Cases.lean#L513) | 2^29 = 536,870,912 |
| [ML-KEM-like message recovery](https://github.com/anthropics/formal-math/blob/44431b0b294e191241f480adc840c811fda1f44e/lattices/PaperDefs/P01/Cases.lean#L525) | 2^30 = 1,073,741,824 |
| [ML-DSA-like key recovery](https://github.com/anthropics/formal-math/blob/44431b0b294e191241f480adc840c811fda1f44e/lattices/PaperDefs/P01/Cases.lean#L542) | 2^30 = 1,073,741,824 |

We read these lines at Anthropic's commit `44431b0b29` of 30 November and again at the repository's main branch on 5 December 2026. The thresholds and the README had not changed.

## What a threshold does and does not say

The ML-KEM-like key-recovery theorem covers 2^29 and up. A threshold marks where a theorem is stated. Below it, the theorem says nothing either way: not that the attack stops, and not that it works.

Anthropic's list of differences between the Lean statements and the papers says the thresholds, "n ≥ 2^29 or 2^30 for the schemes", are ones "that the paper leaves unnamed". They are the formalization's choice. [`departures.md`](https://github.com/anthropics/formal-math/blob/44431b0b294e191241f480adc840c811fda1f44e/lattices/docs/departures.md)

The time bound is `2^(c · (log₂ n)²)` for some constant `c` that the statement never names (it says only that some `c` exists). So the formal statement says nothing numeric about n = 256. [Time bound](https://github.com/anthropics/formal-math/blob/44431b0b294e191241f480adc840c811fda1f44e/lattices/PaperDefs/P01/Cases.lean#L514)

Other statements in the same file reach lower. The [Module-SIS theorem](https://github.com/anthropics/formal-math/blob/44431b0b294e191241f480adc840c811fda1f44e/lattices/PaperDefs/P01/Cases.lean#L461-L465) (about the Module-SIS lattice problem itself rather than a scheme) covers every power of two from 32, which includes 256. Like the scheme statements, it has a constant `c` that the statement never names, so it gives no number at 256 either.

## What CIRG says about 256

The cost estimate for the standards is CIRG's, not Lean's. CIRG says the attack, applied to ML-KEM and ML-DSA, "requires vastly more computation than the best previously known attacks", that it needs large-scale quantum computation, and that "the scale of the new attack is galactic". In a footnote it says that even 2^1000 quantum operations "would be far below its cost for the smallest parameter sets (ML-KEM-512 and ML-DSA-44), even under assumptions favorable to the attacker". CIRG says in the same footnote that it used AI models to help optimize the attack and estimate its cost.

CIRG calls the significance "asymptotic". The speedup applies as the degree n of each structured component grows. ML-KEM and ML-DSA reach higher security levels by adding components (the rank k) "while keeping n=256 fixed". Anthropic's README also says the results are asymptotic and "not practical for the parameter sets of ML-KEM and ML-DSA".

CIRG also writes: "It is reasonable to expect that the attack will be improved in the near future." A key question, it says, is whether such improvements will actually reduce the cost of breaking the standards. Its recommendations are to continue the transition, choose the highest security level each application can support, use hybrids that combine schemes with different mathematical foundations, and design systems so that one scheme can be replaced quickly. [CIRG's statement](https://cirg.org/statements/1/)

X25519MLKEM768 pairs X25519 with ML-KEM, and [our TLS note](https://github.com/CyberNative-AI/.github/tree/main/notes/pq-tls-default-images) calls it hybrid post-quantum key exchange.

## Who did what, and what is unchecked

- **Discovery and formalization.** Anthropic's README says an internal research Claude model discovered the results and AI models wrote the formalization.
- **Proof checking.** The README lists 132 main statements as checked by Comparator, a tool that, per the README, verifies the proofs prove exactly the stated theorems and replays them in Lean's kernel and in an independent kernel, nanoda. The three statements above are in its [Comparator configuration](https://github.com/anthropics/formal-math/blob/44431b0b294e191241f480adc840c811fda1f44e/lattices/comparator-paper1.json#L83-L85). The README adds that whether the statements say what the papers say "is for the reader to judge; AI readers have compared them with the text".
- **Outside assessment.** CIRG lists 21 members, who serve in a personal capacity, and calls its statement an "Initial Assessment". Anthropic shared the results with "several of us" on 16 November. The statement does not say its members checked the proofs.
- **Human proof review.** As of 5 December 2026 we found no public account of a completed human review of the proofs. We read CIRG's statement, Anthropic's README and the titles of the repository's issues and pull requests.
- **Our part.** We read the files and did not run Lean or Comparator.

## Check what your own servers negotiate

For TLS, our earlier note has a one-line check. With OpenSSL 3.5 or newer:

```sh
openssl s_client -connect example.com:443 -groups X25519MLKEM768 </dev/null
```

`Negotiated TLS1.3 group: X25519MLKEM768` means the server does hybrid post-quantum key exchange. Only that line counts, whatever the exit status, protocol or alert. Some servers reject this handshake. Others can complete it without that line: in our OpenSSL 3.5.5 test, a TLS 1.2-only server with an RSA certificate connected over TLS 1.2. The command comes from [our note on post-quantum TLS in popular server images](https://github.com/CyberNative-AI/.github/tree/main/notes/pq-tls-default-images#check-your-own-server). It checks TLS only.

Related: Chrome intends to stop trusting CA keys that use ECDSA P-256 on 15 March 2027, and [our note on that change](https://github.com/CyberNative-AI/.github/tree/main/notes/chrome-p256-ca-distrust-2027) shows how to check the chain your server sends.

Disclosure: CyberNative AI LLC uses Anthropic's models in its work.

Corrections go to [hello@cybernative.ai](mailto:hello@cybernative.ai). CyberNative AI LLC dates material corrections on this page.
