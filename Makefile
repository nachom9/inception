COMPOSE = docker compose -f srcs/docker-compose.yaml

all:
	$(COMPOSE) up -d --build

build:
	$(COMPOSE) build

up:
	$(COMPOSE) up -d

down:
	$(COMPOSE) down

clean:
	$(COMPOSE) down --volumes

logs:
	$(COMPOSE) logs

re:
	$(COMPOSE) down
	$(COMPOSE) up -d --build

.PHONY: all build up down clean logs re
