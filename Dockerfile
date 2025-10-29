# 빌드 스테이지
FROM openjdk:21-jdk-slim AS builder
WORKDIR /app

# Maven 설치
RUN apt-get update && apt-get install -y maven

# 소스 코드 복사
COPY pom.xml .
COPY src ./src

# Maven 빌드
RUN echo "=== Maven 빌드 시작 ===" && \
    mvn clean package -DskipTests

# 빌드 결과 확인
RUN echo "=== 빌드 결과 ===" && \
    ls -la target/ && \
    ls -la target/*.war

# 실행 스테이지
FROM tomcat:10.1-jdk21-openjdk-slim

# 기본 webapps 정리
RUN rm -rf /usr/local/tomcat/webapps/*

# WAR 파일 복사
COPY --from=builder /app/target/*.war /usr/local/tomcat/webapps/ROOT.war

# Tomcat 포트를 8888로 변경
RUN sed -i 's/port="8080"/port="8888"/g' /usr/local/tomcat/conf/server.xml

EXPOSE 8888

CMD ["catalina.sh", "run"]