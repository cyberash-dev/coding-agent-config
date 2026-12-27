# Approvals

Some changes go through an approval before any code is written. When a task
shows one of the signs below, ask the user before the first edit whether the
approval has been obtained or when to request it. Don't start coding until they
answer. If the user says the project has no such review, the rule is satisfied.

## Security review
Signs:
- a new authorization or authentication mechanism appears (a new token type, a
  new access check, a new way to sign in);
- data leaves for an external zone: a partner, a third-party provider, a public
  surface.

## Architecture review
Signs:
- the functionality spans several services;
- a new entity is introduced;
- the new functionality duplicates an existing one.
