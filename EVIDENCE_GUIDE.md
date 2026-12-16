# Evidence Guide – kya screenshot lena hai (Task wise)

Tip: har screenshot mein **reg number visible** ho (container/volume/job/node name) aur taskbar ka date-time.
Text evidence `scripts/collect_evidence.ps1` (ya .sh) khud `evidence/` folder mein save karta hai.

| # | Task | Command / Jenkins screen | Screenshot |
|---|------|--------------------------|-----------|
| 1 | T1 | `python app.py` + browser localhost:5000, ek valid submit | form + saved list |
| 2 | T1 | `pytest -v` | 3 tests passed |
| 3 | T2 | GitHub repo page | app, tests, Jenkinsfile, receiver, README |
| 4 | T3 | `setup_docker.ps1` output | network/volumes/containers create |
| 5 | T3 | `docker ps` | controller + agent alag containers |
| 6 | T3 | `docker volume ls`, `docker network ls` | 2 volumes + network |
| 7 | T3 | `docker inspect` limits (collect_evidence) | CPU/memory limits |
| 8 | T3/5 | Manage Jenkins > Nodes | Built-In Node executors = 0, agent online |
| 9 | T3 | Agent node configure page | label, executors, remote dir |
| 10 | T4 | Pipeline job configure | Git SCM + Jenkinsfile + polling |
| 11 | T4 | Build #1 Stage View + Console Output | 7 stages green, "Agent name" line |
| 12 | T5.5 | `docker exec <agent> ls -R /home/jenkins/agent/workspace` | job files |
| 13 | T5.6 | Build page > Artifacts, build history | report.json, test-results.xml |
| 14 | T5.7-9 | `docker stop <agent>` > Build Now > queue waiting > `docker start <agent>` > build runs | 3 screenshots |
| 15 | T5.10 | `docker stats` | CPU/mem of both |
| 16 | T6 | Good push > SUCCESS build | stage view + receiver console |
| 17 | T6 | `python scripts/introduce_defect.py`, commit, push > FAILED build | red stage view |
| 18 | T6 | Receiver terminal + `received_reports/latest_report.json` | failed=1 |
| 19 | T6 | `python scripts/fix_defect.py`, commit, push > SUCCESS | green + updated report |

## Commands ka order
`git_init_push.ps1` -> `auto_setup.ps1` -> (Task 4 ke liye Jenkins UI mein job ke screenshots) -> `demo_task5.ps1` -> `demo_task6.ps1`.
Har script `[SCREENSHOT]` par ruk kar Enter ka intezar karta hai - tab screenshot lein.
Windows Firewall 5001 port par prompt aaye to Allow karein.
