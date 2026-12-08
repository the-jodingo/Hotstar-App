# Hotstar-App

A Disney+ Hotstar style landing page, packaged as a Java web application (WAR) with Maven and served by Apache Tomcat. It is a practice project for building and deploying a Java web app.

> **Disclaimer:** This is an educational clone. It is not affiliated with or endorsed by Disney, Hotstar, Marvel, Pixar, Lucasfilm or National Geographic. All logos, posters and video clips belong to their respective owners.

## Contents

- [Features](#features)
- [Tech stack](#tech-stack)
- [Architecture and flow](#architecture-and-flow)
- [Project structure](#project-structure)
- [Requirements](#requirements)
- [Build](#build)
- [Deploy](#deploy)
- [Troubleshooting](#troubleshooting)

## Features

- Auto-rotating hero carousel (a new slide every 5 seconds)
- Brand tiles (Disney, Pixar, Marvel, Star Wars, National Geographic) that play a video on hover
- Horizontally scrolling rows: *Recommended for you*, *Popular Shows* and *New Releases*

This is a front-end demo. Search, login, subscribe and watchlist buttons are visual only, and there is no database or API.

## Tech stack

| Layer | Technology |
|---|---|
| UI | JSP, HTML, CSS, vanilla JavaScript |
| Java | A small `Calculator` class with JUnit tests (not used by the page) |
| Build | Apache Maven, producing `myapp.war` |
| Runtime | Apache Tomcat 9 |
| Code quality (optional) | SonarQube Maven plugin |

## Architecture and flow

### Request flow

```mermaid
sequenceDiagram
    participant B as Browser
    participant T as Tomcat
    participant W as myapp.war
    B->>T: GET /myapp/
    T->>W: Load index.jsp
    W-->>T: Rendered HTML
    T-->>B: HTML page
    B->>T: GET CSS, JS, images, videos
    T-->>B: Static files from assets/
    Note over B: data.js supplies the slides,<br/>main.js runs the carousel,<br/>hover videos and scroll buttons
```

### Build and deployment flow

```mermaid
flowchart LR
    A["Source code"] --> B["Compile"]
    B --> C["Unit tests"]
    C --> D["Package: target/myapp.war"]
    D --> E{"Deploy to"}
    E --> F["Local Tomcat"]
    E --> G["Linux server"]
    E --> H["Docker container"]
    F --> I["http://host:8080/myapp/"]
    G --> I
    H --> I
    C -. optional .-> S["SonarQube analysis"]
```

### Front-end components

```mermaid
flowchart TD
    JSP["index.jsp"] --> CSS["assets/css/style.css"]
    JSP --> DATA["assets/js/data.js<br/>slide list"]
    JSP --> MAIN["assets/js/main.js<br/>behaviour"]
    JSP --> IMG["assets/img/<br/>posters and logos"]
    JSP --> VID["assets/video/<br/>brand clips"]
    DATA --> MAIN
    MAIN --> CAR["Carousel"]
    MAIN --> HOV["Play video on hover"]
    MAIN --> SCR["Row scroll buttons"]
```

## Project structure

```text
Hotstar-App/
├── pom.xml                          # Maven build definition
├── README.md
├── .gitignore
└── src/
    ├── main/
    │   ├── java/in/javahome/myweb/controller/
    │   │   └── Calculator.java      # add, subtract, multiply
    │   └── webapp/
    │       ├── index.jsp            # The page
    │       ├── style.css            # Not referenced by index.jsp
    │       ├── WEB-INF/
    │       │   └── web.xml          # Web application descriptor
    │       └── assets/
    │           ├── css/style.css    # Stylesheet used by the page
    │           ├── js/
    │           │   ├── data.js      # Carousel content
    │           │   └── main.js      # Carousel, hover video, scrolling
    │           ├── img/             # Posters, cards, sliders, logos
    │           └── video/           # Five brand clips (.mp4)
    └── test/java/in/javahome/myweb/controller/
        └── CalculatorTest.java      # JUnit tests
```

## Requirements

| Tool | Version | Needed for |
|---|---|---|
| Git | any recent | Cloning the repository |
| JDK | 8 or newer (build checked with JDK 27) | Compiling and running |
| Apache Maven | 3.x (checked with 3.10.2) | Building the WAR |
| Apache Tomcat | 9.0.x (checked with 9.0.98) | Running the app |
| Docker | any recent | Only for the Docker option |
| SonarQube server | any supported | Only for code analysis |

You also need internet access for the first build (Maven downloads dependencies), port `8080` free, and a modern browser.

### Install the tools

**macOS (Homebrew)**

```bash
brew install git openjdk maven tomcat@9
```

**Ubuntu / Debian**

```bash
sudo apt update
sudo apt install -y git openjdk-17-jdk maven
```

Tomcat installation for Linux is covered in [Option 2](#option-2-linux-server-for-example-aws-ec2).

Check the installation:

```bash
java -version
mvn -version
```

## Build

### 1. Clone

```bash
git clone https://github.com/the-jodingo/Hotstar-App.git
cd Hotstar-App
```

### 2. Run the tests

```bash
mvn clean test-compile org.apache.maven.plugins:maven-surefire-plugin:3.2.5:test
```

Expected result: `Tests run: 2, Failures: 0, Errors: 0`.

The test runner version is set explicitly because the project uses JUnit 3.8.1, which newer runners reject. See [Troubleshooting](#troubleshooting).

### 3. Package

```bash
mvn clean package -DskipTests
```

The output is `target/myapp.war`. `-DskipTests` is used for the reason above, so run step 2 first.

### 4. Code analysis (optional)

With a SonarQube server running and a token created:

```bash
export SONAR_TOKEN=<your-token>
mvn clean compile sonar:sonar -Dsonar.host.url=http://<sonar-host>:9000
```

Keep the token in an environment variable or your CI secret store. Never commit it.

## Deploy

### Option 1: Local Tomcat (macOS)

```bash
TOMCAT_HOME="$(brew --prefix tomcat@9)/libexec"
cp target/myapp.war "$TOMCAT_HOME/webapps/"
"$TOMCAT_HOME/bin/catalina.sh" run
```

Open <http://localhost:8080/myapp/>. Press `Ctrl+C` to stop.

### Option 2: Linux server (for example AWS EC2)

Run these on the server, after building the WAR there:

```bash
VERSION=9.0.98   # use the latest 9.0.x release for a real server
curl -fLO "https://archive.apache.org/dist/tomcat/tomcat-9/v$VERSION/bin/apache-tomcat-$VERSION.tar.gz"
sudo mkdir -p /opt/tomcat
sudo tar -xzf "apache-tomcat-$VERSION.tar.gz" -C /opt/tomcat --strip-components=1

sudo useradd -r -s /usr/sbin/nologin tomcat
sudo cp target/myapp.war /opt/tomcat/webapps/
sudo chown -R tomcat:tomcat /opt/tomcat
sudo -u tomcat /opt/tomcat/bin/startup.sh
```

Allow inbound TCP `8080` in the firewall or EC2 security group, then open `http://<server-ip>:8080/myapp/`.

To redeploy after a change, copy the new WAR over the old one. Tomcat reloads it automatically by default. To stop the server:

```bash
sudo -u tomcat /opt/tomcat/bin/shutdown.sh
```

For anything beyond a demo, remove the sample apps in `/opt/tomcat/webapps/` and put HTTPS in front of Tomcat.

### Option 3: Docker

The repository does not include a Dockerfile. Create one named `Dockerfile` in the project root:

```dockerfile
FROM tomcat:9.0-jdk17-temurin
COPY target/myapp.war /usr/local/tomcat/webapps/myapp.war
EXPOSE 8080
```

Then build and run:

```bash
mvn clean package -DskipTests
docker build -t hotstar-app .
docker run -d --name hotstar-app -p 8080:8080 hotstar-app
```

Open <http://localhost:8080/myapp/>. To remove the container:

```bash
docker rm -f hotstar-app
```

## Troubleshooting

| Problem | Cause and fix |
|---|---|
| `The used JUnit Version 3.8.1 is not supported anymore` | Recent Maven uses a test runner that dropped JUnit 3. Use the commands in [Build](#build), or upgrade the `junit` version in `pom.xml` to `4.13.2`. |
| `source value 8 is obsolete` warnings | The project targets Java 8. The warnings do not stop the build on JDK 27. |
| `certificate_expired` warning for `maven.java.net` | Maven tries an old repository listed by a dependency. The build still succeeds. |
| `404` at `http://localhost:8080/` | The app is served under `/myapp/`. |
| Port `8080` already in use | Stop the other process, or change the connector port in Tomcat's `conf/server.xml`. |
| Videos do not play on first hover | Some browsers block unmuted autoplay until you click once on the page. |

### Known limitation

`pom.xml` declares `bedrock-runtime-maven` as a normal dependency, although the application code does not use it. It adds many unused libraries to the WAR (about 17 MB in total). Removing it is a sensible cleanup.
