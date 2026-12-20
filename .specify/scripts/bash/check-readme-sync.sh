#!/usr/bin/env bash
set -euo pipefail

root_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)
cd "$root_dir"

errors=0

fail() {
  printf 'README sync error: %s\n' "$1" >&2
  errors=$((errors + 1))
}

if [[ ! -f README.md ]]; then
  fail "README.md is missing"
  exit 1
fi

if [[ ! -f manifest.xml ]]; then
  fail "manifest.xml is missing"
else
  grep -q 'edgeexplore' manifest.xml || fail "README target 'edgeexplore' is missing from manifest.xml"
fi

if [[ ! -f resources/jsonData/phrase-catalog.json ]]; then
  fail "phrase-catalog.json is missing"
else
  node - <<'NODE'
const fs = require('fs');

const readme = fs.readFileSync('README.md', 'utf8');
const catalog = JSON.parse(fs.readFileSync('resources/jsonData/phrase-catalog.json', 'utf8'));
const languages = [...new Set(catalog.phrases.map((phrase) => phrase.language))].sort();
const contexts = [...new Set(catalog.phrases.map((phrase) => phrase.context))].sort();

function fail(message) {
  console.error(`README sync error: ${message}`);
  process.exitCode = 1;
}

if (catalog.catalogVersion !== 1) {
  fail(`catalogVersion changed to ${catalog.catalogVersion}; update README.md`);
}

const expectedLanguages = ['en', 'fr'];
const expectedContexts = ['EFFORT_TIME', 'SLOPE', 'SPEED'];

if (JSON.stringify(languages) !== JSON.stringify(expectedLanguages)) {
  fail(`packaged languages changed to ${languages.join(', ')}; update README.md`);
}

if (JSON.stringify(contexts) !== JSON.stringify(expectedContexts)) {
  fail(`effort contexts changed to ${contexts.join(', ')}; update README.md`);
}

for (const language of languages) {
  for (const context of contexts) {
    const count = catalog.phrases.filter((phrase) =>
      phrase.language === language && phrase.context === context
    ).length;

    if (!readme.includes(`${count} phrases by context`) && !readme.includes(`${count} phrases par contexte`)) {
      fail(`${language}/${context} has ${count} phrases; update README.md coverage`);
    }
  }
}

if (!readme.includes('300 phrases')) {
  fail(`catalog has ${catalog.phrases.length} phrases; update README.md`);
}

if (!readme.includes('`en`') || !readme.includes('`fr`')) {
  fail('README.md language coverage is out of sync with the catalog');
}
NODE
fi

for token in 'Edge Explore' 'Connect IQ SDK : 9.3.1' 'Documentation associée'; do
  grep -q "$token" README.md || fail "README.md is missing '$token'"
done

if [[ -f .specify/feature.json ]]; then
  feature_dir=$(node -e 'const fs=require("fs"); const f=JSON.parse(fs.readFileSync(".specify/feature.json","utf8")); process.stdout.write(f.FEATURE_DIR || f.feature_dir || "")')
  if [[ -n "$feature_dir" && -f "$feature_dir/spec.md" ]]; then
    grep -qi 'documentation' "$feature_dir/spec.md" || fail "$feature_dir/spec.md should include a documentation impact section"
  fi
fi

while IFS= read -r link; do
  [[ -f "$link" ]] || fail "README.md link target is missing: $link"
done < <(grep -oE '\]\([^)#]+[^)]*\)' README.md | sed -E 's/^\]\(([^)]*)\)$/\1/' | grep -v '^[a-z]+://' || true)

if (( errors > 0)); then
  exit 1
fi

printf 'README sync check passed\n'
