.PHONY: help up-base up-monitoring up-nodes up-all down-base down-monitoring down-nodes down-all restart-jenkins logs-base logs-monitoring logs-nodes logs-all status clean

# Variables
COMPOSE=docker-compose
PROFILE_BASE=--profile base
PROFILE_MONITORING=--profile monitoring
PROFILE_NODES=--profile nodes
PROFILE_ALL=--profile all

help: ## Mostrar ayuda
	@echo "==================================================="
	@echo "  Jenkins + Grafana Monitoring Stack - Makefile"
	@echo "==================================================="
	@echo ""
	@echo "Comandos disponibles:"
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-20s\033[0m %s\n", $$1, $$2}'
	@echo ""

# ============================================
# COMANDOS DE INICIO
# ============================================

up-base: ## Levantar Jenkins Master + Grafana
	@echo "🚀 Levantando servicios base (Jenkins Master + Grafana)..."
	$(COMPOSE) $(PROFILE_BASE) up -d
	@echo "✅ Servicios base iniciados"
	@echo "   - Jenkins: http://localhost:8080"
	@echo "   - Grafana: http://localhost:3000 (admin/admin)"

up-monitoring: ## Levantar stack de monitoreo (OTel, VictoriaMetrics, Loki, Tempo)
	@echo "📊 Levantando servicios de monitoreo..."
	$(COMPOSE) $(PROFILE_MONITORING) up -d
	@echo "✅ Servicios de monitoreo iniciados"
	@echo "   - OTel Collector: http://localhost:4317 (gRPC), http://localhost:4318 (HTTP)"
	@echo "   - VictoriaMetrics: http://localhost:8428"
	@echo "   - Loki: http://localhost:3100"
	@echo "   - Tempo: http://localhost:3200"

up-nodes: ## Levantar 3 Jenkins Agents
	@echo "🖥️  Levantando Jenkins Agents (nodos)..."
	$(COMPOSE) $(PROFILE_NODES) up -d
	@echo "✅ Jenkins Agents iniciados (agent-1, agent-2, agent-3)"

up-all: ## Levantar todo el stack completo
	@echo "🚀 Levantando stack completo..."
	$(COMPOSE) $(PROFILE_ALL) up -d
	@echo "✅ Stack completo iniciado"
	@echo ""
	@echo "Servicios disponibles:"
	@echo "   - Jenkins: http://localhost:8080"
	@echo "   - Grafana: http://localhost:3000 (admin/admin)"
	@echo "   - VictoriaMetrics: http://localhost:8428"
	@echo "   - Loki: http://localhost:3100"
	@echo "   - Tempo: http://localhost:3200"
	@echo "   - OTel Collector: http://localhost:4317 (gRPC)"

# ============================================
# COMANDOS DE PARADA
# ============================================

down-base: ## Detener servicios base
	@echo "🛑 Deteniendo servicios base..."
	$(COMPOSE) $(PROFILE_BASE) down
	@echo "✅ Servicios base detenidos"

down-monitoring: ## Detener servicios de monitoreo
	@echo "🛑 Deteniendo servicios de monitoreo..."
	$(COMPOSE) $(PROFILE_MONITORING) down
	@echo "✅ Servicios de monitoreo detenidos"

down-nodes: ## Detener Jenkins Agents
	@echo "🛑 Deteniendo Jenkins Agents..."
	$(COMPOSE) $(PROFILE_NODES) down
	@echo "✅ Jenkins Agents detenidos"

down-all: ## Detener todos los servicios
	@echo "🛑 Deteniendo todos los servicios..."
	$(COMPOSE) down
	@echo "✅ Todos los servicios detenidos"

# ============================================
# COMANDOS DE REINICIO
# ============================================

restart-jenkins: ## Reiniciar solo Jenkins Master
	@echo "🔄 Reiniciando Jenkins Master..."
	$(COMPOSE) restart jenkins-master
	@echo "✅ Jenkins Master reiniciado"

restart-all: ## Reiniciar todos los servicios
	@echo "🔄 Reiniciando todos los servicios..."
	$(COMPOSE) restart
	@echo "✅ Todos los servicios reiniciados"

# ============================================
# COMANDOS DE LOGS
# ============================================

logs-base: ## Ver logs de servicios base
	$(COMPOSE) logs -f jenkins-master grafana

logs-monitoring: ## Ver logs de servicios de monitoreo
	$(COMPOSE) logs -f otel-collector victoriametrics loki tempo

logs-nodes: ## Ver logs de Jenkins Agents
	$(COMPOSE) logs -f jenkins-agent-1 jenkins-agent-2 jenkins-agent-3

logs-all: ## Ver logs de todos los servicios
	$(COMPOSE) logs -f

logs-jenkins: ## Ver logs solo de Jenkins Master
	$(COMPOSE) logs -f jenkins-master

logs-grafana: ## Ver logs solo de Grafana
	$(COMPOSE) logs -f grafana

# ============================================
# COMANDOS DE ESTADO Y DIAGNÓSTICO
# ============================================

status: ## Mostrar estado de todos los servicios
	@echo "📊 Estado de los servicios:"
	@echo ""
	$(COMPOSE) ps

health: ## Verificar health de los servicios
	@echo "🏥 Verificando health de los servicios..."
	@echo ""
	@docker ps --filter "name=jenkins-master" --format "table {{.Names}}\t{{.Status}}"
	@docker ps --filter "name=grafana" --format "table {{.Names}}\t{{.Status}}"
	@docker ps --filter "name=otel-collector" --format "table {{.Names}}\t{{.Status}}"
	@docker ps --filter "name=victoriametrics" --format "table {{.Names}}\t{{.Status}}"
	@docker ps --filter "name=loki" --format "table {{.Names}}\t{{.Status}}"
	@docker ps --filter "name=tempo" --format "table {{.Names}}\t{{.Status}}"
	@docker ps --filter "name=jenkins-agent" --format "table {{.Names}}\t{{.Status}}"

# ============================================
# COMANDOS DE LIMPIEZA
# ============================================

clean: ## Limpiar volúmenes y datos (⚠️  CUIDADO: Elimina todos los datos)
	@echo "⚠️  ADVERTENCIA: Esto eliminará todos los volúmenes y datos persistentes"
	@echo "Presiona Ctrl+C para cancelar, o Enter para continuar..."
	@read dummy
	@echo "🧹 Limpiando volúmenes..."
	$(COMPOSE) down -v
	@echo "✅ Volúmenes eliminados"

clean-all: ## Limpiar todo (volúmenes, imágenes, networks)
	@echo "⚠️  ADVERTENCIA: Esto eliminará volúmenes, imágenes y networks"
	@echo "Presiona Ctrl+C para cancelar, o Enter para continuar..."
	@read dummy
	@echo "🧹 Limpiando todo..."
	$(COMPOSE) down -v --rmi all --remove-orphans
	@echo "✅ Limpieza completa"

# ============================================
# COMANDOS DE BUILD
# ============================================

build: ## Construir todas las imágenes
	@echo "🔨 Construyendo imágenes..."
	$(COMPOSE) build
	@echo "✅ Imágenes construidas"

build-jenkins: ## Construir solo imagen de Jenkins
	@echo "🔨 Construyendo imagen de Jenkins..."
	$(COMPOSE) build jenkins-master
	@echo "✅ Imagen de Jenkins construida"

build-agents: ## Construir solo imágenes de Agents
	@echo "🔨 Construyendo imágenes de Agents..."
	$(COMPOSE) build jenkins-agent-1 jenkins-agent-2 jenkins-agent-3
	@echo "✅ Imágenes de Agents construidas"

# ============================================
# COMANDOS DE UTILIDAD
# ============================================

shell-jenkins: ## Abrir shell en Jenkins Master
	docker exec -it jenkins-master /bin/bash

shell-agent-1: ## Abrir shell en Agent 1
	docker exec -it jenkins-agent-1 /bin/bash

shell-agent-2: ## Abrir shell en Agent 2
	docker exec -it jenkins-agent-2 /bin/bash

shell-agent-3: ## Abrir shell en Agent 3
	docker exec -it jenkins-agent-3 /bin/bash

# ============================================
# COMANDOS DE DESARROLLO
# ============================================

dev: ## Modo desarrollo: levantar todo con logs
	@echo "🔧 Iniciando en modo desarrollo..."
	$(COMPOSE) $(PROFILE_ALL) up --build

validate: ## Validar configuración de docker-compose
	@echo "✅ Validando configuración..."
	$(COMPOSE) config

# Default target
.DEFAULT_GOAL := help
