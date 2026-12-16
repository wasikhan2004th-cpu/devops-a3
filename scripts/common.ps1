$REG   = "fa23-bai-026"
$J     = "http://localhost:8080"
$PW    = "admin123"
$JOB   = "$REG-assignment-pipeline"
$NODE  = "$REG-linux"
$CTRL  = "$REG-jenkins-controller"
$AGENT = "$REG-jenkins-agent"
$H = @{ Authorization = "Basic " + [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("admin:$PW")) }

function Jget($path) { Invoke-RestMethod "$J$path" -Headers $H }

function Start-Build {
    $s = $null
    $c = Invoke-RestMethod "$J/crumbIssuer/api/json" -Headers $H -SessionVariable s
    $hh = $H.Clone(); $hh[$c.crumbRequestField] = $c.crumb
    Invoke-RestMethod -Method Post "$J/job/$JOB/build" -Headers $hh -WebSession $s | Out-Null
    Write-Host ">> Build trigger kar di" -ForegroundColor Cyan
}
function Last-BuildNumber { try { (Jget "/job/$JOB/lastBuild/api/json").number } catch { 0 } }

function Wait-NewBuild([int]$before, [int]$timeoutSec = 420) {
    $end = (Get-Date).AddSeconds($timeoutSec)
    while ((Get-Date) -lt $end) {
        try {
            $b = Jget "/job/$JOB/lastBuild/api/json"
            if ($b.number -gt $before -and -not $b.building) { return $b }
        } catch {}
        Start-Sleep -Seconds 5
    }
    throw "Timeout: naya build complete nahi hua"
}
function Show-Build($b) {
    Write-Host ("BUILD #{0}  RESULT = {1}" -f $b.number, $b.result) -ForegroundColor Yellow
    (Invoke-RestMethod "$J/job/$JOB/lastBuild/consoleText" -Headers $H) -split "`n" |
        Select-String -Pattern "Job name|Build number|Agent name|passed|failed|Tests failed|Running on" | ForEach-Object { $_.Line }
}
function Show-LatestReport {
    if (Test-Path "received_reports\latest_report.json") { Get-Content "received_reports\latest_report.json" }
    else { Write-Host "received_reports\latest_report.json nahi mila - receiver isi folder se chalayein" -ForegroundColor Red }
}
function Check-Receiver {
    $ok = (Test-NetConnection localhost -Port 5001 -WarningAction SilentlyContinue).TcpTestSucceeded
    if (-not $ok) { Write-Host "WARNING: report receiver chal nahi raha! Alag terminal mein: python report_receiver.py" -ForegroundColor Red }
}
function Pause-Shot($msg) { Read-Host "`n[SCREENSHOT] $msg  -> lene ke baad Enter dabayein" | Out-Null }
