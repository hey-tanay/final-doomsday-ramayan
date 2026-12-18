.PHONY: test docker-build docker-run compose-up compose-down
test:
	cd app && npm ci && npm test
docker-build:
	docker build -t employee-app:v1 ./app
docker-run:
	docker run --rm -p 3000:3000 employee-app:v1
compose-up:
	docker compose up --build
compose-down:
	docker compose down -v
