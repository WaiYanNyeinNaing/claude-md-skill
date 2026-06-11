# Agentic & Long-Running Engineering — Extended Reference

Read this when the project is a **production AI system** and/or is built/maintained across **many Claude Code sessions over weeks or months**. It covers how state survives between sessions, the harness pattern for long-horizon work, how to survive context compaction, and how to shape `CLAUDE.md` (and the surrounding files) for this regime.

## Contents
1. The two layers — don't conflate them
2. Claude Code's four memory layers
3. The durable checkpoint = filesystem + git
4. The long-running harness (initializer + coding agent)
5. Surviving compaction & context rot
6. Optimizing CLAUDE.md for agentic projects
7. Context & tool engineering for the shipped agent
8. Pitfalls
9. Sources

---

## 1. The two layers — don't conflate them

A production agentic project has **two different memories**, with different mechanisms. Keep them separate in your head:

- **The harness you operate** — the Claude Code sessions you run to build and maintain the project. State lives in `CLAUDE.md`, auto-memory (`MEMORY.md`), subagent memory, and git/progress files.
- **The agent you ship** — your production LLM that calls tools/APIs in prod. State lives in the **Memory Tool** (`memory_20250818`) on the Agent SDK / Messages API, plus your own datastore.

Same governing principle (context is a finite resource), different machinery. Most "the agent forgot X" pain comes from putting state in the wrong layer.

## 2. Claude Code's four memory layers

| Layer | Where | When it loads | Best for |
| --- | --- | --- | --- |
| **`CLAUDE.md`** (you write) | repo root / `~/.claude/` | Start of every session | Stable commands, conventions, architecture, guardrails |
| **Auto-memory `MEMORY.md`** (Claude writes) | project | First ~200 lines / 25KB each session | Emergent patterns: error fixes, required command flags, undocumented deps |
| **Memory Tool** (`memory_20250818`) | API agent's `/memories` dir | On demand (agent retrieves) | Long-running *programmatic* agents you build with the SDK |
| **Subagent memory** (`memory:` frontmatter, v2.1.33+) | `~/.claude/agent-memory/<name>/` (`user`), `.claude/agent-memory/<name>/` (`project`), or `…agent-memory.local/` (`local`) | First ~200 lines injected at subagent start | A named subagent (e.g. code-reviewer) accumulating expertise over time |

The distinction that matters in practice: **`CLAUDE.md` = "your requirements" (deliberate, stable). `MEMORY.md` = "what Claude observed about how you actually work" (emergent, experiential).** Treat them as complementary. Auto-memory is the channel through which *new rules get captured automatically* — but only the first ~200 lines load, so review and prune it periodically or it bloats like an overgrown `CLAUDE.md`.

A subagent memory frontmatter looks like this:

```yaml
---
name: code-reviewer
description: Reviews code for quality, security, and best practices
tools: Read, Write, Edit, Bash
model: sonnet
memory: user
---
You are a code reviewer. As you review code, update your agent memory
with patterns, conventions, and recurring issues you discover.
Before any review: read your memory; apply it; after finishing, update it.
```

## 3. The durable checkpoint = filesystem + git

The single most important idea for months-long work: **memory files carry knowledge; git + a progress log carry *state*.** The durable cross-session checkpoint is not a memory file — it's the filesystem.

The canonical scaffold (see assets in this skill):
- **`feature_list.json`** — the scope, as a checklist of end-to-end features, each with `passes: false` until verified. **Use JSON, not Markdown** — the model is measurably less likely to overwrite or "tidy" a JSON file than a Markdown one.
- **`claude-progress.txt`** — a running log of what's done, what's in progress, what's next, and known blockers.
- **`init.sh`** — a script that starts the dev server / environment so each session doesn't rediscover how to run the project.
- **Frequent git commits** with descriptive messages — the recoverable breadcrumb trail; lets the agent revert bad changes and recover a known-good state.

Anything not written into one of these (or into a memory layer) is at risk the moment context resets.

## 4. The long-running harness (initializer + coding agent)

Anthropic's "Effective harnesses for long-running agents" is the authoritative pattern. Compaction alone is *not* sufficient — even a frontier model in a loop will fail to finish a production app from a single high-level prompt. Two failure modes dominate: the agent tries to **one-shot** the whole thing (and runs out of context mid-feature), and a later session **declares victory prematurely**.

The solution is a two-prompt design (same tools/harness, different *first* prompt):

**Initializer agent — first run only.** Expands the user's prompt into a comprehensive `feature_list.json` (the claude.ai-clone example had 200+ features, all marked failing), and writes `init.sh`, `claude-progress.txt`, and an initial git commit. This is the baseline every future session recovers from.

**Coding agent — every subsequent session.** Runs a fixed "get your bearings" protocol, then makes incremental progress:

1. `pwd` — confirm the working directory (you can only edit here).
2. Read `claude-progress.txt` and `git log --oneline -20` to recover state.
3. Read `feature_list.json`; pick the **single** highest-priority feature that isn't passing.
4. Run `init.sh` and smoke-test that the app still works **before** writing new code (catch undocumented breakage first).
5. Implement that one feature.
6. **Verify end-to-end as a real user would** — not just unit tests or `curl`. For a web app this means driving the actual UI (e.g. via a browser-automation MCP). This is what catches "looks done but isn't."
7. Commit with a descriptive message; flip the feature's `passes` to true only after real verification.
8. Update `claude-progress.txt` with what was done and what's next; then **STOP** — don't start the next feature.

Failure modes → fixes, summarized:

| Failure | Initializer fixes it by… | Coding agent fixes it by… |
| --- | --- | --- |
| Declares the whole project done too early | Writing a structured `feature_list.json` of end-to-end features | Reading the list each session; working one feature at a time |
| Leaves the repo buggy / undocumented | Writing initial git repo + progress notes | Reading progress + git log at start; commit + progress update at end |
| Marks features done prematurely | Setting up the feature list | Self-verifying end-to-end before flipping `passes` |
| Wastes time figuring out how to run the app | Writing `init.sh` | Reading/running `init.sh` at start |

**Fresh window vs compaction:** Anthropic notes you can prefer starting a fresh context window over compaction — the latest models are good at rediscovering state from the filesystem, which is exactly why the progress-log + git scaffold pays off.

## 5. Surviving compaction & context rot

Sessions are ephemeral; Claude Code compacts (summarizes) when the window fills. Treat these as version-dependent guidance, not constants (figures below are community-reported for the v2.1.x line — verify against your version and the official docs):

- Precision starts degrading around **~70%** context fill; hallucinations climb past **~85%**.
- Auto-compact triggers around **~83.5%**; many teams run `/compact` manually around **~60%** to stay ahead of "context rot."
- Use `/clear` only as a last resort at **~90%+**.

What compaction keeps vs. drops is the crucial part: it preserves the current task goal, recent tool outputs, and the latest changes — but **decision context (the "why") is the first casualty.** Implication: **anything that must survive a reset has to live outside the conversation** — in `CLAUDE.md`, `MEMORY.md`, the progress log, or the Memory Tool. Never rely on chat history alone.

Two concrete tactics:
- Guide compaction with a focus hint: `/compact Focus on the auth migration plan and the schema changes`.
- **Put invariants in `CLAUDE.local.md`.** A documented failure mode: a 24/7 agent "forgot" its access-control rules after compaction and began honoring requests it should have blocked. `CLAUDE.local.md` is re-read after every compaction event, unlike conversation history — so security and other non-negotiable rules belong there.

The 1M-token window (Opus/Sonnet 4.6) reduces day-to-day friction for single-session work but does **not** change the architecture: for multi-session, long-horizon work, the initializer/recovery scaffold still applies.

## 6. Optimizing CLAUDE.md for agentic projects

All the base rules still hold (under ~200 lines, "would removing this line cause a mistake?"), and they matter *more* here, because buried rules lose influence as context fills — there are only ~150–200 effective instruction slots before compliance degrades, and the system prompt already consumes ~50. If everything is marked important, nothing is.

Concrete changes for the agentic/long-running regime (the `assets/agentic-claude-md-template.md` file bakes these in):

- **Lead with the session/recovery protocol.** The "read progress log + git log + feature list, run `init.sh`, smoke-test before starting; commit + update progress before stopping" loop is the highest-value addition. Prefix it `IMPORTANT`.
- **Move domain/tool rules to `.claude/rules/*.md` with `globs` frontmatter** so they load just-in-time per file path instead of every session. See `assets/rules-example.md`.
- **Put invariants in `CLAUDE.local.md`** (security, data handling, "never touch generated/ or main") so compaction can't drop them.
- **Document tool/API *conventions*, not the API** — auth scheme, retry/backoff, standardized error shape, which SDK to prefer over raw fetch. Link the reference.
- **Keep volatile state OUT of `CLAUDE.md`.** Current status goes in `claude-progress.txt` / `MEMORY.md`; CLAUDE.md is for things that are true across sessions.
- **Steward auto-memory.** Explicitly tell Claude what to record ("only testing-infra learnings") and to keep the memory folder coherent ("don't create one file per topic"); review `MEMORY.md` weekly.

## 7. Context & tool engineering for the shipped agent

For your production LLM that orchestrates many tools/APIs, the governing principle is to find the **smallest set of high-signal tokens** that maximizes the likelihood of the outcome — context is precious and finite, and more tokens means more "context rot," not better performance.

- **Order the context deliberately:** system instructions → relevant memory → tool definitions → conversation history.
- **Design tools for agents, not as 1:1 API wrappers.** A common error is tools that merely wrap each API endpoint. Make them few and distinct, with unambiguous parameters (name a parameter `user_id`, not `user`) and strict schemas; make them robust to error and clear about intended use.
- **Prefer just-in-time retrieval** — store IDs/paths and fetch on demand rather than dumping everything upfront.
- **Pair the Memory Tool with compaction:** compaction keeps the active window lean; memory persists what must cross the boundary. Neither alone suffices for truly long-running work.
- **Make "recover from a clean context window" the default design assumption** — the same shift-handoff discipline as the Claude Code harness.

## 8. Pitfalls

- **Bloated `CLAUDE.md` / `MEMORY.md`** → degraded compliance. Prune aggressively; long files are a *cause* of ignored rules, not a symptom of thoroughness.
- **One-shot everything** → out of context mid-feature. Restrict scope to one feature per session, explicitly, and instruct the agent to STOP after.
- **Security rules lost to compaction** → move them to `CLAUDE.local.md`.
- **Memory file sprawl** → instruct the agent to keep the memory folder organized and not spin up a file per topic.
- **Trusting compaction to carry decisions** → it won't; record the "why" in the progress log or memory.

## 9. Sources

Primary (read in full; version numbers above are community-reported and change between releases):
- Anthropic — *Effective harnesses for long-running agents* (initializer/coding-agent pattern; `anthropics/claude-quickstarts/autonomous-coding`)
- Anthropic — *Effective context engineering for AI agents*; *Writing tools for agents*
- Claude Code docs — *Manage memory*; *How Claude Code works* (authoritative on auto-memory + compaction)
- Claude Developer Platform — Memory Tool documentation (for the shipped agent)

Secondary synthesis:
- orchestrator.dev — *Claude Code & Agent Memory: Best Practices for 2026* (the four-layer model and compaction thresholds)
