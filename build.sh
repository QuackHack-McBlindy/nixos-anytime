#!/usr/bin/env bash
set -euo pipefail

while [[ $# -gt 0 ]]; do
  case $1 in
    --user)        INSTALL_USER="$2"; shift ;;
    --host)        INSTALL_HOST="$2"; shift ;;
    --flake)       INSTALL_FLAKE_URL="$2"; shift ;;
    --secret-path) INSTALL_SECRET_PATH="$2"; shift ;;
    --secret-file) INSTALL_SECRET_FILE="$2"; shift ;;
    *) echo "Unknown parameter: $1"; exit 1 ;;
  esac
  shift
done

check_required() {
  if [[ -z "${!1:-}" ]]; then
    echo "ERROR: Missing required parameter --${1#INSTALL_}"
    exit 1
  fi
}

check_required "INSTALL_HOST"

if [[ -z "${INSTALL_FLAKE_URL:-}" ]]; then
  check_required "INSTALL_USER"
fi

if [[ -n "${INSTALL_SECRET_FILE:-}" && ! -r "$INSTALL_SECRET_FILE" ]]; then
  echo "ERROR: --secret-file not readable: $INSTALL_SECRET_FILE"
  exit 1
fi

export INSTALL_USER INSTALL_HOST INSTALL_FLAKE_URL INSTALL_SECRET_PATH INSTALL_SECRET_FILE

nix build "${NIXOS_ANYTIME_SELF:-.}#installer-iso" --impure
