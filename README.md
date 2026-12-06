# hr-account

Кадровый кабинет на React, Jmix 2.8.5 и PostgreSQL. Команды запуска выполняются из `D:\hr-docker-compose`.

## Сборка и запуск

При клонировании используйте `git clone --recurse-submodules <URL репозитория>`, чтобы получить бэкенд и фронтенд. Для уже клонированной папки выполните `git submodule update --init --recursive`.

На машине без локального кеша Gradle Wrapper и npm скачивают зависимости при первой сборке. Создайте `.env` по примеру `.env.example`.


Запустите Docker Desktop в режиме Linux-контейнеров. В `.env` задайте `DB_PASSWORD` и `PGADMIN_PASSWORD`. Имя базы по умолчанию — `hr-account`, пользователь — `postgres`.

```powershell
pwsh -NoProfile -File ./build.ps1
docker --context desktop-linux compose up -d --no-build --pull never --wait
docker --context desktop-linux compose ps
```

Сборка использует Java 17 и локальные кеши Gradle и npm. Compose подключает `hr-account/build/libs/hr-account-0.0.1-SNAPSHOT.jar` и `ht-account-front/dist`. Для запуска нужны локальные образы PostgreSQL, pgAdmin, Java 17 и Nginx. Compose использует локальные образы `hr-absence-backend:latest` и `hr-absence-web:latest` для Java и Nginx, а приложение берёт из новой сборки. Другие имена образов можно задать в `.env` через `HR_JAVA_IMAGE` и `HR_NGINX_IMAGE`.

- Кадровый кабинет доступен на [localhost:8080](http://127.0.0.1:8080/). Фронтенд обращается к Jmix через `/rest`. Вход выполняется по имени пользователя и паролю из Jmix. Доступ к разделам определяется ролями учётной записи. [Настройка входа](ht-account-front/README.md).
- pgAdmin доступен на [localhost:5050](http://127.0.0.1:5050/). Для подключения к базе используйте сервер `db`, порт `5432` и пароль из `DB_PASSWORD`.
- PostgreSQL, данные pgAdmin и файловое хранилище используют тома Docker.

Для браузерного входа Compose регистрирует публичный OAuth-клиент `hr-spa` с PKCE. При запуске за HTTPS задайте внешний адрес в `HR_PUBLIC_ORIGIN`, например `https://hr.example.org`. OAuth-сеансы хранятся в памяти контейнера Jmix и сбрасываются при его перезапуске.

Команды `make build` и `make up` предназначены для сборки и запуска из этого каталога. Журналы бэкенда доступны через `docker compose logs -f backend`.

## Локальная почта

Для тестовой доставки через локальный образ MailHog запустите:

```powershell
docker --context desktop-linux compose -f compose.yaml -f compose.mailhog.yaml up -d --no-build --pull never --wait
```

Письма появятся в [MailHog](http://127.0.0.1:8025/). Интервал обработки очереди задаётся через `SMTP_POLL_SECONDS`. Если уже есть образ Mailpit, можно использовать `compose.mailpit.yaml` и при необходимости задать `HR_MAILPIT_IMAGE`.

Для корпоративного шлюза в базовой конфигурации используются `SMTP_ENABLED`, `SMTP_HOST`, `SMTP_PORT` и `SMTP_FROM`. При необходимости дополнительно задайте `SMTP_AUTH`, `SMTP_USER`, `SMTP_PASSWORD` и подходящий режим TLS.

## Остановка

Выполните `docker compose down` с теми же файлами Compose, которые использовали для запуска.
