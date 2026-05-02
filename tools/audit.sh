#!/usr/bin/env bash
# tools/audit.sh — mechanical traceability audit for the Vibe Coding spine.
#
# Implements workflow `09-review-traceability` as a script. Run from your repo
# root; assumes the spine lives under ./docs and tests under ./tests (override
# with env vars). Exit code 0 = clean, 1 = findings.
#
# Usage:
#   tools/audit.sh                 # audit everything
#   tools/audit.sh F-014           # audit one feature
#   tools/audit.sh --articles      # check articles index <-> files
#   DOCS_DIR=docs TESTS_DIR=src tools/audit.sh
#
# Limitations: greps are deliberately simple. Calibrate the patterns to your
# project's id scheme and refine in-repo. See the `09-review-traceability.md`
# workflow for the canonical eight checks.

set -euo pipefail

DOCS_DIR="${DOCS_DIR:-docs}"
TESTS_DIR="${TESTS_DIR:-tests}"
FEATURE_FILTER="${1:-}"

# Patterns — adjust to taste / id scheme.
ID_RE='[A-Z][A-Z0-9]{0,4}-[0-9]{1,4}[a-z]?'   # matches R-014, SEL-08, R-12a, etc.
F_RE='F-[0-9]{1,4}'
Q_RE='Q-[0-9]{1,4}'
ADR_RE='ADR-[0-9]{1,4}'
COMMIT_TAG_RE='^(F-[0-9]+:|fix\(F-[0-9]+\):|chore:|docs:|docs\(article\):|test:|refactor:)'

red() { printf '\033[31m%s\033[0m\n' "$*"; }
yellow() { printf '\033[33m%s\033[0m\n' "$*"; }
green() { printf '\033[32m%s\033[0m\n' "$*"; }
header() { printf '\n== %s ==\n' "$*"; }

findings=0
note_finding() { findings=$((findings + 1)); }

require_dir() {
  if [[ ! -d "$1" ]]; then
    red "missing directory: $1 (set DOCS_DIR / TESTS_DIR)"; exit 2
  fi
}

# --- Articles-only mode -------------------------------------------------------
if [[ "${1:-}" == "--articles" ]]; then
  header "Articles index ↔ files"
  if [[ ! -f articles/INDEX.md ]]; then
    red "articles/INDEX.md missing"; exit 1
  fi
  # Files referenced from the index but missing on disk.
  while IFS= read -r ref; do
    [[ -z "$ref" ]] && continue
    [[ -f "articles/$ref" ]] || { red "INDEX cites missing file: $ref"; note_finding; }
  done < <(grep -oE 'articles/[A-Za-z0-9_.-]+\.md' articles/INDEX.md \
            | sed 's|articles/||' | sort -u | grep -v '^EXAMPLE\.md$' || true)

  # Files on disk not in INDEX.md.
  while IFS= read -r file; do
    name="$(basename "$file")"
    [[ "$name" == "INDEX.md" ]] && continue
    grep -qE "$name" articles/INDEX.md || { red "Article not indexed: $file"; note_finding; }
  done < <(find articles -maxdepth 1 -type f -name '*.md' | sort)

  # Front-matter validation. Every article must declare title/date/category/model/applies_to/review_by.
  required_keys=(title date category model applies_to review_by)
  while IFS= read -r file; do
    name="$(basename "$file")"
    [[ "$name" == "INDEX.md" || "$name" == "EXAMPLE.md" ]] && continue
    head="$(head -n 30 "$file")"
    # Must open with a YAML front-matter block.
    if ! head -n1 "$file" | grep -q '^---'; then
      red "$file: missing YAML front-matter"; note_finding
      continue
    fi
    for key in "${required_keys[@]}"; do
      grep -qE "^${key}:" <<<"$head" || { red "$file: front-matter missing '${key}:'"; note_finding; }
    done
  done < <(find articles -maxdepth 1 -type f -name '*.md' | sort)

  if (( findings == 0 )); then green "articles: clean"; exit 0; fi
  red "articles: $findings findings"; exit 1
fi

# --- Spine layout sanity ------------------------------------------------------
require_dir "$DOCS_DIR"
[[ -d "$DOCS_DIR/features" ]] || { red "missing $DOCS_DIR/features"; exit 2; }

header "Spine layout"
for f in PRODUCT.md ARCHITECTURE.md open-questions.md; do
  if [[ ! -f "$DOCS_DIR/$f" ]]; then yellow "missing: $DOCS_DIR/$f"; note_finding; fi
done
if [[ ! -f "$DOCS_DIR/REQUIREMENTS.md" ]] && [[ ! -d "$DOCS_DIR/requirements" ]]; then
  yellow "missing both $DOCS_DIR/REQUIREMENTS.md and $DOCS_DIR/requirements/"; note_finding;
fi

# Helper: collect all requirement ids declared in REQUIREMENTS.md / requirements/*.md.
collect_requirement_ids() {
  {
    [[ -f "$DOCS_DIR/REQUIREMENTS.md" ]] && grep -oE "$ID_RE" "$DOCS_DIR/REQUIREMENTS.md" || true
    [[ -d "$DOCS_DIR/requirements" ]] && grep -ohRE "$ID_RE" "$DOCS_DIR/requirements" || true
  } | sort -u
}

# Helper: feature files in scope.
features_in_scope() {
  if [[ -n "$FEATURE_FILTER" ]]; then
    find "$DOCS_DIR/features" -maxdepth 1 -type f -name "${FEATURE_FILTER}*.md"
  else
    find "$DOCS_DIR/features" -maxdepth 1 -type f -name 'F-*.md'
  fi | sort
}

# --- 1. Orphan requirements ---------------------------------------------------
header "1. Orphan requirements (not linked from any F-NNN.md)"
req_ids="$(collect_requirement_ids)"
if [[ -z "$req_ids" ]]; then
  yellow "no requirement ids found — skipping"
else
  feature_blob="$(features_in_scope | xargs -I{} cat "{}" 2>/dev/null || true)"
  while IFS= read -r id; do
    [[ -z "$id" ]] && continue
    if ! grep -qF "$id" <<<"$feature_blob"; then
      red "orphan requirement: $id"; note_finding
    fi
  done <<<"$req_ids"
fi

# --- 2. Orphan features (no linked requirement id) ----------------------------
header "2. Features without linked requirement ids"
while IFS= read -r f; do
  [[ -z "$f" ]] && continue
  if ! grep -qE "$ID_RE" "$f"; then
    red "feature has no requirement id: $f"; note_finding
  fi
done < <(features_in_scope)

# --- 3. Orphan tests (test names without an id) -------------------------------
header "3. Tests without a behavior id in the name"
if [[ -d "$TESTS_DIR" ]]; then
  # Heuristic: lines with `it(`, `test(`, `def test_`, or `describe(` that lack any ID.
  while IFS= read -r match; do
    [[ -z "$match" ]] && continue
    if ! grep -qE "$ID_RE" <<<"$match"; then
      red "untagged test: $match"; note_finding
    fi
  done < <(grep -RnE "(it\(|test\(|def test_|describe\()" "$TESTS_DIR" 2>/dev/null || true)
else
  yellow "no $TESTS_DIR/ directory — skipping test scan"
fi

# --- 4. Untested acceptance (heuristic — best-effort) -------------------------
header "4. Acceptance criteria not referenced from any test"
if [[ -d "$TESTS_DIR" ]] && [[ -n "$req_ids" ]]; then
  test_blob="$(grep -RhE "$ID_RE" "$TESTS_DIR" 2>/dev/null || true)"
  while IFS= read -r id; do
    [[ -z "$id" ]] && continue
    if ! grep -qF "$id" <<<"$test_blob"; then
      yellow "no test references requirement: $id"; note_finding
    fi
  done <<<"$req_ids"
fi

# --- 5. Untagged commits ------------------------------------------------------
header "5. Untagged commits since last release tag (or last 50)"
if git rev-parse --git-dir >/dev/null 2>&1; then
  range="$(git describe --tags --abbrev=0 2>/dev/null || true)"
  if [[ -n "$range" ]]; then range_arg="${range}..HEAD"; else range_arg="HEAD~50..HEAD"; fi
  while IFS= read -r line; do
    [[ -z "$line" ]] && continue
    sha="${line%% *}"; msg="${line#* }"
    if ! grep -qE "$COMMIT_TAG_RE" <<<"$msg"; then
      red "untagged commit: $sha $msg"; note_finding
    fi
  done < <(git log --pretty=format:'%h %s' "$range_arg" 2>/dev/null || true)
else
  yellow "not a git repo — skipping commit scan"
fi

# --- 6. Unresolved Q-NNN referenced from in-scope features --------------------
header "6. Open questions blocking in-scope features"
if [[ -f "$DOCS_DIR/open-questions.md" ]]; then
  while IFS= read -r f; do
    [[ -z "$f" ]] && continue
    qs="$(grep -oE "$Q_RE" "$f" | sort -u || true)"
    while IFS= read -r q; do
      [[ -z "$q" ]] && continue
      status_line="$(grep -E "^\s*-?\s*$q\b" "$DOCS_DIR/open-questions.md" || true)"
      if [[ -z "$status_line" ]]; then
        red "$f: references $q but no entry in open-questions.md"; note_finding
      elif ! grep -qiE 'decided|resolved|ADR-' <<<"$status_line"; then
        red "$f: depends on $q (status looks open)"; note_finding
      fi
    done <<<"$qs"
  done < <(features_in_scope)
else
  yellow "no $DOCS_DIR/open-questions.md — skipping"
fi

# --- 7. Unlinked ADRs ---------------------------------------------------------
header "7. ADRs not linked from any feature or ARCHITECTURE.md"
if [[ -d "$DOCS_DIR/adr" ]]; then
  consumer_blob="$(cat "$DOCS_DIR/ARCHITECTURE.md" 2>/dev/null || true; features_in_scope | xargs cat 2>/dev/null || true)"
  while IFS= read -r adr; do
    name="$(basename "$adr" .md)"
    id="$(grep -oE "$ADR_RE" <<<"$name" | head -1 || true)"
    [[ -z "$id" ]] && continue
    if ! grep -qF "$id" <<<"$consumer_blob"; then
      yellow "ADR not referenced anywhere: $id ($adr)"; note_finding
    fi
  done < <(find "$DOCS_DIR/adr" -maxdepth 1 -type f -name '*.md' | sort)
fi

# --- 8. Reality Check fingerprints --------------------------------------------
# Stronger than a literal grep for the word 'fingerprint': require a value matching
# at least one of: 40-hex git sha, ISO-8601 timestamp, integer pid, or fixture-id token.
FP_VALUE_RE='([0-9a-f]{7,40}|[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9:+.-]+|pid[:=][0-9]+|fixture[-_]id[:=][A-Za-z0-9_-]+)'
header "8. Reality Check transcripts missing a fingerprint"
while IFS= read -r f; do
  [[ -z "$f" ]] && continue
  # Look for "Reality Check" sections; require at least one of the fingerprint markers.
  if grep -qiE 'reality check|smoke run' "$f"; then
    if ! grep -qEi "$FP_VALUE_RE" "$f"; then
      red "Reality Check without verifiable fingerprint value: $f"; note_finding
    fi
  fi
done < <(features_in_scope)

# --- 9. Feature flag register -------------------------------------------------
header "9. Feature flag register vs code references"
if [[ -f "$DOCS_DIR/flags.md" ]]; then
  registered="$(grep -oE 'feat\.[a-z0-9_.]+' "$DOCS_DIR/flags.md" | sort -u || true)"
  if [[ -n "$registered" ]]; then
    while IFS= read -r flag; do
      [[ -z "$flag" ]] && continue
      # Best-effort: look for the flag name anywhere outside docs/.
      if ! git grep -qF "$flag" -- ':!docs/' ':!articles/' 2>/dev/null; then
        yellow "flag registered but no code reference: $flag"; note_finding
      fi
    done <<<"$registered"
  fi
fi
# --- 10. Diff size budget (per slice) -----------------------------------------
# Soft cap: <200 net LOC added per slice (excluding lockfiles & snapshot files).
# Larger requires an explicit "Diff Size Waiver:" line in the F-NNN spec.
DIFF_SIZE_CAP="${DIFF_SIZE_CAP:-200}"
DIFF_FILES_CAP="${DIFF_FILES_CAP:-10}"
header "10. Diff size budget (cap: ${DIFF_SIZE_CAP} net LOC, ${DIFF_FILES_CAP} files)"
if git rev-parse --git-dir >/dev/null 2>&1; then
  base="$(git merge-base HEAD origin/main 2>/dev/null || git merge-base HEAD main 2>/dev/null || echo "HEAD~1")"
  # Net additions across non-generated files.
  diff_lines="$(git diff --numstat "$base"..HEAD 2>/dev/null \
    | awk '$3 !~ /(lock|\.snap|\.lock|pnpm-lock|package-lock|yarn\.lock|Cargo\.lock|poetry\.lock|uv\.lock|go\.sum|__snapshots__)/ {add += $1} END {print add+0}')"
  diff_files="$(git diff --name-only "$base"..HEAD 2>/dev/null \
    | grep -vE '(lock|\.snap|\.lock|pnpm-lock|package-lock|yarn\.lock|Cargo\.lock|poetry\.lock|uv\.lock|go\.sum|__snapshots__)' \
    | wc -l | tr -d ' ')"
  if (( diff_lines > DIFF_SIZE_CAP )) || (( diff_files > DIFF_FILES_CAP )); then
    waiver_found=0
    while IFS= read -r f; do
      [[ -z "$f" ]] && continue
      if grep -qiE '^\s*Diff Size Waiver:' "$f"; then waiver_found=1; fi
    done < <(features_in_scope)
    if (( waiver_found == 0 )); then
      red "diff size: ${diff_lines} LOC across ${diff_files} files exceeds cap; no 'Diff Size Waiver:' in any in-scope F-NNN.md"
      note_finding
    else
      yellow "diff size: ${diff_lines} LOC / ${diff_files} files (waiver present)"
    fi
  fi
fi

# --- 11. Assertion erosion ----------------------------------------------------
# Reject commits that delete net assertions from test files unless prefixed
# with refactor: / test: / chore:.
header "11. Assertion / test erosion in non-refactor commits"
if git rev-parse --git-dir >/dev/null 2>&1; then
  range="$(git describe --tags --abbrev=0 2>/dev/null || true)"
  if [[ -n "$range" ]]; then range_arg="${range}..HEAD"; else range_arg="HEAD~50..HEAD"; fi
  while IFS= read -r sha; do
    [[ -z "$sha" ]] && continue
    msg="$(git log -1 --pretty=format:'%s' "$sha")"
    # Skip commits where deletions are explicitly allowed.
    if grep -qE '^(refactor:|test:|chore:|docs:)' <<<"$msg"; then continue; fi
    # Sum +/- in test files.
    test_delta="$(git show --numstat "$sha" 2>/dev/null \
      | awk '$3 ~ /(test|spec|__tests__|_test\.go|\.test\.|\.spec\.)/ {add+=$1; del+=$2} END {print (add+0) - (del+0)}')"
    # Count assertion-shaped lines added vs removed (heuristic).
    assert_added="$(git show "$sha" -- '*test*' '*spec*' 2>/dev/null \
      | grep -cE '^\+[[:space:]]*(assert|expect\(|should\.|it\(|test\(|def test_)' || true)"
    assert_removed="$(git show "$sha" -- '*test*' '*spec*' 2>/dev/null \
      | grep -cE '^-[[:space:]]*(assert|expect\(|should\.|it\(|test\(|def test_)' || true)"
    if (( assert_removed > assert_added )) && (( test_delta < 0 )); then
      red "assertion erosion: $sha '$msg' removed $((assert_removed-assert_added)) more assertions than it added"
      note_finding
    fi
  done < <(git log --pretty=format:'%h' "$range_arg" 2>/dev/null || true)
fi

# --- 12. Test pyramid smell ---------------------------------------------------
# Inverted pyramid: dramatically more e2e/integration than unit tests.
header "12. Test pyramid smell (inverted pyramid)"
if [[ -d "$TESTS_DIR" ]]; then
  unit_count="$(find "$TESTS_DIR" -type f \( -path '*unit*' -o -path '*/lib/*' \) 2>/dev/null | wc -l | tr -d ' ')"
  e2e_count="$(find "$TESTS_DIR" -type f \( -path '*e2e*' -o -path '*integration*' -o -path '*end-to-end*' \) 2>/dev/null | wc -l | tr -d ' ')"
  if (( e2e_count > 0 )) && (( unit_count > 0 )) && (( e2e_count > unit_count * 2 )); then
    yellow "inverted pyramid: ${e2e_count} integration/e2e files vs ${unit_count} unit files"
    note_finding
  fi
fi

# --- 13. MCP allowlist enforcement --------------------------------------------
# If docs/mcp-allowlist.md exists, every tool name referenced in code that
# matches the registry's pattern must appear in the allowlist.
header "13. MCP / tool allowlist registry"
if [[ -f "$DOCS_DIR/mcp-allowlist.md" ]]; then
  # Tools are listed in a markdown table; first column has the name.
  registered_tools="$(awk -F '|' '/^\|[^-]/ {gsub(/[ \t`]/, "", $2); print $2}' "$DOCS_DIR/mcp-allowlist.md" \
    | grep -vE '^(Tool|Toolname|name|)$' || true)"
  # Heuristic: scan code for common MCP/tool invocation idioms.
  while IFS= read -r ref; do
    [[ -z "$ref" ]] && continue
    if [[ -n "$registered_tools" ]] && ! grep -qF "$ref" <<<"$registered_tools"; then
      red "tool reference '$ref' not in $DOCS_DIR/mcp-allowlist.md"; note_finding
    fi
  done < <(git grep -oE 'mcp\.[a-zA-Z_.-]+|web\.fetch|tool\.[a-zA-Z_.-]+' -- ':!docs/' ':!articles/' 2>/dev/null | awk -F: '{print $NF}' | sort -u || true)
fi

# --- 14. Secrets / real-data presence in prompt-context files ------------------
# Scan F-NNN.md and articles for things that look like secrets or real PII.
header "14. Secrets / real PII heuristic in spine artifacts"
SECRET_RE='(AKIA[0-9A-Z]{16}|ASIA[0-9A-Z]{16}|ghp_[A-Za-z0-9]{36}|github_pat_[A-Za-z0-9_]{82}|sk-[A-Za-z0-9]{32,}|xoxb-[A-Za-z0-9-]{20,}|-----BEGIN (RSA |OPENSSH |EC )?PRIVATE KEY-----)'
while IFS= read -r f; do
  [[ -z "$f" ]] && continue
  if grep -qE "$SECRET_RE" "$f" 2>/dev/null; then
    red "possible secret pasted into spine artifact: $f"; note_finding
  fi
done < <({ features_in_scope; find articles -maxdepth 1 -type f -name '*.md' 2>/dev/null; } | sort -u)

# --- 15. Executable contract trace --------------------------------------------
# For every F-NNN-<slug>.contract.* file, every behavior token (route / signature
# / event-name / cli-flag) must appear in the matching F-NNN.md file alongside a
# requirement id. We don't parse the contract semantically; we extract candidate
# tokens and require co-occurrence with at least one ID_RE on the same feature
# page. This is a smoke check, not a proof.
header "15. Executable contract <-> requirement-id trace"
while IFS= read -r contract; do
  [[ -z "$contract" ]] && continue
  base="$(basename "$contract")"
  fnum="$(grep -oE "$F_RE" <<<"$base" | head -1 || true)"
  [[ -z "$fnum" ]] && continue
  fspec="$(find "$DOCS_DIR/features" -maxdepth 1 -type f -name "${fnum}*.md" | head -1)"
  if [[ -z "$fspec" ]]; then
    red "contract $contract has no matching $fnum spec"; note_finding; continue
  fi
  # Tokens that look like behaviors: HTTP route paths, event names, CLI flags,
  # exported symbols. Heuristic; tighten per-project as needed.
  tokens="$(grep -oE '("/[A-Za-z0-9_./{}:-]+"|--[a-z][a-z0-9-]+|[A-Z][A-Za-z0-9_]+\s*\(|"[a-z]+\.[a-z]+(\.[a-z]+)*")' "$contract" 2>/dev/null \
    | sed 's/[[:space:]]*($//' | sort -u || true)"
  spec_blob="$(cat "$fspec")"
  while IFS= read -r tok; do
    [[ -z "$tok" ]] && continue
    if ! grep -qF "$tok" <<<"$spec_blob"; then
      yellow "contract token not echoed in $fspec: $tok"; note_finding
    fi
  done <<<"$tokens"
  # Ensure the spec page itself has at least one requirement id.
  if ! grep -qE "$ID_RE" "$fspec"; then
    red "$fspec has a contract file but no requirement id"; note_finding
  fi
done < <(find "$DOCS_DIR/features" -maxdepth 1 -type f -name 'F-*.contract.*' 2>/dev/null | sort)

# --- 16. Perf-ledger ratchet --------------------------------------------------
# If docs/perf-ledger.md exists, find regressions > 10% on the latest measurement
# per (feature, metric, env) triple compared to the historical best.
header "16. Perf-ledger ratchet (>10% regression vs best)"
PERF_LEDGER="${PERF_LEDGER:-$DOCS_DIR/perf-ledger.md}"
PERF_RATCHET_PCT="${PERF_RATCHET_PCT:-10}"
if [[ -f "$PERF_LEDGER" ]]; then
  awk -v cap="$PERF_RATCHET_PCT" -F '|' '
    /^\|[[:space:]]*[0-9]{4}-[0-9]{2}-[0-9]{2}/ {
      for (i=1;i<=NF;i++) gsub(/^[ \t]+|[ \t]+$/, "", $i)
      date=$2; feat=$3; metric=$4; val=$5+0; fixt=$6; sha=$7; env=$8; notes=$10
      if (notes ~ /regression-accepted/) next
      key=feat"|"metric"|"env
      if (!(key in best) || val < best[key]) { best[key]=val; bestref[key]=date" "sha }
      latest_date[key]=date; latest_val[key]=val; latest_sha[key]=sha
    }
    END {
      for (k in latest_val) {
        if (best[k] <= 0) continue
        delta=(latest_val[k] - best[k]) * 100.0 / best[k]
        if (delta > cap) {
          printf("regression: %s latest=%g (%s) vs best=%g (%s) Δ=+%.1f%%\n", k, latest_val[k], latest_sha[k], best[k], bestref[k], delta)
          ec=1
        }
      }
      exit ec
    }
  ' "$PERF_LEDGER" 2>/dev/null | while IFS= read -r line; do red "$line"; note_finding; done
fi

# --- 17. Spine-version pin ----------------------------------------------------
# If this is a consuming repo (vendor/vibe-coding/VERSION exists), warn when
# docs/.spine-version is missing or doesn't match the vendored version.
header "17. Spine-version pin (consuming repo)"
if [[ -f vendor/vibe-coding/VERSION ]]; then
  vendored="$(awk -F': ' '/^version:/ {print $2; exit}' vendor/vibe-coding/VERSION 2>/dev/null \
    || head -n1 vendor/vibe-coding/VERSION 2>/dev/null | tr -d ' v')"
  if [[ ! -f "$DOCS_DIR/.spine-version" ]]; then
    red "vendor/vibe-coding/ present but $DOCS_DIR/.spine-version missing"; note_finding
  else
    pinned="$(head -n1 "$DOCS_DIR/.spine-version" | tr -d ' v')"
    if [[ -n "$vendored" ]] && [[ -n "$pinned" ]] && [[ "$vendored" != "$pinned" ]]; then
      red "spine version mismatch: vendored=v$vendored, pinned=v$pinned (update $DOCS_DIR/.spine-version)"
      note_finding
    fi
  fi
fi

# --- 18. ADR review_by staleness ----------------------------------------------
header "18. ADR review_by staleness"
if [[ -d "$DOCS_DIR/adr" ]]; then
  today="$(date -u +%Y-%m-%d)"
  while IFS= read -r adr; do
    review="$(grep -oE 'Review by:\*?\*?[[:space:]]*[0-9]{4}-[0-9]{2}-[0-9]{2}' "$adr" 2>/dev/null \
      | grep -oE '[0-9]{4}-[0-9]{2}-[0-9]{2}' | head -1)"
    if [[ -z "$review" ]]; then
      yellow "ADR missing 'Review by:' field: $adr"; note_finding
    elif [[ "$review" < "$today" ]]; then
      yellow "ADR review overdue ($review): $adr"; note_finding
    fi
  done < <(find "$DOCS_DIR/adr" -maxdepth 1 -type f -name '*.md' | sort)
fi

# --- Summary ------------------------------------------------------------------
echo
if (( findings == 0 )); then
  green "spine audit: clean"; exit 0
fi
red "spine audit: $findings findings"
exit 1
