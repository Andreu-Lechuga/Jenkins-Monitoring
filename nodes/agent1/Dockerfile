FROM jenkins/inbound-agent:latest

USER root

# Instalar herramientas adicionales
RUN apt-get update && apt-get install -y \
    curl \
    wget \
    vim \
    git \
    htop \
    && rm -rf /var/lib/apt/lists/*

# Crear directorio de trabajo
RUN mkdir -p /home/jenkins/agent && \
    chown -R jenkins:jenkins /home/jenkins/agent

USER jenkins

WORKDIR /home/jenkins/agent

# Variables de entorno
ENV JENKINS_AGENT_NAME=agent-1
ENV JENKINS_AGENT_WORKDIR=/home/jenkins/agent
