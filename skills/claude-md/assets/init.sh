#!/usr/bin/env bash
# init.sh — bootstrap the dev environment so each session doesn't rediscover
# how to run the project. The coding agent runs this at the start of a session
# and smoke-tests the app BEFORE writing new code.
#
# Fill in the steps for YOUR stack. Keep it idempotent (safe to run repeatedly).
set -euo pipefail

echo "==> Installing dependencies"
# npm ci            # or: pnpm install --frozen-lockfile / pip install -r requirements.txt

echo "==> Running migrations / setup"
# pnpm db:migrate   # or your equivalent

echo "==> Starting dev server"
# Replace with your server command. Background it so the smoke test can run.
# npm run dev &
# SERVER_PID=$!

echo "==> Waiting for server to be ready"
# Replace URL/port. Times out instead of hanging forever.
# for i in $(seq 1 30); do
#   if curl -sf http://localhost:3000/health >/dev/null; then echo "ready"; break; fi
#   sleep 1
# done

echo "==> Smoke test"
# Minimal end-to-end check that the app is not broken, e.g.:
# curl -sf http://localhost:3000/ >/dev/null && echo "smoke test OK"

echo "init.sh complete. Dev server (if started) is running."
