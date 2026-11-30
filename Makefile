ci:
	@docker compose -p blog-test -f docker-compose.yml up --abort-on-container-exit --exit-code-from app; \
	status=$$?; \
	docker compose -p blog-test -f docker-compose.yml down -v; \
	exit $$status