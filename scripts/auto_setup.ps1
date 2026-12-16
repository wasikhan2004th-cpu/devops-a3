# Run from project root:  .\scripts\auto_setup.ps1
param([string]$RepoUrl = "https://github.com/wasikhan2004th-cpu/devops-a3.git")
. "$PSScriptRoot\common.ps1"
Check-Receiver

docker network create "$REG-jenkins-network"
docker volume create "$REG-jenkins-home"
docker volume create "$REG-agent-workspace"
docker build -t "$REG-controller-img" docker/controller
docker build -t "$REG-agent-img" docker/agent

docker rm -f $CTRL 2>$null | Out-Null
docker run -d --name $CTRL --network "$REG-jenkins-network" --cpus 2 --memory 2g -p 8080:8080 `
  -v "${REG}-jenkins-home:/var/jenkins_home" -e REG=$REG -e GIT_REPO_URL=$RepoUrl -e JENKINS_ADMIN_PASSWORD=$PW "$REG-controller-img"

Write-Host "Controller start ho raha hai (1-3 min)..." -ForegroundColor Cyan
$secret = ""
for ($i = 0; $i -lt 90 -and -not $secret; $i++) {
    Start-Sleep -Seconds 4
    $secret = (docker exec $CTRL cat /var/jenkins_home/agent-secret.txt 2>$null) -join ""
}
if (-not $secret) { docker logs --tail 40 $CTRL; throw "Agent secret nahi mila - upar ke logs bhejein" }

docker rm -f $AGENT 2>$null | Out-Null
docker run -d --name $AGENT --network "$REG-jenkins-network" --cpus 1 --memory 1g -v "${REG}-agent-workspace:/home/jenkins/agent" `
  -e JENKINS_URL="http://${CTRL}:8080" -e JENKINS_WEB_SOCKET=true -e JENKINS_AGENT_NAME=$NODE -e JENKINS_SECRET=$secret `
  -e JENKINS_AGENT_WORKDIR=/home/jenkins/agent --add-host host.docker.internal:host-gateway "$REG-agent-img"

for ($i = 0; $i -lt 40; $i++) {
    Start-Sleep -Seconds 3
    try { if (-not (Jget "/computer/$NODE/api/json").offline) { Write-Host "AGENT ONLINE: $NODE" -ForegroundColor Green; break } } catch {}
}
docker ps --filter "name=$REG"
Write-Host "Jenkins: $J  (admin / $PW)  Job: $JOB" -ForegroundColor Green
