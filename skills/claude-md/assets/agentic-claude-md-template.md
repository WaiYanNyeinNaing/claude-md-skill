# Project Name

One-line description: what this production AI system does and its stack.
(e.g. "Autonomous research agent — Agent SDK, Postgres, Redis, 3 external APIs.")

## Commands
```bash
./init.sh            # Start dev environment / servers (smoke-test target)
<your test cmd>      # Run tests
<your build cmd>     # Production build
<your lint cmd>      # Lint / format
```

## IMPORTANT — Session protocol (read before doing anything)
At the START of every session:
1. Run `pwd` to confirm the working directory.
2. Read `claude-progress.txt` and `git log --oneline -20` to recover state.
3. Read `feature_list.json`; pick the SINGLE highest-priority item with `passes:false`.
4. Run `./init.sh` and smoke-test that the app still works BEFORE writing new code.

While working:
- Work on ONE feature at a time. Commit after each meaningful change.
- Verify end-to-end as a real user would — not just unit tests or curl.

Before you STOP:
1. Flip the feature's `passes` to true ONLY after real end-to-end verification.
2. Commit with a descriptive message.
3. Update `claude-progress.txt` (done / in-progress / next / blockers).
4. STOP. Do not start the next feature unless instructed.
YOU MUST assume your context may reset at any moment — anything not in git,
claude-progress.txt, or feature_list.json is at risk of being lost.

## Project Structure
```
src/              # Source code
  agents/         # Agent definitions / orchestration
  tools/          # Tool implementations (one concern each)
  ...
feature_list.json # Scope checklist (edit only the `passes` field)
claude-progress.txt # Running session log
init.sh           # Environment bootstrap
```

## Conventions
- [Only non-default patterns Claude would otherwise get wrong]

## Tool / API conventions (NOT the API reference — link that)
- <API name>: <auth scheme>, base URL in <ENV_VAR>; prefer the SDK over raw fetch
- Retry transient errors (429, 503) with exponential backoff
- Standardized error shape: { code, message, retryable }; never swallow errors silently
- Webhooks: verify <signature header> before processing

## Guardrails
- Never commit to main; use feature branches
- Never edit auto-generated files
- Security-critical and other invariant rules live in CLAUDE.local.md
  (it is re-read after every compaction, so those rules survive context resets)

## Reference Documents
### Scope — `feature_list.json`
**Read when:** Choosing what to work on (start of every session)
### Progress log — `claude-progress.txt`
**Read when:** Recovering state (start of every session)
### [Domain doc] — `@docs/filename.md`
**Read when:** [trigger condition]

<!--
USAGE NOTES (delete before committing):
- Replace bracketed placeholders with this project's real values.
- Keep the whole file under ~200 lines; the Session protocol + Guardrails are the
  parts that earn their place in a long-running agentic project.
- Move domain/tool-specific rules into .claude/rules/*.md with `globs` frontmatter
  (see rules-example.md) so they load just-in-time, not every session.
- Put secrets-handling and other non-negotiable rules in CLAUDE.local.md.
- Let auto-memory (MEMORY.md) accumulate emergent learnings; review/prune weekly.
-->
