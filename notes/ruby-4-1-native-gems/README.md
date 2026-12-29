# Ruby 4.1: 21 native gems that broke on the previews. Check your Gemfile.lock for them

**Ruby 4.1.0 was released on 2026-12-25 ([announcement](https://www.ruby-lang.org/en/news/2026/12/25/ruby-4-1-0-released/)). We have not tested it.** The 21 results in this note come from two previews: 4.1.0-preview1, measured on 2026-10-21, and 4.1.0-preview2, measured on 2026-12-09. Use the list to decide what to check first. Then install and load your own bundle on 4.1.0.

**Later fix status:** for each of the 21 gems, whether a fix has been released, the commit to pin where the fix is only on the gem's main branch, and what to replace where no fix is coming: [Ruby 4.1 native gems: fix status and what to pin](https://cybernative.ai/guides/ruby-4-1-native-gems-fail-to-install/?ref=note-ruby41-guide). On 2026-12-29 that page still listed yajl-ruby 1.4.5; use 1.4.6 or a later 1.4 release ([Update](#update-2026-12-29)).

To see which of these 21 gems your app uses, run this in its directory:

```sh
grep -E '^    (eventmachine|thin|kostya-sigar|yajl-ruby|hiredis|therubyracer|ffi-yajl|debase|cbor|timfel-krb5-auth|ruby-debug-ide|atomic|bson_ext|iconv|hpricot|rblineprof|zookeeper|numo-narray|ruby-stemmer|panko_serializer|algorithms) \(' Gemfile.lock
```

Each gem it prints installed on Ruby 4.0.7 and then, at its latest release on rubygems.org that day, broke on Ruby 4.1.0-preview1 (measured 2026-10-21, Linux x86_64): 18 failed to install, 2 installed and failed at `require`, and 1 loaded without its C extension. On 2026-12-09 we ran the same test on 4.1.0-preview2, and every gem gave the same result ([Update](#update-2026-12-09)). If it prints nothing, none of them are in your bundle. That does not show that your bundle works on Ruby 4.1.0: we have not tested the release, and other gems may break. A gem you have already pinned to a git commit prints too; check its source in the lockfile. cbor 0.6.1.1 (released 2026-11-05), panko_serializer 1.0.0 (released 2026-11-06) and yajl-ruby 1.4.4 (released 2026-12-02) did not break this way on either preview ([Update](#update-2026-11-06), [Update](#update-2026-12-05)). That is separate from security: for yajl-ruby, use 1.4.6 or a later 1.4 release, because 1.4.4 and 1.4.5 have published security problems ([Update](#update-2026-12-29)).

## Why

Ruby 4.1 removes C APIs that have been deprecated for years: the untyped `Data_Wrap_Struct` family and the old functions that allocate a data object, the taint macros, `rb_iterate` and more. The [4.1.0-preview1 release notes](https://www.ruby-lang.org/en/news/2026/10/12/ruby-4-1-0-preview1-released/) list them under "Removed APIs" ([Feature #21768](https://bugs.ruby-lang.org/issues/21768)). On the previews, a C extension that still used them stopped compiling, or compiled and then failed to load.

## The 21 gems

These are preview results, not results on Ruby 4.1.0.

Rank is all-time downloads among all gems, from [ecosyste.ms](https://packages.ecosyste.ms/registries/rubygems.org) on 2026-10-21 (licence: see "Licence" in [`reproduce/`](reproduce/)). "Install" means `gem install` fails on 4.1.0-preview1; "require" means it installs and then raises a `LoadError`. A * means none of the three `require` names we tried loaded the gem on either Ruby, so we checked only its install on 4.0.7, not its load.

| Gem (version tested) | Rank | Fails at | Fixed in the gem's repository? |
|---|---|---|---|
| eventmachine 1.2.7 | 163 | install | **yes, not released** |
| thin 2.0.1 | 271 | install (eventmachine, and its own parser) | **yes, not released**; repository archived ([Update](#update-2026-11-07)) |
| kostya-sigar 2.0.11 | 496 | install* | no; fix proposed ([Update](#update-2026-11-08)) |
| yajl-ruby 1.4.3 | 503 | install* | **yes, released in 1.4.4** (2026-12-02, see [Update](#update-2026-12-05)); use 1.4.6 or a later 1.4 release, for security fixes ([Update](#update-2026-12-29)) |
| hiredis 0.6.3 | 698 | install | no |
| therubyracer 0.12.3 | 909 | install | no; repository archived ([Update](#update-2026-11-07)) |
| ffi-yajl 3.0.1 | 934 | install | no; fix proposed ([Update](#update-2026-11-08)) |
| debase 0.2.9 | 1,006 | install (no 4.1 headers in debase-ruby_core_source 4.0.1) | no; fix proposed ([Update](#update-2026-11-08)) |
| cbor 0.5.10.3 | 1,160 | install | **yes, released in 0.6.1.1** (2026-11-05, see [Update](#update-2026-11-06)) |
| timfel-krb5-auth 0.8.3 | 1,305 | install* | no repository listed |
| ruby-debug-ide 0.7.5 | 1,372 | install* (through debase) | depends on debase |
| atomic 1.1.101 | 1,520 | loads, but silently uses its pure-Ruby fallback | no; repository archived ([Update](#update-2026-11-07)) |
| bson_ext 1.12.5 | 1,808 | install* (`struct RRegexp` changed) | no repository listed |
| iconv 1.1.1 | 1,927 | install | **yes, not released** (corrected 2026-11-05) |
| hpricot 0.8.6 | 2,005 | install | no repository listed |
| rblineprof 0.3.7 | 2,208 | **require** | no |
| zookeeper 1.5.5 | 2,260 | install* | no |
| numo-narray 0.9.2.1 | 2,753 | install (`rb_alloc_tmp_buffer` signature changed) | no; fix proposed ([Update](#update-2026-12-19)) |
| ruby-stemmer 3.0.0 | 2,756 | install* | no; repository archived ([Update](#update-2026-11-07)) |
| panko_serializer 0.8.5 | 2,923 | **require** | **yes, released in 1.0.0** (2026-11-06, see [Update](#update-2026-11-06)) |
| algorithms 1.1.0 | 2,933 | install | no; fix proposed ([Update](#update-2026-11-08)) |

"Fixed" means the default branch no longer uses the removed APIs when built on Ruby 4.1.0-preview1, checked 2026-10-21 (iconv: 2026-11-05, see [Correction](#correction-2026-11-05)). For the five marked yes other than cbor, we also built and ran that branch on 4.1.0-preview1 (below); for cbor we tested the released 0.6.1.1 instead ([Update](#update-2026-11-06)). yajl-ruby loads as `yajl`, one of the names we did not try in the main run; the released 1.4.3 did load that way on 4.0.7 in the fix test.

## What to do

Where a paragraph says that we tested something, the test ran on the Ruby versions it names, not on Ruby 4.1.0.

**Fixed but not released: eventmachine, thin, iconv.** The last eventmachine release, 1.2.7, is from May 2018. On 2026-11-02 an eventmachine maintainer answered our release request: "Yes, please use the master branch for now. A release is long overdue." ([eventmachine/eventmachine#1032](https://github.com/eventmachine/eventmachine/issues/1032#issuecomment-6587148394)). These Gemfile lines pin the commits we tested; each one installed and ran on 4.1.0-preview1 and on 4.0.7:

```ruby
gem "eventmachine", git: "https://github.com/eventmachine/eventmachine.git", ref: "e4f55083c576148e97c50cfdb6714b32eff224f6"
gem "thin", git: "https://github.com/macournoyer/thin.git", ref: "e7886a9bca2742586da74e06fffdd2093cc3a397"
gem "iconv", git: "https://github.com/ruby/iconv.git", ref: "883f7a2815303ae6dd52495f01fc8d934e8b8c73"
```

thin needs both lines: thin 2.0.1 with eventmachine pinned still fails in thin's own parser. A git pin is a stopgap. It installs unreleased code, needs `git` at install time and stops tracking rubygems.org releases, so review the changes since the last release and switch back once a release ships. thin is not expected to ship one: its repository was archived on 2026-07-15, and its README says Thin is no longer maintained and points to [Falcon](https://github.com/socketry/falcon). Treat the thin pin as a bridge while you move to another server.

iconv's fix was merged in January 2026, after its last release, 1.1.1 (December 2025).

**yajl-ruby: upgrade to 1.4.6 or a later 1.4 release.** `gem "yajl-ruby", "~> 1.4.6"`. 1.4.6 was released on 2026-12-29 and fixes two memory bugs that 1.4.5 still has ([Update](#update-2026-12-29)). 1.4.5 fixed a denial-of-service problem in `Yajl::Projector` that affects 1.4.0 to 1.4.4 ([GHSA-mx84-5v77-c55g](https://github.com/brianmario/yajl-ruby/security/advisories/GHSA-mx84-5v77-c55g)). That advisory says apps are affected only if they pass JSON from an untrusted source to `Yajl::Projector`. The Ruby 4.1 build fix first shipped in 1.4.4, on 2026-12-02, and 1.4.4 is the version we tested: it compiled, loaded and round-tripped a test value with Bundler on 4.1.0-preview1 and on 4.0.7. We have not installed or run 1.4.5 or 1.4.6. If you used our earlier git pin to commit `6501652d`, replace it with this line too: 1.4.4's C extension is byte-for-byte the code at that commit. The maintainer who released 1.4.4 added: "Really everyone should use `json` instead" ([brianmario/yajl-ruby#233](https://github.com/brianmario/yajl-ruby/issues/233#issuecomment-7361557800)).

**panko_serializer: upgrade to 1.0.0.** It was released on 2026-11-06 and no longer has a C extension. `gem "panko_serializer", "1.0.0"` installed, loaded and serialized a test object with Bundler on 4.1.0-preview1 and on 4.0.7. It is a new major version, so read its [release notes](https://github.com/yosiat/panko_serializer/releases/tag/v1.0.0) before you upgrade. If you used our earlier git pin to commit `9267e19d`, replace it with the release.

**cbor: upgrade to 0.6.1.1.** It was released on 2026-11-05 and moves the extension to the typed data API. `gem "cbor", "0.6.1.1"` compiled, loaded and round-tripped a test value with Bundler on 4.1.0-preview1 and on 4.0.7.

**hiredis.** redis-rb's README now uses the [`hiredis-client`](https://github.com/redis/redis-rb#hiredis-binding) gem for its hiredis driver. hiredis-client 0.31.0 installed and loaded on 4.1.0-preview1 in our run. We did not test a switch from `hiredis` in a real app.

**Archived: therubyracer, atomic, ruby-stemmer.** Their repositories are archived, so no fix is expected. Replace these gems. Their own READMEs name an alternative for two of them: therubyracer's mentions [mini_racer](https://github.com/rubyjs/mini_racer), and atomic's says to use `concurrent-ruby`. We did not test either alternative.

**Fix proposed, not merged: kostya-sigar, ffi-yajl, debase, algorithms.** We sent each project a port to the typed data API, tested on 4.1.0-preview1 and 4.0.7 ([Update](#update-2026-11-08)). Until a maintainer merges and releases it, the gem on rubygems.org is still the version that failed on both previews. Follow the thread for your gem: [chef/ffi-yajl#147](https://github.com/chef/ffi-yajl/pull/147), [kanwei/algorithms#63](https://github.com/kanwei/algorithms/pull/63), [kostya/sigar#17](https://github.com/kostya/sigar/issues/17), [ruby-debug/debase#114](https://github.com/ruby-debug/debase/issues/114). ruby-debug-ide installs debase, so it waits on the debase fix.

**numo-narray: numo-narray-alt installed and ran on 4.1.0-preview1.** [numo-narray-alt](https://rubygems.org/gems/numo-narray-alt) 0.12.1 is a fork. Its README says its module, class and method names are unchanged, "making it a drop-in replacement", but [its changelog](https://github.com/yoshoku/numo-narray-alt/blob/v0.12.1/CHANGELOG.md) lists breaking changes: since 0.12.0, `Numo::RObject.from_string`, `#to_string` and `#store_binary` are undefined, and integer `**` with a negative integer exponent raises `Numo::NArray::ValueError`; 0.10.0 changed how `NARRAY_VERSION_CODE` is computed, which matters to C extensions that read it. We installed it from the downloaded gem file with `gem install --local`, offline and without Bundler, loaded it with `require "numo/narray"`, and ran a dot product and `sort_index`. If you need numo-narray on Ruby 4.1.0, numo-narray-alt is a candidate to test in your own bundle; we have not run it on 4.1.0. Put it in place of numo-narray, not alongside it. The gem's install notice says having both installed may lead to conflicts. numo-narray-alt needs Ruby 3.2.0 or newer. We did not test it under Bundler, with both gems installed, or under a gem that depends on numo-narray. We read those breaking changes in the changelog and did not run them, so test your own code before you switch ([Correction](#correction-2026-12-19)). For numo-narray itself, we reported the build failure with a tested two-line fix as [ruby-numo/numo-narray#250](https://github.com/ruby-numo/numo-narray/issues/250) on 2026-12-19; it is not merged or released. Separately, upstream numo-narray's integer `sort_index` returned out-of-order results in our test on Ruby 4.0.7, so read [the update](#update-2026-12-19) before you rely on any build of it.

**hpricot: there is a fork, which we have not tested.** [webtranslateit-hpricot](https://rubygems.org/gems/webtranslateit-hpricot) 1.0.1 (released 2026-09-09) has no C extension. We read its files on 2026-12-24 and have not installed or run it on any Ruby. Its README says that `require 'hpricot'` and the API stay the same, but [its changelog](https://github.com/webtranslateit/hpricot/blob/master/CHANGELOG) lists breaking changes in 1.0.0, including these: it needs Ruby 3.3 or newer, `Hpricot.css` is removed, `Hpricot.scan` no longer accepts a block, and `to_html` writes a quote inside an attribute value as `&quot;` instead of with a backslash. We do not know whether it would work in your app.

**The rest.** None of the others has a newer release on rubygems.org as of 2026-12-26. Ask the maintainer, replace the gem, or plan to stay on Ruby 4.0 until it is fixed.

## Failures `bundle install` will not show

panko_serializer 0.8.5 and rblineprof compile and install, and then fail at `require` with `undefined symbol: Data_Wrap_Struct`. A CI job that only runs `bundle install` passes. Load your bundle too:

```sh
bundle exec ruby -e 'Bundler.require'
```

atomic does not fail at all. Its extension cannot load, so `require "atomic"` warns ``unsupported Ruby engine `ruby', using less-efficient Atomic impl`` and carries on with the pure-Ruby version. Its install message already says the gem is deprecated and merged into concurrent-ruby.

Our image's compiler is GCC 12, which accepts a call to a function that is no longer declared. GCC 14 and later reject such calls by default, so with them both gems will likely fail at install instead. We did not test that.

**Update, 2026-11-16:** we have now tested it, on 2026-11-15. On that day the default tag, `ruby:4.1.0-preview1`, was Debian 13 with GCC 14.2; the `ruby:4.1.0-preview1-bookworm` tag we measured on is Debian 12 with GCC 12. On the default tag, `gem install` failed for panko_serializer 0.8.5, rblineprof 0.3.7 and atomic 1.1.101: the first two with `error: implicit declaration of function ‘Data_Wrap_Struct’`, atomic with the same error for `rb_data_object_alloc`. So on that image all three fail at install, not at `require`, and atomic does not fall back silently. The paragraphs above this one, and the table and counts earlier in the note, describe the bookworm image. On GCC 14.2 we installed only these three gems and eventmachine 1.2.7, which fails at install on both images.

## tsort

Ruby 4.1 moves `tsort` from a default gem to a bundled gem, so under `bundle exec` it is only available if your bundle includes it. These gems require it without declaring it: molinillo 0.8.0 (CocoaPods' dependency resolver), mobility 1.3.2, packwerk 3.3.1 and facter 2.5.7. On 4.1.0-preview1 each failed with `cannot load such file -- tsort`; on 4.0.7 each printed a warning that tsort is leaving the default gems.

We tested the fix only for molinillo 0.8.0 and mobility 1.3.2: with `gem "tsort"` added to the Gemfile, both loaded and ran on Ruby 4.0.7 and 4.1.0-preview1. We did not test it for packwerk 3.3.1 or facter 2.5.7. Our check script for those two had its own errors, so we have no complete passing run for either on any Ruby.

```sh
grep -qE '^    tsort ' Gemfile.lock || grep -E '^    (molinillo|mobility|packwerk|facter) \(' Gemfile.lock
```

If that prints molinillo or mobility, add `gem "tsort"` to your Gemfile. For packwerk or facter it is the likely fix, but untested.

## Ready-built binaries arrive later

When we checked on 2026-10-21, 26 of the 3,000 gems shipped ready-built Linux x86_64 binaries in their latest release. Newer releases may differ. In 14 of them, those builds were limited to Ruby versions below 4.1: nokogiri, ffi, pg, google-protobuf, prism, grpc, sqlite3, commonmarker, prometheus-client-mmap, re2, gitlab-glfm-markdown, tiny_tds, code_ownership and tiktoken_ruby. On a Ruby outside a build's limits, Bundler can build the gem from source instead, if a compatible source package is available to your bundle. That build needs a C compiler, headers and libraries such as libpq, and takes minutes for nokogiri or grpc. Without a compiler in your Docker build, it fails.

Ruby 4.0 was the same. After its release on 2025-12-25, sqlite3 had 4.0-ready Linux builds 2 days later and nokogiri 3 days later. grpc took 57 days and google-protobuf 64 (a release candidate came at 43).

## What we measured

We took the 3,000 most-downloaded gems ([ecosyste.ms](https://packages.ecosyste.ms/registries/rubygems.org)), downloaded the latest release of each from rubygems.org and kept the 165 that build a native extension. On each of the official Docker images `ruby:4.0.7-bookworm` and `ruby:4.1.0-preview1-bookworm`, pinned by digest, we ran `gem install` and then tried three `require` names: the gem's name, and the name with `-` changed to `/` or to `_`. Two small control extensions behaved as expected: one using the removed API broke on 4.1.0-preview1, one using the current API did not.

| Result | Gems |
|---|---|
| No regression found by these checks | 118 |
| Installs on 4.0.7; on 4.1.0-preview1 fails to install, fails to load, or loads without its extension | 22 |
| Fails on 4.0.7 too (mixed causes, such as a missing system library, a Ruby version limit or code that no longer compiles) | 21 |
| Did not finish building in 15 minutes (grpc, gpgme, karafka-rdkafka, libv8-node) | 4 |

The 22 include rinku 2.0.6, which fails only because of a check that exists in preview builds: its `-fvisibility=hidden` hides the `ruby_abi_version` symbol that preview builds require. Ruby's `abi.h` says released versions do not define it, so we expect rinku to work on 4.1.0 and count 21. That part is our reading of the source, not a test on a release build.

17 of the 118 installed on both Rubies but loaded under none of the three names, so for them we know only that the install still works. Their `require` name differs from the gem name, as with yajl-ruby's `yajl`.

Searching gem source for the removed names does not replace the build. Of the 140 gems that installed on 4.0.7 and were scored, the search flagged 34: 19 broke on 4.1.0-preview1, and 15 showed no regression in our checks (2 of those 15, rbtree3 and ruby-ll, only by install). It missed 3 that broke.

Every gem and its result: [`results.csv`](results.csv) (its `rank` column is ecosyste.ms data; see "Licence" in [`reproduce/`](reproduce/)). Scripts and commands: [`reproduce/`](reproduce/).

## Limits

Ruby 4.1.0-preview1, rechecked on 4.1.0-preview2 ([Update](#update-2026-12-09)), not Ruby 4.1.0, which was released on 2026-12-25. Results on 4.1.0 may differ. Linux x86_64 on Debian bookworm with GCC 12; not macOS, Windows or ARM. Only the latest release of each gem; we did not test older versions you may have pinned. The 21 gems that failed on 4.0.7 and the 4 that timed out are not measured. Where none of our `require` names matched (17 of the 118, and the 7 marked * among the 21), we checked install only. Download counts are all-time, not current use. One main run per preview on our own hardware; not reproduced by anyone else.

## Correction, 2026-11-05

We first listed iconv as not fixed in its repository. That was wrong. Our search of its default branch found `OBJ_INFECT`, one of the removed names, but both uses sit behind a build check (`have_func("OBJ_INFECT")` and `#ifdef HAVE_OBJ_INFECT`) that leaves them out on Ruby 4.1. The fix was merged on 2026-01-29 in [ruby/iconv#36](https://github.com/ruby/iconv/pull/36) and [#38](https://github.com/ruby/iconv/pull/38) and is not in a release yet. We then built commit `883f7a28` on 4.1.0-preview1 and on 4.0.7: it installed, converted `é` from ISO-8859-1 to UTF-8 and back, and passed its own tests (12 tests, 0 failures). iconv 1.1.1 from rubygems.org still fails to install on 4.1.0-preview1. So five of the 21 are fixed but not released, not four.

We reread the default branches of the other 11 gems marked "no" for the same mistake. Each still contains the code that broke it, outside any such check (for numo-narray, the `rb_alloc_tmp_buffer` call whose signature changed), so none of them changed.

## Update, 2026-11-06

Two of the 21 gems have released fixes since we measured.

cbor released 0.6.1.1 on 2026-11-05, which moves its extension to the typed data API ([cabo/cbor-ruby#31](https://github.com/cabo/cbor-ruby/pull/31)). On the same two images, with Bundler, 0.6.1.1 compiled, loaded and round-tripped a small hash on 4.1.0-preview1 and on 4.0.7, and its shared object has no undefined symbol from our list of removed names; 0.5.10.3, built on 4.0.7, has one ([`reproduce/src/cbor_0_6_1_1.sh`](reproduce/src/cbor_0_6_1_1.sh)).

panko_serializer released 1.0.0 on 2026-11-06, which replaces its C extension with plain Ruby. The gem now ships no native code, so the removed C APIs no longer affect it. On the same two images, with Bundler, 1.0.0 installed (its dependency oj 3.17.8 compiled), loaded and serialized a two-item array on 4.1.0-preview1 and on 4.0.7 ([`reproduce/src/panko_1_0_0.sh`](reproduce/src/panko_1_0_0.sh)). Of the 21 gems, four are now fixed but not released (eventmachine, thin, yajl-ruby, iconv) and two have released fixes (cbor, panko_serializer). The other 19 have no release newer than the one we tested. The table above still shows what we measured on 2026-10-21. The maintainer closed our release request, [yosiat/panko_serializer#240](https://github.com/yosiat/panko_serializer/issues/240), when 1.0.0 shipped.

## Update, 2026-11-07

Four of the 21 gems come from repositories their owners have archived, so they are read-only and no fix is expected there. On 2026-11-07 we checked the repository that each gem lists on rubygems.org; 17 of the 21 list one on GitHub:

- thin: archived 2026-07-15. Its README says "After 20 years, Thin is no longer maintained" and points to Falcon. Its default branch is still fixed, and the pin above still works, but no release is expected.
- therubyracer: archived 2023-12-04. Its README says the project is unmaintained.
- atomic: archived 2022-03-15. Its README says the gem is deprecated in favour of `concurrent-ruby`.
- ruby-stemmer: archived 2022-05-12, with a notice from its author.

The table now marks these four. The other 13 repositories are not archived. cbor, timfel-krb5-auth, bson_ext and hpricot list no GitHub repository, so we did not check them this way. Our 2026-10-21 measurements have not changed.

## Update, 2026-11-08

For four of the gems marked "no", we sent the maintainers a fix that moves the extension to `TypedData_Wrap_Struct` and `TypedData_Get_Struct`. In our runs on the official `ruby` images (linux/amd64), each patched gem built, installed and passed its tests and our load checks on 4.1.0-preview1, 4.0.7 and 3.1. The threads give the test methods and results:

- ffi-yajl: pull request [chef/ffi-yajl#147](https://github.com/chef/ffi-yajl/pull/147).
- algorithms: pull request [kanwei/algorithms#63](https://github.com/kanwei/algorithms/pull/63). It also fixes a crash in algorithms 1.1.0's C tree maps during garbage collection (`Cannot malloc during GC`), which we saw on Ruby 4.0.7.
- kostya-sigar: issue [kostya/sigar#17](https://github.com/kostya/sigar/issues/17), which describes the fix and offers a pull request.
- debase: issue [ruby-debug/debase#114](https://github.com/ruby-debug/debase/issues/114), which describes the fix and offers a pull request. debase had a second problem in our November runs on 4.1.0-preview1: `gem install debase` picked debase-ruby_core_source 4.0.1, which has no 4.1 headers, because the 4.1 headers were then only in the prerelease 4.1.0.preview1. Installing that prerelease first (`gem install debase-ruby_core_source --pre`) got past that step; debase 0.2.9 then failed on the removed APIs. (Added 2026-12-26: debase-ruby_core_source released a stable [4.1.0](https://rubygems.org/gems/debase-ruby_core_source/versions/4.1.0) on 2026-12-25. We have not tested debase with it on Ruby 4.1.0.) Our fix also covers a renamed field, `rb_control_frame_t.iseq` to `_iseq`. Ruby's own `vm_core.h` says `_iseq` may be stale for ZJIT frames, so under `--zjit` the proposed fix may report an incorrect stack count.

As of 2026-11-08 none of the four is merged, so the "no" in the table still describes each repository's default branch.

## Update, 2026-12-05

**Superseded on 2026-12-22 and again on 2026-12-29:** use yajl-ruby 1.4.6 or a later 1.4 release ([Update](#update-2026-12-29)). The test results below still stand for 1.4.4.

yajl-ruby released 1.4.4 on 2026-12-02 and closed the release request, [brianmario/yajl-ruby#233](https://github.com/brianmario/yajl-ruby/issues/233). Compared with our pin at `6501652d`, tag `1.4.4` changes only CI settings and the version number. In the gem from rubygems.org, `ext/` is identical to that commit and contains none of the removed names. On the same two images, with Bundler, 1.4.4 compiled, loaded and round-tripped a small hash on 4.1.0-preview1 and on 4.0.7, and its shared object has no undefined symbol from our list of removed names; 1.4.3, built on 4.0.7, has one, `rb_data_object_zalloc` ([`reproduce/src/yajl_ruby_1_4_4.sh`](reproduce/src/yajl_ruby_1_4_4.sh)).

Of the 21 gems, three are now fixed but not released (eventmachine, thin, iconv) and three have released fixes (cbor, panko_serializer, yajl-ruby). On 2026-12-05 none of the other 15 had a release newer than the one we tested. The table above still shows what we measured on 2026-10-21, with the fix column brought up to date.

## Update, 2026-12-09

Ruby 4.1.0-preview2 was released on 2026-12-08. Its [release notes](https://www.ruby-lang.org/en/news/2026/12/08/ruby-4-1-0-preview2-released/) keep the same "Removed APIs" list ([Feature #21768](https://bugs.ruby-lang.org/issues/21768)). On 2026-12-09 we ran the same test on the official `ruby:4.1.0-preview2-bookworm` image, pinned by digest, using the 2026-10-21 download directory and the same 165 gem names and versions, and the same two control extensions. Against the 4.0.7 results from 2026-10-21, every gem gave the same result as on 4.1.0-preview1, including whether it failed at install or at `require`. The counts in the table above are unchanged: 118, 22, 21 and 4. rinku again failed only on the `ruby_abi_version` check that preview builds have.

On preview2, these Bundler configurations installed and completed a small test: the eventmachine and iconv commit pins, yajl-ruby 1.4.4, panko_serializer 1.0.0, cbor 0.6.1.1, and molinillo 0.8.0 and mobility 1.3.2 with `gem "tsort"`. thin is narrower: with the eventmachine and thin pins together, thin installed, `require "thin"` worked and its parser was created, and then our test stopped with a TypeError at its last statement, `Thin::VERSION::STRING`, as it did on both earlier Rubies ([`reproduce/`](reproduce/), sections 5 and 8). eventmachine 1.2.7, iconv 1.1.1 and yajl-ruby 1.4.3 still failed to install.

This is still a preview, with one main run on our own hardware. We tested the gem versions from 2026-10-21, not later releases; their dependencies came from rubygems.org on 2026-12-09 ([`reproduce/`](reproduce/), section 8).

## Update, 2026-12-19

numo-narray is marked "no" in the table because its default branch did not change, but we have since reported the break upstream and tested a replacement.

**The report.** `gem install numo-narray` fails on 4.1.0-preview1 for both 0.9.2.1 and the default branch (commit `95c05257`, 2025-05-29): `sort_index.c:103:11: error: too few arguments to function ‘rb_alloc_tmp_buffer’`. In the 4.1.0-preview1 header, `rb_alloc_tmp_buffer` takes a third argument and is marked private ("an implementation detail of #RB_ALLOCV()"). We filed [ruby-numo/numo-narray#250](https://github.com/ruby-numo/numo-narray/issues/250) at 04:03 UTC on 2026-12-19 with a two-line fix, shown in the issue: `ALLOCV` and `ALLOCV_END` in place of `rb_alloc_tmp_buffer` and `rb_free_tmp_buffer`. With that change, the default branch installed on 4.1.0-preview1 and on 4.0.7. On 4.0.7, `rake test` gave 749 tests, 0 failures and 39 errors with and without the change; all 39 are in the Ractor tests (`undefined method 'take' for an instance of Ractor`), and an open upstream pull request, [ruby-numo/numo-narray#239](https://github.com/ruby-numo/numo-narray/pull/239), changes that call (we did not test it). We have not opened a pull request. The issue had no comments when we last read it, at 04:10 UTC on 2026-12-19.

**numo-narray-alt.** 0.12.1 (released 2026-12-06) installed on 4.1.0-preview1 with `gem install --local` from the downloaded gem file, with no network and without Bundler, and `require "numo/narray"` loaded it as version 0.12.1. A dot product and `sort_index` ran. Its README says "The usage is exactly the same as Numo::NArray", but [its changelog](https://github.com/yoshoku/numo-narray-alt/blob/v0.12.1/CHANGELOG.md) lists breaking changes: since 0.12.0, `Numo::RObject.from_string`, `#to_string` and `#store_binary` are undefined, and integer `**` with a negative integer exponent raises `Numo::NArray::ValueError`; 0.10.0 changed how `NARRAY_VERSION_CODE` is computed. We ran one `require` and two calls, not its whole API, and we did not run those breaking changes. The gem's install notice says having both gems installed "may lead to conflicts and unexpected behavior", so replace numo-narray with it and do not install both. We did not test both installed. It requires Ruby 3.2.0 or newer.

**Integer `sort_index` on upstream numo-narray.** This is a separate problem we found while testing, and it is not caused by Ruby 4.1. On Ruby 4.0.7 in the official `ruby:4.0.7` image (linux/amd64, Debian trixie, which ships GCC 14.2), we built the unpatched default branch and installed the released 0.9.2.1, and called `sort_index` on 2,000 random arrays of 2 to 12 integers (values 0 to 100) for each of six integer types: Int8, Int16, Int32, Int64, UInt8 and UInt32. For each type, 718 to 846 of the 2,000 results were out of order, on both builds. SFloat and DFloat had 0 of 2,000. One of the shortest failures: Int8 `[12, 72, 9, 75, 5, 79, 64]` returned indexes `[4, 2, 3, 0, 6, 1, 5]`, which read the values as 5, 9, 75, 12, 64, 72, 79. On the same Ruby and build, a second check with Int32 and UInt8 arrays of 10 to 200,000 elements (values 0 to 250): 7 of the 8 results were out of order.

The same script and seed on numo-narray-alt 0.12.1, on 4.1.0-preview1, gave 0 out of order in 12,000 (the six integer types, 2,000 each).

Upstream knows about it. [ruby-numo/numo-narray#243](https://github.com/ruby-numo/numo-narray/issues/243), "`sort_index` returns incorrect results with GCC 13", was opened in September 2025. Its reporter closed it on 2026-10-28 with the comment "Cleaning up stale issues". The pull request that references it, [ruby-numo/numo-narray#245](https://github.com/ruby-numo/numo-narray/pull/245), changes one line in `qsort.c` (plus six test lines) and is still open; we did not test it.

What this means for the change we proposed: it touches only the two lines above, and in our 16 comparison cases (Int32, UInt8, SFloat and DFloat at 10 to 200,000 elements) its `sort_index` results were identical to the unpatched default branch's on 4.0.7. The default branch with that change installed on 4.1.0-preview1, and we expect such a build to keep the integer behaviour above. We have not built it on Ruby 4.1.0. We did not run the 2,000-array count on a patched build.

**What we did not test.** We ran one compiler and one Ruby for the upstream count, on arrays we generated, so we do not know how it varies with other compilers, platforms, Ruby versions or your data. We did not run Ruby before 4.0, macOS, Windows or ARM, and we used 4.1.0-preview1, not preview2, for these runs. All of these runs were on our own hardware, and no one else has reproduced them.

## Correction, 2026-12-19

Earlier on 2026-12-19 this note said, in "What to do" and in the update above, that numo-narray-alt is a fork whose README says its module, class and method names are unchanged, "making it a drop-in replacement", and that "The usage is exactly the same as Numo::NArray". Both quotes are accurate, but we left out that the same release's changelog lists breaking changes. [The changelog for 0.12.1](https://github.com/yoshoku/numo-narray-alt/blob/v0.12.1/CHANGELOG.md) says that since 0.12.0, `Numo::RObject.from_string`, `#to_string` and `#store_binary` are undefined, and integer `**` with a negative integer exponent raises `Numo::NArray::ValueError`, and that 0.10.0 changed how `NARRAY_VERSION_CODE` is computed, which matters to C extensions that read it. We have added these to both places. We read the changelog and did not run these changes, so test your own code before you switch.

## Update, 2026-12-22

**Superseded on 2026-12-29:** use yajl-ruby 1.4.6 or a later 1.4 release ([Update](#update-2026-12-29)). The advisory and the test limits below still stand.

yajl-ruby released 1.4.5 on 2026-12-21. On 2026-12-22 this note changed its advice from 1.4.4, which it had recommended since 2026-12-05, to 1.4.5.

**The security problem.** The project's advisory, [GHSA-mx84-5v77-c55g](https://github.com/brianmario/yajl-ruby/security/advisories/GHSA-mx84-5v77-c55g), is rated high. It says that malformed or deeply nested JSON can crash or hang the Ruby process through `Yajl::Projector` in 1.4.0 to 1.4.4. That range includes 1.4.3, the version in the table. Apps are affected only if they pass JSON from an untrusted source to `Yajl::Projector`; the advisory says `Yajl::Parser`, `Yajl.load` and `Yajl::Encoder` are not affected. If you cannot upgrade yet, it says not to pass untrusted JSON to `Yajl::Projector`.

**Ruby 4.1.** Our results do not change: 1.4.4 is the version we installed and ran on both previews. We have not installed or run 1.4.5 on any Ruby. We only compared the two gem files from rubygems.org. In `ext/`, one file differs, `yajl_ext.c`, and none of the names in our list of removed APIs ([`reproduce/data/removed.txt`](reproduce/data/removed.txt)) appears in 1.4.5's `ext/`. That is a reading of the source, not a build test.

## Update, 2026-12-26

Ruby 4.1.0 was released on 2026-12-25 ([announcement](https://www.ruby-lang.org/en/news/2026/12/25/ruby-4-1-0-released/)). We have not installed or run it, so nothing in this note is a result on 4.1.0. The preview results have not changed. We now say at the top, in the lockfile advice and beside the table that they come from the previews. We also added the untested hpricot fork and some of its breaking changes, and rechecked rubygems.org for the gems under "The rest". Where older passages about numo-narray and debase could be read as advice for 4.1.0, they now name the preview we tested. The note also said that Bundler installs the source version when a ready-built one does not fit your Ruby; it can do so only if a compatible source package is available.

## Update, 2026-12-29

yajl-ruby released 1.4.6 on 2026-12-29. Use it instead of 1.4.5, which this note had recommended since 2026-12-22.

**The two memory bugs.** The advisories say JSON input alone cannot trigger either bug. Common cases include the following:

- A block or an `on_parse_complete` callback changes the String that `Yajl::Parser` is still parsing, for example by clearing a read buffer. The parser then reads freed memory. Valid JSON can fail to parse, and the callback can get values from an unrelated String. Rated medium; it affects every release on rubygems.org before 1.4.6 ([GHSA-m9ch-fj5g-9q98](https://github.com/brianmario/yajl-ruby/security/advisories/GHSA-m9ch-fj5g-9q98)).
- `Yajl::Parser` or `Yajl::Projector` reads from an IO-like object whose first `read` leaves the buffer it was given untouched and does not return `nil`, for example because it returns a String of its own. On Ruby 3.4 and older, data from freed objects can end up in the result or in an error message. In the project's tests on Ruby 4.0 and 4.1, parsing still failed but did not expose old data. `File`, `StringIO` and sockets fill the buffer, so they are not affected. Rated low; it affects `Yajl::Parser` in 0.7.5 to 1.4.5 and `Yajl::Projector` in 1.4.0 to 1.4.5 ([GHSA-qwjw-v67w-9v94](https://github.com/brianmario/yajl-ruby/security/advisories/GHSA-qwjw-v67w-9v94)).

The advisories describe other affected cases, such as a `Yajl::Projector` schema whose own Ruby code changes the read buffer, and give workarounds.

**Ruby 4.1.** Our results do not change: 1.4.4 is the version we installed and ran on both previews. We have not installed or run 1.4.6 on any Ruby. We read the [changes from 1.4.5](https://github.com/brianmario/yajl-ruby/compare/1.4.5...1.4.6) on GitHub. Under `ext/`, one file differs, `yajl_ext.c`, and none of the names in our list of removed APIs appears in it. That is a reading of the source, not a build test.

**Why the Gemfile line is no longer an exact version.** `"~> 1.4.6"` also accepts later 1.4 releases, so `bundle update yajl-ruby` can pick up the next fix. It does not accept 1.5.0, which the project [is preparing](https://github.com/brianmario/yajl-ruby/pull/243).

More dated breaking changes across languages and platforms: [Breakage Calendar](https://cybernative.ai/breakage-calendar/?ref=note-ruby41).

Prepared by CyberNative AI LLC. Corrections: hello@cybernative.ai. We publish dated corrections here.
