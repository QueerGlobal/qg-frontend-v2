#!/usr/bin/env bash
# Portable CI checks mirrored from .github/workflows/node.js.yml (Node matrix build job).
# Serialized matrix: node-version [16.x] runs as a single Linux leg on Cloudflare Workers Builds.
# Optional subset: CI_CHECKS=node,npm-ci,build,test (comma-separated).
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

CI_PROVIDER="${CI_PROVIDER:-github-actions}"

# GitHub Actions matrix node-version values (major only), in run order.
MATRIX_NODE_MAJORS=(16)

ALL_CHECKS=(node npm-ci build test)
if [[ -n "${CI_CHECKS:-}" ]]; then
  IFS=',' read -ra SELECTED <<< "${CI_CHECKS}"
else
  SELECTED=("${ALL_CHECKS[@]}")
fi

is_known_check() {
  local name="$1"
  for known in "${ALL_CHECKS[@]}"; do
    if [[ "$known" == "$name" ]]; then
      return 0
    fi
  done
  return 1
}

validate_ci_checks_selection() {
  local c normalized ran_any=0
  for c in "${SELECTED[@]}"; do
    normalized="${c//[[:space:]]/}"
    if [[ -z "$normalized" ]]; then
      printf '[ci-checks] CI_CHECKS contains an empty token\n' >&2
      return 1
    fi
    if ! is_known_check "$normalized"; then
      printf '[ci-checks] Unknown CI_CHECKS token: %s (known: %s)\n' "$normalized" "${ALL_CHECKS[*]}" >&2
      return 1
    fi
    ran_any=1
  done
  if [[ $ran_any -eq 0 ]]; then
    printf '[ci-checks] CI_CHECKS selected no checks\n' >&2
    return 1
  fi
}

if ! validate_ci_checks_selection; then
  exit 1
fi

should_run() {
  local name="$1"
  for c in "${SELECTED[@]}"; do
    c="${c//[[:space:]]/}"
    if [[ "$c" == "$name" ]]; then
      return 0
    fi
  done
  return 1
}

declare -A STEP_STATUS=()
declare -A STEP_SECONDS=()
FAILED=0
TOTAL_START=$(date +%s)

run_step() {
  local key="$1"
  local label="$2"
  shift 2
  local start end elapsed code
  start=$(date +%s)
  set +e
  "$@"
  code=$?
  set -e
  end=$(date +%s)
  elapsed=$((end - start))
  STEP_SECONDS[$key]=$elapsed
  if [[ $code -eq 0 ]]; then
    STEP_STATUS[$key]="PASS"
    printf '[ci-checks] %s: PASS (%ss)\n' "$label" "$elapsed"
  else
    STEP_STATUS[$key]="FAIL"
    FAILED=1
    printf '[ci-checks] %s: FAIL (%ss, exit %s)\n' "$label" "$elapsed" "$code"
  fi
}

ensure_node_major() {
  local major="${CI_NODE_MAJOR:-}"
  if ! command -v node >/dev/null 2>&1; then
    echo "Node.js is not installed." >&2
    return 1
  fi
  local installed
  installed="$(node -p "process.versions.node.split('.')[0]")"
  node -v
  if [[ -z "$major" ]]; then
    return 0
  fi
  if [[ "$installed" == "$major" ]]; then
    return 0
  fi
  if [[ "$CI_PROVIDER" == "cloudflare" ]]; then
    printf '[ci-checks] Warning: expected Node %s, found Node %s (continuing on cloudflare)\n' "$major" "$(node -v)" >&2
    return 0
  fi
  echo "Expected Node ${major}, found Node $(node -v)." >&2
  return 1
}

run_npm_ci() {
  npm ci
}

run_build() {
  local major
  major="$(node -p "process.versions.node.split('.')[0]")"
  if [[ "$major" -gt 16 ]]; then
    export NODE_OPTIONS="${NODE_OPTIONS:---openssl-legacy-provider}"
    printf '[ci-checks] Using NODE_OPTIONS=%s for react-scripts build on Node %s\n' "$NODE_OPTIONS" "$(node -v)"
  fi
  npm run build --if-present
}

run_tests() {
  npm run test:ci
}

run_matrix_leg() {
  local major="$1"
  export CI_NODE_MAJOR="$major"
  printf '\n[ci-checks] Matrix leg: Node %s.x\n' "$major"

  if should_run node; then
    run_step "node-${major}" "Node ${major}" ensure_node_major
  fi

  if should_run npm-ci; then
    run_step "npm-ci-${major}" "npm ci" run_npm_ci
  fi

  if should_run build; then
    run_step "build-${major}" "npm run build" run_build
  fi

  if should_run test; then
    run_step "test-${major}" "npm run test:ci" run_tests
  fi
}

for major in "${MATRIX_NODE_MAJORS[@]}"; do
  run_matrix_leg "$major"
done

TOTAL_END=$(date +%s)
TOTAL_ELAPSED=$((TOTAL_END - TOTAL_START))

printf '\n[ci-checks] Summary (total %ss)\n' "$TOTAL_ELAPSED"
for key in "${ALL_CHECKS[@]}"; do
  if should_run "$key"; then
    for major in "${MATRIX_NODE_MAJORS[@]}"; do
      case "$key" in
        node) step_key="node-${major}" ;;
        npm-ci) step_key="npm-ci-${major}" ;;
        build) step_key="build-${major}" ;;
        test) step_key="test-${major}" ;;
        *) step_key="$key" ;;
      esac
      status="${STEP_STATUS[$step_key]:-SKIP}"
      secs="${STEP_SECONDS[$step_key]:-0}"
      printf '  - %s (node %s): %s (%ss)\n' "$key" "$major" "$status" "$secs"
    done
  fi
done

if [[ $FAILED -ne 0 ]]; then
  printf '[ci-checks] Overall: FAIL\n'
  exit 1
fi

printf '[ci-checks] Overall: PASS\n'
exit 0