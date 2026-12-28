#!/bin/bash

# STEP-1: INSTALLING GIT
yum install git -y

# STEP-2: ADDING THE JENKINS REPOSITORY
sudo wget -O /etc/yum.repos.d/jenkins.repo \
    https://pkg.jenkins.io/redhat-stable/jenkins.repo
sudo rpm --import https://pkg.jenkins.io/redhat-stable/jenkins.io-2023.key

# STEP-3: INSTALLING JAVA 17 AND JENKINS
yum install java-17-amazon-corretto -y
yum install jenkins -y

# STEP-4: STARTING AND ENABLING JENKINS
systemctl start jenkins.service
systemctl enable jenkins.service
systemctl status jenkins.service
