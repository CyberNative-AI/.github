#!/bin/bash
# Update 2026-11-06: cbor 0.6.1.1 (released 2026-11-05) under Bundler.
# Prints RUBY, INSTALL rc, REQUIRE_RUN rc, a round trip, and removed symbols left undefined in its shared objects.
# Update 2026-12-05: CBOR_V overrides the version (default 0.6.1.1); the 0.5.10.3 run on 4.0.7 is the check of the count.
# If install, require, the shared object, the removed-name list or nm fails, it prints NOT_COUNTED and exits 1.
set -u
fail() { echo "NOT_COUNTED $1"; exit 1; }
V="${CBOR_V:-0.6.1.1}"
L=/src/data/removed.txt
W=/work/C${V//./}-$ARM; rm -rf "$W"; mkdir -p "$W" && cd "$W" || fail "work directory $W"
export HOME="$W/home" BUNDLE_PATH="$W/bundle" BUNDLE_APP_CONFIG="$W/.bundle"; mkdir -p "$HOME"
printf 'source "https://rubygems.org"\ngem "cbor", "%s"\n' "$V" > Gemfile
echo "RUBY $(ruby -e 'print RUBY_DESCRIPTION')"
bundle install --jobs 4 > install.txt 2>&1; rc=$?; echo "INSTALL rc=$rc"; tail -3 install.txt
[ "$rc" -eq 0 ] || fail "install rc=$rc"
bundle exec ruby -e '
require "cbor"
v = {"a" => [1, 2.5, "x", nil, true]}
b = v.to_cbor
spec = Gem.loaded_specs["cbor"]
puts "CBOR #{spec.version} bytes=#{b.bytesize} roundtrip=#{CBOR.decode(b) == v}"
puts "SO #{Dir.glob(File.join(spec.full_gem_path, "**", "*.so")).join(" ")}"
' > run.txt 2>&1; rc=$?; echo "REQUIRE_RUN rc=$rc"; head -20 run.txt
[ "$rc" -eq 0 ] || fail "require rc=$rc"
[ -r "$L" ] && [ -s "$L" ] || fail "removed-name list $L missing or empty"
read -r -a sos <<< "$(sed -n 's/^SO //p' run.txt)"
[ "${#sos[@]}" -gt 0 ] || fail "no shared object"
n=0
for so in "${sos[@]}"; do
  nm -D --undefined-only "$so" > nm.txt || fail "nm rc=$? on $so"
  awk '{print $NF}' nm.txt > undefined.txt || fail "awk rc=$? on $so"
  c=$(grep -c -x -F -f "$L" undefined.txt); g=$?   # grep 1 = no match, a valid zero
  [ "$g" -le 1 ] || fail "grep rc=$g on $so"
  n=$((n + c))
done
echo "REMOVED_UNDEFINED $n"
