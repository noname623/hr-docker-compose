# hr-account

Кадровый кабинет на React, Jmix 2.8.5 и PostgreSQL.

## Первый запуск

Нужны Git и Docker с Compose v2 для Linux-контейнеров. На Windows и macOS можно использовать Docker Desktop, на Linux — Docker Engine с плагином Compose. Для первой сборки нужен доступ к репозиториям проекта, Docker Hub, Gradle Plugin Portal, Maven Central, репозиторию Jmix и npm.

Клонируйте репозиторий с подмодулями и перейдите в каталог проекта.

```sh
git clone --recurse-submodules <URL-репозитория> hr-docker-compose
cd hr-docker-compose
docker compose up --build --wait
```

Если каталог уже клонирован, сначала выполните `git submodule update --init --recursive` из корня проекта. Для подмодулей используются права доступа к соответствующим репозиториям.

В PowerShell команда `./build.ps1` сама загружает отсутствующие подмодули перед сборкой. После успешной сборки выполните `docker compose up --wait`.

Compose скачивает образы и собирает JAR и фронтенд внутри Docker. Java, Gradle, Node.js и npm на хосте не требуются. Базовые сервисы рассчитаны на Linux-контейнеры amd64 и arm64.

- Кадровый кабинет доступен на [127.0.0.1:8080](http://127.0.0.1:8080/). Фронтенд обращается к Jmix через `/rest`. Вход выполняется по имени пользователя и паролю из Jmix. Доступ к разделам определяется ролями учётной записи. [Настройка входа](ht-account-front/README.md).
- pgAdmin доступен на [127.0.0.1:5050](http://127.0.0.1:5050/). При первом запуске с новым томом pgAdmin логин — `admin@example.com`, пароль — `hr-local-pgadmin`. Эти значения работают сразу после клонирования. Свои данные можно задать в `.env` до первого запуска. Для подключения к базе используйте хост `db`, порт `5432`, пользователя `postgres` и пароль `hr-local-db`.
- PostgreSQL, данные pgAdmin и файловое хранилище используют тома Docker.

Для собственных настроек скопируйте `.env.example` в `.env` и заполните нужные поля. Перед использованием вне локальной разработки задайте собственные пароли. Если том PostgreSQL уже создан, используйте его текущие учётные данные. Изменение `DB_PASSWORD` в `.env` не меняет пароль в существующей базе.

Команда `docker compose build` собирает образы отдельно, `docker compose ps` показывает состояние сервисов, а `docker compose logs -f backend` выводит журналы Jmix. Также доступны `make build` и `make up`.

## HTTPS

Для HTTPS подготовьте файлы сертификата и ключа, указанные в [конфигурации Nginx](ht-account-front/nginx-tls.conf), и разместите их в `tls/`. Файл `auth-config.json` в корне проекта задаёт настройки браузерной авторизации. Для встроенной авторизации Jmix достаточно содержимого `{}`. Укажите внешний адрес в `HR_PUBLIC_ORIGIN`, например `https://hr.example.org`, и используйте Compose v2.24.4 или новее.

```sh
docker compose -f compose.yaml -f compose.tls.yaml up --build --wait
```

Для браузерного входа Compose регистрирует публичный OAuth-клиент `hr-spa` с PKCE. OAuth-сеансы хранятся в памяти контейнера Jmix и сбрасываются при его перезапуске.

## Локальная почта

```sh
docker compose -f compose.yaml -f compose.mailpit.yaml up --build --wait
```

Письма доступны в [Mailpit](http://127.0.0.1:8025/). Интервал обработки очереди задаётся через `SMTP_POLL_SECONDS`. Для MailHog используйте `compose.mailhog.yaml`. Его образ рассчитан на amd64, поэтому на arm64 требуется эмуляция.

Для корпоративного шлюза в базовой конфигурации используются `SMTP_ENABLED`, `SMTP_HOST`, `SMTP_PORT` и `SMTP_FROM`. При необходимости дополнительно задайте `SMTP_AUTH`, `SMTP_USER`, `SMTP_PASSWORD` и подходящий режим TLS.

## Остановка

Выполните `docker compose down` с теми же файлами Compose, которые использовали для запуска.
