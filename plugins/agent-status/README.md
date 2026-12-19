# agent-status

Показывает в tmux, что делают агенты (Claude Code, Codex): маркер в табе,
пикер всех агентов и переход к тому, кто ждёт вас. Идея — инбокс Zellij 0.46,
но данные приходят из хуков агентов: в tmux их собственный протокол (OSC 7501)
не работает.

Две части:

- **Хуки агента** (`hooks/`, `bin/agent-state`) пишут состояние в опции панели
  tmux, в которой агент запущен. Вне tmux ничего не делают.
- **tmux-плагин** (`tmux/`) читает эти опции: маркер, пикер, сброс «просмотрено».

## Состояния

| Состояние | Claude Code | Codex |
|---|---|---|
| `working` | `UserPromptSubmit`, `PostToolUse(Failure)` | `UserPromptSubmit`, `PostToolUse` |
| `blocked` — ждёт вас | `Notification` (`permission_prompt`, `elicitation_dialog`) | `PermissionRequest` |
| `done` | `Stop` | `Stop` |
| `error` | `StopFailure` | — |
| `idle` | `SessionStart`, `Interrupt` | `SessionStart`, `Interrupt` |
| (снимается) | `SessionEnd` | `SessionEnd` |

Опции панели: `@agent_state`, `@agent_app` (`claude`/`codex`),
`@agent_since` (epoch последней смены состояния).

`done` и `error` значат «есть что посмотреть»: они становятся `idle`, когда
панель оказывается на экране (смена панели, окна, сессии или фокус терминала),
и сразу пишутся как `idle`, если ход закончился у вас на глазах.

## tmux

```tmux
run-shell /path/to/plugins/agent-status/tmux/agent-status.tmux
# маркер — после имени окна
setw -g window-status-format '#I #W#{E:@agent-status-marker}'
setw -g window-status-current-format '#I #W#{E:@agent-status-marker}'
```

| Клавиша | Что делает |
|---|---|
| `prefix a` | пикер: fzf в popup, сверху кто ждёт вас, превью — экран панели |
| `prefix A` | к агенту, который ждёт вас больше всех (blocked → error → done) |

Опции (ставить до `run-shell`):

| Опция | По умолчанию |
|---|---|
| `@agent-status-picker-key` | `a` |
| `@agent-status-next-key` | `A` |
| `@agent-status-blocked-icon` | ` #[fg=yellow]●` |
| `@agent-status-error-icon` | ` #[fg=red]●` |
| `@agent-status-done-icon` | ` #[fg=green]●` |
| `@agent-status-working-icon` | ` ○` |

Значки — форматы tmux, без запятых. Нужны `fzf` и `focus-events on` (без него
нельзя понять, смотрите ли вы на экран, и законченный ход всегда будет `done`).

## Codex

Хуки плагинов Codex запускаются только после ревью: один раз откройте `/hooks`
в Codex и доверьте хуки `agent-status`. После изменения хуков — снова.
