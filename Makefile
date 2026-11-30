.PHONY: build build-local build-local-fluxcp up up-traefik up-fluxcp up-local up-local-traefik up-local-fluxcp run down logs help init init-local init-local-fluxcp extract-sql extract-sql-local clean reset init-env init-sql-override init-db init-fluxcp

# Default target
help:
	@echo "Available commands:"
	@printf "  %-28s %s\n" "make init"              "Initialize project (.env + build + extract SQL + override)"
	@printf "  %-28s %s\n" "make reset"             "Clean everything and reinitialize (clean + down + init)"
	@printf "  %-28s %s\n" "make init-env"          "Generate .env with defaults if missing"
	@printf "  %-28s %s\n" "make build"             "Pull Docker images from the registry"
	@printf "  %-28s %s\n" "make build-local"       "Build rAthena images from ../rathena-docker"
	@printf "  %-28s %s\n" "make build-local-fluxcp" "Build local rAthena and FluxCP images"
	@printf "  %-28s %s\n" "make extract-sql"       "Extract SQL files from rAthena image"
	@printf "  %-28s %s\n" "make extract-sql-local" "Extract SQL files from local rAthena image"
	@printf "  %-28s %s\n" "make init-sql-override" "Create override to update default"
	@printf "  %-28s %s\n" "make init-db"           "Initialize database with SQL files"
	@printf "  %-28s %s\n" "make up"                "Start core rAthena services (detached)"
	@printf "  %-28s %s\n" "make up-traefik"        "Start core services with Traefik"
	@printf "  %-28s %s\n" "make up-fluxcp"         "Start core services with Traefik and FluxCP"
	@printf "  %-28s %s\n" "make up-local"          "Start core services using local rAthena images"
	@printf "  %-28s %s\n" "make up-local-traefik"  "Start local rAthena services with Traefik"
	@printf "  %-28s %s\n" "make up-local-fluxcp"   "Start local rAthena and FluxCP images with Traefik"
	@printf "  %-28s %s\n" "make init-local"        "Initialize and start using local rAthena images"
	@printf "  %-28s %s\n" "make init-local-fluxcp" "Initialize local images and FluxCP"
	@printf "  %-28s %s\n" "make init-fluxcp"      "Start FluxCP and initialize its database"
	@printf "  %-28s %s\n" "make run"               "Start core services and show logs (Ctrl+C to stop)"
	@printf "  %-28s %s\n" "make down"              "Stop all services and remove containers"
	@printf "  %-28s %s\n" "make logs"              "Show logs from all services"
	@printf "  %-28s %s\n" "make follow"            "Show logs and follow (streaming)"
	@printf "  %-28s %s\n" "make clean"             "Remove generated files (logs, SQL)"
	@printf "  %-28s %s\n" "make help"              "Show this help message"

# Initialize project: build images and extract SQL files
init: init-env build extract-sql init-sql-override init-db up
	@echo "Initialization complete! rAthena services are up."

# Initialize using locally built rAthena images
init-local: init-env build-local extract-sql-local init-sql-override init-db up-local
	@echo "Initialization complete! rAthena services are up using local images."

# Initialize and start FluxCP using locally built images
init-local-fluxcp: init-env build-local-fluxcp extract-sql-local init-sql-override init-db up-local-fluxcp
	@echo "Initializing FluxCP database..."
	@./scripts/init-fluxcp.sh

# Reset everything: clean, stop services, and reinitialize
reset: clean init
	@echo "Reset complete! Run 'make up' to start fresh services."

# Initialize .env with defaults if missing
init-env:
	@echo "Initializing .env file..."
	@./scripts/init-env.sh

# Pull Docker images from registry
build:
	@echo "Pulling Docker images from registry..."
	docker compose pull


# Extract SQL files from the built image
extract-sql:
	@echo "Extracting SQL initialization files..."
	@./scripts/extract-sql.sh

# Extract SQL files from the locally built rAthena utility image
extract-sql-local:
	@echo "Extracting SQL initialization files from local rAthena image..."
	@RATHENA_SQL_IMAGE=rathena:all ./scripts/extract-sql.sh

# Create final override SQL to update default account based on .env
init-sql-override:
	@echo "Generating SQL override ..."
	@./scripts/init-sql-override.sh

# Initialize database with SQL files
init-db:
	@echo "Initializing database..."
	@./scripts/init-db.sh

# Initialize FluxCP database
init-fluxcp:
	@echo "Initializing FluxCP database..."
	@$(MAKE) up-fluxcp
	@./scripts/init-fluxcp.sh

# Start services (detached)
up:
	@echo "Starting rAthena services..."
	docker compose up --detach

# Start services with Traefik
up-traefik:
	@echo "Starting rAthena services with Traefik..."
	docker compose -f docker-compose.yml -f docker-compose.traefik.yml up --detach

# Start services with Traefik and FluxCP
up-fluxcp:
	@echo "Starting rAthena services with Traefik and FluxCP..."
	docker compose -f docker-compose.yml -f docker-compose.traefik.yml -f docker-compose.fluxcp.yml up --detach

# Start services using local rAthena images
up-local:
	@echo "Starting rAthena services with local images..."
	docker compose -f docker-compose.yml -f docker-compose.local.yml up --detach

# Start local rAthena services with Traefik
up-local-traefik:
	@echo "Starting local rAthena services with Traefik..."
	docker compose -f docker-compose.yml -f docker-compose.local.yml -f docker-compose.traefik.yml up --detach

# Start local rAthena and FluxCP services with Traefik
up-local-fluxcp:
	@echo "Starting local rAthena and FluxCP services with Traefik..."
	docker compose -f docker-compose.yml -f docker-compose.local.yml -f docker-compose.traefik.yml -f docker-compose.fluxcp.yml -f docker-compose.fluxcp.local.yml up --detach

# Start services (foreground) and show logs
run:
	@echo "Starting rAthena services (foreground)..."
	docker compose up

# Stop services
down:
	@echo "Stopping rAthena services..."
	docker compose -f docker-compose.yml -f docker-compose.traefik.yml -f docker-compose.fluxcp.yml down --remove-orphans

# Show logs
logs:
	@echo "Showing logs from all services..."
	docker compose logs --tail=100
# Show logs

follow:
	@echo "Showing logs from all services..."
	docker compose logs --follow --tail=10

# Clean generated files, and containers/volumes
clean: down
	@echo "Cleaning generated files..."
	@./scripts/clean.sh