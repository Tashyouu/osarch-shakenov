# Lab 7 - CLI dojo
Driver: Tamerlan Shakenov (Me)
Pair: None
Date: 06.12.2026
Started: 18:23 (it's 7:23 PM  to 7:37 PM in the files, since everything was done in the Windows 11 guest where the time was selected automatically, which was incorrect to the actual time in Almaty)
Finished: 18:37 (7:37 PM in the guest)
Guest: Windows 11 (Command Prompt, no GUI, no PowerShell)

Note on time: Windows guest clock was in 12-hour format (07:23 PM to 07:37 PM), converted to 24-hour Almaty time (19:23 to 19:37).

## Commands and timestamps

| # | Challenge | Command | Time |
|---|---|---|---|
| 1 | Print the full path of the folder you are in | `cd` | 19:23 |
| 2 | Create `C:\dojo\a\b\c` with one command | `mkdir C:\dojo\a\b\c` | 19:24 |
| 3 | Write today's date into `C:\dojo\info.txt` | `date /t > C:\dojo\info.txt` | 19:24 |
| 4 | Add the computer name to the end of that file, then print the file | `echo %COMPUTERNAME% >> C:\dojo\info.txt` and `type C:\dojo\info.txt` | 19:25 |
| 5 | Print your home folder and computer name from environment variables | `echo %USERPROFILE%` and `echo %COMPUTERNAME%` | 19:25 |
| 6 | List every `.exe` in `C:\Windows\System32` whose name starts with `"net"` | `dir C:\Windows\System32\net*.exe` | 19:25 |
| 7 | Count the `.dll` files in `System32` (one number on the screen) | `dir /b C:\Windows\System32\*.dll \| find /c /v ""` | 19:26 |
| 8 | Show only your IPv4 address and default gateway lines | `ipconfig \| findstr /i "IPv4 Gateway"` | 19:26 |
| 9 | Show the MAC address of your network adapter | `getmac` | 19:26 |
| 10 | Ping your default gateway exactly two times | `ping -n 2 192.168.122.2` | 19:27 |
| 11 | Find the IP address of `ubuntu.com` and which DNS server answered | `nslookup ubuntu.com` | 19:27 |
| 12 | Show the route to `8.8.8.8` without name lookups | `tracert -d 8.8.8.8` | 19:28 |
| 13 | Show which PID is listening on port 135 | `netstat -ano \| findstr :135` | 19:28 |
| 14 | Turn that PID into a program name (one command) | `tasklist /fi "PID eq 624"` | 19:29 |
| 15 | Start Notepad, then end it from the command line | `start notepad` and `taskkill /im notepad.exe` | 19:29 |
| 16 | List every `svchost.exe` with the services running inside it | `tasklist /svc /fi "IMAGENAME eq svchost.exe"` | 19:30 |
| 17 | List the files in `C:\Windows\Logs` (and below) changed in the last 7 days | `forfiles /p C:\Windows\Logs /s /d -7` | 19:31 |
| 18 | Show when this machine last booted (one line only, Administrator) | `systeminfo \| findstr /i "Boot Time"` | 19:31 |
| 19 | Mirror `C:\dojo` to `C:\dojo-copy`, skip `*.txt` files, and write a log file | `robocopy C:\dojo C:\dojo-copy /MIR /XF *.txt /LOG:C:\dojo\robocopy.log` | 19:32 |
| 20 | Check the protected system files without repairing them (Administrator) | `sfc /verifyonly` | 19:37 |

## Read the help

- **Challenge 17 (`forfiles /?`):** The `/P` switch specifies the starting path (`C:\Windows\Logs`), `/S` recurses into subdirectories, and `/D` selects files by last modified date relative to the current date (used `/D -7`).
- **Challenge 19 (`robocopy /?`):** The `/MIR` switch mirrors the directory tree (equivalent to `/E` plus `/PURGE`), `/XF *.txt` excludes files matching the `*.txt` wildcard, and `/LOG:C:\dojo\robocopy.log` writes the status output to a log file.

## Challenge 20 result

`sfc /verifyonly` completed verification at 100% and reported: `Windows Resource Protection did not find any integrity violations.` This means all protected Windows system files are intact and no corruption or missing system files were detected.

## Five hardest

Saved in [evidence/output-for-five-hardest.txt](evidence/output-for-five-hardest.txt) using `>>` redirection without screenshots:

1. **Challenge 13** (`netstat -ano | findstr :135`) — found PID `624` listening on TCP port `135`.
2. **Challenge 14** (`tasklist /fi "PID eq 624"`) — resolved PID `624` to `svchost.exe`.
3. **Challenge 17** (`forfiles /p C:\Windows\Logs /s /d -7`) — recursive file search by date filter after reading `forfiles /?`.
4. **Challenge 18** (`systeminfo | findstr /i "Boot Time"`) — checked system boot timestamp (`12/6/2026, 7:21:38 PM`) in an elevated Command Prompt.
5. **Challenge 20** (`sfc /verifyonly`) — ran read-only system file integrity verification in an elevated Command Prompt.

## What did not work the first time

1. **Admin privileges required for challenges 18 and 20.** System inventory and `sfc` checks require an elevated Command Prompt (`Run as administrator`), so a separate administrator CMD window was opened for those tasks.
2. **Console appearance during `sfc /verifyonly` redirection.** When redirecting `sfc /verifyonly >> C:\dojo\evidence\output-for-five-hardest.txt`, the terminal showed a blank line with no progress percentage on screen while scanning in the background; waiting for the scan to finish completed the output cleanly.
3. **Interpreting `forfiles /D` sign.** In `forfiles /?`, `/D -7` filters by date relative to 7 days ago (`<= today - 7 days`), whereas `+MM/dd/yyyy` filters files modified on or after a specific date.

## Evidence

- [evidence/output-for-five-hardest.txt](evidence/output-for-five-hardest.txt) — plain text output collected with `>>` for challenges 13, 14, 17, 18, and 20.
