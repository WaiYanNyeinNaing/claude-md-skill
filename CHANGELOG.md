# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2026-06-11

### Added
- Initial release of the `claude-md` Claude Code skill.
- `SKILL.md` covering core CLAUDE.md authoring practices: the ≤200-line discipline, the test for every line, WHY/WHAT/HOW structure, progressive disclosure (`@imports`, `.claude/rules/`, `.claude/skills/`, `docs/`), the file hierarchy, and the audit checklist.
- Agentic / long-running engineering module: the two memory layers, the initializer + coding-agent harness, and surviving context compaction.
- Templates in `assets/`: `claude-md-template.md`, `agentic-claude-md-template.md`, `feature_list.json`, `claude-progress.txt`, `init.sh`, `rules-example.md`.
- References in `references/`: `examples.md` (three worked examples) and `agentic-engineering.md` (extended reference).
- Plugin-marketplace support via `.claude-plugin/marketplace.json` and `.claude-plugin/plugin.json`.
- `install.sh` for copying the skill into a Claude Code skills directory.

[1.0.0]: https://github.com/WaiYanNyeinNaing/claude-md-skill/releases/tag/v1.0.0
