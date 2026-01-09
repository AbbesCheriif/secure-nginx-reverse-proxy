IMAGE_NAME=secure-nginx-proxy-nginx

.PHONY: build up down scan bench check-headers

build:
	docker compose build

up:
	docker compose up --build -d

down:
	docker compose down

scan:
	trivy image --exit-code 1 --severity HIGH,CRITICAL $(IMAGE_NAME)

bench:
	bash scripts/bench.sh

check-headers:
	bash scripts/check-headers.sh
