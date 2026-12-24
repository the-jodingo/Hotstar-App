FROM tomcat:9.0-jdk17-temurin

# Tomcat only needs to write to these folders. The rest stays owned by root.
RUN useradd --system --uid 10001 --home-dir /usr/local/tomcat --shell /usr/sbin/nologin app \
 && mkdir -p /usr/local/tomcat/conf/Catalina \
 && chown -R app /usr/local/tomcat/conf/Catalina /usr/local/tomcat/logs /usr/local/tomcat/temp /usr/local/tomcat/webapps /usr/local/tomcat/work

COPY target/myapp.war /usr/local/tomcat/webapps/myapp.war

USER 10001
EXPOSE 8080

HEALTHCHECK --interval=15s --timeout=3s --start-period=20s --retries=3 \
  CMD ["curl", "-fsS", "-o", "/dev/null", "http://localhost:8080/myapp/"]
