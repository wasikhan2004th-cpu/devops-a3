# Project root se chalayein (wahi folder jahan report_receiver.py chal raha hai). Repo push ho chuka ho.
. "$PSScriptRoot\common.ps1"
Check-Receiver
function Push-AndWait($msg) {
    $n = Last-BuildNumber
    git add -A; git commit --allow-empty -m $msg; git push origin main
    Write-Host ">> Push ho gaya. SCM polling (max ~1 min) ka intezar..." -ForegroundColor Cyan
    $b = Wait-NewBuild $n; Show-Build $b; return $b
}
Write-Host "== STEP 1: Original working code -> SUCCESS ==" -ForegroundColor Green
$b = Push-AndWait "demo: original working code"; Show-LatestReport
Pause-Shot "SUCCESS build (Jenkins stage view) + receiver terminal + report"

Write-Host "== STEP 2-4: Defect -> FAILED + report receiver ==" -ForegroundColor Green
python scripts/introduce_defect.py
$b = Push-AndWait "demo: introduce validation defect"; Show-LatestReport
Pause-Shot "FAILED build (red stage view, console) + receiver terminal + failed report"

Write-Host "== STEP 5-6: Fix -> SUCCESS + updated report ==" -ForegroundColor Green
python scripts/fix_defect.py
$b = Push-AndWait "demo: fix validation defect"; Show-LatestReport
Pause-Shot "corrected SUCCESS build + updated report + build history"
(Jget "/job/$JOB/api/json?tree=builds[number,result]").builds | Format-Table
& "$PSScriptRoot\collect_evidence.ps1"
