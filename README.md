# Jenkins + Grafana Monitoring Stack

Sistema completo de monitoreo para Jenkins con Grafana, implementando los 3 pilares de observabilidad: **Métricas**, **Logs** y **Traces**.

## 📋 Tabla de Contenidos

- [Arquitectura](#arquitectura)
- [Componentes](#componentes)
- [Requisitos](#requisitos)
- [Inicio Rápido](#inicio-rápido)
- [Comandos Disponibles](#comandos-disponibles)
- [Estructura del Proyecto](#estructura-del-proyecto)
- [Configuración](#configuración)
- [Acceso a Servicios](#acceso-a-servicios)
- [Troubleshooting](#troubleshooting)

## 🏗️ Arquitectura

```
┌─────────────────────────────────────────────────────────┐
│                    Jenkins Master                        │
│         (JCasC + Job DSL + OpenTelemetry)               │
└────────────────────┬────────────────────────────────────┘
                     │
         ┌───────────┼───────────┐
         │           │           │
    ┌────▼───┐  ┌───▼────┐  ┌──▼─────┐
    │ Agent1 │  │ Agent2 │  │ Agent3 │
    └────┬───┘  └───┬────┘  └──┬─────┘
         │          │           │
         └──────────┼───────────┘
                    │
         ┌──────────▼──────────┐
         │  OTel Collector     │
         │  (Punto Central)    │
         └──────────┬──────────┘
                    │
         ┌──────────┼──────────┐
         │          │          │
    ┌────▼────┐ ┌──▼───┐ ┌───▼────┐
    │Victoria │ │ Loki │ │ Tempo  │
    │ Metrics │ │      │ │        │
    └────┬────┘ └──┬───┘ └───┬────┘
         │         │          │
         └─────────┼──────────┘
                   │
            ┌──────▼──────┐
            │   Grafana   │
            └─────────────┘
```

## 🧩 Componentes

### Servicios Base
- **Jenkins Master** (puerto 8080): Servidor principal de Jenkins con configuración automática
- **Grafana** (puerto 3000): Plataforma de visualización y dashboards

### Stack de Monitoreo
- **OpenTelemetry Collector** (puertos 4317/4318): Punto central para recolección de telemetría
- **VictoriaMetrics** (puerto 8428): Almacenamiento de métricas (compatible con Prometheus)
- **Loki** (puerto 3100): Almacenamiento y consulta de logs
- **Tempo** (puerto 3200): Almacenamiento y consulta de traces

### Jenkins Agents
- **agent-1, agent-2, agent-3**: Tres nodos simulando máquinas virtuales

## 📦 Requisitos

- Docker Engine 20.10+
- Docker Compose 2.0+
- Make (opcional, para usar comandos del Makefile)
- 4GB RAM mínimo (8GB recomendado)
- 10GB espacio en disco

## 🚀 Inicio Rápido

### 1. Clonar o descargar el proyecto

```bash
cd JenkinsGrafana
```

### 2. Levantar todo el stack

```bash
# Opción 1: Usando Make
make up-all

# Opción 2: Usando Docker Compose directamente
docker-compose --profile all up -d
```

### 3. Verificar que los servicios estén corriendo

```bash
make status
# o
docker-compose ps
```

### 4. Acceder a los servicios

- **Jenkins**: http://localhost:8080 (admin/admin123)
- **Grafana**: http://localhost:3000 (admin/admin)

## 📝 Comandos Disponibles

### Comandos de Inicio

```bash
make up-base          # Levantar Jenkins Master + Grafana
make up-monitoring    # Levantar stack de monitoreo
make up-nodes         # Levantar 3 Jenkins Agents
make up-all           # Levantar todo el stack completo
```

### Comandos de Parada

```bash
make down-base        # Detener servicios base
make down-monitoring  # Detener servicios de monitoreo
make down-nodes       # Detener Jenkins Agents
make down-all         # Detener todos los servicios
```

### Comandos de Logs

```bash
make logs-base        # Ver logs de servicios base
make logs-monitoring  # Ver logs de monitoreo
make logs-nodes       # Ver logs de agents
make logs-all         # Ver logs de todos los servicios
make logs-jenkins     # Ver logs solo de Jenkins
make logs-grafana     # Ver logs solo de Grafana
```

### Comandos de Diagnóstico

```bash
make status           # Estado de todos los servicios
make health           # Verificar health de servicios
```

### Comandos de Limpieza

```bash
make clean            # Limpiar volúmenes (⚠️ elimina datos)
make clean-all        # Limpieza completa (volúmenes + imágenes)
```

### Comandos de Build

```bash
make build            # Construir todas las imágenes
make build-jenkins    # Construir solo Jenkins
make build-agents     # Construir solo Agents
```

### Comandos de Utilidad

```bash
make shell-jenkins    # Abrir shell en Jenkins Master
make shell-agent-1    # Abrir shell en Agent 1
make shell-agent-2    # Abrir shell en Agent 2
make shell-agent-3    # Abrir shell en Agent 3
make validate         # Validar configuración
```

## 📁 Estructura del Proyecto

```
JenkinsGrafana/
├── docker-compose.yml              # Compose principal con profiles
├── Makefile                        # Comandos de gestión
├── .env                            # Variables de entorno
├── README.md                       # Este archivo
│
├── base/                           # Servicios base
│   ├── jenkins/
│   │   ├── Dockerfile
│   │   ├── plugins.txt            # Plugins de Jenkins
│   │   └── casc_configs/
│   │       └── jenkins.yaml       # Configuración JCasC
│   └── grafana/
│       ├── grafana.ini
│       └── provisioning/
│           ├── datasources/       # Datasources automáticos
│           │   ├── victoriametrics.yml
│           │   ├── loki.yml
│           │   └── tempo.yml
│           └── dashboards/        # Dashboards automáticos
│               ├── dashboard.yml
│               └── jenkins-dashboard.json
│
├── monitoring/                     # Stack de monitoreo
│   ├── otel-collector/
│   │   └── otel-collector-config.yml
│   ├── loki/
│   │   └── loki-config.yml
│   └── tempo/
│       └── tempo-config.yml
│
└── nodes/                          # Jenkins Agents
    ├── agent1/
    │   └── Dockerfile
    ├── agent2/
    │   └── Dockerfile
    └── agent3/
        └── Dockerfile
```

## ⚙️ Configuración

### Variables de Entorno (.env)

```bash
# Grafana
GRAFANA_ADMIN_USER=admin
GRAFANA_ADMIN_PASSWORD=admin

# Jenkins
JENKINS_ADMIN_USER=admin
JENKINS_ADMIN_PASSWORD=admin123

# Timezone
TZ=America/Santiago
```

### Jenkins Configuration as Code (JCasC)

Jenkins se configura automáticamente al iniciar usando JCasC:
- Usuario admin creado automáticamente
- 3 nodos (agents) pre-configurados
- Jobs de ejemplo creados automáticamente
- Plugin de OpenTelemetry configurado

### Plugins de Jenkins Instalados

- Configuration as Code (JCasC)
- Job DSL
- Pipeline
- Git/GitHub
- Blue Ocean
- Prometheus
- OpenTelemetry
- Y más...

## 🌐 Acceso a Servicios

| Servicio | URL | Credenciales |
|----------|-----|--------------|
| Jenkins | http://localhost:8080 | admin/admin123 |
| Grafana | http://localhost:3000 | admin/admin |
| VictoriaMetrics | http://localhost:8428 | - |
| Loki | http://localhost:3100 | - |
| Tempo | http://localhost:3200 | - |
| OTel Collector | http://localhost:4317 (gRPC) | - |
| OTel Collector | http://localhost:4318 (HTTP) | - |

## 🔍 Flujo de Datos

### Métricas
```
Jenkins → OTel Collector → VictoriaMetrics → Grafana
```

### Logs
```
Jenkins/Agents → OTel Collector → Loki → Grafana
```

### Traces
```
Jenkins → OTel Collector → Tempo → Grafana
```

## 🎯 Jobs de Ejemplo

Jenkins viene con 2 jobs de ejemplo pre-configurados:

1. **monitoring-jobs/health-check**: Job simple para verificar el estado de los nodos
2. **monitoring-jobs/load-test**: Job para generar carga y probar el monitoreo

## 🐛 Troubleshooting

### Los agentes no se conectan a Jenkins

1. Verificar que los agentes estén corriendo:
```bash
docker ps | grep jenkins-agent
```

2. Ver logs de los agentes:
```bash
make logs-nodes
```

3. Reiniciar Jenkins:
```bash
make restart-jenkins
```

### Grafana no muestra datos

1. Verificar que los datasources estén configurados:
   - Ir a Configuration → Data Sources en Grafana

2. Verificar que los servicios de monitoreo estén corriendo:
```bash
make health
```

3. Ver logs del OTel Collector:
```bash
docker-compose logs -f otel-collector
```

### Problemas de memoria

Si los contenedores se quedan sin memoria:

1. Aumentar memoria disponible para Docker
2. Reducir el número de servicios levantados:
```bash
# Solo base
make up-base

# Agregar monitoreo después
make up-monitoring
```

### Limpiar y empezar de nuevo

```bash
make clean-all
make up-all
```

## 📊 Dashboards en Grafana

El proyecto incluye un dashboard básico de Jenkins que muestra:
- Estado de Jenkins
- Número de nodos activos
- Logs de Jenkins en tiempo real

Puedes crear más dashboards personalizados usando los datasources configurados.

## 🔐 Seguridad

⚠️ **IMPORTANTE**: Esta configuración es para desarrollo/testing. Para producción:

1. Cambiar todas las contraseñas en `.env`
2. Habilitar HTTPS
3. Configurar autenticación robusta
4. Implementar secrets management
5. Configurar firewalls y network policies

## 📚 Recursos Adicionales

- [Jenkins Documentation](https://www.jenkins.io/doc/)
- [Grafana Documentation](https://grafana.com/docs/)
- [OpenTelemetry Documentation](https://opentelemetry.io/docs/)
- [VictoriaMetrics Documentation](https://docs.victoriametrics.com/)
- [Loki Documentation](https://grafana.com/docs/loki/)
- [Tempo Documentation](https://grafana.com/docs/tempo/)

## 📄 Licencia

Este proyecto es de código abierto y está disponible bajo la licencia MIT.

## 🤝 Contribuciones

Las contribuciones son bienvenidas. Por favor, abre un issue o pull request.

---

**Desarrollado con ❤️ para monitoreo de Jenkins**
