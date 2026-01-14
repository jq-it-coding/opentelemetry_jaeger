# Freelance Cockpit - Makefile
# Commandes utiles pour gérer le projet

.PHONY: help start stop restart logs logs-n8n logs-db status clean backup restore

# Couleurs pour l'affichage
CYAN := \033[0;36m
GREEN := \033[0;32m
YELLOW := \033[0;33m
RED := \033[0;31m
RESET := \033[0m

help: ## Afficher l'aide
	@echo "$(CYAN)Freelance Cockpit - Commandes disponibles:$(RESET)"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "  $(GREEN)%-15s$(RESET) %s\n", $$1, $$2}'

start: ## Démarrer les services (n8n + PostgreSQL)
	@echo "$(CYAN)🚀 Démarrage des services...$(RESET)"
	docker-compose up -d
	@echo "$(GREEN)✅ Services démarrés$(RESET)"
	@echo "$(YELLOW)📍 n8n accessible sur: http://localhost:5678$(RESET)"

stop: ## Arrêter les services
	@echo "$(CYAN)🛑 Arrêt des services...$(RESET)"
	docker-compose down
	@echo "$(GREEN)✅ Services arrêtés$(RESET)"

restart: ## Redémarrer les services
	@echo "$(CYAN)🔄 Redémarrage des services...$(RESET)"
	docker-compose restart
	@echo "$(GREEN)✅ Services redémarrés$(RESET)"

logs: ## Afficher les logs de tous les services
	docker-compose logs -f

logs-n8n: ## Afficher les logs de n8n uniquement
	docker-compose logs -f n8n

logs-db: ## Afficher les logs de PostgreSQL uniquement
	docker-compose logs -f postgres

status: ## Afficher le statut des services
	@echo "$(CYAN)📊 État des services:$(RESET)"
	@docker-compose ps

health: ## Vérifier la santé des services
	@echo "$(CYAN)🏥 Healthcheck des services...$(RESET)"
	@echo "$(YELLOW)n8n:$(RESET)"
	@curl -s http://localhost:5678/healthz || echo "$(RED)❌ n8n non accessible$(RESET)"
	@echo ""
	@echo "$(YELLOW)PostgreSQL:$(RESET)"
	@docker-compose exec -T postgres pg_isready -U n8n || echo "$(RED)❌ PostgreSQL non accessible$(RESET)"

setup: ## Configuration initiale (copier .env.example vers .env)
	@if [ ! -f .env ]; then \
		cp .env.example .env; \
		echo "$(GREEN)✅ Fichier .env créé$(RESET)"; \
		echo "$(YELLOW)⚠️  IMPORTANT: Éditer .env et configurer:$(RESET)"; \
		echo "  - POSTGRES_PASSWORD"; \
		echo "  - N8N_BASIC_AUTH_PASSWORD"; \
		echo "  - N8N_ENCRYPTION_KEY (utiliser 'make generate-key')"; \
	else \
		echo "$(RED)⚠️  .env existe déjà$(RESET)"; \
	fi

generate-key: ## Générer une clé de chiffrement pour N8N_ENCRYPTION_KEY
	@echo "$(CYAN)🔑 Génération d'une clé de chiffrement...$(RESET)"
	@openssl rand -base64 32

backup: ## Créer un backup de la base de données
	@echo "$(CYAN)💾 Création du backup...$(RESET)"
	@mkdir -p backups
	@docker-compose exec -T postgres pg_dump -U n8n n8n > backups/backup_$$(date +%Y%m%d_%H%M%S).sql
	@echo "$(GREEN)✅ Backup créé dans backups/$(RESET)"

restore: ## Restaurer le dernier backup (usage: make restore FILE=backups/backup_xxx.sql)
	@if [ -z "$(FILE)" ]; then \
		echo "$(RED)❌ Erreur: Spécifier FILE=backups/backup_xxx.sql$(RESET)"; \
		exit 1; \
	fi
	@echo "$(YELLOW)⚠️  Restauration de $(FILE)...$(RESET)"
	@docker-compose exec -T postgres psql -U n8n n8n < $(FILE)
	@echo "$(GREEN)✅ Backup restauré$(RESET)"

clean: ## Supprimer les volumes (⚠️ PERTE DE DONNÉES)
	@echo "$(RED)⚠️  ATTENTION: Cette commande va supprimer toutes les données !$(RESET)"
	@read -p "Êtes-vous sûr ? [y/N] " -n 1 -r; \
	echo; \
	if [[ $$REPLY =~ ^[Yy]$$ ]]; then \
		docker-compose down -v; \
		echo "$(GREEN)✅ Volumes supprimés$(RESET)"; \
	else \
		echo "$(CYAN)Annulé$(RESET)"; \
	fi

build: ## Rebuild les images Docker
	@echo "$(CYAN)🔨 Rebuild des images...$(RESET)"
	docker-compose build --no-cache
	@echo "$(GREEN)✅ Images reconstruites$(RESET)"

pull: ## Mettre à jour les images Docker
	@echo "$(CYAN)📥 Mise à jour des images...$(RESET)"
	docker-compose pull
	@echo "$(GREEN)✅ Images mises à jour$(RESET)"

psql: ## Ouvrir un shell psql dans PostgreSQL
	@echo "$(CYAN)🔧 Connexion à PostgreSQL...$(RESET)"
	docker-compose exec postgres psql -U n8n

shell-n8n: ## Ouvrir un shell dans le container n8n
	@echo "$(CYAN)🔧 Shell dans n8n...$(RESET)"
	docker-compose exec n8n sh

shell-db: ## Ouvrir un shell dans le container PostgreSQL
	@echo "$(CYAN)🔧 Shell dans PostgreSQL...$(RESET)"
	docker-compose exec postgres sh

test-qonto: ## Test rapide de l'API Qonto (nécessite QONTO_API_KEY dans .env)
	@echo "$(CYAN)🧪 Test API Qonto...$(RESET)"
	@if [ -z "$$QONTO_API_KEY" ]; then \
		echo "$(RED)❌ QONTO_API_KEY non définie dans .env$(RESET)"; \
		exit 1; \
	fi
	@curl -s -H "Authorization: $$QONTO_API_KEY" \
		https://thirdparty.qonto.com/v2/transactions?per_page=1 | \
		python3 -m json.tool || echo "$(RED)❌ Échec du test$(RESET)"

install: setup start ## Installation complète (setup + start)
	@echo "$(GREEN)✅ Installation terminée !$(RESET)"
	@echo "$(YELLOW)📍 Accéder à n8n: http://localhost:5678$(RESET)"
	@echo "$(YELLOW)📖 Lire la documentation: docs/quickstart.md$(RESET)"

dev: start logs-n8n ## Mode développement (start + logs)

.DEFAULT_GOAL := help
