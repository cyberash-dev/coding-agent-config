# Database

## Queries
- A new query with a `JOIN` has an index behind it: every column in `WHERE` and
  `JOIN ... ON` is covered by a `PRIMARY KEY`, `UNIQUE`, or `CREATE INDEX`.
  Without one the query turns into a full table scan at production volume.
- Name the column-to-index mapping in the PR description. If a column isn't
  covered, add the migration with the index before the query ships.

## Migrations
- A new migration is registered wherever the project's build or migration
  runner looks for it. A file that only lies on disk is never applied.
