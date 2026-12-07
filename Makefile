NAME		= inception
COMPOSE		= docker compose -f srcs/docker-compose.yml
DATA_DIR	= /home/$(USER)/data

all: up

up:
	@mkdir -p $(DATA_DIR)/mariadb $(DATA_DIR)/wordpress
	@$(COMPOSE) up -d --build --remove-orphans

down:
	@$(COMPOSE) down

stop:
	@$(COMPOSE) stop

start:
	@$(COMPOSE) start

clean:
	-@docker stop $$(docker ps -qa) 2>/dev/null
	-@docker rm $$(docker ps -qa) 2>/dev/null
	-@docker rmi -f $$(docker images -qa) 2>/dev/null
	-@docker volume rm $$(docker volume ls -q) 2>/dev/null
	-@docker network rm $$(docker network ls --filter "type=custom" -q) 2>/dev/null
	@sudo rm -rf $(DATA_DIR)/mariadb/* $(DATA_DIR)/wordpress/*

fclean: clean

re: fclean all

.PHONY: all up down stop start clean fclean re