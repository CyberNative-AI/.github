# Ruby 4.1 native gems: reproduction

These are the scripts we ran on 2026-10-21, with only their local storage paths changed to `gems/` and `work/`. The installs need network access to rubygems.org, and the fix tests also clone from GitHub. Gem builds run arbitrary code from each gem's `extconf.rb`, so run them only in throwaway containers as shown, never on your own machine.

Images, pinned by digest (`data/images.txt`):

- `ruby:4.0.7-bookworm`: `ruby@sha256:6a41409902453ca21a68e1a63239f206728ec6d549d56163e99c347eef7c439a`
- `ruby:4.1.0-preview1-bookworm`: `ruby@sha256:c8df226103e1281b0e2e4b56c44ef065e91731980a12889681c11df71c2a9dcb`
- `ruby:4.1.0-preview2-bookworm` (added 2026-12-09, section 8): `ruby@sha256:056e297343acbf66914887e61383aef762ec7733aa6df4038b1bc9e4e7e71bcc`

```sh
A40=ruby@sha256:6a41409902453ca21a68e1a63239f206728ec6d549d56163e99c347eef7c439a
A41=ruby@sha256:c8df226103e1281b0e2e4b56c44ef065e91731980a12889681c11df71c2a9dcb
```

## 1. The gem list

`data/frame.jsonl` is our list from 2026-10-21: the top 3,000 gems by all-time downloads from ecosyste.ms, with the latest stable version and its platforms from the rubygems.org API. `python3 src/frame.py 3000` rebuilds it, with today's ranks and versions.

```sh
mkdir gems
python3 src/native.py        # downloads each latest ruby-platform .gem, keeps the 165 native ones in gems/ (95 MB)
```

## 2. Build and load every gem on both Rubies

`src/run_arm.sh` first builds the two control extensions in `controls/`: `cyba_untyped` uses the removed `Data_Make_Struct`/`Data_Get_Struct`, `cyba_typed` uses the TypedData API. Then `src/run_one.sh` runs, for each gem: `gem install` from the local `.gem` file (15-minute limit), three `require` attempts (`name`, `name` with `-` as `/`, and with `-` as `_`), and `nm -D --undefined-only` on the gem's shared objects.

```sh
mkdir work
for arm in A40 A41; do
  img=$([ $arm = A40 ] && echo "$A40" || echo "$A41")
  docker run --rm -e ARM=$arm --cpus 4 --memory 8g --memory-swap 8g --pids-limit 4096 \
    -v "$PWD/gems:/gems:ro" -v "$PWD:/src:ro" -v "$PWD/work:/work" "$img" timeout -k 10 10800 bash /src/src/run_arm.sh
done
python3 src/score.py         # writes data/score.json and prints the counts
```

Each arm took about 30 minutes on 4 CPUs. Each `gem install` stops after 15 minutes, each `require` after 2, and the whole arm after 3 hours. The container runs as root, so files in `work/` are owned by root.

`score.py` decides each gem's outcome:

- **ENV**: fails to install, or installs but does not load, on 4.0.7. In our run the causes were mixed: system libraries missing from the image, gems that reject the Ruby version, and code that no longer compiles.
- **TIMEOUT**: either install hit the 15-minute limit.
- **BREAK**: works on 4.0.7, and on 4.1.0-preview1 fails to install, stops loading, or has a shared object with an undefined removed symbol (`data/removed.txt`: identifiers in 4.0.7's public headers that are gone from 4.1.0-preview1's).
- **OK**: everything else, meaning no regression found by these checks. A gem none of whose three `require` names loads on either Ruby (NOREQ in `score.json`) counts as OK if it installs on both; for those 17 only the install is checked. The 7 NOREQ gems among the 22 BREAK broke at install.

Causes were then checked by hand against `work/A41/res/<gem>/install.log`: thin and ruby-debug-ide fail because a dependency (eventmachine, debase) fails, and rinku fails only on preview builds (see the note).

## 3. The source search

```sh
python3 src/static_scan.py   # writes data/static.jsonl: removed identifiers found in each gem's C/C++ sources
```

## 4. Ready-built binaries

```sh
python3 src/arm_p.py         # writes data/arm_p.json from data/frame.jsonl
```

## 5. tsort and the tested fixes

`src/r_exec.sh` bundles one gem at a time and requires it. `src/fix_exec.sh` bundles the git-pinned commits from the note, the released versions as a check, and molinillo and mobility with `gem "tsort"`. Run each with `ARM=A40` and `ARM=A41`:

```sh
for arm in A40 A41; do
  img=$([ $arm = A40 ] && echo "$A40" || echo "$A41")
  docker run --rm -e ARM=$arm --cpus 2 --memory 4g --memory-swap 4g --pids-limit 2048 -v "$PWD:/src:ro" -v "$PWD/work:/work" "$img" timeout -k 10 5400 bash /src/src/r_exec.sh
  docker run --rm -e ARM=$arm --cpus 4 --memory 6g --memory-swap 6g --pids-limit 2048 -v "$PWD:/src:ro" -v "$PWD/work:/work" "$img" timeout -k 10 10800 bash /src/src/fix_exec.sh
done
```

Each `bundle install` stops after 15 minutes (20 in `fix_exec.sh`) and each smoke test after 5. Results are in `work/R-<arm>/<gem>/` and `work/FIX-<arm>/<case>/` (`install.rc`, `run.rc`, logs, `Gemfile.lock`). Four smoke tests in these scripts are wrong:

- thin's last statement, `Thin::VERSION::STRING`, raises a TypeError on both Rubies after `require "thin"` and `Thin::HttpParser.new` have succeeded. The note claims only that thin installs and its parser loads.
- The cocoapods probe never loads Molinillo. molinillo has its own probe, which is the one the note uses.
- The facter probe, after `require "facter"`, requires `facter/custom_facts/core/directed_graph`, a path that does not exist, and stops with a LoadError on 4.0.7.
- The packwerk probe references the private constant `Packwerk::Graph` and stops with a NameError on 4.0.7.

On 4.1.0-preview1, facter and packwerk fail with `cannot load such file -- tsort` before reaching those lines, and on 4.0.7 they print the tsort warning first. That supports the diagnosis, but neither has a complete passing run, so the note does not claim the `gem "tsort"` fix for them.

## 6. Update 2026-11-06: cbor 0.6.1.1 and panko_serializer 1.0.0

`src/panko_1_0_0.sh` bundles the released `panko_serializer` 1.0.0, requires it, serializes a two-item array and prints the gem's declared extensions and the number of `.so` files it ships. It needs network access to rubygems.org:

```sh
for arm in A40 A41; do
  img=$([ $arm = A40 ] && echo "$A40" || echo "$A41")
  docker run --rm -e ARM=$arm --cpus 2 --memory 4g --memory-swap 4g --pids-limit 2048 -v "$PWD:/src:ro" -v "$PWD/work:/work" "$img" timeout -k 10 1800 bash /src/src/panko_1_0_0.sh
done
```

On both Rubies it printed `INSTALL rc=0`, `REQUIRE_RUN rc=0`, `PANKO 1.0.0 extensions=[] so_files=0` and `JSON [{"id":1,"name":"a"},{"id":2,"name":"b"}]` (2026-11-06). Results are in `work/P100-<arm>/`.

`src/cbor_0_6_1_1.sh` does the same for `cbor` 0.6.1.1 with a round trip of a small hash, and then counts the undefined symbols of its shared object that appear in `data/removed.txt`. Run it with the same loop, replacing the script name. On both Rubies it printed `INSTALL rc=0`, `REQUIRE_RUN rc=0`, `CBOR 0.6.1.1 bytes=12 roundtrip=true` and `REMOVED_UNDEFINED 0` (2026-11-06). As a check of the count, the same script with 0.5.10.3 on 4.0.7 printed `REMOVED_UNDEFINED 1`. Results are in `work/C0611-<arm>/`.

Update 2026-12-06: the earlier `src/cbor_0_6_1_1.sh` could print `REMOVED_UNDEFINED 0` after a failed step. It now stops instead: if the install, the `require`, the shared object, `data/removed.txt` or `nm` fails, it prints `NOT_COUNTED` with the reason and exits 1. `CBOR_V` selects another version. For the check on Ruby 4.0.7, run the same loop with `for arm in A40; do` and add `-e CBOR_V=0.5.10.3` to `docker run`. Rerun on 2026-12-06 on the same images, the results are unchanged: 0.6.1.1 printed `INSTALL rc=0`, `REQUIRE_RUN rc=0` and `REMOVED_UNDEFINED 0` on both; 0.5.10.3 on 4.0.7 printed `REMOVED_UNDEFINED 1` (`rb_data_object_wrap`). Results are in `work/C0611-<arm>/` (`work/C05103-A40/` for the check).

## 7. Update 2026-12-05: yajl-ruby 1.4.4

`src/yajl_ruby_1_4_4.sh` bundles the released `yajl-ruby` 1.4.4, requires it as `yajl`, encodes and parses a small hash, and then counts the undefined symbols of its shared object that appear in `data/removed.txt`. If the install, the `require`, the shared object, `data/removed.txt` or `nm` fails, it prints `NOT_COUNTED` with the reason and exits 1 instead of printing a count. Run it with the loop in section 6, replacing the script name. `YAJL_V` selects another version. On 2026-12-05, 1.4.4 printed `INSTALL rc=0`, `REQUIRE_RUN rc=0` and `REMOVED_UNDEFINED 0` on both images; 1.4.3 on 4.0.7 printed `REMOVED_UNDEFINED 1` (`rb_data_object_zalloc`). Results are in `work/Y144-<arm>/` (`work/Y143-A40/` for the check).

## 8. Update 2026-12-09: Ruby 4.1.0-preview2

To run the main test on preview2, use the loop in section 2 in a new directory, with `A41` set to the preview2 digest. `src/score.py` then compares 4.0.7 with preview2:

```sh
A41=ruby@sha256:056e297343acbf66914887e61383aef762ec7733aa6df4038b1bc9e4e7e71bcc
```

We did not rerun 4.0.7: we ran only preview2 and scored it against our 2026-10-21 results on 4.0.7, using the 2026-10-21 download directory, the same 165 gem names and versions, and the same rules. The controls behaved as before (`cyba_untyped` broke, `cyba_typed` did not), and the counts were 118 OK, 22 BREAK, 21 ENV and 4 TIMEOUT. For every gem, the outcome, the `gem install` exit code, the `require` names that loaded and the removed symbols left undefined matched our preview1 run, so `../results.csv` describes preview2 too.

`src/fix_preview2.sh` follows `src/fix_exec.sh`, but tests the Gemfile lines the note gives now, with the released versions the note calls broken as checks. It is the script we ran, with only its first comment reworded. Run it on preview2:

```sh
docker run --rm -e ARM=A42 --cpus 4 --memory 6g --memory-swap 6g --pids-limit 2048 -v "$PWD:/src:ro" -v "$PWD/work:/work" "$A41" timeout -k 10 10800 bash /src/src/fix_preview2.sh
```

On 2026-12-09, `install.rc` and `run.rc` were 0 for `em-head`, `iconv-head`, `yajl-144`, `panko-100`, `cbor-0611`, `molinillo-tsort` and `mobility-tsort`. `thin-head` installed and stopped at the same wrong `Thin::VERSION::STRING` statement as in section 5, after `require "thin"` and `Thin::HttpParser.new`. The checks `em-rel`, `iconv-rel` and `yajl-rel` failed to install (`install.rc` 5). Results are in `work/PINS-A42/<case>/`.

## Licence

The MIT licence in `LICENSE` covers the scripts, the control extensions and the documentation in this folder, which CyberNative AI LLC wrote. It does not cover the ecosyste.ms data below.

`data/frame.jsonl` is adapted from the [ecosyste.ms](https://ecosyste.ms) packages API for rubygems.org, fetched 2026-10-21 and licensed under [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/). From it come the fields `name`, `downloads`, `downloads_period` and `repo`, and the order behind `rank`. We changed the data: we kept the 3,000 gems with the most all-time downloads, numbered them in that order as `rank`, and added fields from the rubygems.org API (`latest`, `latest_date`, `platforms`, `ruby_platform`, `ext_hits`). We share the adapted `data/frame.jsonl` under CC BY-SA 4.0. The same applies to the `rank` column of `../results.csv` and the Rank column and "no repository listed" entries in the note, which come from it. Every other column of `results.csv` is our own measurement.
