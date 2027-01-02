# UnSpot — веб-превью Flutter-приложения

Веб-сборка пользовательского приложения UnSpot на Flutter (`unspot-x/user-app-flutter`).
Сайт: https://unspot-x.github.io/user-app-flutter-hosting/ (GitHub Pages, ветка `main`, корень).

Это проверочная сборка, не релиз. В репозитории только готовые статические файлы
(`flutter build web`) и скрипт публикации; исходный код — в приватном
`unspot-x/user-app-flutter`. Новые коммиты в исходный репозиторий сайт сами не
обновляют: публикация — это коммит со свежей сборкой в `main` этого репозитория.

## Что внутри

- Выбор компании, вход по паролю, обновление токена, оболочка с вкладками и меню «Ещё».
- «Мои бронирования» (неделя, карточка брони, действия) — открываются из «Ещё».
- Остальные разделы — заглушки «Раздел переносится».
- Вне превью: SSO, 2FA, календари, веб-разделы внутри приложения.

Сейчас собирается ветка `claude/project-thread-7hu4fa` исходного репозитория: это
черновые PR #2 (вход) и #3 (бронирования), сведённые вместе, потому что в `main`
кода ещё нет. После слияния PR сборку надо переключить на `main`.

## Как войти

Компания: `codex-test.unspot.ru` (тестовый стенд, который принимает запросы с
`unspot-x.github.io`). Учётные данные в репозитории не хранятся.

## Настройка

`assets/assets/config/config.json` — конфигурация развёртывания. Её можно править
прямо здесь, без пересборки; скрипт публикации её сохраняет.

GitHub Pages не отдаёт `index.html` на вложенные пути, поэтому на неизвестный адрес отвечает
`404.html`: он передаёт маршрут своей сборке (корневой или `pr-<номер>/`) как `#/<маршрут>`.
Прямые ссылки и обновление страницы открываются и с адресами без `#`, и со старыми `#/`.
Сервер со своим доменом может просто отдавать `index.html` на все пути, `404.html` там не нужен.

## Как опубликовать новую сборку

Нужен Flutter 3.50.1 (`flutter --version`).

```bash
git -C ../user-app-flutter checkout <ветка или SHA>
tools/publish.sh ../user-app-flutter            # для своего домена: tools/publish.sh ../user-app-flutter /
git add -A && git commit -m "chore: publish <ветка> <sha>" && git push origin main
```

Pages обновляется через 1–2 минуты после пуша.

## Превью pull request'ов

Перед слиянием PR его сборку можно выложить в папку `pr-<номер>/`:
https://unspot-x.github.io/user-app-flutter-hosting/pr-<номер>/ . Корневая сборка (main) при этом
не меняется. Конфигурация стенда берётся из корневой.

```bash
git -C ../user-app-flutter fetch origin pull/<номер>/head && git -C ../user-app-flutter checkout --detach FETCH_HEAD
tools/publish-pr.sh <номер> ../user-app-flutter
git add -A pr-<номер> && git commit -m "chore: preview PR #<номер> <sha>" && git push origin main
```

`tools/prune-prs.sh` удаляет папки закрытых и слитых PR. `tools/publish.sh` папки `pr-*` не трогает.

<!-- unspot-publication:start -->
Источник: `unspot-x/user-app-flutter`, ветка `main`, SHA `fbfebc03d92948cbe3160d9725ffa51db75dd298`.
Собрано: 2027-01-02.
<!-- unspot-publication:end -->
