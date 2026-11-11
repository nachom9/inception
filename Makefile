COMPOSE = docker compose -f srcs/docker-compose.yml
DATA_DIR = /home/imelero-/data

all: prepare
	$(COMPOSE) up -d --build

prepare:
	mkdir -p $(DATA_DIR)/mariadb
	mkdir -p $(DATA_DIR)/wordpress

build:
	$(COMPOSE) build

up: prepare
	$(COMPOSE) up -d

down:
	$(COMPOSE) down

clean:
	$(COMPOSE) down --volumes

logs:
	$(COMPOSE) logs

re: down prepare
	$(COMPOSE) up -d --build

.PHONY: all prepare build up down clean logs re
