# jhins-trip-planner

[Chinese / README_CN](./README_CN.md)

End-to-end trip-planning plugin and custom marketplace repository for Claude Code, plus standalone skill installation instructions for Codex.

> **Renamed in 2026-04:** the skill was previously called `travel-itinerary-redesign`. The name was too narrow — redesign is only one of three output modes. If you already have the old plugin installed, run:
>
> ```text
> /plugin uninstall travel-itinerary-redesign@jhins-travel-guide-skills
> /plugin marketplace update jhins-travel-guide-skills
> /plugin install jhins-trip-planner@jhins-travel-guide-skills
> ```
>
> Standalone-skill users should remove the old `travel-itinerary-redesign/` folder from `~/.claude/skills/` or `.claude/skills/` and install the new `jhins-trip-planner/` folder.

This repository now has a plugin-first layout. The Claude plugin lives at the repository root, and the actual skill payload is under [`./skills/jhins-trip-planner/`](./skills/jhins-trip-planner/).

## Repository layout

- [`.claude-plugin/plugin.json`](./.claude-plugin/plugin.json): Claude plugin manifest
- [`.claude-plugin/marketplace.json`](./.claude-plugin/marketplace.json): custom Claude marketplace manifest for this repo
- [`skills/jhins-trip-planner/`](./skills/jhins-trip-planner/): actual skill directory
- [`skills/jhins-trip-planner/SKILL.md`](./skills/jhins-trip-planner/SKILL.md): main skill file
- [`skills/jhins-trip-planner/references/intake.md`](./skills/jhins-trip-planner/references/intake.md): trip-brief intake — required inputs, question order, minimum-viable-brief threshold, theme/pace/medication/accessibility/child/self-drive/food captures
- [`skills/jhins-trip-planner/references/trip-prep.md`](./skills/jhins-trip-planner/references/trip-prep.md): pre-trip prep — visa + transit visa, payment/currency, SIM, insurance, local etiquette, religious/festival overlap, multi-country parallel verification
- [`skills/jhins-trip-planner/references/weather-and-output.md`](./skills/jhins-trip-planner/references/weather-and-output.md): weather-aware planning (incl. climate-shift risk) and output-format selection
- [`skills/jhins-trip-planner/references/travel-mode.md`](./skills/jhins-trip-planner/references/travel-mode.md): independent travel vs guided tours — when to suggest a private-guide / hybrid insert, licensed-operator vetting
- [`skills/jhins-trip-planner/references/hotel-selection.md`](./skills/jhins-trip-planner/references/hotel-selection.md): hotel evidence, tiering, progressive search, timeout degradation, and output rules
- [`skills/jhins-trip-planner/references/transportation.md`](./skills/jhins-trip-planner/references/transportation.md): round-trip transport booking, timing, pricing, transfer planning, and arrival time rules
- [`skills/jhins-trip-planner/references/local-specialties.md`](./skills/jhins-trip-planner/references/local-specialties.md): local souvenir and specialty recommendation rules (selection criteria, tiering, customs/transport constraints)
- [`skills/jhins-trip-planner/references/travel-sources.md`](./skills/jhins-trip-planner/references/travel-sources.md): canonical travel information sources, cross-referencing rules, login-wall fallback (search aggregators), and citation format
- [`skills/jhins-trip-planner/references/knowledge-layers.md`](./skills/jhins-trip-planner/references/knowledge-layers.md): dual-layer knowledge model (Reasoning vs Local Knowledge), bright-line test, per-category degradation, destination-matching framework, search advisory cards, and the login-wall exhaustion gate
- [`skills/jhins-trip-planner/references/dining-rules.md`](./skills/jhins-trip-planner/references/dining-rules.md): restaurant selection rules — cuisine-diversity matrix, operating-status verification, target-date calendar checks, ward consistency, meal × cuisine × area intake, reservation channels, peak-season recheck, and swap cascades
- [`skills/jhins-trip-planner/references/safety-and-emergency.md`](./skills/jhins-trip-planner/references/safety-and-emergency.md): safety and emergency rules — destination-specific emergency numbers, medical access, consular support, insurance claim path, theft / loss response, and destination-specific risk notes
- [`skills/jhins-trip-planner/references/budget.md`](./skills/jhins-trip-planner/references/budget.md): budget rules — category split by region band, hidden costs, refundable-vs-non decision triggers, FX / payment timing
- [`skills/jhins-trip-planner/references/attractions.md`](./skills/jhins-trip-planner/references/attractions.md): attraction rules — booking lead times, capacity and timed entry, last admission, seasonal closure, anchor density per day
- [`skills/jhins-trip-planner/references/final-check.md`](./skills/jhins-trip-planner/references/final-check.md): on-trigger self-contained 20-point final verification checklist (loaded once right before finalizing output)
- [`skills/jhins-trip-planner/assets/trip-data.schema.md`](./skills/jhins-trip-planner/assets/trip-data.schema.md): field list for the `trip` object every HTML deliverable embeds
- [`skills/jhins-trip-planner/assets/template.html`](./skills/jhins-trip-planner/assets/template.html): zero-dependency, responsive single-file HTML renderer that reads `#trip-data` JSON directly (with Leaflet map + interactive `backups[]` preview)
- [`skills/jhins-trip-planner/assets/validate.js`](./skills/jhins-trip-planner/assets/validate.js): zero-dependency validator for that object (`node validate.js <trip.json | page.html>`, `--selftest`, `--gcj02-to-wgs84`)
- [`skills/jhins-trip-planner/agents/openai.yaml`](./skills/jhins-trip-planner/agents/openai.yaml): OpenAI/Codex-facing metadata bundled inside the skill package
- [`skills/jhins-trip-planner/references/deep/`](./skills/jhins-trip-planner/references/deep/): opt-in deep references (extended tables + examples for `budget` / `dining-rules` / `intake` / `safety-and-emergency` / `trip-prep`). LLM reads only when a main reference's pointer crosses a depth trigger.
- [`evals/jhins-trip-planner/`](./evals/jhins-trip-planner/): evaluation suite decoupled from the runtime skill package — `test-prompts.json` (41 regression cases), `trigger-eval.json` (20 trigger-accuracy queries), `smoke-eval.json` (6-case low-cost release smoke pack), and auto-generated [`provenance.md`](./evals/jhins-trip-planner/provenance.md)
- [`scripts/gen-provenance.js`](./scripts/gen-provenance.js): deterministically generates `evals/*/provenance.md` from `test-prompts.json` (`--check` detects drift)
- [`scripts/check-provenance.sh`](./scripts/check-provenance.sh): validates every `rule_refs` anchor in `test-prompts.json` resolves to a real heading and verifies `provenance.md` is in sync
- [`scripts/check-version.sh`](./scripts/check-version.sh): `VERSION` must match `SKILL.md` (body + frontmatter) / `plugin.json` / `marketplace.json`
- [`scripts/check-size.sh`](./scripts/check-size.sh): `SKILL.md` and reference files must stay under line, byte, and line-density budgets
- [`scripts/check-all.sh`](./scripts/check-all.sh): aggregator — runs links, provenance, version, size, JSON syntax, and `validate.js` (`--selftest` + `template.html`) in one command (wired into [`.github/workflows/ci.yml`](./.github/workflows/ci.yml))

## Claude Code: install from marketplace

This repository is now set up as a Claude plugin and also as its own custom marketplace source.

Users can install it with these documented Claude Code commands:

```text
/plugin marketplace add jhinzzz/jhins-travel-guide-skills
/plugin install jhins-trip-planner@jhins-travel-guide-skills
```

Equivalent non-interactive CLI commands:

```bash
claude plugin marketplace add jhinzzz/jhins-travel-guide-skills
claude plugin install jhins-trip-planner@jhins-travel-guide-skills
```

After installation, the skill is available through the plugin.

> Maintainers: local plugin testing, official-marketplace submission, and the per-release checklist live in [RELEASING.md](./RELEASING.md).

## Codex: install with the built-in skill installer

OpenAI's Codex skills docs state that `$skill-installer` can install skills from curated sources and from other repositories.

That means Codex users do not need to manually download the skill if they are willing to use the documented installer workflow.

Prompt pattern inside Codex:

```text
Use $skill-installer to install the skill from jhinzzz/jhins-travel-guide-skills, path skills/jhins-trip-planner
```

There is no separately documented package-manager-style shell command such as `codex skill install ...`. The documented path is to invoke `$skill-installer` from within Codex.

## Codex: manual install fallback

If the user does not want to use `$skill-installer`, install the skill manually by copying the nested skill directory:

1. Copy or symlink [`./skills/jhins-trip-planner/`](./skills/jhins-trip-planner/) to one of Codex's documented skill locations.
2. Make sure the installed directory ends with `jhins-trip-planner/SKILL.md`.
3. Restart Codex if the skill does not appear automatically.

Codex skill locations documented by OpenAI:

- User scope: `$HOME/.agents/skills/<skill-name>/`
- Repo scope: `.agents/skills/<skill-name>/`

## Standalone skill install in Claude Code

Claude Code also supports standalone skills outside the plugin marketplace.

If a user wants to install just the raw skill instead of the plugin:

1. Copy or symlink [`./skills/jhins-trip-planner/`](./skills/jhins-trip-planner/) to `~/.claude/skills/jhins-trip-planner/` for personal use, or `.claude/skills/jhins-trip-planner/` inside a project.
2. Make sure the installed directory ends with `jhins-trip-planner/SKILL.md`.
3. Restart Claude Code if the top-level `.claude/skills/` directory was created for the first time during the current session.

## What users get

The `jhins-trip-planner` skill is designed for:

- planning a trip from a rough brief
- restructuring fragmented travel notes
- redesigning an itinerary page into a reusable, weather-aware guide
- planning round-trip transport (flights, high-speed rail, trains, buses, shuttles, ferries, taxis) with booking windows, price ranges, recommended arrival times, and backup options
- producing hotel recommendations and route-fit dining and shopping notes
- recommending destination-specific souvenirs and local specialties with evidence-based tiering and customs/transport warnings

Expected outputs:

- Planning-only requests: itinerary advice in chat or a markdown outline unless files are explicitly requested
- Redesign/page-build requests: both markdown and HTML deliverables
- Standalone page requests: a single HTML file
- Maintainable project requests: split HTML, CSS, and JS when appropriate

## Changelog

Full version history: [CHANGELOG_EN.md](./CHANGELOG_EN.md) (English) · [CHANGELOG.md](./CHANGELOG.md) (中文).

## References

- Codex skills docs: [developers.openai.com/codex/skills](https://developers.openai.com/codex/skills)
- Claude Code discover/install plugins: [code.claude.com/docs/en/discover-plugins](https://code.claude.com/docs/en/discover-plugins)
- Claude Code create plugins: [code.claude.com/docs/en/plugins](https://code.claude.com/docs/en/plugins)
- Claude Code plugin marketplaces: [code.claude.com/docs/en/plugin-marketplaces](https://code.claude.com/docs/en/plugin-marketplaces)
- Claude Code plugins reference: [code.claude.com/docs/en/plugins-reference](https://code.claude.com/docs/en/plugins-reference)
