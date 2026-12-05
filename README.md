# Fortune Pies

Учебное API на Rust, Axum и SQLx. Запрос `GET /pie` возвращает случайное предсказание из
PostgreSQL с полями `id`, `prediction`, `created_at` и `category`.

## Локальный запуск

Нужны Nix, devenv 2.3+ и GPG-ключ для учебного хранилища. Внутри `devenv shell`
подготовьте секреты и запустите только PostgreSQL.

```sh
pass init "$GPG_RECIPIENT"
secretspec set PGPASSWORD --profile development
devenv up -d postgres
```

Узнайте путь к административному сокету командой
`devenv eval services.postgres.settings.unix_socket_directories`. Подключитесь через
этот сокет и задайте роли `pies` тот же пароль через `\password` в psql.

```sh
psql -h /путь/к/сокету -p "$PGPORT" -d postgres
```

```text
\password pies
```

После подготовки роли перезапустите devenv с полным набором процессов.

```sh
devenv down
devenv up -d
xh --ignore-stdin GET "$API_URL/pie"
```

При запуске PostgreSQL проходит проверку готовности, затем `app:migrate` применяет
миграции и стартует API. PostgreSQL и HTTP получают свободные порты, а Portless выдаёт
каждому клону собственный адрес `.localhost`. Если на Linux порт 80 требует права
администратора, используйте `DEVENV_PROXY_LISTEN=127.0.0.1:8080 devenv up -d` и URL с
портом из журнала.

Для staging в отдельном клоне запустите `devenv --profile staging up -d postgres`.
Сохраните отдельный пароль через `secretspec set PGPASSWORD --profile staging`. Узнайте
сокет и порт командой
`devenv --profile staging eval services.postgres.settings.unix_socket_directories env.PGPORT`.
Через этот сокет создайте роль `CREATE ROLE pies_staging LOGIN IN ROLE pies;` и задайте
ей сохранённый пароль командой `\password pies_staging`. Затем выполните
`devenv --profile staging down` и `devenv --profile staging up -d`.

В Zsh для автоматической активации добавьте `eval "$(direnv hook zsh)"` в `~/.zshrc`,
затем выполните `direnv allow` в корне проекта.

## Бэкап и восстановление

Из dev shell, где уже заданы `PGHOST` и `PGPORT`:

```sh
export GPG_RECIPIENT
PGUSER=pies PGDATABASE=pies secretspec run --profile development -- \
  scripts/db-backup.sh backups/fortune-pies.sql.zst.gpg
```

Создайте отдельную учебную базу восстановления. В shell с настроенным административным
подключением через Unix-сокет:

```sh
set -o pipefail
gpg --decrypt backups/fortune-pies.sql.zst.gpg |
  zstd --decompress |
  psql -X --set ON_ERROR_STOP=on --dbname "$RESTORE_DB"
```

Каталог `backups/` исключён из Git. Расширение `pass fzf` устанавливается в личное
хранилище, например в `~/.password-store/.extensions/fzf.bash`.

## Проверки

```sh
fmt
chk
prek install
prek run --all-files
```

Хук `pre-commit` запускает `chk`, а `commit-msg` проверяет формат сообщения через
`convco`.

SQLx проверяет запрос по закоммиченным метаданным `.sqlx/`. Локально без БД используйте
`SQLX_OFFLINE=true devenv shell -- chk` и
`SQLX_OFFLINE=true devenv shell -- cargo test --locked`. GitHub Actions запускает эти
проверки на каждом push и pull request.

После изменения SQL-запроса или схемы примените миграции к учебной БД и обновите
метаданные командой
`secretspec run --profile development -- cargo sqlx prepare -- --all-targets`.
SecretSpec подставляет пароль в процессы приложения и миграций при запуске.
