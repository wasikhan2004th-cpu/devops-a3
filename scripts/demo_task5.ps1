. "$PSScriptRoot\common.ps1"
Check-Receiver
Write-Host "== 1. Controller aur Agent alag containers ==" -ForegroundColor Green
docker ps --filter "name=$REG"; docker volume ls --filter "name=$REG"; docker network ls --filter "name=$REG"
docker inspect --format '{{.Name}}  CPUs(nano)={{.HostConfig.NanoCpus}}  Memory={{.HostConfig.Memory}}' $CTRL $AGENT
Pause-Shot "docker ps + volumes + network + limits"

Write-Host "== 2-3. Built-in executors = 0, Agent connected ==" -ForegroundColor Green
(Jget "/computer/api/json").computer | Select-Object displayName, numExecutors, offline | Format-Table
Pause-Shot "executors table (Built-In Node = 0, agent online) + Jenkins Nodes page"

Write-Host "== 4-6. Pipeline Agent par, workspace, artifacts, history ==" -ForegroundColor Green
$n = Last-BuildNumber; Start-Build; $b = Wait-NewBuild $n; Show-Build $b
Write-Host "-- Agent workspace:"; docker exec $AGENT ls -R /home/jenkins/agent/workspace
Write-Host "-- Controller workspace (khali/na-maujood hona chahiye):"; docker exec $CTRL ls /var/jenkins_home/workspace 2>&1
Write-Host "-- Artifacts:"; (Jget "/job/$JOB/lastBuild/api/json").artifacts | Select-Object fileName
Write-Host "-- Build history:"; (Jget "/job/$JOB/api/json?tree=builds[number,result]").builds | Format-Table
Pause-Shot "build output, agent workspace, artifacts, history (+ Jenkins build page Artifacts)"

Write-Host "== 7. Agent stop ==" -ForegroundColor Green
docker stop $AGENT
for ($i = 0; $i -lt 20; $i++) { Start-Sleep -Seconds 3; try { if ((Jget "/computer/$NODE/api/json").offline) { break } } catch {} }
docker ps -a --filter "name=$REG"
Pause-Shot "agent stopped, controller running"

Write-Host "== 8. Build queue mein ==" -ForegroundColor Green
$n = Last-BuildNumber; Start-Build; Start-Sleep -Seconds 8
(Jget "/queue/api/json").items | Select-Object id, why | Format-List
Pause-Shot "queue 'waiting for agent' (Jenkins dashboard Build Queue bhi dikhayein)"

Write-Host "== 9. Agent restart, queued build chalega ==" -ForegroundColor Green
docker start $AGENT
$b = Wait-NewBuild $n; Show-Build $b
Pause-Shot "queued build successfully executed"

Write-Host "== 10. docker stats ==" -ForegroundColor Green
docker stats --no-stream
Pause-Shot "docker stats (CPU/Memory)"
& "$PSScriptRoot\collect_evidence.ps1"
