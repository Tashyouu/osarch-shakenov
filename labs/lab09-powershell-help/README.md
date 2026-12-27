# Lab 9 - The help-system scavenger hunt

Pair: None · Driver first half: Tamerlan Shakenov  
Machine: HP Victus 16-e0xxx (AMD Ryzen 7 5800H, 32 GB RAM), Windows 10 Pro host (Build 26300); PowerShell 7.7.1  
Date: 27.12.2026

## What I did

1. Verified PowerShell 7 (7.7.1) and updated the local help database:

   ```powershell
   $PSVersionTable.PSVersion
   Update-Help -UICulture en-US -ErrorAction SilentlyContinue
   Get-Help Get-Process -Examples
   ```

2. Created the lab folder and started a transcript:

   ```powershell
   New-Item -ItemType Directory -Force ~\lab09-powershell-help\evidence
   Start-Transcript -Path ~\lab09-powershell-help\evidence\help-session.txt -Force
   ```

3. Answered all fifteen questions using only built-in PowerShell help tools (`Get-Command`, `Get-Help`, `Get-Member`, `Get-Alias`). Stopped the transcript and repeated three questions in `cmd.exe`.

## The fifteen questions

### Q1 - stop a service

**Answer:** `Stop-Service`. The parameter `-Force` forces the cmdlet to stop a service even if that service has dependent services.

**Path:** `Get-Command *service*` → `Get-Help Stop-Service -Examples` → `Get-Help Stop-Service -Parameter Force`

**Note:** The description in help is explicit: “Forces the cmdlet to stop a service even if that service has dependent services.”

### Q2 - list folder contents recursively

**Answer:** `Get-ChildItem`. The parameter is `-Recurse` (gets the items in the specified locations and in all child items of the locations).

**Path:** `Get-Command *item*` → `Get-Help Get-ChildItem -Examples` → `Get-Help Get-ChildItem -Parameter Recurse`

### Q3 - show hidden files

**Answer:** Add `-Force` to `Get-ChildItem`. Yes, there is more than one way: on the FileSystem provider you can also use `-Attributes Hidden` (or combine attributes).

**Path:** `Get-Help Get-ChildItem -Parameter Force` → `Get-Help Get-ChildItem -Examples`

**Note:** `-Force` allows the cmdlet to get items that otherwise can’t be accessed by the user, such as hidden or system files.

### Q4 - 20 newest System log events with Get-WinEvent

**Answer:**

```powershell
Get-WinEvent -LogName System -MaxEvents 20
```

**Path:** `Get-Help Get-WinEvent -Examples` → `Get-Help Get-WinEvent -Parameter LogName,MaxEvents`

### Q5 - wildcards in Get-Process -Name

**Answer:** Yes, `-Name` accepts wildcards. The line in help is:  
`Accept wildcard characters?  true`

**Path:** `Get-Help Get-Process -Parameter Name`

### Q6 - what is gci and its other aliases

**Answer:** `gci` is an alias for `Get-ChildItem`. The other aliases for `Get-ChildItem` on my machine are `dir` and `ls`.

**Path:** `Get-Alias gci` → `Get-Alias -Definition Get-ChildItem`

### Q7 - every cmdlet whose noun is Item

**Answer:** `Clear-Item`, `Copy-Item`, `Get-Item`, `Invoke-Item`, `Move-Item`, `New-Item`, `Remove-Item`, `Rename-Item`, `Set-Item` (9 cmdlets).

**Path:** `Get-Command *item*` → `Get-Command -Noun Item` → `(Get-Command -Noun Item).Count`

**Note:** First ran `Get-Command *item*`, which returned many unrelated commands (`Get-ChildItem`, `*ItemProperty`, etc.). Filtering with `-Noun Item` gave the exact nine cmdlets.

### Q8 - verb for creating a new user

**Answer:** The approved verb is `New` (not `Create`). The command that lists approved verbs is `Get-Verb`.

**Path:** `Get-Verb` (look for `New` in the Common group: “Creates a resource”)

### Q9 - process object properties for memory use

**Answer:** At least three:  
- `WorkingSet64` (alias `WS`)  
- `PrivateMemorySize64`  
- `VirtualMemorySize64` (alias `VM`)  
Also visible: `PagedMemorySize64` (alias `PM`) and `NonpagedSystemMemorySize64` (alias `NPM`).

**Path:** `Get-Process | Get-Member -MemberType Properties` → looked for *Memory* / *WorkingSet* / *Virtual* properties

### Q10 - full type name of Get-Service objects

**Answer:** `Get-Member` reports `System.Service.ServiceController#StartupType`. The underlying .NET type is `System.ServiceProcess.ServiceController`.

**Path:** `Get-Service | Get-Member | Select-Object -First 5`

### Q11 - comparison operators about topic and case-sensitive equality

**Answer:** The topic is `about_Comparison_Operators`. The case-sensitive equality operator is `-ceq`.

**Path:** `Get-Help about_*` → `Get-Help about_Comparison_Operators`

### Q12 - test TCP port 443 on example.com

**Answer:**

```powershell
Test-NetConnection -ComputerName example.com -Port 443
```

**Path:** `Get-Command *connection*` → `Get-Help Test-NetConnection -Parameter Port`

### Q13 - what -WhatIf does and its about topic

**Answer:** `-WhatIf` shows what would happen if the cmdlet ran, without actually performing the action. The topic that explains it once for every command that supports it is `about_CommonParameters`.

**Path:** `Get-Help Stop-Service -Parameter WhatIf` → `Get-Help about_CommonParameters`

### Q14 - export objects to CSV without overwriting

**Answer:** `Export-Csv`. The parameter is `-NoClobber` (prevents overwriting an existing file).

**Path:** `Get-Command *csv*` → `Get-Help Export-Csv -Parameter NoClobber`

### Q15 - current execution policy and changing it for current user

**Answer:** Current policy: `RemoteSigned`. The cmdlet is `Set-ExecutionPolicy`. The parameter value that changes it only for the current user is `-Scope CurrentUser`.

**Path:** `Get-ExecutionPolicy` → `Get-Help Set-ExecutionPolicy -Parameter Scope`

## Three questions in CMD

I repeated Q1, Q2 and Q3 in `cmd.exe` using only CMD’s own help (`help`, `/?`, `sc /?`, `sc stop /?`, `net help stop`, `dir /?`).

| Question | CMD command | Help read | What I could not find |
|----------|-------------|-----------|-----------------------|
| Q1 stop a service (with dependencies) | `sc stop <service>` or `net stop <service>` | `sc stop /?` → `sc /?` → `net help stop` | `sc stop /?` failed with `[SC] OpenService FAILED 123` because `sc stop` treats `/?` as a service name. `sc /?` and `net help stop` show how to stop a service, but there is no documented equivalent of `-Force` to force-stop dependent services. |
| Q2 list folder contents recursively | `dir /s` | `dir /?` | Found easily: `/S` displays files in the specified directory and all subdirectories. |
| Q3 show hidden files | `dir /ah` (or `dir /a:h`) | `dir /?` | Found under `/A` attributes (`H` = Hidden). Unlike PowerShell there is no single switch that shows both hidden and system files the way `-Force` does; you must know the attribute letters. |

## PowerShell vs CMD help

CMD’s help was noticeably harder to use when I did not already know the command name. Running `help` only lists built-in commands such as `DIR`, so external tools like `sc` and `net` do not appear at all - I had to already know they existed before I could run `sc /?` or `net help stop`. In PowerShell, `Get-Command *service*` and `Get-Command -Noun Item` let me discover cmdlets by pattern without prior knowledge of the exact name.

Consistency was another clear difference. In CMD, `dir /?` uses terse single-letter switches with one-line descriptions and zero examples, while `sc stop /?` treated `/?` as a service name and returned an error (`OpenService FAILED 123`). PowerShell’s `Get-Help` gave the same structured layout (`-Examples`, `-Parameter`, `-Full`) for every cmdlet, and the `about_*` topics explained concepts such as `-WhatIf` and `-ceq` once instead of repeating them poorly across pages.

Most importantly, CMD has no equivalent to `Get-Member`: `dir` and `sc` return plain text, so I could not inspect output properties (for example `WorkingSet64`) or discover the type name of the objects returned by a command (`System.ServiceProcess.ServiceController`). That single missing capability made exploring what a command actually returns much harder in CMD.

## What did not work the first time

1. **Red errors during `Update-Help`.** A few modules reported that no updatable help files could be found. This is expected for modules without online help; `-ErrorAction SilentlyContinue` suppressed them and `Get-Help Get-Process -Examples` still showed full examples.

2. **CMD `sc stop /?` syntax error.** Running `sc stop /?` returned `[SC] OpenService FAILED 123: The filename, directory name, or volume label syntax is incorrect.` because `sc stop` expects a service name rather than `/?`. Using `sc /?` and `net help stop` showed the actual syntax.

3. **Too many results for Q7.** `Get-Command *item*` returned many unrelated cmdlets (`Get-ChildItem`, `*ItemProperty`, etc.). Switching to `Get-Command -Noun Item` narrowed the list to the exact nine cmdlets.

## Evidence

- [evidence/cmd-equivalents.txt](evidence/cmd-equivalents.txt) - CMD help outputs for Q1, Q2 and Q3 (including the `sc stop /?` error)
- [evidence/help-session.txt](evidence/help-session.txt) - full PowerShell transcript of the help commands used
