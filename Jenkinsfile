pipeline {
    agent { label 'fa23-bai-026-linux' }          // <-- your reg number label
    options { timestamps() }
    triggers { pollSCM('* * * * *') }             // SCM polling every minute
    environment {
        REG_NO       = 'fa23-bai-026'             // <-- your reg number
        RECEIVER_URL = 'http://host.docker.internal:5001/report'
    }
    stages {
        stage('Checkout') {
            steps {
                checkout scm
                sh 'git log -1 --pretty="Commit: %h - %s"'
            }
        }
        stage('Environment Check') {
            steps {
                echo "Job name    : ${env.JOB_NAME}"
                echo "Build number: ${env.BUILD_NUMBER}"
                echo "Agent name  : ${env.NODE_NAME}"
                sh 'hostname; pwd; python3 --version'
            }
        }
        stage('Install Dependencies') {
            steps {
                sh 'python3 -m venv venv && . venv/bin/activate && pip install -r requirements.txt'
            }
        }
        stage('Test') {
            steps {
                script {
                    // do not stop here on failure: report must still be generated/sent
                    env.TEST_RC = sh(returnStatus: true, script: '''
                        . venv/bin/activate
                        pytest -v --junitxml=test-results.xml > test-output.txt 2>&1
                        rc=$?
                        cat test-output.txt
                        exit $rc
                    ''').toString()
                }
            }
        }
        stage('Generate Report') {
            steps { sh 'venv/bin/python generate_report.py' }
        }
        stage('Archive Artifacts') {
            steps {
                archiveArtifacts artifacts: 'report.json,test-results.xml,test-output.txt', fingerprint: true
                junit allowEmptyResults: true, testResults: 'test-results.xml'
            }
        }
        stage('Send Report') {
            steps {
                sh 'curl -sS -f -X POST -H "Content-Type: application/json" --data @report.json "$RECEIVER_URL"'
            }
        }
        stage('Evaluate Result') {
            steps {
                script {
                    if (env.TEST_RC != '0') {
                        error "Tests failed (pytest exit code ${env.TEST_RC}) - marking build FAILED"
                    }
                }
            }
        }
    }
}
