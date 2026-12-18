# Changelog

[中文 / CHANGELOG.md](./CHANGELOG.md)

Iteration log for the `jhins-trip-planner` skill. Each entry states **what changed** and **what improved** — not the background or the trade-offs behind it. Latest on top.

Version numbers follow the spirit of semver:
- `0.x.0` — new coverage area or structural refactor
- `0.x.y` — small patch, no user-visible behavior change

## [0.22.0] — 2026-12-18

Architecture, portability, context-efficiency, and CI engineering upgrade across the skill package, validator, HTML deliverable pipeline, and evaluation suite.

### Added
- **`skills/jhins-trip-planner/references/final-check.md`** — extracted the 20 self-contained Final Check assertions from `SKILL.md` into an on-trigger reference read once right before output finalization.
- **`skills/jhins-trip-planner/assets/template.html`** — zero-dependency, responsive single-file HTML shell that renders directly from `<script id="trip-data">` JSON (with Leaflet map and interactive `backups[]` swap preview), eliminating prose-vs-data drift.
- **`evals/jhins-trip-planner/`** — decoupled evaluation assets from the runtime skill package: sorted `test-prompts.json` (added Case 40 covering `travel-mode.md` and Case 41 covering intake hygiene + `final-check.md`, achieving 100% reference-file coverage), 20-query `trigger-eval.json`, 6-case `smoke-eval.json`, and auto-generated `provenance.md`.
- **`scripts/gen-provenance.js`** — deterministic provenance generator with `--check` drift detection.
- **`.github/workflows/ci.yml`** — GitHub Actions workflow running `scripts/check-all.sh` on every push and pull request.

### Changed
- **`SKILL.md` slimming & portability** — reduced from 218 lines / 26.3 KB to 170 lines / 17.8 KB (-32%): inlined the 4-line citation format so `travel-sources.md` moves completely to `On trigger`; split `intake.md` into `§§0–4` (Always) and `§§5–10` (On trigger); removed broken `../../` links escaping the skill directory; dropped generic trigger word `planner`, added negative scope boundary and `compatibility` / `metadata` frontmatter; removed redundant `Non-Goals`; standardized `<skill-dir>/assets/validate.js` invocation.
- **Intake hygiene & cross-file alignment** — closed `FUTURE.md §11` intake gaps (origin city, ambiguous budget default+disclose, bare-month >7-day window, `planning-only` hotel scope, collapsed `room style` into `hardware preference`); aligned `lead anchor` vs daily stop count wording; aligned `travel-sources.md §Non-Goals` with Tier A/B verification; removed legacy router `weather-and-output.md §3`.
- **Codex packaging fix** — moved `agents/openai.yaml` into `skills/jhins-trip-planner/agents/openai.yaml` and updated `default_prompt` to match defaults-first intake.
- **`assets/validate.js` expanded** — added mechanical checks for `budget` presence & >15% overage warning, `signature` specialty ≥2 sources, `operatingStatus.verified === false`, >90-day staleness warnings, partial phone-number ban regex in `safety`, `days[]` date bounds, and `backups[]` shape (20 selftest assertions).
- **Hygiene scripts hardened** — `check-size.sh` enforces line, byte, and single-line density budgets; `check-links.sh` blocks links escaping skill boundaries and checks `agents/openai.yaml`; `check-version.sh` validates frontmatter `metadata.version`; `check-provenance.sh` verifies zero provenance drift; `check-all.sh` runs JSON validation plus `validate.js --selftest` and `template.html`.

## [0.21.0] — 2026-07-27

HTML deliverables carry their own structured data, so editing an itinerary no longer means re-researching it.

### Added
- **`assets/trip-data.schema.md`** — the field list for the `trip` object embedded in every HTML deliverable (trip · days · attractions · dining · hotels · transport · budget · safety). Coordinates are WGS-84 throughout; every price and rating carries a source and a date. New `backups[]` pre-stages a replacement for rain, a sell-out, a weekly closure, and a budget overrun.
- **`assets/validate.js`** — zero-dependency validator. Missing fields, an unsourced price, only one transport leg, two lead anchors on one day, colliding coordinates, or a point outside the destination bounding box each fail with the offending field named. Ships with `--gcj02-to-wgs84` for Amap / Tencent coordinates.
- **test-prompts.json cases 38 + 39** — the HTML must embed the data and run the validator; a follow-up edit parses what is already there.

### Changed
- **weather-and-output.md §2** — adds the data-embed rule and the Leaflet map rule. "Swap day 3's dinner" now parses and rewrites the existing data, re-verifying only what actually changed.
- **SKILL.md §Final Check** — run `node assets/validate.js` before handing over an HTML file; field presence and source pairing are the validator's job.
- **README / README_CN** — `assets/` and attractions.md added to the layout list.

## [0.20.0] — 2026-07-27

How hard a claim is verified now depends on how bad it is if wrong, and batch verification collapses from up to six sequential fan-outs into one.

### Changed
- **knowledge-layers.md §3 gains an evidence-tier table** — Tier A (ruins the trip: restaurant operating status · capacity/timed-entry · visa and entry · round-trip schedule and fare · disaster closures · hotel existence) keeps the full standard; Tier B (disrupts a day: opening hours · weekly closures · ticket prices · walking times · shop hours) needs one authoritative source plus its research date; Tier C (landmark background · district character · crowd levels · packing advice) needs no fetch. Tiers B and C stop paying Tier-A cost; the line on what may never be invented is unchanged.
- **SKILL.md §Batch Verification** — one trigger, "≥5 combined items or the trip spans ≥2 cities or countries", sliced by geography (city, then district) instead of by domain. An itinerary fans out at most once and no venue is looked up by two agents; country-level items attach to one slice per country.
- **Six domain thresholds join the combined list** — dining §10 · hotel · specialties · attractions · safety §9 · trip-prep §1.
- **Hotel nightly rates point at §Progressive Search** instead of entering the tier table.
- **test-prompts.json cases 8 + 12 + 14** — now assert a single geography-sliced fan-out.

### Added
- **test-prompts.json cases 35 + 36 + 37** — a Tier-B claim clears on one source, a Tier-A claim keeps the full standard, one geography-sliced fan-out.
- **provenance.md** — case coverage added for the new rules.

## [0.19.0] — 2026-07-27

Efficiency release: the rules are unchanged; where they live and how questions are paced is not.

### Changed
- **All 20 `SKILL.md §Final Check` items rewritten as self-contained assertions** — each states the observable the rule produces, judgeable against the draft without re-reading the corpus.
- **`SKILL.md §Navigation` is the single router, split into Always / On-trigger tiers** — links drop from 76 to 47, so lazy loading actually works.
- **`intake.md §1` is now defaults-first** — unstated parameters get explicit defaults, and only plan-changing items go into one structured question (max four). Intake costs 1–2 turns instead of many, with the confirmation gate intact.
- **Transport mode and room style go into that batched question** rather than being defaulted silently.
- **`SKILL.md §Confirmation Checkpoints`** — intake-time checkpoints fold into the batched question; mid-flight checkpoints are still asked one at a time.
- **`test-prompts.json` case 3** — now asserts one batched question plus a two-turn ceiling.

### Added
- **`intake.md §0` Traveller Profile Recall** — check for a stored traveller profile first (home city · usual party · pace · hotel tier · loyalty programmes). If present, read it back in one sentence; if absent, skip silently.
- **`test-prompts.json` cases 33 + 34** — a complete minimum-viable brief skips core-input questions; a missing profile degrades silently.
- **`provenance.md`** — case coverage added for the new rules.

## [0.18.0] — 2026-06-26

### Added
- **dining-rules.md §12 Destination Signature Priority** — the destination's signature categories (Osaka 粉物, Hakata ramen, San Sebastián pintxos) take meal slots first. Signatures may repeat; time-bound ones go in their real slot. Diversity no longer pushes travellers away from what they came to eat.
- **local-specialties.md §Seasonal Availability** — season-bound specialties are checked against the trip date; out of season, the year-round form is offered instead.
- **test-prompts.json cases 31 + 32** — signature priority over diversity; specialty tiering + seasonal availability.

### Changed
- **dining-rules.md §1** — diversity demoted from a hard rule to the default after signatures are placed.
- **local-specialties.md §Tiering** — rewritten as an AND-list: strong local identity AND ≥2 sources AND transportable, with a weak-evidence cap.
- **provenance.md** — case coverage added for the new rules.

## [0.17.0] — 2026-06-26

### Added
- **`attractions.md`** — attraction / activity rules, where "what to do" used to be one line. §1 Advance Booking & Capacity (per-category lead times · sell-out list · release-day rush · unbookable target date = checkpoint) · §2 Operating Calendar & Time-Slot Fit (last admission ≠ closing · weekly and seasonal closures · timed-slot scheduling) · §3 Anchor-Per-Day & Density · §4 Output Card.
- **test-prompts.json cases 29 + 30** — capacity-capped advance booking; last admission + seasonal closure + leisurely density.

### Changed
- **SKILL.md** — Navigation gains an attractions row; Core Workflow step 4 becomes a pointer; Confirmation Checkpoints gains "capacity/timed-entry not bookable for target date"; Final Check gains an attractions line.
- **provenance.md** — case coverage added for the new rules.

## [0.16.0] — 2026-06-26

### Changed
- **Parallel batch-verification skeleton extracted to `SKILL.md §Batch Verification`** — it was repeated verbatim in 7 places; each domain file now keeps only its trigger threshold, its return fields, and a pointer. Editing the protocol drops from seven edits to one, with no behavior change.
- Fixed a dangling reference in `deep/dining-rules.md`; it now resolves to the real §Batch Verification anchor.

## [0.15.0] — 2026-06-21

### Added
- Hotel hardware-freshness signal: hard-product vs soft-product split, two-tier read (opening/renovation year → recency-weighted recent-review proxy → 未能核实), and a Hardware field on every card, scout card, and comparison table.
- Recency-weighted reviews: last-12-month sentiment weighted ≥ lifetime aggregate; a negative hardware delta is surfaced, not averaged away.
- Intake §10 hardware preference (modern-hardware-preferred / heritage-OK / no-preference) driving §Hardware Weighting: disclose always, weight conditionally, proxy never forces `avoid`.
- knowledge-layers §3 carve-out: a recognized hotel brand does not get the landmark Reasoning-Layer pass for hardware/recency.
- travel-sources §Reading OTA Listings for Hardware Condition.

### Changed
- Hotel tier definitions rewritten as explicit AND-lists (incl. recency); "weak evidence" defined.
- Split independent-vs-guided out of weather-and-output.md into travel-mode.md (single responsibility).
- De-duplicated operating-status detection and the ≥2-source rule to single canonical homes.
- Trimmed SKILL.md restated web-verification body to a pointer.

## [0.14.0] — 2026-06-03

### Added

- **Channel ladder: JS-render + fingerprint-resistant render tiers — `travel-sources.md §Login-Wall Fallback`** — the channel order is upgraded from two rungs (static fetch → search-aggregator snippet) to a four-rung capability ladder: ① static fetch (no JS) ② JS-rendering headless browser ③ fingerprint-resistant render ④ search aggregators (guaranteed floor). Described by capability, never naming a specific tool; a runtime missing a rung skips to the next.
- **test-prompts.json case 25** — channel-ladder JS-render-tier regression test.

### Changed

- **`deep/dining-rules.md §2`** — clarified that the Google Maps banner needs a JS-rendering rung to reach; on a failed static fetch its absence is non-signal, never read as "open".
- **`hotel-selection.md §Progressive Search` + §Timeout Degradation** — "price unreachable" fallback gains a precondition: climb the render rungs first; the Timeout Degradation table gains a guard line: a static-fetch blank/302 is not counted toward degradation.
- **`travel-sources.md` Case A / Case B refactor** — Case A widened to "a live page recovered at any ladder rung is §2 verification"; Case B is "the authoritative page stayed walled at every available rung, only then the weak snippet bar," scoping the "Maps banner unreachable" claim to the static rung.
- **`knowledge-layers.md §6` exhaustion gate** — upgraded to "climb the channel ladder (JS / fingerprint-resistant render rungs), then ≥2 channels (≥1 aggregator)".
- **FUTURE.md §8** — authenticated-fetch direction marked "partially addressed by v0.14.0's render rungs"; §1 test-case count 24→25.
- **SKILL.md / VERSION / plugin.json / marketplace.json** — 0.13.0 → 0.14.0.

## [0.13.0] — 2026-06-03

### Added

- **Cross-strait / Greater China permits (NOT a visa) — `trip-prep.md §2` + `deep/trip-prep.md`** — main §2 gets one bullet: Mainland↔Taiwan, HK/Macau↔Taiwan and Mainland↔HK/Macau use permits + endorsements, not tourist visas; lists the routing pairs, treats the lead time like a visa lead time at intake. The deep file gets `§Cross-Strait Greater China Permits` with the full matrix (individual-vs-group eligibility, return-leg 台胞证/回乡证).
- **Thermal-immersion safety for vulnerable travellers — `safety-and-emergency.md §6` + deep §6** — new rule framed as thermal exposure for vulnerable travellers (children + elderly/cardiac + reuse of the existing pregnancy ≥40 °C note), in risk→trigger→action style: keep immersion brief, coolest pool, exit at first flushing/dizziness, hydrate, surface the facility's posted age-floor / time-limit. No fabricated pediatric threshold. Trigger is "an onsen appears in the itinerary".
- **Disaster / closure-status recheck — `safety-and-emergency.md §6` + deep §6** — new rule firing on a specific signal (named post-disaster closure status / active official advisory window / named seasonal hazard window per weather §1): recheck official closure status via the government tourism-board / national-park-authority / disaster-agency source class, 3–5 days before departure, appended as one line inside the existing pre-trip recheck block (dining §8).
- **test-prompts.json cases 21–24** — 21 cross-strait permit, 22 pediatric onsen, 23 Taroko post-quake disaster recheck, 24 integration.

### Changed

- **SKILL.md §Final Check** — zero new invariants (stays at 19): onsen carry-forward folded into the existing Intake carry-forward bullet; disaster recheck reworded the existing Pre-trip recheck bullet's trigger.
- **intake.md §7 Child carry-forward rule** gains one clause: "an onsen appears in the itinerary → carry the child band into thermal-immersion safety per safety §6."
- **FUTURE.md** — fixed the §2 line 41 wording; wrote in the `destinations/` migration trigger; updated §1 test-case count 19→24.
- **SKILL.md / VERSION / plugin.json / marketplace.json** — 0.12.1 → 0.13.0.

## [0.12.1] — 2026-06-02

### Fixed

- **snippet-level §2 bar reframed as Case A / Case B** — corrected the too-strict snippet bar:
  - **Case A (check first)** — if anonymous fetch of the authoritative platform (Tabelog / Dianping) already returns name + rating + price + ward, that **is** §2 verification: cite normally, no "not-live-page" qualifier, do not run the weaker aggregator bar.
  - **Case B (authoritative page walled)** — point #1 relaxed to "one authoritative-sourced snippet OR ≥2 independent aggregator hits."
- **§2 signal #3 "Google Maps Permanently-closed banner" is unreachable to anonymous fetch → made explicit** — the bar now says "do the strongest closure check the reachable channels allow and flag residual uncertainty."
- **hotel-selection.md §Progressive Search — added a "price unreachable" branch** — when name+area+rating are present but price isn't, mark the rate field `price requires login — verify on booking` rather than dropping the candidate or inventing a number.
- **test-prompts.json case 20** reframed to Case A / Case B assertions.

### Changed

- **SKILL.md / VERSION / plugin.json / marketplace.json** — 0.12.0 → 0.12.1.

## [0.12.0] — 2026-06-02

### Added

- **`travel-sources.md` §Login-Wall Fallback — snippet-level §2 evidence bar** — when the live page is login-walled, clear a restaurant from snippets only when **all four** hold — ① ≥2 aggregators surface the same name + address ② current-year / recent activity in the snippets ③ no closure language in any snippet ④ name + district match the address (§4). A snippet-cleared restaurant ships with a visible qualifier `（经聚合器快照核实，非活页 / verified via aggregator snippet, not live page）`; below the bar → search advisory card.
- **International-platform symmetry** — §Login-Wall Fallback's trigger generalizes from "China platforms login-walled" to access failure modes (login wall / 302 / blank / captcha / cookie-consent wall / rate-limit / geo-block), covering Booking.com / TripAdvisor / Google Maps / Tabelog.
- **test-prompts.json case 20** (`international-login-wall-snippet-bar`) — a Tokyo/Ebisu izakaya scenario simulating Tabelog 302 + Google Maps consent wall.

### Changed

- **Channel order consolidated (de-duplicated)** — makes `§Login-Wall Fallback` the single canonical source: the Source-Selection table row and `knowledge-layers.md §6` become pointers; the DuckDuckGo cell is reworded tool-agnostically.
- **SKILL.md / VERSION / plugin.json / marketplace.json** — 0.11.0 → 0.12.0.

## [0.11.0] — 2026-05-30

### Added

- **`travel-sources.md` §Login-Wall Fallback (Search Aggregators)** — new source class: general search aggregators (DuckDuckGo HTML endpoint / Bing), marked explicitly as a retry channel (the underlying datum still belongs to the original platform), not a primary source.
- **`knowledge-layers.md` §6 exhaustion gate** — hard rule added: a single platform's login wall / 302 / timeout / blank is NOT a search failure; before degrading to a search advisory card you must try ≥2 channels (≥1 search aggregator). Both hotel-flow `IF search fails` branches rewritten to match.
- **`dining-rules.md` §11 rationalization table + red flag** — nails two excuses and a STOP red flag: before writing a restaurant advisory card, ask "how many channels, and was one an aggregator?"
- **`dining-rules.md` §3 operating-hours gate** — "opening hours must cover the meal slot".
- **test-prompts.json case 19** (`login-wall-exhaustion-gate`) — Shunde lunch scenario simulating Dianping 302 + Amap login wall.
- **provenance.md** — added the missing `knowledge-layers.md` section and registered case 19's coverage.

### Changed

- **SKILL.md §Fallback Rules (Web verification stalls)** — added "a login wall / 302 / blank is not a failure — retry via a search aggregator (≥2 channels) per §6 exhaustion gate before degrading."
- **Version** — 0.10.0 → 0.11.0 (VERSION / SKILL.md / plugin.json / marketplace.json in sync).

## [0.8.0] — 2026-04-23

### Changed

- **Main reference files slimmed down** — the three heaviest files cut by -45%:
  - `budget.md`: 88 → 52 lines (-40%)
  - `dining-rules.md`: 190 → 110 lines (-42%)
  - `safety-and-emergency.md`: 205 → 104 lines (-49%)
  - All anchors preserved.
- **Introduced `references/deep/` opt-in subdirectory** — the trimmed-out extended content migrated to `references/deep/{budget,dining-rules,safety-and-emergency}.md`, read only when a main reference's pointer triggers a depth threshold.
- **SKILL.md adds a "Deep references (opt-in)" note** (3 lines, after Navigation).
- `scripts/check-size.sh` now also checks `deep/` with relaxed thresholds (> 400 warn / > 500 error).
- **`FUTURE.md` rewritten** — from "5 conditionally-triggered technical directions" to a strategic positioning + ecosystem roadmap: domain specialists land as separate skills routed by trigger words.

## [0.7.2] — 2026-04-23

### Added

- **`references/budget.md`** — new 4-section budget reference.
  - §1 Category split defaults by region band (East Asia / mainland China+SEA / Western Europe / Nordics-Iceland / US / Middle East / South+SEA rural — 7 tiers, each with 6 category percentages in local currency).
  - §2 Hidden-cost checklist in "situation → specific line item" format: entry/departure taxes, tipping layers, IC-card deposits, FX fees, DCC traps, duty-free liquid limits, self-drive hidden charges, peak surcharges, return-country customs.
  - §3 Refundable vs non-refundable decision: 7 triggers to spend the premium (age 70+, pregnancy 28w+, young kids, risk-window overlap, pending visa, narrow connection, business) + 4 scenarios to skip (solo flexible, short low-risk, already-flexible multi-leg, premium > 20% of lodging total).
  - §4 FX and payment timing: lock-rate / hold-currency / pay-by-card / pay-cash / refuse-DCC decisions, ordered by destination stability.
- SKILL.md Navigation gets a new row; Core Workflow §3 now references budget.md §1; Final Check upgrades its budget line from "present" to a 4-point audit (band · hidden costs · refundable · FX).
- `test-prompts.json` adds case 14 (Argentina 10 days, tight budget, FX-sensitive) — exercises all 4 budget.md sections. `provenance.md` adds the budget.md section plus case 14's trip-prep §3 and Fallback Rules references.

## [0.7.1] — 2026-04-23

### Fixed

- **Plugin metadata version drift** — `.claude-plugin/plugin.json` and `.claude-plugin/marketplace.json` (two places) bumped from `0.5.2` to `0.7.1`.

### Added

- **Release hygiene pack** — four checks:
  - `scripts/check-version.sh` — VERSION must agree with SKILL.md, plugin.json, marketplace.json; any drift exits 1.
  - `scripts/check-size.sh` — SKILL.md > 250 lines → error; `reference/*.md` > 220 warn / > 260 error.
  - `scripts/check-all.sh` — aggregator runs `check-links.sh` / `check-provenance.sh` / `check-version.sh` / `check-size.sh` in one command.
- README / README_CN Release checklist now points to `scripts/check-all.sh`.

### Added

- **Rule Provenance mechanism**
  - `scripts/check-provenance.sh` — verifies that every `rule_refs` anchor in `test-prompts.json` actually points to a heading in the target rule file. Zero dependencies, with a jq fast path when available.
  - `skills/jhins-trip-planner/references/provenance.md` — reverse index (rule → cases that cover it).
  - SKILL.md top meta line adds a pointer to provenance.md.
  - FUTURE.md §1 (test automation) updated.

## [0.6.4] — 2026-04-22

### Changed

- SKILL.md §Confirmation Checkpoints gets a batching rule: multiple intake-phase checkpoints can be asked in a single batch (max 3, priority order legal/safety > scheduling > preference); mid-flight checkpoints (budget overage, restaurant swap, pace/theme conflict) still fire **one at a time**.
- dining-rules.md §3 peak list now covers Eid al-Fitr / al-Adha: `Middle East Ramadan (daytime closures) + Eid al-Fitr / al-Adha (2–4 day public holidays, date shifts by moon sighting, many venues closed or on special hours)`. Previously only Ramadan was listed.

## [0.6.3] — 2026-04-22

### Added

- `.gitignore` — explicitly excludes `session-learnings-*.md` (personal session notes) and locally generated cache directories from git.
- `FUTURE.md` item 1 gets a clarification: the `rule_refs` field in `test-prompts.json` is a human-readable annotation, not a machine assertion; `check-links.sh` does not scan JSON.

## [0.6.2] — 2026-04-22

### Added

- `VERSION` file, this `CHANGELOG.md`, and `FUTURE.md` — versioning infrastructure. SKILL.md now shows the current version number at the top.
- CHANGELOG backfilled to v0.3.0.
- FUTURE.md records 5 conditionally triggered future directions (test automation / thresholds.json / destinations/ split / triggers matrix / agentification).

## [0.6.1] — 2026-04-22

### Added

- `scripts/check-links.sh` — bash script that scans the skill package and validates cross-file references: every `[text](file.md)` points to a real file, every `§Anchor` matches a heading in the target file, orphan reference files are warned.
- Smart anchor parsing.

## [0.6.0] — 2026-04-22

### Added

- **Accessibility capture** (`intake.md §6`) — wheelchair / dialysis / in-cabin oxygen / pregnancy / service animal / allergies carry-forward. Each category must be explicitly resolved in downstream hotel / attraction / transport cards.
- **Children age banding** (`intake.md §7`) — 0-2 / 3-5 / 6-9 / 10-14 / 15-17, each band mapping to different attraction / lodging / restaurant constraints.
- **Transit visa blind spots** (`trip-prep.md §2`) — US has no sterile transit, Hong Kong 24/72/168h, Dubai stopover, Singapore VFTF, Schengen ATV-required countries.
- **Interline baggage conflicts** (`transportation.md`) — piece-vs-weight system clashes, self-transfer time budgeting, duty-free liquid re-screening, cabin-bag size mismatches.
- **Climate shift risk** (`weather-and-output.md §1`) — European summer heat waves, earlier cherry blossoms, late-season typhoons, North American wildfire smoke, coral season disruption. Any use of seasonal averages must carry a disclaimer.
- **Ethical tourism guardrails** (`safety-and-emergency.md §6`) — 7 categories of default redirects (captive wildlife / orphanage voluntourism / long-neck photography / turtle contact, etc.).
- **Religious festival expansion** (`trip-prep.md §6`) — beyond Ramadan, adds Holi / Songkran / Shabbat / Buddhist Lent, each in "situation → specific action" format.
- **Guided vs independent decision** (`weather-and-output.md §4`) — 7 conditions that trigger a guided-tour recommendation + 4 scenarios for staying independent.
- **Payment friction in practice** (`trip-prep.md §3`) — destination-specific friction for China / Japan / Iceland / Germany-Austria / India / Argentina / United States.
- **Minimum viable brief threshold** (`intake.md §2`) — with destination + dates + party + budget in hand, detailed planning can proceed; pace/theme have defaults and do not block.
- **Capture relevance rule** (top of `intake.md`) — irrelevant captures should not be mechanically asked (two adults: skip accessibility; no kids: skip age banding).
- **Peak-period pre-trip recheck now covers planning-only mode** — SKILL.md Mode-Specific Scope adds one line.

### Changed

- **SKILL.md slimmed by 44%** (331 → 190 lines). Adds a North Star + Navigation table; rule details move down into their reference files, SKILL.md keeps only pointers.
- **Split `planning-rules.md`** into three focused files:
  - `intake.md` (142 lines) — §1-§10 numbered, capture + carry-forward
  - `trip-prep.md` (108 lines) — §1-§7 numbered, visa + payment + SIM + insurance + etiquette + safety pointer
  - `weather-and-output.md` (70 lines) — weather + output + downstream pointers + independent-vs-guided
- **`test-prompts.json` structured** — the prose `expected` field is replaced with machine-checkable `assertions` (13 cases).

## [0.5.2] — 2026-04-22

### Added

- **Safety & Emergency module** (`safety-and-emergency.md`) — destination-specific emergency numbers (police / fire / ambulance / tourist police), one foreigner-friendly hospital per city, home-country embassy / consulate with after-hours line, insurer claim path (not just purchase), step-by-step theft / loss response (passport, cards, phone, luggage), destination-specific risk phrased as **risk → specific trigger → specific action**.
- **Partial-number ban** — consular and hospital phone numbers must be complete and verified, or left empty with an explicit "→ Fetch from official site before departure: {URL}" pointer. No skeleton placeholders like `+81-3-xxxx-xxxx` that look real under stress.
- **Authoritative-platform rule for safer-venue selection** — when risk mitigation tells the traveller how to pick a restaurant / operator / taxi stand, recommendations must cite the destination-authoritative platform (DTCM-certified list for Dubai tour operators, Gambero Rosso / TheFork / Dissapore for Rome dining, Tabelog for Tokyo, Dianping for mainland China), not TripAdvisor by default.
- **Local etiquette & cultural norms at intake** — `planning-rules.md` §Trip Preparation now covers dress codes (mosques / temples / Michelin), tipping norms per region, shoes-off rules, photography restrictions (Kyoto Gion, religious interiors, Middle East airports / military), public-behavior lines (PDA / drinking-in-public / head / feet / left-hand), bargaining etiquette, and festival sensitivities (Ramadan / Sabbath / Buddhist Lent). Every item phrased as **situation → specific action**.
- **Pace / theme / moveable-festival confirmation checkpoints** — SKILL.md adds 4 new intake-time checkpoints: pace ≠ density mismatch, multi-theme conflict, pace × adventure sub-intensity orthogonal conflict (e.g., `leisurely` + sunrise-hike must be resolved per-day), Ramadan / moveable religious-festival overlap (reconfirm the year's exact dates from an official source before drafting dining / etiquette).
- **Adventure sub-intensity at intake** — when the user picks `adventure & outdoor`, the skill captures the single-day intensity ceiling (sunrise-hike / full-day trek / open-water dive / multi-pitch climb / whitewater rafting). These override the nominal pace and are not interchangeable.
- **Chronic medication at intake** — long-term prescription medication is captured as a **generic drug name** (not brand) and carried into the Trip Preparation parallel row schema, so per-country legality flags surface before drafting — never re-asked in the safety section.
- **Minors crossing borders** — `planning-rules.md` §Visa and Entry captures notarized-consent / translated-birth-certificate / apostille requirements for minors travelling with only one parent (high-enforcement destinations: UAE, Saudi Arabia, South Africa, Mexico, several EU members), raised at intake rather than at the airport.
- **Parallel verification for multi-country / multi-city trips** — any trip crossing ≥ 2 countries spawns 2 parallel sub-agents by country returning a structured row (visa + processing time · entry requirements · primary currency + dominant payment methods · recommended SIM / eSIM · destination-specific etiquette red flags · chronic-medication legality flag · minors-documents flag · source URLs · research date). Any trip crossing ≥ 2 cities spawns 2–3 sub-agents for the full safety block per city. Hotel shortlists > 4 candidates and specialty shortlists > 5 candidates also gain parallel verification.
- **Moveable-festival calendar sources** — `travel-sources.md` adds UAE Moon Sighting Committee, Saudi Umm al-Qura calendar, Israel Ministry of Religious Services, Thailand Buddhist Lent calendar as authoritative year-specific sources (±1 day last-minute moon-sighting shift).
- **DTCM certified tour-operator list** — `travel-sources.md` adds the Dubai Department of Economy and Tourism certified list as the primary source for desert safari / guided-tour vetting in Dubai.

### Changed

- Final Check audits the intake-carry-forward chain (chronic-medication generics → Trip Preparation row → Safety §2; minors documents raised at intake; Ramadan / moveable-festival date verified from official source before drafting).
- Final Check adds a Pace & theme row (daily density matches chosen pace; theme conflicts resolved before drafting; adventure sub-intensity reconciled per day).
- Peak-period recheck block is now single-sourced in `dining-rules.md` §3 and referenced elsewhere (no more duplicated peak-list inventory).
- Fallback Rules unify web-verification thresholds (restaurants / hotels / specialties / transport / consular-safety) into a single batch table.
- `test-prompts.json` adds three v0.5.2 scenarios: id:11 (Bali adventure + wellness pace-theme conflict), id:12 (Japan-Korea-Thailand spring-festival multi-country with chronic medication), id:13 (Dubai with 8-year-old during Ramadan).

## [0.5.1] — 2026-04-21

### Added

- **Self-drive planning hardening** — aligned with the dining-rules rigor model.
  - **Route-book app per self-drive day** — `transportation.md` §Rental Car / Self-Drive prescribes the on-the-ground navigation app: **Amap** as the route book for mainland China driving; **Google Maps** elsewhere, with regional fallbacks (Yandex / Naver / Kakao / Waze) where Google coverage is weak or blocked. Each driving day saved as a named multi-stop route; offline-map download required for low-signal segments (Iceland Highlands / F-roads, US national parks, Australian outback, Tibetan plateau, remote coastal routes).
  - **Driver-readiness intake triad** — `planning-rules.md` §Intake captures three driver-readiness elements whenever the user chooses self-drive: (1) **licence validity at destination** (mainland China does not recognise foreign/IDP; Japan requires JAF translation); (2) **driving side** (LHD vs RHD, with an adaptation-day recommendation for first-time side switchers); (3) **daily driving-time ceiling** (default 6h solo fit adult; 4–5h with elderly/kids/pregnant/pets; 3–4h on high-altitude or mountain days).
  - **Self-drive fallback branches** — SKILL.md Fallback Rules add four self-drive edge cases: licence not recognised at destination; long stretches of low/no cellular signal (require offline-map download + fuel-gap flagging); first-time driving on the opposite traffic side (short adaptation first leg, not the longest transfer); vulnerable co-travellers or mountain/high-altitude routes (lower the daily ceiling).
  - **Self-drive day card three required fields** — each driving day carries **total distance (km) · total driving time · longest single uninterrupted driving segment**, analogous to the four restaurant fields in `dining-rules.md` §5. All three must fit under the intake ceiling; otherwise split the day or drop a stop.
  - **Confirmation checkpoint for self-drive overage** — finalising a driving day that exceeds the intake ceiling now triggers explicit user confirmation, alongside existing checkpoints (budget > 15%, restaurant swap cascade, peak-season recheck).
  - **Offline-map download in pre-trip checklist** — `planning-rules.md` §Communication adds offline-map download for any trip segment crossing low/no cellular signal areas.

### Changed

- Final Check includes a `Self-drive` verification row (intake captured · day card three fields · app named · offline-map on checklist).
- `Minimal Output Shape`, `guide-redesign` block, and `Default Page Shape` all list self-drive card fields so the output contract is explicit.
- `test-prompts.json` adds two self-drive scenarios: id:9 (Western Sichuan domestic self-drive with elderly passengers) and id:10 (Iceland Ring Road international self-drive with LHD→RHD switch).

## [0.5.0] — 2026-04-21

### Added

- **Dining rules** — dedicated `dining-rules.md`: cross-day cuisine-diversity matrix, operating-status verification in the destination's language (closure / on-hold / relocated / rebuilt notices, plus "Permanently closed" on Google Maps), target-date operating calendar (weekly closures + destination-specific peak closures), ward/address consistency, four-field restaurant card (cuisine · platform rating · walking time from anchor · per-person price band in local currency), 10-minute walking radius, reservation channels + lead time, pre-departure peak recheck block, restaurant swap cascade, batched parallel verification.
- **Restaurant quantitative benchmarks** — platform-specific rating floors (Tabelog compressed scale ≥ 3.45/3.55/3.80; Dianping ≥ 4.5; TripAdvisor ≥ 4.0; Google Maps ≥ 4.3; local-authority alternates like TheFork / Yelp / OpenRice / Zomato). Per-person price tiers (Value / Mid / High) are always in **local currency** with destination-calibrated anchors, not a fixed JPY band.
- **Parallel sub-agent verification protocol** — for any trip with 5+ venues, verification runs as a batch through 2–3 parallel sub-agents returning structured rows (operating status · address · closures · peak-season notes · reservation channel · source URL).
- **Peak-period pre-trip recheck block** — trips overlapping destination-specific peaks (Japan GW / Obon / New Year; China Spring Festival / National Day; European Christmas / Easter / August holiday; US Thanksgiving / Christmas; Middle East Ramadan) carry a "3–5 days before departure" recheck block listing irregular-closure and peak-closure-risk venues by name and target date.
- Renamed the skill to `jhins-trip-planner` (previously `travel-itinerary-redesign`).

### Changed

- Data traceability tightened: explicit "do not trust restaurants from training data" rule — every restaurant's current status must be verified before appearing in the output.
- Food preference intake now captures three binding elements: **meal slot × cuisine × area**. "X or Y" cuisine requests produce two main-line candidates, not a merged pick.
- Swap cascade checkpoint: after any restaurant / hotel / anchor swap, run the §9 cascade (daily card, detail section, pre-trip recheck block, nav anchors, cuisine matrix) and confirm with the user.
- New web-verification fallback: if WebFetch stalls or a venue ID resolves to a relocated business, do not guess and do not silently drop — retry via a different source, or escalate to parallel sub-agents.
- Test suite adds cases across Japan GW and European Christmas so the peak-period rigor is not only tested against Japan.

## [0.4.0] — 2026-04-20

### Added

- **Local specialties** — `local-specialties.md`: three-stage filtering / signature · recommended · niche · skip tiering / customs and transport constraints / embedding shopping stops near their production origin.
- **Travel sources** — `travel-sources.md`: canonical data-source inventory (platform × purpose matrix) + citation format + rating thresholds.
- **Data traceability hard constraint** — all prices / schedules / ratings / availability must cite source + research date; never fabricate specific flight numbers / train numbers / shop names.

### Changed

- A bundle of optimizations after 11 rounds of internal skill quality iteration (the items below):
  - Dominant-mode transport routes (e.g., Shanghai → Hangzhou high-speed rail) no longer block on preference questions — the primary mode is given directly with alternatives listed.
  - Intake batching: when 3+ core inputs are missing, the first 2–3 questions are batched; vague requests get destination inspiration.
  - Budget overage checkpoint fires at 15% threshold.
  - Conflicting constraints fallback: explicit conflict exposure + prioritization options.
  - Last-minute trip (within 48h) fallback: skip booking-window advice, prioritize real-time channels.
  - Buffer time criteria quantified: nearby (~1 km / 10-min walk) vs cross-district (transit / >1 km) vs with-luggage (+10–15 min).
  - Output verification replaced "check screenshots" with concrete HTML validation criteria (375px viewport, broken anchors).
  - Workflow renumbered to a continuous 1–11 sequence.
  - Editing Rules deduplicated; Final Check refactored to reference canonical sources.
  - Evidence standards in `hotel-selection.md` and `transportation.md` now cross-reference `travel-sources.md`.

## [0.3.0] — 2026-04-19

### Added

- First version-numbered release. Pre-existing coverage: intake order, hotel selection, transport baseline rules, mode-specific scope table, multilingual auto-detection.
- License switched to MIT (briefly used CC BY-SA 4.0 before).

## [0.2.0] — 2026-04-18

### Added

- Comprehensive trip preparation (visa, payment, SIM, insurance).
- Booking rules and J-person rigor.
- Mode-specific scope table.
- Enhanced hotel-selection specificity.
- Trigger words in frontmatter.
- De-duplicated transport rules across files.
- Comprehensive transportation planning.

## [0.1.0] — 2026-04-17

### Added

- Initial skill with day-by-day itinerary workflow.
- Plugin-first repository layout.
- Claude Code and Codex installation support.

## Earlier (unversioned) — 2026-04-19 to 2026-04-20

- Initial `travel-itinerary-redesign` skill: three planning modes (planning-only / guide-redesign / existing-page-refactor) + weather awareness + baseline intake question order + skill plugin structure.
