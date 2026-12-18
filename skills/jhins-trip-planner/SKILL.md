---
name: jhins-trip-planner
description: >
  End-to-end travel planning, itinerary guide design, and existing trip-page refactoring covering destinations, round-trip transport, hotels, dining, attractions, budget, packing, safety, and local specialties — domestic or international, solo or group, self-drive or guided. Use whenever the user asks to plan a trip, organize travel notes into a guide, or get travel advice. Do not use for non-travel planning (project schedules, study plans, meal prep, or general geography trivia).
  Trigger words: 旅行规划, 行程安排, 旅行攻略, 交通规划, 酒店推荐, 餐厅推荐, 帮我规划旅行, 出行计划, 行前准备, 特产推荐, 手信, 伴手礼, 预算估算, trip planning, travel itinerary, travel guide, plan a trip, itinerary redesign, hotel recommendations, restaurant recommendations, local souvenirs, jhins-trip-planner.
compatibility: Requires web search/fetch for live verification of prices, schedules, and venues; Node.js optional for running assets/validate.js on HTML deliverables.
metadata:
  version: "0.22.0"
  author: jhinzzz
---

# Jhins Trip Planner

Version: **0.22.0**

## North Star

The goal is a trip the user will actually enjoy and remember. The rules below exist to prevent fabrication and preserve real constraints — not to generate rule-satisfying reports. When a rule and the user's experience conflict, surface the conflict rather than silently satisfying the rule.

## Navigation

**Always** = read at the start of any trip request. **On trigger** = read only when the trigger fires. This table is the *only* router — later sections state rules, not pointers.

| Read this | When | Tier |
|---|---|---|
| [intake.md](references/intake.md) §§0–4 | Profile recall, defaults-first brief capture, MVB threshold, theme, pace | **Always** |
| [knowledge-layers.md](references/knowledge-layers.md) §§1–3 | Classifying named entities and applying Tier A/B/C verification | **Always** |
| [intake.md](references/intake.md) §§5–10 | Conditional captures: medication, accessibility, child bands, self-drive triad, food triad, hardware & transport | On trigger |
| [travel-sources.md](references/travel-sources.md) | Platform selection, rating floors, OTA hardware reading, login-wall channel ladder | On trigger |
| [knowledge-layers.md](references/knowledge-layers.md) §§4–6 | Destination inspiration, search advisory cards, exhaustion gate | On trigger |
| [trip-prep.md](references/trip-prep.md) | International or cross-border trip: visa/permits, transit visa, payment, SIM, insurance, etiquette, festivals | On trigger |
| [weather-and-output.md](references/weather-and-output.md) | Weather (incl. climate-shift risk); producing markdown / HTML files | On trigger |
| [assets/trip-data.schema.md](assets/trip-data.schema.md) | Emitting or editing an HTML deliverable (`trip` JSON contract + `assets/template.html`) | On trigger |
| [travel-mode.md](references/travel-mode.md) | Independent-vs-guided decision, private-guide inserts, licensed-operator vetting | On trigger |
| [transportation.md](references/transportation.md) | Round-trip transport, booking windows, arrival times, transfers, self-drive route-book, multi-carrier luggage | On trigger |
| [budget.md](references/budget.md) | Budget breakdown, hidden costs, refundable-vs-not, FX / payment timing | On trigger |
| [hotel-selection.md](references/hotel-selection.md) | Hotel shortlist requested | On trigger |
| [dining-rules.md](references/dining-rules.md) | Any restaurant enters the draft | On trigger |
| [attractions.md](references/attractions.md) | Any attraction enters the draft — booking lead times, capacity, timed-entry, last-admission, seasonal closure, lead anchor | On trigger |
| [local-specialties.md](references/local-specialties.md) | Souvenirs, 特产, 手信 | On trigger |
| [safety-and-emergency.md](references/safety-and-emergency.md) | Multi-day itinerary or any full trip plan | On trigger |
| [final-check.md](references/final-check.md) | Once right before finalizing a full plan or guide deliverable | On trigger |

Follow the pointer instead of restating rules from a reference file.

**Deep references (opt-in)**: `references/deep/` holds extended tables and destination-specific detail for `budget.md`, `dining-rules.md`, `intake.md`, `safety-and-emergency.md`, and `trip-prep.md`. Open a deep file only when its main reference points there or the request hits a stated depth trigger (5+ restaurants, cross-currency + tight budget, multi-city international safety, accessibility/minors, high-risk transit or payment friction).

## Data Traceability (Hard Constraint)

Every factual claim — flight/train numbers, fares, schedules, hotel names, restaurant names, shop names, prices, ratings — must cite a real source and research date using this compact format:

- Inline: `(来源: 携程, 2026-04-18)` or `(Source: Booking.com, checked 2026-04)`
- Price: `¥400–¥650/晚 (携程, 2026-04-18)` · Rating: `大众点评 4.8分` / `TripAdvisor 4.5/5` · Schedule: `(12306, 查询日期 2026-04-18)`

Apply verification depth by failure impact per [knowledge-layers.md](references/knowledge-layers.md) §3:
- **Tier A** (restaurant status, capacity-capped booking, visa/entry, round-trip transport, disaster closures, hotel existence) requires ≥2 independent sources and live verification. For hotels, use progressive search per [hotel-selection.md](references/hotel-selection.md) §Progressive Search.
- **Tier B** (opening hours, weekly closures, ticket price ranges, walking times, shop hours) requires 1 authoritative source + date.
- **Never trust restaurants from training data.** Verify every restaurant's operating status against the **target date** per [dining-rules.md](references/dining-rules.md) §§2–3 before it appears in output.
- When data is unavailable, give a typical range labeled `approximate` and explain why; for Local Knowledge items whose verification fails after the exhaustion gate, degrade to a search advisory card ([knowledge-layers.md](references/knowledge-layers.md) §§5–6).
- Labels: single-source → `approximate`; multi-source confirmed → `verified`; insufficient → `verify locally`. Flag any data older than 3 months.

## Classify The Task First

1. `planning-only` — advice, outline, or recommendation. Conversational or markdown outline only, unless files are explicitly requested.
2. `guide-redesign` — reusable guide / page / shareable artifact. Produces markdown + HTML per [weather-and-output.md](references/weather-and-output.md) §2.
3. `existing-page-refactor` — subtype of `guide-redesign` where existing content must be preserved and re-mapped before new planning.

When a request could fit both `planning-only` and `guide-redesign`, confirm once before generating files.

## Mode-Specific Scope

Use the lightest path that fits; start lighter when in doubt:

| Step | `planning-only` | `guide-redesign` / refactor |
|---|---|---|
| Trip prep (visa, payment, SIM, insurance, etiquette) | Critical flags only | Full checklist |
| Safety & emergency | Short block (numbers + insurer + embassy one-liner) | Full section per [safety-and-emergency.md](references/safety-and-emergency.md) |
| Inventory | Brief + constraints | Full page map |
| Transport | Summary (mode, window, price, timing) | Full cards per [transportation.md](references/transportation.md) |
| Timeline + budget | Day-by-day outline + budget estimate | Full daily cards + category budget |
| Local context (dining / shops / attractions) | Key items inline with booking lead times | Full embedded blocks with buffers |
| Hidden-mode friction | Skip | Convert tabs/modes to open anchors |
| Weather | Apply | Apply |
| Hotels | Direction if requested or full multi-day brief | Full shortlist with cards |
| Local specialties | Signature items if relevant | Full cards per [local-specialties.md](references/local-specialties.md) |
| Pre-trip recheck (peak-period overlap) | Short block (dates + names) per [dining-rules.md](references/dining-rules.md) §8 | Full block per §8 |
| Readability & responsive layout | Conversational | Guide-style chips/tables; desktop 2-col, mobile 1-col |
| Verify | Advice completeness | `validate.js` (HTML) + [final-check.md](references/final-check.md) |

## Language

- Detect the user's language from their first message and follow language switches mid-conversation.
- Place names: user's language first, local-language in parentheses on first mention (e.g., "东京（Tokyo）" or "Tokyo (東京)").
- Skill instructions are in English for LLM readability; output always matches the user's language.

## Intake

Follow [intake.md](references/intake.md) for profile recall, defaults-first brief capture, minimum-viable-brief threshold, relevance rule, and conditional captures. Start detailed planning only after the brief crosses the minimum-viable threshold in [intake.md](references/intake.md) §2. For destination-inspiration flows ("推荐个地方"), use the objective destination-matching framework in [knowledge-layers.md](references/knowledge-layers.md) §4 with no named entities.

## Confirmation Checkpoints

Pause and confirm before crossing any of these — rule bodies live in the referenced files.

**Batching rule**: checkpoints firing at **intake time** fold into the single batched intake question ([intake.md](references/intake.md) §1 step 3) — up to four items, ranked by risk (legal/safety > scheduling > preference), rest deferred. **Mid-flight checkpoints** (budget overage, swap cascade, pace/theme conflict discovered while scheduling) are asked **one at a time** to keep decisions isolated.

- Switching from advice/outline into markdown + HTML deliverables
- Replacing an existing page structure (vs. reorganizing inside it) or dropping existing venues/notes
- Choosing a transport mode when the user has stated no preference
- Treating missing dates, destination, or budget as permission to invent specifics
- Budget overage >15% — present overage, suggest trims, confirm
- Restaurant/hotel/anchor-attraction swap after first draft — run the swap cascade ([dining-rules.md](references/dining-rules.md) §9)
- Capacity-capped or timed-entry attraction unavailable for target date — surface and offer date shift or substitute anchor ([attractions.md](references/attractions.md) §1)
- Publishing a peak-overlapping trip without the single "3–5 days before departure" recheck block ([dining-rules.md](references/dining-rules.md) §8)
- Self-drive day exceeding the intake driving-time ceiling ([intake.md](references/intake.md) §8)
- Daily stop density exceeding the chosen pace, or conflicting themes (e.g., `adventure` + `wellness`, `photography` + `family-young-kids`), or `leisurely` paired with high-intensity adventure sub-activities — reconcile per day before drafting
- Trip window overlapping **Ramadan or a moveable religious festival** — verify year-specific dates from an official calendar before drafting etiquette/dining

## Fallback Rules (When Evidence Is Incomplete)

Degrade gracefully — state what is missing and apply the matching fallback:

- **Missing dates / destination** → scaffold mode; surface assumptions; skip day-by-day sequencing.
- **Missing budget / food preferences** → neutral structure; mark hotel/dining as provisional.
- **No reliable forecast** → seasonal averages labeled `approximate` + climate-shift disclaimer ([weather-and-output.md](references/weather-and-output.md) §1).
- **Weak hotel evidence** → cap at backup/niche/omit per [hotel-selection.md](references/hotel-selection.md); degrade to search advisory card on timeout.
- **Missing transport preference** → present dominant mode with alternatives and confirm, or compare competitive modes and wait.
- **Transport / ticket / off-peak data unavailable** → use sourced ranges for transport; label tickets "advance booking likely required — verify"; omit unverified off-peak timing.
- **Visa / entry unknown** → flag before booking; assume nothing.
- **Self-drive infeasible/risky** → follow [transportation.md](references/transportation.md) §Rental Car / Self-Drive.
- **Last-minute trip (≤48h)** → real-time channels only; warn about availability/price; skip visa-dependent options.
- **Conflicting constraints** (e.g., luxury on tight budget, 10 stops in 2 days) → surface the conflict and offer 2–3 prioritization choices.
- **Thin specialty data** → category guidance + `verify locally`, or search advisory card when unverified.
- **Contradictory existing content** → preserve source facts and flag the conflict instead of inventing a resolution.
- **Web verification stalls** → a login wall / 302 / blank on one platform is **not** failure; climb the channel ladder and satisfy the exhaustion gate ([knowledge-layers.md](references/knowledge-layers.md) §6) before degrading.
- **Batch verification** → fan out parallel sub-agents per §Batch Verification below when the list reaches ≥5 items or ≥2 cities/countries.

## Batch Verification

Verification fans out **once per itinerary**, not once per domain. One sub-agent per geographic slice verifies every domain item in that slice so fetches stay out of the main conversation and no entity is fetched twice.

**Single trigger**: the combined Tier-A + Tier-B verification list ([knowledge-layers.md](references/knowledge-layers.md) §3) reaches **≥5 items**, or the trip spans **≥2 cities or countries**.

1. Draft the itinerary skeleton first — names selected, unverified.
2. Compute the combined Tier-A + Tier-B list across all domains in one step.
3. Slice by **geography** (city, then district). Attach country-level items (visa/entry/payment/SIM, nationwide emergency numbers) to **one** slice per country.
4. Fan out **one sub-agent per slice** (typically 2–4, uncapped for multi-country trips; even a single geographic slice uses one sub-agent to isolate fetches).
5. Each sub-agent returns **one structured row per item** using its domain's return fields (`dining-rules` §10 · `hotel-selection` §Parallel Verification · `local-specialties` §Parallel Verification · `attractions` §Verification and Fallback · `safety-and-emergency` §9 · `trip-prep` §1) and independently obeys its domain's degradation/exhaustion rules.
6. The main conversation synthesizes, de-duplicates across slices, and decides the final output.
7. Emit one status line: `Dispatched N sub-agents for verification across M slices`.

## Core Workflow

1. **Inventory** the brief or existing page. Preserve all existing facts; move instead of deleting.
2. **Plan round-trip transport first** ([transportation.md](references/transportation.md)). Anchor arrival day forward from realistic "available in the city" time; anchor departure day backward from the hard cutoff (factoring hotel check-out + luggage).
3. **Build the day-by-day timeline & budget** using day archetypes (`arrival`, `city`, `day-trip`, `weather-buffer`, `food-day`, `departure`) and category budget ([budget.md](references/budget.md) §1–§2). Compare total against stated budget.
4. **Embed local context per day** — dining ([dining-rules.md](references/dining-rules.md)), attractions ([attractions.md](references/attractions.md)), intra-city transit, and self-drive route-book fields when applicable. Apply transition buffers between activities: **nearby** (≤1 km) 15–20 min · **cross-district** 30–45 min · **with luggage** +10–15 min (default to the longer tier when uncertain).
5. **Adapt to weather, hotels, and specialties** — apply weather/climate-shift rules ([weather-and-output.md](references/weather-and-output.md)), hotel evidence/hardware cards ([hotel-selection.md](references/hotel-selection.md)), and geographic specialty embeds ([local-specialties.md](references/local-specialties.md)).
6. **Format for scannability & portability** — compact tables/chips, open anchors (no hidden core tabs unless requested), responsive layout for HTML deliverables using [assets/template.html](assets/template.html) and `<script id="trip-data">`.
7. **Verify before finishing** — run §Final Check below.

## Final Check

Before emitting a full plan or guide deliverable:
1. For HTML deliverables, run `node <skill-dir>/assets/validate.js <file.html>` (where `<skill-dir>` is the directory containing this `SKILL.md`, e.g., `${CLAUDE_PLUGIN_ROOT}/skills/jhins-trip-planner`) and fix every reported error.
2. Read [final-check.md](references/final-check.md) once and judge the draft against all 20 self-contained assertions without reopening other references unless a check fails.

## Minimal Output Shape

- **`planning-only`**: Trip summary (theme + pace) · assumptions/missing inputs · trip-prep & etiquette flags (international) · round-trip transport · day-by-day outline with pace-calibrated buffers (plus self-drive fields if applicable) · budget estimate · hotel direction if in scope · signature specialties if relevant · weather/packing notes · short safety block · sourced prices/schedules.
- **`guide-redesign` (default page skeleton)**: Hero summary (theme + pace) · trip-prep checklist · destination-triggered etiquette · round-trip transport cards · prep/packing · daily itinerary cards · reservation/ticket deadlines · hotel shortlist (check-in/out + luggage) · category budget · specialty cards · embedded dining/shopping/transit notes · single pre-trip recheck block (if peak/disaster triggered) · full safety & emergency section · reference appendix · sourced claims. When asked for a reduced page, drop the reference appendix first, then the pre-trip recheck block (only if untriggered); **always retain** safety & emergency, both transport legs, and budget breakdown.
