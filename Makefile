COMPOSE ?= docker compose

.PHONY: build up down logs config tls-up mail-up

build:
	$(COMPOSE) build

up:
	$(COMPOSE) up --build --wait

down:
	$(COMPOSE) down

logs:
	$(COMPOSE) logs -f

config:
	$(COMPOSE) config --quiet
	$(COMPOSE) -f compose.yaml -f compose.tls.yaml config --quiet
	$(COMPOSE) -f compose.yaml -f compose.mailpit.yaml config --quiet
	$(COMPOSE) -f compose.yaml -f compose.mailhog.yaml config --quiet

tls-up:
	$(COMPOSE) -f compose.yaml -f compose.tls.yaml up --build --wait

mail-up:
	$(COMPOSE) -f compose.yaml -f compose.mailpit.yaml up --build --wait
