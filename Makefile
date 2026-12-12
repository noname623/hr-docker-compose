COMPOSE ?= docker compose
BASE = $(COMPOSE) -f compose.yaml

.PHONY: build up down logs config tls-up mail-up

build:
	$(BASE) build

up:
	$(BASE) up --build --wait

down:
	$(BASE) down

logs:
	$(BASE) logs -f

config:
	$(BASE) config --quiet
	$(BASE) -f compose.tls.yaml config --quiet
	$(BASE) -f compose.mailpit.yaml config --quiet
	$(BASE) -f compose.mailhog.yaml config --quiet

tls-up:
	$(BASE) -f compose.tls.yaml up --build --wait

mail-up:
	$(BASE) -f compose.mailpit.yaml up --build --wait
