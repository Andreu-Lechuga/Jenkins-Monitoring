FROM jenkins/jenkins:lts-jdk17

USER root

# Instalar dependencias adicionales
RUN apt-get update && apt-get install -y \
    curl \
    wget \
    vim \
    git \
    && rm -rf /var/lib/apt/lists/*

USER jenkins

# Copiar lista de plugins
COPY plugins.txt /usr/share/jenkins/ref/plugins.txt

# Instalar plugins
RUN jenkins-plugin-cli --plugin-file /usr/share/jenkins/ref/plugins.txt

# Saltar el wizard de configuración inicial
ENV JAVA_OPTS="-Djenkins.install.runSetupWizard=false"

# Exponer puertos
EXPOSE 8080 50000
