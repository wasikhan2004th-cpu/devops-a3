FROM jenkins/jenkins:lts-jdk17
USER root
RUN apt-get update && apt-get install -y git curl && rm -rf /var/lib/apt/lists/*
USER jenkins
ENV JAVA_OPTS="-Djenkins.install.runSetupWizard=false"
RUN jenkins-plugin-cli --plugins workflow-aggregator git github timestamper junit
COPY init.groovy.d/ /usr/share/jenkins/ref/init.groovy.d/
