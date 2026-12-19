# agents

Мои плагины для Claude Code и Codex. Репозиторий — маркетплейс сразу для обоих:

- `.claude-plugin/marketplace.json` — для Claude Code;
- `.agents/plugins/marketplace.json` — для Codex.

Каждый плагин лежит в `plugins/<имя>/` со своими манифестами
(`.claude-plugin/plugin.json`, `.codex-plugin/plugin.json`). Cursor берёт
плагины и настройки Claude Code, отдельно его не поддерживаем.

| Плагин | Что делает |
|---|---|
| [agent-status](plugins/agent-status) | Состояние агента (работает, ждёт вас, закончил) в табах tmux и пикер агентов |
| [acommit](plugins/acommit) | `/acommit`: коммиты в стиле истории репозитория, с разбиением на логические части |

## Установка

Claude Code:

```sh
claude plugin marketplace add <путь-или-git-url>
claude plugin install agent-status@agents
claude plugin install acommit@agents
```

Codex:

```sh
codex plugin marketplace add <путь-или-git-url>
codex plugin add agent-status@agents
codex plugin add acommit@agents
```

## Новый плагин

1. `plugins/<имя>/` с `.claude-plugin/plugin.json` и `.codex-plugin/plugin.json`
   (одинаковые `name` и `version`).
2. Строка в `plugins` обоих маркетплейсов.
3. `claude plugin validate .` и `claude plugin validate plugins/<имя>`.

Claude и Codex кешируют плагин по версии: после изменений поднимайте `version`
в обоих манифестах, иначе обновление не подтянется.
