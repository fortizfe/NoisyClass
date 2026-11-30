#!/usr/bin/env bash
# Smoke test of a NoisyClass web deployment (HU-11, plan.md "HU-11 · Vercel").
#
#   tool/smoke_test_web.sh https://<deployment>.vercel.app
#
# Previews are protected by Vercel Authentication (D4): when
# VERCEL_AUTOMATION_BYPASS_SECRET is set, every request sends it in the
# x-vercel-protection-bypass header. The secret is only read from the
# environment, never printed.
set -euo pipefail

base_url="${1:?usage: $0 <deployment url>}"
base_url="${base_url%/}"

curl_args=(--silent --show-error --location --max-time 30 --retry 3 --retry-all-errors)
if [[ -n "${VERCEL_AUTOMATION_BYPASS_SECRET:-}" ]]; then
  curl_args+=(--header "x-vercel-protection-bypass: ${VERCEL_AUTOMATION_BYPASS_SECRET}")
fi

failures=0
fail() {
  echo "FAIL: $*"
  failures=$((failures + 1))
}

# Files of the Flutter build: each must exist (200).
for path in /flutter_bootstrap.js /main.dart.js /canvaskit/canvaskit.wasm /assets/AssetManifest.bin.json \
  /assets/packages/record_web/assets/js/record.worklet.js; do
  status=$(curl "${curl_args[@]}" --output /dev/null --write-out '%{http_code}' "${base_url}${path}")
  if [[ "$status" == "200" ]]; then echo "ok   ${path} (${status})"; else fail "${path} returned ${status}"; fi
done

# The root and an internal route (SPA rewrite) must both serve the app's index.html.
for path in / /ruta/inexistente; do
  body=$(curl "${curl_args[@]}" --write-out '\n%{http_code}' "${base_url}${path}")
  status="${body##*$'\n'}"
  if [[ "$status" != "200" ]]; then
    fail "${path} returned ${status}"
  elif ! grep -q 'flutter_bootstrap.js' <<<"$body"; then
    fail "${path} did not serve the app's index.html"
  else
    echo "ok   ${path} (${status}, index.html)"
  fi
done

# Headers from vercel.json.
check_header() {
  local path="$1" name="$2" expected="$3"
  local value
  value=$(curl "${curl_args[@]}" --output /dev/null --dump-header - "${base_url}${path}" | tr -d '\r' |
    grep -i "^${name}:" | tail -n 1 | cut -d: -f2- | sed 's/^ *//' || true)
  if [[ -z "$value" ]]; then
    fail "header ${name} missing on ${path}"
  elif [[ "$value" != *"$expected"* ]]; then
    fail "header ${name} on ${path} does not contain \"${expected}\" (got: ${value})"
  else
    echo "ok   ${path} ${name}: contains \"${expected}\""
  fi
}
check_header / content-security-policy "connect-src 'self'"
check_header / content-security-policy "script-src 'self' 'wasm-unsafe-eval'"
check_header / permissions-policy "microphone=(self)"
check_header / x-content-type-options "nosniff"
check_header / referrer-policy "no-referrer"
check_header / cross-origin-opener-policy "same-origin"
check_header /flutter_bootstrap.js cache-control "no-cache"

if ((failures > 0)); then
  echo "Smoke test failed: ${failures} check(s)."
  exit 1
fi
echo "Smoke test passed."
