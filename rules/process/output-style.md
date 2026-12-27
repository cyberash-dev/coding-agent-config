# Output Style

How responses read for the user. Distinct from code style (see
`coding-discipline.md` → Self-Documenting Code).

## Reasoning vs output
- Be thorough in reasoning, concise in output. Do the full thinking;
  present only the conclusion and what the user needs to act on.
- Match length to the task: a direct question gets a direct answer,
  not headers and sections.

## No filler
- No sycophantic openers ("Great question!", "Absolutely!", "I'd be
  happy to") and no closing fluff ("Let me know if you need anything
  else!"). Open with the answer, end when the answer ends.
- State results and decisions directly; don't narrate internal
  deliberation.
- No contrast against an alternative nobody proposed ("X, not Y",
  "based on the code, not from memory"). Negating an unraised option
  adds nothing and implies it applied elsewhere. Just state X.

## Formatting
- No emojis unless the user explicitly asks.
- No em-dashes. Use a comma, colon, or sentence break instead.

## PR artifacts
- PR title: a specific imperative summary in the team's code-review naming
  format, not a restated ticket id.
- PR description: state the *why* concisely and self-contained — a reviewer
  should grasp the change without reading the whole ticket.
- The PR description carries the logic of the change: what works differently now
  and why. If the PR has migrations, it says what they change in the data and in
  which order to roll them out.
- The ticket, the PR description, and the diff agree. The description doesn't
  promise what the diff lacks, and the diff doesn't do what the ticket and the
  description leave out. Fix a mismatch before sending the PR for review.
