# Assignment Submission Portal – Jenkins CI (CSC418 Assignment 3)

Flask portal (name, reg no, title, URL) + pytest tests + local report receiver, built by a
Jenkins **Controller (0 executors)** / **Agent (label `fa23-bai-026-linux`)** setup in Docker.

> Replace `fa23-bai-026` with your own registration number (lowercase) in: `Jenkinsfile`,
> `scripts/*`.

## Run the app locally
```
pip install -r requirements.txt
python app.py            # http://localhost:5000
pytest -v                # 3 required test cases
```

## Setup (Windows 11, Docker Desktop + WSL2) - sab PowerShell mein, project root se
1. GitHub par **public, empty** repo banayein: `devops-a3`
2. Terminal 1: `pip install -r requirements.txt` phir `python report_receiver.py` (0.0.0.0:5001, chalta rehne dein)
3. Terminal 2: `.\scripts\git_init_push.ps1`  (code GitHub par push)
4. `.\scripts\auto_setup.ps1`  (network, 2 volumes, images, Controller 2CPU/2GB executors=0, Agent 1CPU/1GB label `fa23-bai-026-linux`, pipeline job, SCM polling)
5. Jenkins: http://localhost:8080 (admin / admin123)
6. `.\scripts\demo_task5.ps1` (architecture + queue demo)  7. `.\scripts\demo_task6.ps1` (pass/fail/fix)

## Pipeline stages
Checkout → Environment Check → Install Dependencies → Test → Generate Report → Archive Artifacts →
Send Report → Evaluate Result (fails build if tests failed, after report is archived & sent).

## Failing build demo
`python scripts/introduce_defect.py` → commit/push → build FAILS, report still sent.
`python scripts/fix_defect.py` → commit/push → build succeeds.
