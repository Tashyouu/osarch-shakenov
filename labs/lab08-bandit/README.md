# Lab 8 - Bandit 0–12, and my first bash script

Pair: Shakenov / PARTNER_SURNAME · Driver first half: DRIVER_SURNAME  
Machine: HP Victus 16-e0xxx (AMD Ryzen 7 5800H, 32 GB RAM), Windows 10 Pro host; Ubuntu Server 26.04.1 LTS guest in VMware Workstation Pro  
Date: 13.12.2026

No Bandit passwords are published here. They are kept in a private file outside this repository.

## What I did

1. Connected to each level over SSH on port 2220, changing only the user name (`bandit0` … `bandit12`):

   ```bash
   ssh bandit0@bandit.labs.overthewire.org -p 2220
   ```

2. Solved levels 0 to 12 and logged the command and reasoning for each (table below).
3. Wrote `scripts/bandit.sh` to replace the connection command, then made it executable:

   ```bash
   chmod +x scripts/bandit.sh
   ```

4. Tested the script and checked it with ShellCheck:

   ```bash
   ./scripts/bandit.sh
   ./scripts/bandit.sh 5
   shellcheck scripts/bandit.sh
   ```

## Levels

| Level | Command | Reasoning |
|---|---|---|
| 0 → 1 | `ls -la`, `cat readme` | The goal names a file `readme` in the home directory, so `ls` confirms it is there and `cat` prints it. |
| 1 → 2 | `cat ./-` | The file is named `-`, which `cat` reads as standard input, so the `./` prefix makes it a path. |
| 2 → 3 | `cat ./"--spaces in this filename--"` | The name has spaces and starts with dashes, so quotes keep it as one argument and `./` stops it being read as an option. |
| 3 → 4 | `ls -la inhere`, `cat inhere/...Hiding-From-You` | The goal says the file in `inhere` is hidden, and `-a` lists names that start with a dot. |
| 4 → 5 | `file ./inhere/*`, `cat ./inhere/-file07` | Only one file is human-readable, and `file` shows which one is ASCII text without opening each. |
| 5 → 6 | `find . -type f -size 1033c ! -executable` | The goal gives an exact size (1033 bytes) and says the file is not executable, and `find` can filter on both. |
| 6 → 7 | `find / -user bandit7 -group bandit6 -size 33c 2>/dev/null` | The file is somewhere on the server with a known owner, group and size, and `2>/dev/null` hides the permission errors. |
| 7 → 8 | `grep -w "millionth" data.txt` | The password is next to the word `millionth`, so `grep` prints just that line. |
| 8 → 9 | `sort data.txt \| uniq -u` | The password is the only line that occurs once, and `uniq -u` needs sorted input to compare duplicates. |
| 9 → 10 | `strings data.txt \| grep "="` | The file is mostly binary and the password follows several `=` signs, so `strings` extracts the text and `grep` filters it. |
| 10 → 11 | `base64 -d data.txt` | The goal says the data is Base64-encoded, and `-d` decodes it. |
| 11 → 12 | `tr 'A-Za-z' 'N-ZA-Mn-za-m' < data.txt` | Every letter is rotated by 13 positions, and applying the same rotation with `tr` restores it. |
| 12 → 13 | `xxd -r data.txt stage1`, then `file` with `gzip -dc` / `bzip2 -dc` / `tar -xf` | The file is a hexdump of repeatedly compressed data, so `xxd -r` rebuilds the binary and `file` shows which tool each layer needs. |

## The script

[scripts/bandit.sh](scripts/bandit.sh) takes a level number and connects to that level:

```bash
./scripts/bandit.sh <level>    # for example: ./scripts/bandit.sh 5
```

It replaces the command typed at every level, `ssh banditN@bandit.labs.overthewire.org -p 2220`. SSH asks for the password itself, so none is stored in the script.

It makes three checks before connecting, and each failure prints a message to standard error and exits with status 1:

| Check | Why |
|---|---|
| Exactly one argument (`$#`) | With no argument there is no level to connect to, and extra arguments suggest a typing mistake. |
| Digits only (`^[0-9]+$`) | The argument becomes part of the user name, so text such as `abc` must not reach `ssh`. |
| Range 0–12 | These are the levels covered in this lab. |

## Result

- Levels 0 to 12 are documented above.
- Without an argument the script refuses and exits with status 1.
- `./scripts/bandit.sh 5` reaches the password prompt for `bandit5`.
- ShellCheck reports no findings (exit code 0).

## What did not work the first time

1. **Level 12, read-only home directory.** `xxd -r data.txt` in `~` failed because the home directory is not writable. I created a temporary directory (`mktemp -d`), copied `data.txt` there and unpacked the layers in it.
2. **Level 12, missing file extensions.** `gzip -d` and `bzip2 -d` did not accept files without `.gz` / `.bz2` names. I used `-dc` with redirection (`gzip -dc file > next`) and checked each result with `file`.
3. **ShellCheck not installed.** The first run returned exit code 127 (command not found). I installed it with `sudo apt update && sudo apt install -y shellcheck` and ran it again.

## Evidence

- [evidence/script-run-level-5.txt](evidence/script-run-level-5.txt) — the script connecting as `bandit5`
- [evidence/script-run-no-argument.txt](evidence/script-run-no-argument.txt) — the refusal and its exit code
- [evidence/shellcheck-clean.txt](evidence/shellcheck-clean.txt) — ShellCheck with no findings
