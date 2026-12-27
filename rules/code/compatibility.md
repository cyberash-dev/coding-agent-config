# Compatibility

## Public API, events, and metrics
- Public APIs, events, and metrics only grow: a new field, a new enum value, a
  new endpoint, a new metric. An existing field, value, or metric is not
  removed, renamed, or given another type or meaning in the same change.
- Removal takes two steps: first deprecate (the field is marked obsolete and
  consumers have a replacement), then remove it in a separate change once no
  consumers are left.
- An event schema change comes with a change to every descriptor that parses
  the event downstream; otherwise the new field never reaches the parsed data.

## Consumers
- Before changing an endpoint or an event, find all of its consumers: other
  services, the frontend, mobile SDKs, data exports. Search every repository
  that may hold one, not only the one being edited.
- Check the neighbouring flows that run through the same code (anonymous users,
  scheduled jobs, SDK clients). A change made for one scenario doesn't break
  the others.
