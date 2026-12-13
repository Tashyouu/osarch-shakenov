# Lab 8 - OverTheWire Bandit

Name: Tamerlan Shakenov · Date: 13.12.2026 · Machine: HP Victus 16-e0xxx laptop (AMD Ryzen 7 5800H, 32 GB RAM), Windows 10 Pro host with Ubuntu Server 26.04.1 LTS guest in VMware Workstation Pro

Note on passwords: all Bandit level passwords are omitted from this repository and stored privately outside version control, on my host machine.

## Walkthrough (Levels 0 to 12)

| Level | Command | Why it works |
|---|---|---|
| `0 → 1` | `ls -la` then `cat readme` | Lists the files in the home directory and prints the plain-text password file `readme`. |
| `1 → 2` | `cat ./-` | Prefixes `-` with `./` so `cat` treats it as a file path instead of reading from standard input. |
| `2 → 3` | `cat "spaces in this filename"` | Quotes the filename so the shell passes spaces as a single argument rather than splitting words. |
| `3 → 4` | `ls -la inhere` then `cat inhere/.hidden` | Uses `-a` to reveal dot-prefixed hidden files inside `inhere/` before printing `.hidden`. |
| `4 → 5` | `file ./inhere/*` then `cat ./inhere/-file07` | Inspects file types across `inhere/` to find the only ASCII text file and reads it with `./` prefix. |
| `5 → 6` | `find . -type f -size 1033c ! -executable` | Filters regular files by exact byte size (`1033c`) and excludes executable files. |
| `6 → 7` | `find / -user bandit7 -group bandit6 -size 33c 2>/dev/null` | Searches the filesystem by owner, group, and byte size while redirecting permission errors to `/dev/null`. |
| `7 → 8` | `grep -w "millionth" data.txt` | Matches the exact keyword `millionth` in `data.txt` to extract the line containing the password. |
| `8 → 9` | `sort data.txt | uniq -u` | Sorts all lines so identical entries become adjacent, allowing `uniq -u` to isolate the unique line. |
| `9 → 10` | `strings data.txt | grep "="` | Extracts printable ASCII sequences from binary data and filters lines containing `=`. |
| `10 → 11` | `base64 -d data.txt` | Decodes the Base64-encoded contents of `data.txt` back into readable ASCII text. |
| `11 → 12` | `tr 'A-Za-z' 'N-ZA-Mn-za-m' < data.txt` | Shifts alphabetical characters by 13 positions (ROT13) to restore the original password string. |
| `12 → 13` | `xxd -r data.txt` + repeated `file` / `gzip -dc` / `bzip2 -dc` / `tar -xf` | Reverses the hex dump into binary (`stage1`) inside `/tmp/b12` and unpacks nested gzip, bzip2, and tar layers (`data5.bin` → `data9.bin`) until `ASCII text` is reached. |

## Helper script

Saved as [scripts/bandit.sh](scripts/bandit.sh) (`chmod +x`):

```bash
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
```

### Verification

- **No argument (`./bandit.sh`):** prints `Error: expected exactly one argument. Usage: ./bandit.sh <level>` to `stderr` and exits with status `1` ([evidence/script-run-no-argument.txt](evidence/script-run-no-argument.txt)).
- **Valid level (`./bandit.sh 5`):** connects to `bandit5@bandit.labs.overthewire.org` on port `2220` and displays the OverTheWire SSH login banner and password prompt ([evidence/script-run-level-5.txt](evidence/script-run-level-5.txt)).
- **Static analysis (`shellcheck`):** passes with zero warnings or errors and exit code `0` ([evidence/shellcheck-clean.txt](evidence/shellcheck-clean.txt)).

## What did not work the first time

1. **Read-only home directory on Level 12.** Running `xxd -r data.txt` directly in `~` failed because the `bandit12` home directory is not writable. Fix: created a temporary working directory (`mktemp -d` / `/tmp/b12`), copied `data.txt` there, and unpacked all layers inside `/tmp`.
2. **Compressed archive extensions.** `gzip -d` and `bzip2 -d` refuse files without `.gz` / `.bz2` suffixes when decompressing in place. Fix: used `-dc` with output redirection (`gzip -dc file > next` and `bzip2 -dc file > next`) and checked each stage with `file`.
3. **`shellcheck` not preinstalled on the Ubuntu guest.** Running `shellcheck` initially returned exit code `127` (`Command 'shellcheck' not found`). Fix: installed it via `sudo apt update && sudo apt install -y shellcheck` and re-ran the check cleanly (`exit: 0`).

## Evidence

- [scripts/bandit.sh](scripts/bandit.sh) - executable Bash helper script for connecting to Bandit levels `0–12`
- [evidence/script-run-level-5.txt](evidence/script-run-level-5.txt) - SSH connection output and password prompt for level `5`
- [evidence/script-run-no-argument.txt](evidence/script-run-no-argument.txt) - error message and exit code `1` when invoked without arguments
- [evidence/shellcheck-clean.txt](evidence/shellcheck-clean.txt) - clean `shellcheck` run with exit code `0`
