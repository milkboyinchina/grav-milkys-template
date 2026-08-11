# ==============================================================================
# Makefile - Shortcuts for Development, Testing, RAG Indexing & Deployment
# ==============================================================================

.PHONY: help deploy deploy-pages deploy-config deploy-user deploy-all clear-cache index-rag index-rag-rebuild backup

help:
	@echo "Available commands:"
	@echo "  make deploy-all       - Deploy entire project (excluding cache/logs/backup)"
	@echo "  make deploy-pages     - Deploy user/pages/ directory"
	@echo "  make deploy-config    - Deploy user/config/ directory"
	@echo "  make deploy-user      - Deploy complete user/ directory"
	@echo "  make clear-cache      - Clear Grav CMS cache in Docker container"
	@echo "  make index-rag        - Run incremental RAG vector indexing"
	@echo "  make index-rag-rebuild- Force complete rebuild of RAG SQLite index"
	@echo "  make backup           - Create local backup archive"

deploy-all:
	@bash ./bin/deploy.sh all

deploy-pages:
	@bash ./bin/deploy.sh pages

deploy-config:
	@bash ./bin/deploy.sh config

deploy-user:
	@bash ./bin/deploy.sh user

deploy:
	@bash ./bin/deploy.sh

clear-cache:
	@docker exec grav-lamp-web php bin/grav clearcache

index-rag:
	@docker exec grav-lamp-web php bin/plugin ai-chatbot index-rag

index-rag-rebuild:
	@docker exec grav-lamp-web php bin/plugin ai-chatbot index-rag --rebuild

backup:
	@bash ./bin/backup.sh pages
