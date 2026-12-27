# Reliability

## Repeated calls and races
- Repeating an operation with the same data is safe: it doesn't create a second
  record, charge money twice, or send a duplicate request to an external
  service.
- Concurrent creation of one entity is accounted for: the duplicate is rejected
  by a unique key or a database conflict, not by a "no such record yet" check
  before the insert.
- No calls to an external service while a row lock (`SELECT ... FOR UPDATE`) is
  held or a database transaction is open: a slow response keeps the lock and
  stalls other requests.
- An operation that spans several services doesn't lose atomicity: a failure
  between steps never leaves a record in an intermediate status (`PENDING`)
  forever. Such a status has a way out: a retry, a reconciliation, or a
  rollback.

## Retries and timeouts
- The number of retries is bounded.
- Retries don't multiply: if the client or a lower layer already retries, the
  upper layer doesn't add its own on top.
- A zero or negative retry limit read from settings doesn't turn into an
  infinite loop.
- The timeout of a call is chosen from the endpoint's real duration, not taken
  from a shared default.

## Rolling out a breaking change
- Only a breaking change needs a flag: existing behaviour is altered or
  narrowed rather than extended. For example, an existing field or endpoint
  starts behaving differently, an endpoint stops accepting input it used to
  accept, or the result of an existing scenario changes. Such a change sits
  behind a flag that can be switched at runtime: if it breaks, it is turned off
  without rolling back the release.
- A flag doesn't override `compatibility.md`: the meaning, type, or format of an
  existing public API field, event, or metric doesn't change under a flag
  either.
- An extension needs no flag when existing clients and scenarios keep working
  as before: a new optional field, a new enum value, a new endpoint, a new
  scenario next to the old ones.
