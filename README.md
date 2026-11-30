# Упаковка в Docker Compose

[![hexlet-check](https://github.com/otfantik/devops-engineer-from-scratch-project-74/actions/workflows/hexlet-check.yml/badge.svg)](https://github.com/otfantik/devops-engineer-from-scratch-project-74/actions)
![CI/CD](https://github.com/otfantik/devops-engineer-from-scratch-project-74/actions/workflows/push.yml/badge.svg)

Автоматизация развертывания и обновления локального окружения с помощью Docker Compose, Github Actions (CI), Makefile

Учебный проект Хекслета: https://ru.hexlet.io/programs/devops-engineer-from-scratch
Как это должно работать: https://asciinema.org/a/zVrFYtslVReMsTyqEEetdWUY5

## Стек

- Node.js 26
- Fastify (веб-фреймворк)
- PostgreSQL 18 (база данных)
- Caddy 2 (reverse proxy, HTTPS, компрессия)
- Docker Compose v2
- GitHub Actions (CI/CD)
- Makefile (удобные команды)
- pnpm (пакетный менеджер)

## Установка

```
git clone https://github.com/otfantik/devops-engineer-from-scratch-project-74.git
cd devops-engineer-from-scratch-project-74
```
### Скопируйте шаблон переменных окружения и при необходимости отредактируйте значения:

```
cp .env.example .env
```
# отредактируйте .env: замените CHANGE_ME на пароль (например, password)
# DATABASE_PASSWORD и POSTGRES_PASSWORD должны совпадать
.env не коммитится (см. .gitignore). В нём — параметры подключения к PostgreSQL.
Если .env не создан, Docker Compose использует значения по умолчанию из docker-compose.yml (переменные вида ${VAR:-default}).
## Использование

Запустить приложение (dev-режим, с горячей перезагрузкой, PostgreSQL и Caddy):

```
docker compose up
```
Откройте в браузере:

https://localhost — приложение через Caddy (HTTPS, самоподписанный сертификат — принять предупреждение).
http://localhost:8080 — приложение напрямую (без Caddy).
Проверить, что Caddy перенаправляет HTTP на HTTPS:

```
curl -I http://localhost
```
Должно быть:
``` 
HTTP/1.1 308 Permanent Redirect
Location: https://localhost/
```
Остановить окружение:

```
docker compose down
```
Остановить и удалить данные (тома PostgreSQL):

```
docker compose down -v
```
### Полезные команды Makefile

```
make ci          # запустить тесты в изолированном проекте Compose (не трогает dev-данные)
make compose-up  # docker compose up
make compose-down # docker compose down
```
## Тесты

Тесты запускаются в отдельном проекте Compose (-p blog-test), поэтому не затрагивают данные разработки. После прогона ресурсы тестового проекта удаляются (down -v).

```
make ci
echo $?   # 0 — тесты прошли, не 0 — упали
```
## База данных

PostgreSQL запускается как сервис db в docker-compose.yml. Данные хранятся в именованном томе pgdata и переживают пересоздание контейнеров (docker compose down без -v). Команда docker compose down -v удаляет том и очищает данные.

Проверить содержимое базы:

```
docker compose exec db psql -U postgres -c 'SELECT title FROM articles'
```
## Docker Hub

Образ приложения публикуется на Docker Hub:

Имя образа: otfantik/devops-engineer-from-scratch-project-74
Теги: latest и (полный SHA коммита, github.sha)
Узнать, из какого коммита собран образ:

```
docker buildx imagetools inspect otfantik/devops-engineer-from-scratch-project-74:<commit-sha>
```
Digest из сводки успешного запуска GitHub Actions (Summary) совпадает с Digest в выводе imagetools inspect.

## CI/CD

Workflow .github/workflows/push.yml на каждый push:

Прогоняет тесты через Docker Compose (make ci). Если тесты падают — workflow останавливается, образ не пушится.
Собирает production-образ (Dockerfile.production).
Пушит на Docker Hub с тегами latest и (полный SHA коммита, github.sha).
Пишет digest образа в Summary запуска.

<details>
<summary>Автоматические тесты Хекслета</summary>

Тесты запускаются на каждый коммит. За запуск отвечает файл `.github/workflows/hexlet-check.yml` — не удаляйте и не переименовывайте ни его, ни репозиторий.

</details>

## О Хекслете

[Хекслет](https://ru.hexlet.io/) — школа программирования: авторские программы обучения с практикой, поддержкой наставников и реальными проектами, которые остаются в резюме. Этот репозиторий — один из таких проектов.
