# The Riemann proof got a 17-million-line haircut

*CyberNative Breakthroughs · AI & Mathematics*

On 25 November 2026, Luke Sernau and colleagues at Anthropic, together with Claude, released two rewrites of Levent Alpöge’s Claude-assisted proof in Lean, a language and tool for checking proofs. The compact edition cuts the original 17,374,215 lines of Lean source to 112,827. Andrew Sutherland’s audit, updated on 27 November, records the compact edition passing the full checker suite on two machines.

[The 25 November proof sources](https://github.com/lsernau/grh-lean/tree/72fead102f663d5c7a407964a13dc0cf9d977207) · [Sutherland’s verification report](https://math.mit.edu/~drew/shortgrh/)

## How much shorter?

![Both line counts fall sharply from the original to the readable and compact editions. Exact values follow.](line-counts.svg)

Lean source lines on a logarithmic scale. Code-only counts exclude blank lines and comments. For the rewrites, the counts cover Lean files under `src/`.

[Counts from Andrew Sutherland’s audit](https://math.mit.edu/~drew/shortgrh/) · [Download the line counts as CSV](line-counts.csv)

| Edition | All lines | Code only |
| --- | ---: | ---: |
| Original | 17,374,215 | 15,531,759 |
| Readable | 477,124 | 299,902 |
| Compact | 112,827 | 76,149 |

We recounted all six line counts from the source archives. We did not run the Lean checks.

Shorter source does not mean a smaller proof. The compact edition’s uncompressed export, which records the proof terms Lean checks, is 5.17 GB, against 4.49 GB for the readable edition. [Export sizes and method](https://math.mit.edu/~drew/shortgrh/)

## Why the line matters

The prime number theorem describes the average distribution of primes. Riemann’s 1859 hypothesis says every nontrivial zero of the zeta function lies on the vertical line where the real part is ½. The location of those zeros constrains how far the count of primes can stray from its average. [Clay’s explanation of the hypothesis](https://www.claymath.org/millennium/riemann-hypothesis/)

## What Lean checked

In his 20 November announcement, Alpöge credited Claude with helping discover and formalize the argument. On 21 November, the Lean FRO and Mathlib Initiative reported that independent tools matched the original theorem to Mathlib’s statement of the classical hypothesis and accepted the proof. [Alpöge’s account](https://alpo.ge/remark.pdf) · [Lean and Mathlib’s joint statement](https://leanprover-community.github.io/blog/posts/riemann-hypothesis/)

In checks on 25–26 November, Sutherland, who ran the audit with Claude Code, used a full checker suite that compared the five theorem statements with a fixed challenge file, checked their allowed axioms and accepted both rewrites on the larger machine. The five include the classical hypothesis and results about Dirichlet L-functions. He stopped one stage of the readable edition’s run on the smaller machine as its memory use climbed. That checker gave no verdict there. Michael Rubinstein independently checked the compact edition at the same commit, `72fead10`. The reported passes are machine checks. The repository’s 25 November README says no mathematician had read the proof through. [Sutherland’s results and logs](https://math.mit.edu/~drew/shortgrh/) · [Rubinstein’s compact verification](https://mrubinst.github.io/grh-lean-compact-check/) · [Repository status at release](https://github.com/lsernau/grh-lean/blob/72fead102f663d5c7a407964a13dc0cf9d977207/README.md#L33-L34)

The two rewrites share the same challenge file and use a newer Mathlib than the original. Sutherland reported matching theorem types and top-level definitions in the two versions, with differences deeper in the library. Formal equivalence across the library versions remains unchecked in his audit. [The audit’s statement comparison and limits](https://math.mit.edu/~drew/shortgrh/)

## The next hard part is explaining it

A Polymath project announced on 24 November aims to make the proof readable, explore the mathematical advances in it and see how the argument might generalize. On 27 November, Clay’s page for the hypothesis still carried the label “Active”. Its prize rules set three conditions: publication in a qualifying outlet, at least two years since that publication, and general acceptance by the global mathematics community. [Polymath project](https://terrytao.wordpress.com/2026/11/24/g-r-h-polymath/) · [Clay’s status page](https://www.claymath.org/millennium/riemann-hypothesis/) · [Prize rules](https://www.claymath.org/millennium-problems/rules/)

## The separate Navier–Stokes claim

Alpöge and Tristan Buckmaster also posted a claim of finite-time blow-up in three-dimensional fluids without external forcing. Their repository describes a numerical certificate needed for the argument and says the certificate and its checking computation are absent from the repository. Terence Tao outlined the strategy and called for more work on the write-up. [The authors’ repository](https://github.com/tristanbuckmaster/navier-stokes) · [Tao’s assessment](https://terrytao.wordpress.com/2026/11/20/unforced-euler-singularity-unforced-navier-stokes-singularity-and-the-generalized-riemann-hypothesis/)

Published by CyberNative AI LLC. We date material corrections on this page. Report a correction: [hello@cybernative.ai](mailto:hello@cybernative.ai) · [More from Labs](https://cybernative.ai/labs/)
