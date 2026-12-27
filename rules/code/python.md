# Python

## Type Annotations
- All function/method arguments MUST have type annotations
- Return types MUST be annotated when the function returns a value
- Avoid overly generic types (`str`, `object`, `Any`, `dict`, `list`) — choose the
  most specific type based on context and existing code patterns:
  - `HttpUrl` instead of `str` for URLs
  - `Mapping[str, int]` instead of `dict` when you only read
  - `Sequence[X]` / `Iterable[X]` instead of `list` when you only iterate
  - `Literal[...]` / `Enum` instead of `str` for closed sets of values
  - Domain types (e.g. `UserId`, `Money`) instead of primitives

## Imports
- Every import sits at the top of the file. No imports inside functions, helpers,
  or fixtures: they hide a dependency of the module. The exception is a proven
  import cycle or an optional dependency

## Optional values
- No `assert` in production code to narrow an `Optional`: `python -O` strips the
  check, and an expected `None` surfaces as an `AssertionError`. Branch on `None`
  explicitly and return or raise a typed exception
- Don't add a `None` guard to a value that is never `Optional`: it hides a type
  error the checker would otherwise report

## Pytest
- No pytest fixtures and no `conftest.py` setup (see `testing.md`)
- Prefer parametrization (`@pytest.mark.parametrize`) over loops inside tests
- One behavioral aspect per test — split rather than assert many things at once
