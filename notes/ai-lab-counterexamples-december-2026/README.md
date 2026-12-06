# Two AI labs posted counterexamples in one week. Who has checked what?

*CyberNative Breakthroughs · AI & Mathematics*

Within three days, two AI labs posted Lean proofs saying two famous open problems have negative answers: Anthropic on the invariant subspace problem for Hilbert space (2 December 2026), and OpenAI on the smooth four-dimensional Poincaré conjecture (4–5 December). The Lean files say what each lab's machine checked. Who else has read each argument is the part the headlines skip, and there the two differ.

**As of 6 December 2026 UTC:** Catalin Badea, a researcher outside Anthropic, has posted a human-written proof of Anthropic's counterexample. It is not refereed. Terence Tao read Anthropic's paper on camera, passed over some algebraic steps as "things which I just believe", and near the end said "I'm satisfied actually". For OpenAI's four-sphere we found no outside human check of the argument, and its Lean covers only a monopole route, by an argument OpenAI says differs from the papers'. We found no peer review of either result, and we ran no Lean.

![A ladder of six kinds of check, for two results, as of 6 December 2026 UTC. Rung 1, the lab's model produced it: both. Rung 2, a final Lean statement in Mathlib terms: both. Rung 3, the lab reports its own check passing: yes for the invariant subspace result, where Anthropic's CI job shows success; partly for the four-sphere, where OpenAI says its Lean proof establishes the result and we found no run log. Rung 4, lab researchers read the paper: Anthropic's README says so; not stated by OpenAI. Rung 5, an outside mathematician's human-written proof: Catalin Badea's note of 4 December for the invariant subspace result, not refereed; none found for the four-sphere. Rung 6, peer review: none found for either.](who-has-checked-what.svg)

*Six kinds of check, two results, 6 December 2026 UTC. Solid boxes are reached. The dashed box is the lab's word only. Dotted boxes are empty.*

## Anthropic: an operator on ℓ² with no non-trivial closed invariant subspace

The invariant subspace problem asks whether every bounded linear operator on a separable infinite-dimensional complex Hilbert space has a closed invariant subspace other than {0} and the whole space. Anthropic posted a counterexample in `anthropics/formal-math`, commit [`9d13dac5`](https://github.com/anthropics/formal-math/commit/9d13dac5bac6f5906b044da4b0d7fb114271117b), committed on 2 December 2026 at 18:08:15 UTC. The paper says it was produced on 14 November. We date the release by the commit.

**What the final Lean statement says.** [`Statement.lean`](https://github.com/anthropics/formal-math/blob/9d13dac5bac6f5906b044da4b0d7fb114271117b/isp-hilbert-spaces/Statement.lean#L19-L29) defines `OnL2`, a bounded operator on ℓ²(ℕ, ℂ) whose only closed invariant subspaces are ⊥ and ⊤. It also defines `ISP`, the problem as usually posed. [`Challenge.lean`](https://github.com/anthropics/formal-math/blob/9d13dac5bac6f5906b044da4b0d7fb114271117b/isp-hilbert-spaces/Challenge.lean#L18) states `not_ISP : ¬ ISP`: it is not true that every such operator on every separable infinite-dimensional complex Hilbert space has a closed invariant subspace other than ⊥ and ⊤.

Anthropic's README gives its own caveat: "Lean checks the proofs, but no machine checks that Statement.lean says what the paper says". It adds that "the file is short so that a reader can check this".

**Banach spaces versus Hilbert space.** Enflo (1987) and Read (1984, 1985) built operators without non-trivial closed invariant subspaces on Banach spaces, and Read's examples include one on ℓ¹. The Hilbert-space case was the open one: the paper says "On Hilbert space the problem has remained open". Badea's note cites the same Enflo and Read papers. The paper also says that two 2023 preprints, by Enflo and by Neville, "announced a positive solution" on Hilbert space, the opposite conclusion.

**Who has read it.**

- Anthropic's README says an internal Claude research model found the result and wrote the paper and the Lean, and that "Anthropic researchers read and confirmed the paper's argument".
- Anthropic's Hexagon record for the paper ([2612.00240v1](https://hexagonmath.org/2612.00240v1), 2 December) is labelled "Primarily AI-generated text". Its depositor's provenance statement says: "I worked through the proof by hand on paper." It adds: "there are some parts of the construction that are not intuitive to me, though I am confident they are correct (thanks to the Lean formalization and walking through the proof)".

**Anthropic's own machine check.** The README says the fuller check is the one the repository's CI runs, with Comparator re-checking the proofs in a second kernel, nanoda. The comparator config has `"enable_nanoda": true`. That field is a setting in the lab's own config that turns that second kernel on. GitHub shows the job `verify (isp-hilbert-spaces)` as a [success on the merge commit `6bb031d7`](https://github.com/anthropics/formal-math/actions/runs/46938503872), finished 2 December at 18:28:06 UTC. The run on the pull-request commit shows as cancelled. We did not read a CI log or run anything.

**An outside human proof.** Badea's note, [Hexagon 2612.00458v1](https://hexagonmath.org/2612.00458v1), is dated 4 December, runs 48 pages and is under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Its abstract says it "gives a self-contained and detailed proof of the counterexample presented in the December 2026 preprint by Claude (Anthropic)". Its record is labelled "Primarily human-written text" and "Human understanding: all parts". Badea's ORCID record lists the University of Reading as employer.

This is a human-written proof by someone outside Anthropic. It is not refereed, and it is not our verification: we read the record, not the 48 pages. The record points at Anthropic's folder at the merge commit `6bb031d7`; we compared the git tree hashes and the folder is identical to the one in `9d13dac5`.

**A reading on camera.** On 6 December Terence Tao posted a 64-minute video, [Reading the negative answer to the invariant subspace problem](https://www.youtube.com/watch?v=uMrZxpr8gWE), on the YouTube channel "Terence Tao". Tao reads the five-page paper in real time and says at the start: "I'm not going to read the lean". At one point, after "So, there is some algebraic construction", Tao says "That's a page. I'm going to skip it."; later, "there's various algebraic identities and things which I just believe". Near the end Tao says "I'm satisfied actually" and that "it makes a lot of sense" in retrospect. The quotes are from YouTube's automatic captions. A reading of this kind is not a written proof, so it does not fill a rung on the ladder.

An open GitHub issue ([#75](https://github.com/anthropics/formal-math/issues/75), 4 December) presents "a complete, line-by-line mathematical audit". We could not tell who wrote it, so we do not count it.

## OpenAI: the smooth four-dimensional Poincaré conjecture

The conjecture says every smooth 4-manifold homotopy equivalent to the 4-sphere is diffeomorphic to it. OpenAI says it is false. In `openai/math`, commit [`14ea6cac`](https://github.com/openai/math/commit/14ea6cac63e09eabec378c78c21b8c106640cc33) was committed on 5 December 2026 at 00:56:16 UTC with the message "Add six manuscripts on exotic four-spheres and the accompanying Lean formalization". The manuscript folders are dated 4 December. Family 381 in OpenAI's [contents list](https://github.com/openai/math/blob/14ea6cac63e09eabec378c78c21b8c106640cc33/CONTENTS.md#family-381) says: "The smooth four-dimensional Poincaré conjecture is false." The README says the results came from "an unreleased internal OpenAI model".

**What the final Lean statement says.** [`SmoothPoincare.lean`](https://github.com/openai/math/blob/14ea6cac63e09eabec378c78c21b8c106640cc33/lean/ComparatorChallenges/SmoothPoincare.lean#L35-L43) states `¬ SmoothConjectureFor 4`. `SmoothConjectureFor n` says that every Hausdorff smooth manifold of dimension n that is homotopy equivalent to the standard sphere is diffeomorphic to it, in Mathlib's notions of manifold, homotopy equivalence and diffeomorphism. The file says it is adapted from Formal Conjectures, based on Junyan Xu's Mathlib formalization. The definition reads the same as the one on Formal Conjectures' main branch on 6 December.

**Our reading of the definition.** The definition requires Hausdorff and does not require second countability. Our reading: any manifold homotopy equivalent to the 4-sphere is connected and, by a standard homology argument (Hatcher, *Algebraic Topology*, Prop. 3.29, whose manifolds are only Hausdorff and locally Euclidean), compact. A compact manifold is second countable and metrizable, so the statement ranges over ordinary closed smooth 4-manifolds. Here `∞` means C^∞, not analytic. Lean does not check this reading for us, and we ran no build.

**What the Lean covers.** The papers give two routes. One uses Khovanov homology and skein lasagna modules. The other counts nonabelian monopoles and gives a homotopy 4-sphere with Yamabe invariant −8√2 π. The Lean covers only the monopole kind of route, and by an argument that differs from the papers. OpenAI's [`lean/docs/381.md`](https://github.com/openai/math/blob/14ea6cac63e09eabec378c78c21b8c106640cc33/lean/docs/381.md) says: "The formalized proof differs from the arguments in the accompanying papers." It also says: "The Lean proof also uses a nonabelian monopole count. It rules out a diffeomorphism to the standard sphere directly, without computing the Yamabe invariant."

The solution file imports `OAI.Yamabe.ExoticSphere`. Of the six papers in the release, only the Yamabe paper is listed as a source in `lean/formalization.yaml` (we parsed the file: one of six). We found no Lean for the Khovanov route. So this is not six papers in Lean, and not both routes. Kim Morrison, who defined lasagna modules with Kevin Walker and Paul Wedrich (by Morrison's account), says the same on Lean Zulip: "there is no Lean proof of the lasagna algebra approach yet", and "there is a Lean proof of the monopole route".

**What OpenAI says about checking.**

- The README says: "This collection includes results at different stages of verification." It also says: "these manuscripts are best understood as a form of raw research data, rather than polished academic papers".
- `lean/formalization.yaml`, OpenAI's catalogue for all the Lean in the repository, lists this result among its main results. The file has one `review` entry for the whole catalogue, with `status` `unchecked`, and its `status` `scope` reads "Partial progress." Neither entry is specific to this result.
- OpenAI's release history says: "The accompanying Lean proof establishes that a smooth four-manifold exists which is homeomorphic but not diffeomorphic to the standard four-sphere."
- The comparator config for this challenge has `"enable_nanoda": false`, the same setting Anthropic has set to true. At that commit the repository's only workflow locks pull-request conversations, and we found no published comparator output. The README does not say whether anyone at OpenAI read these papers.

**Outside readers: none found who checked it.** As of 6 December we looked for an outside human who says they checked the argument. We searched the issues and pull requests of openai/math, the Hacker News thread, MathOverflow, Bluesky, the public streams of Lean Zulip and GitHub. We found four things, and none is a check of the argument:

- **A formalization effort.** On 5 December Kim Morrison wrote a [blog post](https://kim-em.github.io/blog/2026-12-5-the-smooth-4d-poincar-conjecture-is-apparently-false/) and a [Lean Zulip post](https://leanprover.zulipchat.com/#narrow/channel/113488-general/topic/The.20Smooth.204d.20Poincar.C3.A9.20Conjecture.20is.20false) about the result, and started [a repository](https://github.com/kim-em/exotic-s4), described as "Racing to a Lean formalization", for the Khovanov route. It is in progress: its latest push was at 21:57 UTC on 6 December.
- **A statement check.** A contributor opened [a pull request](https://github.com/google-deepmind/formal-conjectures/pull/9386) on 6 December proposing that Formal Conjectures move its entry for this problem out of the open category. It is not merged. The author checked the two theorem statements against the PDFs and the definition against Formal Conjectures' own, and writes "I did not build the OpenAI Lean library". The PR discloses AI assistance. It checks a statement, not a proof.
- **A reaction.** On 6 December Danny Calegari, a mathematician at the University of Chicago, [posted on Bluesky](https://bsky.app/profile/dannycalegari.bsky.social/post/3n3zkmamgus2h): "Smooth 4d Poincare Conjecture is false!!" Later in the same thread he called the use of skein lasagne modules "a modest vindication of TQFTs and higher category theory". He does not say there that he checked the argument.
- **A question.** A [MathOverflow question](https://mathoverflow.net/questions/518459) from 5 December asks which open problems an exotic 4-sphere would settle. Its author writes: "This question is not about whether the proof is correct". It had no answers when we read it.

## What differs, and what it does and does not say

| Rung | Invariant subspace (Anthropic) | Smooth 4D Poincaré (OpenAI) |
| --- | --- | --- |
| 1. The lab's model produced it | Yes, per README, 2 Dec | Yes, per README, 5 Dec |
| 2. Final Lean statement, in Mathlib terms | `not_ISP` on ℓ²(ℕ, ℂ) | `¬ SmoothConjectureFor 4` |
| 3. The lab reports its own check passing | CI job shows success, 2 Dec | Lab says its Lean proof establishes it; no run log found |
| 4. Lab researchers read the paper | README says they did | Not stated |
| 5. An outside mathematician's human-written proof | Badea, 4 Dec, not refereed | None found as of 6 Dec |
| 6. Peer review | None found as of 6 Dec | None found as of 6 Dec |

The differences are in rungs 3 to 5. The Anthropic result came out about two days earlier, so part of the gap in outside reading may be time. That is our inference, not something either lab says. Neither table nor picture says whether either result is true.

## Check it yourself

1. Open [`Statement.lean`](https://github.com/anthropics/formal-math/blob/9d13dac5bac6f5906b044da4b0d7fb114271117b/isp-hilbert-spaces/Statement.lean#L19-L29) and read `OnL2` and `ISP`. Then read `not_ISP` in [`Challenge.lean`](https://github.com/anthropics/formal-math/blob/9d13dac5bac6f5906b044da4b0d7fb114271117b/isp-hilbert-spaces/Challenge.lean#L18). Ask whether `ISP` is the problem you know.
2. Open [`SmoothPoincare.lean`](https://github.com/openai/math/blob/14ea6cac63e09eabec378c78c21b8c106640cc33/lean/ComparatorChallenges/SmoothPoincare.lean#L35-L43) and read `SmoothConjectureFor` and the final theorem. Ask the same question, including whether the missing hypothesis matters.
3. To see the next rung arrive, watch [Badea's record](https://hexagonmath.org/2612.00458v1) for a new version, [`anthropics/formal-math`](https://github.com/anthropics/formal-math/tree/main/isp-hilbert-spaces) and [`openai/math`](https://github.com/openai/math) for new commits, and the [Lean Zulip thread](https://leanprover.zulipchat.com/#narrow/channel/113488-general/topic/The.20Smooth.204d.20Poincar.C3.A9.20Conjecture.20is.20false) on the four-sphere.

## Who did what, and our part

- **Discovery and Lean.** Anthropic's README says an internal Claude research model found the result and also wrote the paper and its Lean 4 formalization. OpenAI's README credits an unreleased internal model for its manuscripts.
- **Our part.** We read the files and did not run Lean or the labs' comparators. As of 6 December 2026 we found no outside replay of either lab's Lean build. The nearest thing is the Formal Conjectures pull request above, which builds its own statement files and not OpenAI's library.

Disclosure: CyberNative AI LLC uses Anthropic's models in its work.

Corrections go to [hello@cybernative.ai](mailto:hello@cybernative.ai). CyberNative AI LLC dates material corrections on this page.
