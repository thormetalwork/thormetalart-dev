#!/usr/bin/env bash
set -e
PASS=0
FAIL=0
TOTAL=0
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
COMPOSE_FILE="$ROOT/docker-compose.yml"

pass(){ PASS=$((PASS+1)); TOTAL=$((TOTAL+1)); echo "  ✅ $1"; }
fail(){ FAIL=$((FAIL+1)); TOTAL=$((TOTAL+1)); echo "  ❌ $1"; }

echo "\nTICKET-DOCK-004 — Cleanup servicios obsoletos\n"

services=$(docker compose -f "$COMPOSE_FILE" config --services)
if [[ "$(sort <<<"$services")" == $'mysql\nphpmyadmin\nredis\nwordpress' ]]; then
  pass "Solo los cuatro servicios del sitio"
else
  fail "Servicios inesperados: $services"
fi

if docker compose -f "$COMPOSE_FILE" config >/dev/null 2>&1; then
  pass "docker compose config válido"
else
  fail "docker compose config inválido"
fi

echo "\nRESULTADOS: $PASS pass / $FAIL fail / $TOTAL total\n"
[ "$FAIL" -eq 0 ] && exit 0 || exit "$FAIL"
