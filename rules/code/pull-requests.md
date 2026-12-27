# Pull Requests

## One PR, one deliverable

A PR carries exactly one deliverable: a unit that is built, released, and
rolled back on its own. A service is one deliverable; a library shared by
several services is another; so is a CI config or a schema migration that ships
separately.

- A change that touches two deliverables becomes two PRs on two branches, even
  when one task or ticket asks for both.
- Order them by dependency: the library or contract PR merges first, and the
  consumer PR builds on the released or merged version.
- List the deliverables a task touches before creating a branch. More than one
  means a branch and a PR for each.
- A file inside a deliverable that exists only for it (its tests, build files,
  configs, migrations) stays in the same PR.

## Moving files

Move or rename a file in a commit of its own, without editing its content. Git
detects a rename by similarity, so a move mixed with a rewrite shows up as a
deletion plus new code and cuts the file's history.
