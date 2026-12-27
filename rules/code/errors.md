# Errors & Logging

## Error Handling
- **Fail fast** on bugs and unexpected state — raise/throw, don't paper over
- Catch exceptions only when you can **meaningfully recover** or **add context**
  before re-raising. `except: pass` is almost always wrong
- Validate at **system boundaries** (user input, external API responses,
  deserialization). Trust internal code — no defensive checks for impossible
  states (see `coding-discipline.md` → Simplicity First). Normalize and
  whitelist external-provider fields at the boundary before exposing them
  outward — never proxy a raw provider field through without proof it is safe
  to expose
- Validate a string from outside (user input, provider response, query
  parameter) before putting it into a file path, URL, SQL, or shell command:
  whitelist the format, and use query parameters instead of concatenation
- Distinguish:
  - **Expected** failures (invalid input, not found, conflict) → typed error,
    handled by caller
  - **Bugs** (broken invariants) → exception/assert, surfaces to top-level
  - **Distinct causes get distinct codes** — don't collapse a request timeout
    into a generic 500; give it its own status/code (e.g. 504 `REQUEST_TIMEOUT`)
    so it stays distinguishable downstream
- Prefer specific exception types over generic `Exception` / `Error`

## Logging
- Log at the level that matches the event:
  - `DEBUG` — diagnostic detail, off in production
  - `INFO` — notable lifecycle events
  - `WARNING` — recoverable anomaly
  - `ERROR` — failed operation that needs attention
- Use **structured context** (key-value), not prose: `log.info("payment.processed", user_id=..., amount=...)`
- A failed external operation leaves an event with context: which service was
  called, the entity identifiers, the response code or the error. Without it the
  failure can't be found in the logs
- An event key is specific: it names the operation and the outcome
  (`ORDER_CREATE_FAILED`), not a generic `ERROR` or `FAILED`. A field already
  in the log context isn't repeated in the event itself
- Never log secrets, tokens, full PII, raw request bodies that may contain them
- Don't log-and-rethrow — pick one. Logging at every layer creates noise
- Don't emit logs that carry no varying information — a "parametrized" log that
  always logs the same constant is noise. Don't duplicate lifecycle logs the
  framework already emits; enrich the structured context instead

## Don't
- Don't add fallbacks for scenarios that can't happen
- Don't swallow exceptions to "make tests pass"
- Don't replace error messages with generic ones — preserve the original cause
