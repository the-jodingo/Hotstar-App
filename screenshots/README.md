# Screenshots

Pictures of the finished project and what it looks like when it runs, in the order the setup was done.

## Infrastructure (AWS EC2)

| # | Step | Screenshot |
|---|---|---|
| 1 | EC2 instances for Jenkins, Tomcat, Nexus and SonarQube | ![EC2 instances](01-aws-ec2-instances.png) |
| 5 | Security group rule opening port 8080 | ![Security group](05-security-group-port-8080.png) |

## Jenkins

| # | Step | Screenshot |
|---|---|---|
| 2 | SSH into the Jenkins server | ![SSH](02-ssh-into-jenkins-server.png) |
| 3 | Install Java | ![Install Java](03-install-java.png) |
| 4 | Jenkins service running | ![Jenkins running](04-jenkins-service-running.png) |
| 6 | Setup wizard installing suggested plugins | ![Setup plugins](06-jenkins-setup-plugins.png) |
| 7 | Jenkins welcome page | ![Welcome](07-jenkins-welcome.png) |
| 8 | Installing Stage View, Deploy to container, Nexus and SonarQube plugins | ![Plugins](08-jenkins-install-plugins.png) |
| 9 | Jenkins restarting | ![Restart](09-jenkins-restart.png) |
| 10 | Jenkins sign-in | ![Login](10-jenkins-login.png) |

## Tomcat

| # | Step | Screenshot |
|---|---|---|
| 11 | Extract Apache Tomcat 9 | ![Tomcat install](11-tomcat-install.png) |
| 12 | Tomcat home page | ![Tomcat home](12-tomcat-home-page.png) |

## Build and deploy

| # | Step | Screenshot |
|---|---|---|
| 13 | Jenkins build: `BUILD SUCCESS` | ![Build success](13-jenkins-build-success.png) |
| 15 | Jenkins dashboard with the Hotstarr_App job | ![Dashboard](15-jenkins-dashboard.png) |
| 14 | Hotstar app running on Tomcat | ![App running](14-hotstar-app-running.png) |
