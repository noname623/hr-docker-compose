COMPOSE ?= docker compose

.PHONY: build up down logs config tls-up mail-up

build:
	pwsh -NoProfile -File ./build.ps1

up: build
	$(COMPOSE) up --no-build --pull never -d

down:
	$(COMPOSE) down

logs:
	$(COMPOSE) logs -f

config:
	$(COMPOSE) config --quiet
	$(COMPOSE) -f compose.yaml -f compose.tls.yaml config --quiet
	$(COMPOSE) -f compose.yaml -f compose.mailpit.yaml config --quiet
	$(COMPOSE) -f compose.yaml -f compose.mailhog.yaml config --quiet

tls-up: build
	$(COMPOSE) -f compose.yaml -f compose.tls.yaml up --no-build --pull never -d

mail-up: build
	$(COMPOSE) -f compose.yaml -f compose.mailhog.yaml up --no-build --pull never -d
