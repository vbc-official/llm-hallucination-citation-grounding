#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="185"
SKILL_SLUG="llm-hallucination-citation-grounding"
REPO_URL="https://github.com/vbc-official/llm-hallucination-citation-grounding.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Retrieved Evidence Set" "Ranked source chunks with unique IDs, titles, URLs, and timestamps."
  printf '  - %s: %s\n' "Grounding Strictness" "Closed-book (strictly sources only) vs. hybrid (sources + clearly labeled general context)."
  printf '  - %s: %s\n' "Abstention Policy" "Exact fallback message or escalation path when evidence is missing or conflicting."
  printf '  - %s: %s\n' "Latency Budget" "Whether post-generation claim verification runs inline (sync) or offline (async audit)."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Closed-book grounding prompt with explicit abstention and conflict rules."
  printf '%s\n' "2. [ ] Programmatic citation-ID and URL allowlist validator."
  printf '%s\n' "3. [ ] Claim-level faithfulness verifier (inline or async audit)."
  printf '%s\n' "4. [ ] Unanswerable-query eval slice measuring hallucination vs. false-refusal rates."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
