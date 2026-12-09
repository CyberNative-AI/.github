#!/bin/bash
# Fix test on Ruby 4.1.0-preview2 (2026-12-09): the note's current Gemfile lines, same pattern as fix_exec.sh.
set -u; OUT=/work/PINS-$ARM; mkdir -p $OUT; ruby -v > $OUT/ruby-v.txt; bundle -v >> $OUT/ruby-v.txt
while IFS='|' read -r id gemlines code; do
  d=$OUT/$id; mkdir -p $d/app; cd $d/app
  printf 'source "https://rubygems.org"\n%b\n' "$gemlines" > Gemfile
  export BUNDLE_PATH=$d/bundle HOME=$d
  timeout -k 10 1200 bundle install > $d/install.log 2>&1; echo $? > $d/install.rc
  timeout -k 5 300 bundle exec ruby -e "$code; puts 'SMOKE_OK'" > $d/run.log 2>&1; echo $? > $d/run.rc
  find $d/bundle -name '*.so' -path '*extensions*' 2>/dev/null | sort > $d/so.list
  cp Gemfile Gemfile.lock $d/ 2>/dev/null; rm -rf $d/bundle
done <<'LIST'
em-rel|gem "eventmachine", "1.2.7"|require "eventmachine"; EM.run { EM.add_timer(0.05) { EM.stop } }
em-head|gem "eventmachine", git: "https://github.com/eventmachine/eventmachine.git", ref: "e4f55083c576148e97c50cfdb6714b32eff224f6"|require "eventmachine"; EM.run { EM.add_timer(0.05) { EM.stop } }
thin-head|gem "eventmachine", git: "https://github.com/eventmachine/eventmachine.git", ref: "e4f55083c576148e97c50cfdb6714b32eff224f6"\ngem "thin", git: "https://github.com/macournoyer/thin.git", ref: "e7886a9bca2742586da74e06fffdd2093cc3a397"|require "thin"; Thin::HttpParser.new; puts Thin::VERSION::STRING
iconv-rel|gem "iconv", "1.1.1"|require "iconv"; p Iconv.conv("UTF-8", "ISO-8859-1", "caf\\xE9".b)
iconv-head|gem "iconv", git: "https://github.com/ruby/iconv.git", ref: "883f7a2815303ae6dd52495f01fc8d934e8b8c73"|require "iconv"; p Iconv.conv("UTF-8", "ISO-8859-1", "caf\\xE9".b)
yajl-rel|gem "yajl-ruby", "1.4.3"|require "yajl"; p Yajl::Parser.parse(%q({"a":[1,2]}))
yajl-144|gem "yajl-ruby", "1.4.4"|require "yajl"; p Yajl::Parser.parse(%q({"a":[1,2]}))
panko-100|gem "panko_serializer", "1.0.0"|require "panko_serializer"; p Panko::VERSION
cbor-0611|gem "cbor", "0.6.1.1"|require "cbor"; x = {"a" => [1, 2]}; raise "roundtrip" unless CBOR.decode(x.to_cbor) == x; p CBOR.decode(x.to_cbor)
molinillo-tsort|gem "molinillo", "0.8.0"\ngem "tsort"|require "molinillo"; Molinillo::DependencyGraph.new
mobility-tsort|gem "mobility", "1.3.2"\ngem "tsort"|require "mobility"
LIST
echo DONE > $OUT/DONE
