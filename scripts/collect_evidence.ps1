# Saves text evidence (with timestamps) into .\evidence\ . Run after each demo step.
$REG = "fa23-bai-026"
New-Item -ItemType Directory -Force evidence | Out-Null
$ts = Get-Date -Format "yyyyMMdd-HHmmss"
function Save($name, $cmd) { "# $(Get-Date)  >  $cmd`n" + (Invoke-Expression $cmd | Out-String) | Out-File "evidence\$ts-$name.txt" -Encoding utf8 }
Save "docker-ps"          'docker ps -a --filter "name=fa23-bai-026"'
Save "docker-volumes"     'docker volume ls --filter "name=fa23-bai-026"'
Save "docker-network"     'docker network ls --filter "name=fa23-bai-026"'
Save "limits"             "docker inspect --format '{{.Name}} CPUs(nano)={{.HostConfig.NanoCpus}} Memory={{.HostConfig.Memory}}' $REG-jenkins-controller $REG-jenkins-agent"
Save "docker-stats"       'docker stats --no-stream'
Save "agent-workspace"    "docker exec $REG-jenkins-agent ls -R /home/jenkins/agent/workspace"
Save "received-reports"   'Get-ChildItem received_reports | Select Name,LastWriteTime'
Save "latest-report"      'Get-Content received_reports\latest_report.json'
Write-Host "Saved to .\evidence (timestamp $ts)"
