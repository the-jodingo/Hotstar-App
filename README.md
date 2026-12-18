# Hotstar-App

A Disney+ Hotstar style landing page. Maven packages it as a Java web application (WAR). Jenkins builds it. Apache Tomcat 9 serves it on AWS EC2.

> **Disclaimer:** This is an educational clone. It is not affiliated with or endorsed by Disney, Hotstar, Marvel, Pixar, Lucasfilm or National Geographic. All logos, posters and video clips belong to their respective owners.

## Contents

- [What](#what) — the project, the real-life use, and the lessons
- [How](#how) — build and run the project, step by step

---

# What

## The project

The application is a single page with three parts:

- An automatic carousel. A new slide appears every 5 seconds.
- Five brand tiles (Disney, Pixar, Marvel, Star Wars, National Geographic). Each tile plays a video clip when you put the pointer on it.
- Three rows of posters that scroll sideways: *Recommended for you*, *Popular Shows* and *New Releases*.

The page is a front-end demo. The search box, the login link and the subscribe button do nothing. There is no database and no API.

| Layer | Technology |
|---|---|
| Interface | JSP, HTML, CSS, JavaScript |
| Java | A small `Calculator` class with JUnit tests |
| Build | Apache Maven, which makes `myapp.war` |
| Runtime | Apache Tomcat 9 on Amazon Linux 2023 |
| Automation | Jenkins |
| Code quality (optional) | SonarQube |

## The deployment

![Animated architecture diagram: Hotstar App: Maven WAR on Tomcat](docs/images/architecture.svg)

The work uses four EC2 instances, one for each tool: Jenkins, Tomcat, Nexus and SonarQube.

The flow has four steps:

1. Jenkins gets the code from GitHub.
2. Maven compiles the code, runs the tests and makes `myapp.war`.
3. Jenkins sends the WAR to the Tomcat server.
4. Tomcat serves the page at `/myapp/`.

## Why this is a real-life scenario

Many companies still run Java web applications as WAR files on Tomcat. Banks, insurance companies and internal business systems use this pattern every day. The application in this repository is a demo, but the pipeline around it is the same shape as a production pipeline:

- **The build server and the runtime server are different machines.** This is how production systems work. A build must not use the resources of the live server.
- **The build makes one artifact.** The same WAR file goes to each environment. Nobody compiles code on the live server.
- **The toolchain is complete.** Nexus keeps the artifacts. SonarQube examines the code. Jenkins controls the sequence.
- **The servers are Linux hosts with a firewall in front.** You must open a port before a service is available.

If you can deploy this page, you can deploy a business application. The application code is different, but the pipeline is the same.

## What the problems teach you

Each step in this project has a failure that is usual in real work:

1. **A private key must be protected.** SSH refuses a key file that other users can read. The error is `Permissions 0644 for 'root.pem' are too open`. The fix is `chmod 400`.
2. **A service can run and still be unreachable.** Jenkins starts correctly, but the browser shows nothing until you open port 8080 in the security group. Always examine the firewall before you examine the application.
3. **The Java version must agree.** Maven and Tomcat both need a JDK. This project uses Amazon Corretto 17 on the server.
4. **Tomcat 9 and Tomcat 10 are not compatible.** Tomcat 10 changed the package names from `javax.*` to `jakarta.*`. An application that uses `javax.*` cannot start on Tomcat 10. Know the version of your container before you deploy.
5. **The name of the WAR file becomes part of the URL.** `myapp.war` gives `/myapp/`. A request to `/` gives 404. To serve the application at `/`, give the file the name `ROOT.war`.
6. **Jenkins alone cannot deploy.** You must install the *Deploy to container* plugin, and Tomcat needs a user with the `manager-script` role.
7. **Secrets stay out of the repository.** The Jenkins initial password, the Tomcat manager password and the SonarQube token are never in git.
8. **One tool for each server makes faults easier to find.** When the build fails, you know which machine to examine.

## The result

### 1. The live application

The page runs on Tomcat at `/myapp/`.

![Hotstar app running on Tomcat](screenshots/14-hotstar-app-running.png)

### 2. Tomcat is installed and serving

The Tomcat 9.0.124 home page confirms that the server operates.

![Apache Tomcat home page with the message: you have successfully installed Tomcat](screenshots/12-tomcat-home-page.png)

### 3. The Jenkins build is successful

The console output ends with `BUILD SUCCESS` and `Finished: SUCCESS`. Maven writes `myapp.war` into the Jenkins workspace.

![Jenkins console output that ends with BUILD SUCCESS](screenshots/13-jenkins-build-success.png)

---

# How

This section gives every command. Each step has the screenshot that shows the result.

> **Note:** Replace `<jenkins-dns>` and `<tomcat-dns>` with the public DNS names of your own instances. Replace `root.pem` with the name of your own key file.

## Before you start

| You need | For |
|---|---|
| An AWS account | The EC2 instances |
| An SSH key pair (`.pem` file) | Access to the instances |
| Git | The source code |
| A browser | Jenkins, Tomcat and the application |

For a build on your own computer, you also need JDK 17 or later, and Maven 3.9 or later.

## Step 1 — Create the servers

Start four EC2 instances with Amazon Linux 2023: one for Jenkins, one for Tomcat, one for Nexus and one for SonarQube. Give each instance a name, so that you can identify it later.

![AWS console with the four EC2 instances](screenshots/01-aws-ec2-instances.png)

## Step 2 — Open the ports

Add an inbound rule for TCP port 8080 to the security group. Jenkins and Tomcat both use this port. Keep port 22 open for SSH.

Limit the source to your own IP address. Do not use `0.0.0.0/0` for a real server.

![Security group with an inbound rule for port 8080](screenshots/05-security-group-port-8080.png)

## Step 3 — Connect to the Jenkins server

```bash
cd ~/Downloads
chmod 400 "root.pem"
ssh -i "root.pem" ec2-user@<jenkins-dns>
```

Then become the root user and update the packages:

```bash
sudo su -
yum update -y
```

If you do not use `chmod 400` first, SSH refuses the key and shows `UNPROTECTED PRIVATE KEY FILE`.

![Terminal: chmod 400 on the key, then a successful SSH connection to Amazon Linux 2023](screenshots/02-ssh-into-jenkins-server.png)

## Step 4 — Install Java 17

Jenkins and Maven both need a JDK.

```bash
sudo yum install java-17-amazon-corretto -y
java -version
```

![Terminal: yum installs Amazon Corretto 17 and its dependencies](screenshots/03-install-java.png)

## Step 5 — Install and start Jenkins

Add the Jenkins repository, import its key, then install the package:

```bash
sudo wget -O /etc/yum.repos.d/jenkins.repo https://pkg.jenkins.io/rpm-stable/jenkins.repo
sudo rpm --import https://pkg.jenkins.io/rpm-stable/jenkins.io-2026.key
sudo yum upgrade -y
sudo yum install jenkins -y
```

Start the service and make it start again after a restart:

```bash
sudo systemctl enable jenkins
sudo systemctl start jenkins
sudo systemctl status jenkins
```

The status must show `active (running)`. Jenkins listens on port 8080.

![Terminal: the Jenkins service is active and running](screenshots/04-jenkins-service-running.png)

## Step 6 — Unlock Jenkins

Open `http://<jenkins-dns>:8080` in a browser. Jenkins asks for the initial password. Read it on the server:

```bash
sudo cat /var/lib/jenkins/secrets/initialAdminPassword
```

Then select **Install suggested plugins**.

![Jenkins setup wizard that installs the suggested plugins](screenshots/06-jenkins-setup-plugins.png)

Make the administrator account. Jenkins then shows the welcome page.

![Jenkins welcome page](screenshots/07-jenkins-welcome.png)

## Step 7 — Install the extra plugins

Go to **Manage Jenkins → Plugins → Available plugins**. Install these plugins:

| Plugin | Purpose |
|---|---|
| Pipeline: Stage View | Shows each stage of a build |
| Deploy to container | Sends the WAR to Tomcat |
| Nexus Artifact Uploader | Keeps the artifacts |
| SonarQube Scanner | Examines the code |

![Jenkins plugin manager that installs the selected plugins](screenshots/08-jenkins-install-plugins.png)

Restart Jenkins when the installation is complete.

![Jenkins restarts](screenshots/09-jenkins-restart.png)

Sign in with the administrator account that you made in step 6.

![Jenkins sign-in page](screenshots/10-jenkins-login.png)

## Step 8 — Install Tomcat 9

Connect to the second instance, then download and extract Tomcat:

```bash
ssh -i "root.pem" ec2-user@<tomcat-dns>
sudo su -

VERSION=9.0.124
wget https://archive.apache.org/dist/tomcat/tomcat-9/v$VERSION/bin/apache-tomcat-$VERSION.tar.gz
tar -xzf apache-tomcat-$VERSION.tar.gz
cd apache-tomcat-$VERSION/
```

![Terminal: the Tomcat archive is extracted and the folder contents are shown](screenshots/11-tomcat-install.png)

Start the server:

```bash
./bin/startup.sh
```

Open `http://<tomcat-dns>:8080`. The Tomcat home page confirms a correct installation.

![Apache Tomcat home page](screenshots/12-tomcat-home-page.png)

To stop the server, use `./bin/shutdown.sh`.

## Step 9 — Make a Tomcat user for Jenkins

Jenkins needs an account with the `manager-script` role. Add this user to `conf/tomcat-users.xml`, inside the `<tomcat-users>` element:

```xml
<role rolename="manager-script"/>
<user username="deployer" password="CHANGE_THIS_PASSWORD" roles="manager-script"/>
```

The Manager application refuses connections from other machines by default. To let Jenkins connect, change the `allow` value in `webapps/manager/META-INF/context.xml`, and add the IP address of the Jenkins server.

Restart Tomcat after each change.

> **Warning:** Never put the real password in the repository. Keep it in the Jenkins credentials store.

## Step 10 — Make the Jenkins job

1. Select **New Item**, give the name `Hotstarr_App`, then select **Freestyle project**.
2. In **Source Code Management**, select **Git**. Use this URL: `https://github.com/the-jodingo/Hotstar-App.git`
3. In **Build Steps**, add **Invoke top-level Maven targets**. Use these goals: `clean package`
4. In **Post-build Actions**, add **Deploy war/ear to a container**:
   - WAR/EAR files: `target/myapp.war`
   - Container: **Tomcat 9.x Remote**
   - Credentials: the Tomcat user from step 9
   - Tomcat URL: `http://<tomcat-dns>:8080/`
5. Select **Save**.

The job is visible on the dashboard.

![Jenkins dashboard with the Hotstarr_App job](screenshots/15-jenkins-dashboard.png)

## Step 11 — Build the project

Select **Build Now**, then open the console output. A correct build ends with these lines:

```text
[INFO] Building war: /var/lib/jenkins/workspace/Hotstarr_App/target/myapp.war
[INFO] BUILD SUCCESS
Finished: SUCCESS
```

![Jenkins console output that ends with BUILD SUCCESS](screenshots/13-jenkins-build-success.png)

## Step 12 — Open the application

Go to `http://<tomcat-dns>:8080/myapp/`.

![Hotstar app running on Tomcat](screenshots/14-hotstar-app-running.png)

## Build on your own computer

You do not need Jenkins to build the WAR.

```bash
git clone https://github.com/the-jodingo/Hotstar-App.git
cd Hotstar-App
mvn clean test
mvn clean package
```

`mvn clean test` must show `Tests run: 2, Failures: 0, Errors: 0`.
`mvn clean package` writes `target/myapp.war`, which is approximately 9 MB.

To copy the WAR to a local Tomcat 9:

```bash
cp target/myapp.war "$CATALINA_HOME/webapps/"
"$CATALINA_HOME/bin/startup.sh"
```

Then open <http://localhost:8080/myapp/>.

### With Docker

```bash
mvn clean package
docker build -t hotstar-app .
docker run -d --name hotstar-app -p 8080:8080 hotstar-app
```

To remove the container, use `docker rm -f hotstar-app`.

### With SonarQube (optional)

```bash
export SONAR_TOKEN=<your-token>
mvn clean compile sonar:sonar -Dsonar.host.url=http://<sonarqube-dns>:9000
```

Keep the token in an environment variable or in the Jenkins credentials store. Never commit it.

## Project structure

```text
Hotstar-App/
├── pom.xml                          # Maven build definition
├── Dockerfile                       # Tomcat 9 image with the WAR
├── screenshots/                     # Every step of the setup
├── docs/images/                     # Architecture diagram
└── src/
    ├── main/
    │   ├── java/in/javahome/myweb/controller/
    │   │   └── Calculator.java      # add, subtract, multiply
    │   └── webapp/
    │       ├── index.jsp            # The page
    │       ├── WEB-INF/web.xml      # Web application descriptor
    │       └── assets/
    │           ├── css/style.css    # Stylesheet
    │           ├── js/data.js       # Carousel content
    │           ├── js/main.js       # Carousel, hover video, scrolling
    │           ├── img/             # Posters, cards, sliders, logos
    │           └── video/           # Five brand clips
    └── test/java/in/javahome/myweb/controller/
        └── CalculatorTest.java      # JUnit tests
```

## Troubleshooting

| Problem | Cause and correction |
|---|---|
| `UNPROTECTED PRIVATE KEY FILE` | The key file permissions are too open. Use `chmod 400 root.pem`. |
| The browser cannot reach Jenkins or Tomcat | Port 8080 is closed. Add the rule to the security group. |
| `404` at `http://<host>:8080/` | The application is at `/myapp/`. To use `/`, give the WAR the name `ROOT.war`. |
| `ClassNotFoundException` for a `javax` class | The server is Tomcat 10 or later. Use Tomcat 9. |
| `401` when Jenkins deploys | The Jenkins credentials do not agree with `tomcat-users.xml`. |
| `403` when Jenkins deploys | The Jenkins IP address is not in `context.xml`, or the user does not have the `manager-script` role. |
| `source value 8 is obsolete` | The project targets Java 8. The warning does not stop the build. |
| The videos do not play | The `<video>` tags use `mute`. The correct attribute is `muted`. |
| Port 8080 is in use | Stop the other program, or change the port in `conf/server.xml`. |

## Known gaps

- **There is no `Jenkinsfile`.** The job exists only in the Jenkins interface. Step 10 shows how to make it again.
- **The job is a freestyle project,** so Jenkins does not show a Stage View.
- **The tests cover only the unused `Calculator` class.** There is no test of the page.
