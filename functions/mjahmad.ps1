<#
MJ Ahmad
Location: Dhaka, Bangladesh
Role: Steward of decentralized trust
Manifest: https://ipfs.io/ipfs/bafybeid2bmb5edbdff6h3iakwwk6qfosvuuz6b52pdi4hows3nfvvivxay/mj-ahmad_identity_manifest_v1.3.json
Last updated: 2026-02-28T09:42:00Z
#>

function Invoke-MJ {
    <#
    .SYNOPSIS
        Interactive, nested explorer for mjdocs.json with search, filter, and export/report features.

    .DESCRIPTION
        Menu-driven explorer for the stewardship JSON at D:\mj.io\mj.json.
        - Navigate Projects, Timeline, Contacts, Accounts, SystemRoles.
        - Drill into project details (TagLine, ShortDescription, Mission, Vision, Repository).
        - Drill into Timeline phases and tasks.
        - Search across Projects and Timeline tasks by keyword.
        - Export search results to JSON or text.
        - Export Timeline progress report (summary + progress bar) to a timestamped file.
        - All exports default to D:\mj.io\data\reports\ (created if missing).

    .PARAMETER Path
        Path to the JSON file. Default: D:\mj.io\mj.json

    .NOTES
        Author: MJ Ahmad
        Purpose: Interactive stewardship review, audit-ready exports, and step-by-step inspection.
    #>

    param(
        [string]$Path = "D:\mj.io\mj.json"
    )

    # Ensure JSON exists
    if (-not (Test-Path $Path)) {
        Write-Error "JSON file not found at $Path"
        return
    }

    # Ensure reports folder
    $reportDir = "D:\mj.io\data\reports"
    if (-not (Test-Path $reportDir)) { New-Item -Path $reportDir -ItemType Directory | Out-Null }

    # Load JSON
    try {
        $json = Get-Content $Path -Raw | ConvertFrom-Json
    } catch {
        Write-Error "Failed to parse JSON at $Path. $_"
        return
    }

    function Show-ProgressBarText {
        param($percent, $length = 30)
        $filled = [int]($length * $percent / 100)
        $bar = ("#" * $filled) + ("-" * ($length - $filled))
        return ("{0}% [{1}]" -f $percent, $bar)
    }

    while ($true) {
        Clear-Host
        Write-Host "=== MJDocs Explorer ===" -ForegroundColor Cyan
        Write-Host "1. View Projects"
        Write-Host "2. View Timeline"
        Write-Host "3. View Contacts"
        Write-Host "4. View Accounts"
        Write-Host "5. View SystemRoles"
        Write-Host "6. Search/Filter (with export)"
        Write-Host "7. Export Timeline Progress Report"
        Write-Host "8. LegalIssues"
        Write-Host "9. Exit"
        $choice = Read-Host "Select an option (1-9)"

        switch ($choice) {
            "1" {
                $projects = $json.MJAhmad.Projects
                while ($true) {
                    Clear-Host
                    Write-Host "=== Projects ===" -ForegroundColor Cyan
                    $i = 1
                    foreach ($p in $projects) {
                        Write-Host "$i. [$($p.Id)] $($p.Name) ($($p.Key))" -ForegroundColor Yellow
                        $i++
                    }
                    Write-Host "$i. Back"
                    $projChoice = Read-Host "Enter project number"
                    if (-not $projChoice) { break }
                    if (-not ([int]::TryParse($projChoice, [ref]$null))) { Read-Host "Invalid input. Enter to continue"; continue }
                    if ([int]$projChoice -eq $i) { break }
                    if ([int]$projChoice -lt 1 -or [int]$projChoice -gt ($i-1)) { Read-Host "Out of range. Enter to continue"; continue }
                    $proj = $projects[[int]$projChoice - 1]

                    while ($true) {
                        Clear-Host
                        Write-Host "=== Project: $($proj.Name) ===" -ForegroundColor Cyan
                        Write-Host "1. TagLine"
                        Write-Host "2. ShortDescription"
                        Write-Host "3. Mission"
                        Write-Host "4. Vision"
                        Write-Host "5. Repository"
                        Write-Host "6. Export Project (JSON)"
                        Write-Host "7. Back"
                        $subChoice = Read-Host "Select detail"
                        switch ($subChoice) {
                            "1" { Write-Host $proj.TagLine; Read-Host "Enter to return" }
                            "2" { Write-Host $proj.ShortDescription; Read-Host "Enter to return" }
                            "3" { $proj.Mission | ForEach-Object { Write-Host " - $_" }; Read-Host "Enter to return" }
                            "4" { $proj.Vision | ForEach-Object { Write-Host " - $_" }; Read-Host "Enter to return" }
                            "5" { Write-Host "Path: $($proj.Repository.Path)"; Write-Host "Files: $($proj.Repository.ExampleFiles -join ', ')"; Read-Host "Enter to return" }
                            "6" {
                                $timestamp = (Get-Date).ToString("yyyyMMdd-HHmmss")
                                $outFile = Join-Path $reportDir ("project-{0}-{1}.json" -f $proj.Key, $timestamp)
                                $proj | ConvertTo-Json -Depth 10 | Out-File -FilePath $outFile -Encoding UTF8
                                Write-Host "Exported project to $outFile" -ForegroundColor Green
                                Read-Host "Enter to return"
                            }
                            "7" { break }
                            default { Write-Host "Invalid choice"; Read-Host "Enter to return" }
                        }
                    }
                }
            }
            "2" {
                $timeline = $json.MJAhmad.Timeline[0].Phases
                while ($true) {
                    Clear-Host
                    Write-Host "`n=== QuranerFariwala Recovery Workflow ===" -ForegroundColor Cyan
                    Write-Host "WARNING: Final attempt — Recovery or Shutdown" -ForegroundColor Red
                    Write-Host "------------------------------------------`n" -ForegroundColor Cyan

                    $i = 1
                    foreach ($phase in $timeline | Sort-Object {[int]$_.Step}) {
                        Write-Host "$i. Step $($phase.Step): $($phase.Title)" -ForegroundColor Yellow
                        $i++
                    }
                    Write-Host "$i. Back"
                    Write-Host ""
                    $phaseChoice = Read-Host "Select phase number to view tasks (or Back)"
                    if (-not $phaseChoice) { break }
                    if (-not ([int]::TryParse($phaseChoice, [ref]$null))) { Read-Host "Invalid input. Enter to continue"; continue }
                    if ([int]$phaseChoice -eq $i) { break }
                    if ([int]$phaseChoice -lt 1 -or [int]$phaseChoice -gt ($i-1)) { Read-Host "Out of range. Enter to continue"; continue }

                    $phase = $timeline[[int]$phaseChoice - 1]
                    Clear-Host
                    Write-Host "=== Phase: $($phase.Title) ===" -ForegroundColor Cyan
                    Write-Host "Goal: $($phase.Goal)`n"
                    foreach ($task in $phase.Tasks) {
                        Write-Host "Task $($task.TaskID): $($task.Description)" -ForegroundColor White
                        Write-Host "Status: $($task.Status)`n" -ForegroundColor Green
                    }
                    Read-Host "Enter to return to phases"
                }
            }
            "3" {
                Clear-Host
                $json = Get-Content $Path | ConvertFrom-Json
                Write-Host ""
                Write-Host ("-"*125)
                Write-Host ("   {0,-40} {1,-20} {2,-20} {3,-30} {4,-15}" -f "Name","Phone","WhatsApp","Email","Type") -ForegroundColor Yellow
                Write-Host ""
                foreach ($contact in $json.MJAhmad.Contacts) {
                  Write-Host ("   {0,-40} {1,-20} {2,-20} {3,-30} {4,-15}" -f `
                  $contact.Name, $contact.Phone, $contact.WhatsApp, $contact.Email, $contact.Type)
                }
                if (-Not (Test-Path $Path)) {
                  Write-Host "Contacts file not found." -ForegroundColor Red
                }
                Read-Host "Enter to return"
                }
            "4" {
                Clear-Host
                $json = Get-Content $Path | ConvertFrom-Json
                Write-Host "`n=== Quraner Fariwala Accounts ===" -ForegroundColor Cyan
                Write-Host ""
                foreach ($bank in $json.MJAhmad.Accounts.BankAccounts) {
                    Write-Host "Bank  : $($bank.Bank) | Branch: $($bank.Branch) | AccountName: $($bank.AccountName) | AccountNumber: $($bank.AccountNumber) | RoutingNumber: $($bank.RoutingNumber) | Status: $($bank.Status)" -ForegroundColor Yellow
                }
                foreach ($mobile in $json.MJAhmad.Accounts.MobileBanking) {
                    Write-Host "Mobile: $($mobile.Provider) | Number: $($mobile.Number) | Status: $($mobile.Status)" -ForegroundColor Cyan
                }
                Write-Host "GitHub Sponsors: $($json.MJAhmad.Accounts.Sponsors.Status)" -ForegroundColor Green
                Write-Host "ETH Wallet     : $($json.MJAhmad.Accounts.Crypto.Status)" -ForegroundColor Green
                if (-Not (Test-Path $Path)) {
                    Write-Host "Master data file not found." -ForegroundColor Red
                    return
                }
                Read-Host "Enter to return"
            }
            "5" {
                Clear-Host
                Write-Host "=== SystemRoles ===" -ForegroundColor Cyan
                if ($json.MJAhmad.SystemRoles) {
                    $json.MJAhmad.SystemRoles | Format-Table System, RoleTitle, StewardshipFunction -AutoSize
                } else {
                    Write-Host "No SystemRoles found." -ForegroundColor DarkYellow
                }
                Read-Host "Enter to return"
            }
            "6" {
                Clear-Host
                $keyword = Read-Host "Enter keyword to search (regex supported)"
                if (-not $keyword) { Read-Host "No keyword entered. Enter to return"; continue }
                Write-Host "=== Search Results for '$keyword' ===" -ForegroundColor Cyan

                $results = [System.Collections.ArrayList]::new()

                # Search Projects (Name, TagLine, ShortDescription, Mission, Vision)
                foreach ($proj in $json.MJAhmad.Projects) {
                    $hay = ($proj.Name, $proj.TagLine, $proj.ShortDescription, ($proj.Mission -join " "), ($proj.Vision -join " ")) -join "`n"
                    if ($hay -match $keyword) {
                        $entry = [PSCustomObject]@{
                            Type = "Project"
                            Key  = $proj.Key
                            Id   = $proj.Id
                            Name = $proj.Name
                            MatchExcerpt = ($hay -split "`n" | Where-Object { $_ -match $keyword } | Select-Object -First 3) -join " | "
                        }
                        $results.Add($entry) | Out-Null
                        Write-Host "Project: $($proj.Name) [$($proj.Key)]" -ForegroundColor Yellow
                        Write-Host "  Excerpt: $($entry.MatchExcerpt)`n" -ForegroundColor DarkGray
                    }
                }

                # Search Timeline tasks
                $timeline = $json.MJAhmad.Timeline[0].Phases
                foreach ($phase in $timeline) {
                    foreach ($task in $phase.Tasks) {
                        $hay = ($task.TaskID, $task.Section, $task.Description) -join " "
                        if ($hay -match $keyword) {
                            $entry = [PSCustomObject]@{
                                Type = "TimelineTask"
                                Phase = $phase.Title
                                TaskID = $task.TaskID
                                Description = $task.Description
                                Status = $task.Status
                            }
                            $results.Add($entry) | Out-Null
                            Write-Host "Timeline Task $($task.TaskID): $($task.Description) (Status: $($task.Status))" -ForegroundColor Green
                        }
                    }
                }

                if ($results.Count -eq 0) {
                    Write-Host "`nNo matches found." -ForegroundColor DarkYellow
                    Read-Host "Enter to return"
                    continue
                }

                Write-Host "`nOptions:"
                Write-Host "1. Export results as JSON"
                Write-Host "2. Export results as text summary"
                Write-Host "3. Return"
                $exportChoice = Read-Host "Select option"
                switch ($exportChoice) {
                    "1" {
                        $timestamp = (Get-Date).ToString("yyyyMMdd-HHmmss")
                        $outFile = Join-Path $reportDir ("search-results-{0}.json" -f $timestamp)
                        $results | ConvertTo-Json -Depth 6 | Out-File -FilePath $outFile -Encoding UTF8
                        Write-Host "Exported JSON to $outFile" -ForegroundColor Green
                        Read-Host "Enter to return"
                    }
                    "2" {
                        $timestamp = (Get-Date).ToString("yyyyMMdd-HHmmss")
                        $outFile = Join-Path $reportDir ("search-results-{0}.txt" -f $timestamp)
                        $sb = New-Object System.Text.StringBuilder
                        $sb.AppendLine("Search results for: $keyword") | Out-Null
                        $sb.AppendLine("Generated: $(Get-Date -Format u)") | Out-Null
                        $sb.AppendLine("----") | Out-Null
                        foreach ($r in $results) {
                            $sb.AppendLine(("Type: {0}" -f $r.Type)) | Out-Null
                            if ($r.Type -eq "Project") {
                                $sb.AppendLine(("Project: {0} [{1}]" -f $r.Name, $r.Key)) | Out-Null
                                $sb.AppendLine(("Excerpt: {0}" -f $r.MatchExcerpt)) | Out-Null
                            } else {
                                $sb.AppendLine(("Phase: {0}" -f $r.Phase)) | Out-Null
                                $sb.AppendLine(("TaskID: {0} | Status: {1}" -f $r.TaskID, $r.Status)) | Out-Null
                                $sb.AppendLine(("Description: {0}" -f $r.Description)) | Out-Null
                            }
                            $sb.AppendLine("----") | Out-Null
                        }
                        $sb.ToString() | Out-File -FilePath $outFile -Encoding UTF8
                        Write-Host "Exported text summary to $outFile" -ForegroundColor Green
                        Read-Host "Enter to return"
                    }
                    default { }
                }
            }
            "7" {
                # Export Timeline Progress Report (JSON + human-readable text)
                Clear-Host
                $timeline = $json.MJAhmad.Timeline[0].Phases
                $allTasks = $timeline | ForEach-Object { $_.Tasks } | ForEach-Object { $_ }
                $completed = ($allTasks | Where-Object { $_.Status -eq "Completed" }).Count
                $inProgress = ($allTasks | Where-Object { $_.Status -eq "In Progress" }).Count
                $pending = ($allTasks | Where-Object { $_.Status -eq "Pending" }).Count
                $total = $allTasks.Count
                $setupPercent = if ($total -gt 0) { [math]::Round(($completed / $total) * 100, 2) } else { 0 }
                $barText = Show-ProgressBarText -percent $setupPercent -length 40

                $report = [PSCustomObject]@{
                    GeneratedAt = (Get-Date).ToString("u")
                    Project = "QuranerFariwala Recovery"
                    TotalTasks = $total
                    Completed = $completed
                    InProgress = $inProgress
                    Pending = $pending
                    SetupPercent = $setupPercent
                    ProgressBar = $barText
                    Phases = $timeline | ForEach-Object {
                        [PSCustomObject]@{
                            Step = $_.Step
                            Title = $_.Title
                            Goal = $_.Goal
                            TaskCount = ($_.Tasks).Count
                            Tasks = ($_.Tasks | ForEach-Object {
                                [PSCustomObject]@{
                                    TaskID = $_.TaskID
                                    Section = $_.Section
                                    Description = $_.Description
                                    Status = $_.Status
                                }
                            })
                        }
                    }
                }

                $timestamp = (Get-Date).ToString("yyyyMMdd-HHmmss")
                $jsonOut = Join-Path $reportDir ("timeline-report-{0}.json" -f $timestamp)
                $txtOut  = Join-Path $reportDir ("timeline-report-{0}.txt" -f $timestamp)

                $report | ConvertTo-Json -Depth 10 | Out-File -FilePath $jsonOut -Encoding UTF8

                $sb = New-Object System.Text.StringBuilder
                $sb.AppendLine("Timeline Progress Report") | Out-Null
                $sb.AppendLine("Generated: $(Get-Date -Format u)") | Out-Null
                $sb.AppendLine("") | Out-Null
                $sb.AppendLine("Project: QuranerFariwala Recovery") | Out-Null
                $sb.AppendLine(("Total Tasks: {0}" -f $total)) | Out-Null
                $sb.AppendLine(("Completed: {0}" -f $completed)) | Out-Null
                $sb.AppendLine(("In Progress: {0}" -f $inProgress)) | Out-Null
                $sb.AppendLine(("Pending: {0}" -f $pending)) | Out-Null
                $sb.AppendLine(("Overall Setup: {0}" -f $barText)) | Out-Null
                $sb.AppendLine("") | Out-Null
                foreach ($ph in $report.Phases) {
                    $sb.AppendLine(("Step {0}: {1} (Tasks: {2})" -f $ph.Step, $ph.Title, $ph.TaskCount)) | Out-Null
                    $sb.AppendLine(("  Goal: {0}" -f $ph.Goal)) | Out-Null
                    foreach ($t in $ph.Tasks) {
                        $sb.AppendLine(("    {0} | {1} | {2}" -f $t.TaskID, $t.Status, $t.Description)) | Out-Null
                    }
                    $sb.AppendLine("") | Out-Null
                }
                $sb.ToString() | Out-File -FilePath $txtOut -Encoding UTF8

                Write-Host "Timeline report exported to:" -ForegroundColor Green
                Write-Host "  JSON: $jsonOut" -ForegroundColor DarkCyan
                Write-Host "  Text: $txtOut" -ForegroundColor DarkCyan
                Read-Host "Enter to return"
            }
            "8" {
                Clear-Host
                $json = Get-Content $Path | ConvertFrom-Json
                Write-Host "`n=== Legal Issues ===" -ForegroundColor Red
                foreach ($LegalIssue in $json.MJAhmad.LegalIssues) {
                    Write-Host "Name: $($LegalIssue.Name) | ID: $($LegalIssue.ID) | Status: $($LegalIssue.Status)" -ForegroundColor Yellow
                }
                if (-Not (Test-Path $Path)) {
                    Write-Host "Legal issues file not found." -ForegroundColor Red
                }
                Read-Host "Enter to return"
            }
            "9" {
                Write-Host "Exiting MJDocs Explorer..." -ForegroundColor Cyan
                return
            }
            default {
                Write-Host "Invalid choice. Try again." -ForegroundColor Red
                Read-Host "Enter to continue"
            }
        }
    }
}