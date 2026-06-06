# Python Coding Style

> Extends ../common/rules/coding-style.md

Applies to the Python side of polyglot projects (e.g. dev-orchestrator).
Type safety lives in [type-safety.md](./type-safety.md) — read both.

## Formatting & Linting

Ruff is the single tool for both linting and formatting:

```bash
ruff check . && ruff format --check .
```

Both must pass with zero errors. Auto-fix: `ruff check --fix . && ruff format .`

## Settings & Environment Access

- Load configuration through a typed settings object, not scattered
  `os.getenv()` calls.
- Correct: `settings = get_settings(); value = settings.my_var`
- Wrong: `value = os.getenv('MY_VAR')`
- Back the settings object with `pydantic-settings` (`BaseSettings`) so env vars
  are validated and typed at startup — see [type-safety.md](./type-safety.md).

## Pydantic Schemas

- Use **Pydantic v2** for all data crossing a trust boundary (API I/O, config,
  external payloads).
- Prefer `Literal` over `Enum` for lightweight, JSON-friendly fixed value sets.
- Be explicit about optionality — don't paper over multiple states with
  `default=None`; model distinct shapes as discriminated unions
  (see [type-safety.md](./type-safety.md)).

## Type Hints

- Every function signature, module-level variable, and class attribute is
  annotated (`-> None` explicitly when there is no return).
- Modern syntax only: `list[int]`, `dict[str, int]`, `X | None`, `X | Y`.

## File Organization

- Many small, focused modules over few large ones (see common coding-style).
- Organize by feature/domain, not by technical layer.

## Migrations (Alembic)

- Generate revisions with `alembic revision --autogenerate -m "<message>"`,
  then review the generated migration before committing — autogenerate is a
  starting point, not the final answer.
- Never edit an already-applied migration; add a new one.
