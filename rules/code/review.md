# Self-Review Checklist

## Cleanup
- [ ] No dead code I added (commented-out blocks, unused helpers)
- [ ] No debug prints, `console.log`, `breakpoint()`, `TODO(me)` left behind
- [ ] No committed operational/pipeline artifacts (run logs, integration-run
      dirs, `.state`, `validation.log`): the diff is source only

## Conventions
- [ ] Parallel files stay in sync: a translation key added to one locale
      (`ru.json`) is added to every sibling (`en.json`)
