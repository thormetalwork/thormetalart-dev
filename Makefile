.PHONY: up down restart logs logs-wp logs-mysql build status backup restore clean \
	test test-all test-e2e test-lead test-docker \
       lint lint-php lint-js lint-format lint-phpcs lint-phpstan \
       format fix shell-wp shell-mysql

# ── Stack Management ─────────────────────────────────────────────
up:
	docker compose up -d

down:
	docker compose down

restart:
	docker compose down && docker compose up -d

build:
	docker compose build --no-cache && docker compose up -d

logs:
	docker compose logs -f --tail=100

logs-wp:
	docker compose logs -f --tail=100 wordpress

logs-mysql:
	docker compose logs -f --tail=100 mysql

status:
	docker compose ps

backup:
	bash scripts/backup-database.sh

restore:
	@echo 'Uso: bash scripts/restore-database.sh archivo.sql.gz'

clean:
	docker compose down -v --remove-orphans

shell-wp:
	docker exec -it tma_dev_wordpress bash

shell-mysql:
	docker exec -it tma_dev_mysql mysql -u root -p

# ── Testing ──────────────────────────────────────────────────────
test:
	bash scripts/test-connections.sh

test-all:
	bash scripts/run-all-tests.sh all

test-e2e:
	npm run test:e2e

test-docker:
	bash scripts/run-all-tests.sh docker

test-lead:
	bash scripts/run-all-tests.sh lead

# ── Linting & Static Analysis ───────────────────────────────────
lint: lint-php lint-js lint-phpcs
	@echo "✅ All linting passed"

lint-php:
	@echo "▸ PHP Syntax Check..."
	@find data/wordpress/wp-content/mu-plugins data/wordpress/wp-content/themes/thormetalart -name '*.php' -print0 | xargs -0 -r -n1 php -l

lint-js:
	@echo "▸ ESLint..."
	@npm run lint

lint-format:
	@echo "▸ Prettier Check..."
	@npm run format:check

lint-phpcs:
	@echo "▸ PHPCS WordPress Standards..."
	@vendor/bin/phpcs --standard=.phpcs.xml --report=summary

lint-phpstan:
	@echo "▸ PHPStan Static Analysis..."
	@vendor/bin/phpstan analyse --configuration=phpstan.neon --no-progress

# ── Auto-fix ─────────────────────────────────────────────────────
format:
	@echo "▸ Prettier Fix..."
	@npm run format

fix: format
	@echo "▸ ESLint Fix..."
	@npm run lint:fix
	@echo "▸ PHPCBF Fix..."
	@vendor/bin/phpcbf --standard=.phpcs.xml || true
