import jenkins.model.*
import hudson.security.*
import hudson.slaves.*
import hudson.model.*
import hudson.plugins.git.*
import hudson.triggers.SCMTrigger
import org.jenkinsci.plugins.workflow.job.WorkflowJob
import org.jenkinsci.plugins.workflow.cps.CpsScmFlowDefinition

def j   = Jenkins.get()
def reg = System.getenv('REG')
def repo = System.getenv('GIT_REPO_URL')
def pwd = System.getenv('JENKINS_ADMIN_PASSWORD') ?: 'admin123'

// --- security
def realm = new HudsonPrivateSecurityRealm(false)
realm.createAccount('admin', pwd)
j.setSecurityRealm(realm)
def strat = new FullControlOnceLoggedInAuthorizationStrategy()
strat.setAllowAnonymousRead(false)
j.setAuthorizationStrategy(strat)

// --- Controller built-in executors = 0
j.setNumExecutors(0)
JenkinsLocationConfiguration.get().setUrl('http://localhost:8080/')
j.save()
println("--> Controller: executors=0, admin user created")

// --- Agent node (inbound / websocket), label = node name
def nodeName = "${reg}-linux"
if (j.getNode(nodeName) == null) {
    def launcher = new JNLPLauncher(true)
    launcher.setWebSocket(true)
    def agent = new DumbSlave(nodeName, '/home/jenkins/agent', launcher)
    agent.setNumExecutors(1)
    agent.setLabelString(nodeName)
    agent.setMode(Node.Mode.EXCLUSIVE)
    agent.setRetentionStrategy(new RetentionStrategy.Always())
    j.addNode(agent)
}
def secret = j.getComputer(nodeName).getJnlpMac()
new File('/var/jenkins_home/agent-secret.txt').text = secret
println("--> Agent node ${nodeName} created, secret written")

// --- Pipeline job (Pipeline script from SCM, SCM polling every minute)
def jobName = "${reg}-assignment-pipeline"
try {
    if (repo && j.getItem(jobName) == null) {
        def job = j.createProject(WorkflowJob, jobName)
        def scm = new GitSCM(GitSCM.createRepoList(repo, null), [new BranchSpec('*/main')], null, null, [])
        job.setDefinition(new CpsScmFlowDefinition(scm, 'Jenkinsfile'))
        def trig = new SCMTrigger('* * * * *')
        job.addTrigger(trig)
        trig.start(job, true)
        job.save()
        println("--> Job ${jobName} created for ${repo}")
    }
} catch (Throwable t) {
    println("!!! Job creation failed: ${t}")
}
