# Arch Loop

**Версия workflow: 3.1.0** — [VERSION](VERSION) · [CHANGELOG](CHANGELOG.md).

Навыки для агентов, которые запускают архитектурно-осмысленный цикл улучшения репозитория: review -> plan -> fix -> verify -> learn.

Это не “ещё один code review prompt”. Это state machine поверх Superpowers и arch-rules, чтобы агент не просто нашёл проблемы, а разумно выбрал, что чинить, что только логировать, что блокировать, и как не потерять уроки между циклами.

## Зачем Это Нужно

Когда проект развивается через агентов, легко получить странное состояние:

- код вроде работает;
- тесты иногда зелёные;
- агент уверенно говорит, что всё нормально;
- но непонятно, где архитектурные границы, какие риски остались и почему конкретные правки были сделаны.

`arch-loop` закрывает работу:

> Я хочу дать агенту репозиторий и попросить его улучшать код не хаотично, а по циклу: сначала понять контекст и правила, потом найти реальные проблемы, потом спланировать bounded fixes, потом починить только разумное, всё проверить и записать, что осталось.

Цель не в том, чтобы агент “причесал” весь проект. Цель в том, чтобы он двигался маленькими проверяемыми циклами и не превращал review в вкусовщину или бесконечный рефакторинг.

## Что Внутри

Пакет намеренно разбит на маленькие skills:

- `arch-improvement-loop` - тонкий orchestrator/state machine цикла.
- `arch-improvement-memory` - project-local память повторяющихся уроков.
- `arch-improvement-orientation` - поиск настоящего repo root, source of truth, active paths и test surface.
- `arch-improvement-legacy-discovery` - ограниченный поиск мёртвого кода и лишних зависимостей; отдельный read-only инструмент.
- `arch-improvement-scope-filter` - самостоятельная методика Парето и пяти шагов; обязательный вызов S5 перед финальным планом.
- `arch-improvement-review` - severity-ranked review с разделением `fix-now`, `log-only`, `blocked`.
- `arch-improvement-fix` - bounded repair через TDD и architecture gates.
- `arch-improvement-product-review` - независимое продуктовое ревью пользовательского сценария, ожиданий vs реальности и полноты UX/CLI состояний.
- `arch-improvement-ledger` - markdown-журнал findings, решений, правок, verification и residual risk.
- `arch-rules-context` — определение применимости выбранного baseline и Architecture Context Map.
- `arch-rules-slice-planning` — применение правил к плану и срезам.
- `arch-rules-implementation-review` — архитектурное ревью по применимым правилам.

Контекст использует смысловые условия применимости (`appliesWhen`) и тип знания (`kind`), когда они присутствуют в закреплённом каталоге. Для конкретной задачи формирует компактные представления решений, срезов, ограничений реализации и доказательств ревью. Эти представления ссылаются на один Architecture Context Map; правила остаются независимыми от стадий workflow.

Все 12 скиллов поставляются из одного репозитория. Context, Slice Planning и Implementation Review допускают самостоятельный вызов по своему контракту. Для полного цикла обязательна точка входа `arch-improvement-loop`.

Важный принцип: `arch-improvement-loop` не должен становиться god-skill. Он только управляет переходами state machine. Работу делают узкие skills.

## Что Считается Успешным Циклом

Хороший цикл даёт не “я посмотрел, стало лучше”, а набор проверяемых артефактов:

- найденный source of truth проекта;
- `Architecture Context Map`;
- список findings с severity;
- triage: `fix-now`, `log-only`, `blocked`;
- сохранённый Superpowers plan;
- red/green или другой честный verification для каждой правки;
- ledger section;
- memory update, если цикл нашёл повторяемый урок.

Если чего-то из этого нет, агент не должен заявлять, что цикл завершён.

## State Machine

Цикл работает как state machine:

| State | Смысл |
| --- | --- |
| S0 Bootstrap | repo root, source revision, existing changes, local instructions |
| S1 Memory Load | прочитать project-local memory |
| S2 Orientation | найти source of truth и предварительную Architecture Context Map |
| S3 Intent & Research | уточнить замысел, исследовать применимые вопросы, финализировать карту; approval по полномочиям проекта |
| S3a Legacy Discovery | до трёх кандидатов на удаление или явный SKIPPED/NOT_RUN |
| S4 Review | найти реальные defects и risks |
| S5 Triage & Scope Filter | Обязательный `arch-improvement-scope-filter`; Scope Decision; READY → S6; REVIEW_ONLY / NO_SELECTED_FIXES → S10; BLOCKED → S11 |
| S6 Plan Write | сохранить Superpowers plan |
| S7 Plan Review | критически проверить план до исполнения |
| S8 Execute Fix Slice | чинить только planned slices |
| S9 Verify Gate | свежая verification evidence (двухконтурный гейт: арх + продукт) |
| S10 Ledger Update | записать полный markdown trace |
| S11 Learn Gate | обновить memory или явно сказать `no durable lesson` |
| S12 Stop | короткий финальный отчёт |

### Двухконтурный Гейт Верификации (S9 Verify Gate)

В состоянии **S9 Verify Gate** оркестратор запускает двух параллельных независимых сабагентов:

1. **Архитектурный ревьюер** (`arch-rules-implementation-review`):
   - проверка архитектурных границ и композиционных корней;
   - соответствие baseline AP-правилам;
   - применимые архитектурные ограничения из Context Map;
   - детерминизм и изоляция тестов.
2. **Продуктовый ревьюер** (`arch-improvement-product-review`):
   - сквозная трассировка пользовательского сценария (User Journey): ввод → реакция → результат → ошибки;
   - сопоставление ожиданий пользователя/оператора с фактическим поведением;
   - проверка слепых зон: отсутствие «тихих проглатываний» ошибок, полнота UX/CLI-обратной связи;
   - закрытие всех состояний: пустые данные, отмена (Ctrl-C), фоновый режим, ошибки.

```text
                  ┌──────────────────────┐
                  │ S8 Execute Fix Slice │
                  └──────────┬───────────┘
                             │
                             ▼
                  ┌──────────────────────┐
                  │    S9 Verify Gate    │
                  └──────────┬───────────┘
                             │ (параллельный запуск)
               ┌─────────────┴─────────────┐
               ▼                           ▼
    ┌──────────────────────┐    ┌──────────────────────┐
    │     Архитектура      │    │       Продукт        │
    │  arch-rules-impl-    │    │   arch-improvement-  │
    │       review         │    │   product-review     │
    │                      │    │                      │
    │ • границы слоёв      │    │ • сквозной сценарий  │
    │ • AP-правила         │    │ • ожидания vs факт   │
    │ • бюджет строк       │    │ • blind spots UX/CLI │
    │ • детерминизм тестов │    │ • unhandled states   │
    └──────────┬───────────┘    └──────────┬───────────┘
               │                           │
               └─────────────┬─────────────┘
                             ▼
                    Оба VERDICT: PASS?
                            / \
                       ДА  /   \  НЕТ (FAIL)
                          /     \
                         ▼       ▼
              ┌─────────────┐   ┌──────────────────────┐
              │ S10 Ledger  │   │ S8 Fix / S6 Replan   │
              │   Update    │   │ (возврат на доработку│
              └─────────────┘   │  или triage/blocked) │
                                └──────────────────────┘
```

```mermaid
flowchart TD
    S8[S8 Execute Fix Slice] --> S9[S9 Verify Gate]
    subgraph S9_Parallel["Параллельный двухконтурный гейт"]
        direction LR
        Arch["Архитектурный ревьюер<br/>(arch-rules-implementation-review)<br/>• Границы слоев<br/>• AP-правила<br/>• Применимые критерии<br/>• Детерминизм тестов"]
        Prod["Продуктовый ревьюер<br/>(arch-improvement-product-review)<br/>• Сквозной User Journey<br/>• Ожидания vs Реальность<br/>• Слепые зоны UX/CLI<br/>• Необработанные состояния"]
    end
    S9 --> Arch
    S9 --> Prod
    Arch --> Gate{"Оба VERDICT: PASS?"}
    Prod --> Gate
    Gate -->|ДА| S10[S10 Ledger Update]
    Gate -->|НЕТ| Replan["S8 Fix / S6 Replan<br/>(возврат на доработку)"]
```

Гейт **S9** считается пройденным только тогда, когда **ОБА** ревьюера выдают `VERDICT: PASS`. Любые открытые замечания **P0, P1 или P2** дают `VERDICT: FAIL` и блокируют переход в S10 до их исправления. Только замечания P3 (стиль, косметика) могут быть залогированы как `log-only` без провала гейта.

Жёсткие правила:

- никаких code edits до сохранённого Superpowers plan;
- никакого plan без memory, orientation и Architecture Context Map;
- никаких fix вне плана, кроме минимального unblock verification, и это логируется;
- никакого перехода между состояниями без обязательного артефакта.

Политика интеграции, выпуска и активации принадлежит целевому проекту. Для оценки изменений цикл фиксирует исходную ревизию и фактический срез. Для review-only результатом служат findings, triage и ledger; реализация и S9 не запускаются.

## Зависимости

Пакет не standalone.

Нужно установить:

1. [Superpowers](https://github.com/obra/superpowers)
2. этот repo: [arch-loop](https://github.com/VanDalkvist/arch-loop) (все 12 скиллов).

Также нужен readable architecture baseline:

- preferred: project-pinned rules в целевом проекте;
- fallback: [ai-meatbags/arch-rules](https://github.com/ai-meatbags/arch-rules).

Минимальная поверхность Superpowers:

- `superpowers:using-superpowers`
- `superpowers:brainstorming`
- `superpowers:writing-plans`
- `superpowers:executing-plans`
- `superpowers:test-driven-development`
- `superpowers:verification-before-completion`

Минимальная поверхность arch-rules & review:

- `arch-rules-context`
- `arch-rules-slice-planning`
- `arch-rules-implementation-review`
- `arch-improvement-product-review`

## Bootstrap Для Агента

Если агенту дали только ссылку на этот repo, он должен сделать так:

1. Проверить, что Superpowers установлен.
2. Установить или проверить все 12 скиллов из Arch Loop.
3. Найти readable architecture baseline:
   - project-pinned rules;
   - явно указанный baseline URL;
   - иначе [ai-meatbags/arch-rules](https://github.com/ai-meatbags/arch-rules).
4. Проверить наличие всех `arch-*` skills из этого репозитория.
5. Проверить доступность baseline и `arch-rules-context`.
6. Запустить `arch-improvement-loop`: предварительная карта на S2, финальная на S3.

Fail-fast форма:

```text
Cannot start arch-improvement-loop.
Missing: <Superpowers skill | arch-rules skill | readable architecture-rules baseline>
Tried: <paths and URLs checked>
Next action: <install dependency or provide baseline URL/path>
```

Нельзя деградировать в обычный review checklist, если не найден baseline или не установлены зависимости.

## Что Чинить, А Что Только Логировать

Чинить:

- P0/P1/P2 defects с реальным impact;
- broken contracts;
- security/privacy/secret issues;
- architecture boundary violations;
- runtime/config validation failures;
- missing tests вокруг выбранной правки.

Только логировать:

- стиль;
- вкусовые переименования;
- широкие рефакторы без понятного эффекта;
- “было бы красиво”;
- speculative design;
- unrelated failures, если они не блокируют verification текущего slice.

Блокировать:

- destructive changes;
- внешне видимые действия;
- credential/secret/data migration изменения;
- product или architecture decisions, требующие согласования.

## Установка В Codex

Инструкция для агента:

```text
First ensure Superpowers is installed and that these skills are available: superpowers:using-superpowers, superpowers:writing-plans, superpowers:executing-plans, superpowers:test-driven-development, superpowers:verification-before-completion.
Before running arch-improvement-loop, resolve a readable architecture-rules baseline. Prefer project-pinned rules; otherwise use https://github.com/ai-meatbags/arch-rules.
Install all skills from https://github.com/VanDalkvist/arch-loop/tree/main/skills into Codex.
Use the Codex skill-installer flow if available. Install all twelve arch-* skills from the same revision.
Fail fast if Superpowers, required Arch Loop skills, or a readable baseline is missing.
After installation, restart Codex so the skills are discovered.
```

Manual fallback:

```sh
git clone https://github.com/VanDalkvist/arch-loop.git
cd arch-loop
mkdir -p "${CODEX_HOME:-$HOME/.codex}/skills"
cp -R skills/arch-* "${CODEX_HOME:-$HOME/.codex}/skills/"
```

## Установка В Claude Code

Сначала установи Superpowers plugin или подтверди эквивалентные Superpowers skills: https://claude.com/plugins/superpowers

Personal install:

```sh
git clone https://github.com/VanDalkvist/arch-loop.git
cd arch-loop
mkdir -p "$HOME/.claude/skills"
cp -R skills/arch-* "$HOME/.claude/skills/"
```

Project install:

```sh
git clone https://github.com/VanDalkvist/arch-loop.git
cd your-project
mkdir -p .claude/skills
cp -R ../arch-loop/skills/arch-* .claude/skills/
```

Claude Code skills documentation: https://code.claude.com/docs/en/skills

## Project Artifacts

По умолчанию skills пишут project-local артефакты:

- memory: `docs/arch-improvement/memory.md` или `.arch-improvement/memory.md`
- ledger: `docs/arch-improvement/review-log.md` или `.arch-improvement/review-log.md`
- plans: `docs/superpowers/plans/YYYY-MM-DD-arch-improvement-cycle-N.md`, если local instructions не говорят иначе

Эти файлы нужны, чтобы следующий цикл не начинался с нуля.

## Проверка

```sh
find skills -name SKILL.md -maxdepth 3 -print
grep -R "<project-specific-name>\|<absolute-home-path>\|<private-user-name>" -n skills docs README.md AGENTS.md scripts || true
```

Для Codex schema validation:

```sh
for skill in skills/arch-*; do
  uv run --with pyyaml python "$HOME/.codex/skills/.system/skill-creator/scripts/quick_validate.py" "$skill"
done
```

## License

MIT.
