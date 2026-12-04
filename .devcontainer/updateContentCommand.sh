#!/bin/bash
set -euo pipefail

echo "[updateContentCommand]:: Starting Background Dependency Installation..."

# ------------------------------------------------------
# 1. ENVIRONMENT INFRASTRUCTURE SETUP
# ------------------------------------------------------
command -v uv >/dev/null || {
	log "FATAL: uv not on PATH"
	exit 1
}
[ -d .venv ] || {
	log "Creating .venv..."
	uv venv .venv
}

REQ_FILES=()
for f in "${PLATFORM_DIR}"/requirements*.txt "${PROJECT_DIR}"/requirements*.txt; do
	[ -f "$f" ] && REQ_FILES+=("$f")
done
if [ "${#REQ_FILES[@]}" -gt 0 ]; then
	REQ_SHA=$(cat "${REQ_FILES[@]}" | sha256sum | awk '{print $1}')
	# Checksum lives in .venv (bind-mounted → persists with the artifact across rebuilds).
	if [ "$(cat .venv/.req-sha 2>/dev/null)" != "${REQ_SHA}" ]; then
		log "Python deps changed — rebuilding .venv to target state (${#REQ_FILES[@]} requirements file(s))..."
		uv venv --clear .venv
		args=()
		for f in "${REQ_FILES[@]}"; do args+=(-r "$f"); done
		uv pip install "${args[@]}"
		echo "${REQ_SHA}" >.venv/.req-sha
	else
		log "Python deps unchanged — skipping."
	fi
fi

# Python Dependencies
echo "[updateContentCommand]:: Installing Python requirements via uv..."
uv pip install -r requirements.txt -r requirements-dev.txt
