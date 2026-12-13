#!/usr/bin/env bash
set -euo pipefail

# Connect to OverTheWire Bandit level N over SSH on port 2220.
# Usage: ./bandit.sh <level>

if [ "$#" -ne 1 ]; then
  echo "Error: expected exactly one argument. Usage: $0 <level>" >&2
  exit 1
fi

level="$1"

if ! [[ "$level" =~ ^[0-9]+$ ]]; then
  echo "Error: level must be a non-negative integer. Usage: $0 <level>" >&2
  exit 1
fi

if [ "$level" -lt 0 ] || [ "$level" -gt 12 ]; then
  echo "Error: level must be between 0 and 12." >&2
  exit 1
fi

user="bandit${level}"
ssh "${user}@bandit.labs.overthewire.org" -p 2220
