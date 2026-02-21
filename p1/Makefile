NAME_HOST=redarnet_host
NAME_ROUTER=redarnet_router

all: build

build: build-host build-router

build-host:
	docker build -t $(NAME_HOST) ./host

build-router:
	docker build -t $(NAME_ROUTER) ./router

clean:
	docker rmi -f $(NAME_HOST) $(NAME_ROUTER) 2>/dev/null || true

re: clean build

.PHONY: all build build-host build-router clean re
