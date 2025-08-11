.PHONY: mock up down clean release-holds

mock:
	npm i -g @stoplight/prism-cli || true
	prism mock --config .prism.yml openapi.yaml

up:
	docker compose -f docker-compose.mock.yml up --build

down:
	docker compose -f docker-compose.mock.yml down

release-holds:
	psql $$DATABASE_URL -c "SELECT release_expired_holds();"