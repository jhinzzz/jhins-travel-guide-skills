# Final Check

Judge the drafted output against the assertions below before handing it to the user. Each assertion is decidable by reading the draft — **do not reopen other reference files to run this check**. If an assertion fails, open only the reference that owns the rule and fix the draft.

## Mechanical Check First (HTML Deliverables)

When the deliverable is HTML, run the validator first (resolve `<skill-dir>` to the directory containing `SKILL.md`, e.g., `${CLAUDE_PLUGIN_ROOT}/skills/jhins-trip-planner` in a Claude Code plugin):

```bash
node <skill-dir>/assets/validate.js <file.html>
```

Fix every error it reports. It checks field presence, source/date pairing, staleness (>90 days), both transport legs, budget presence, single `leadAnchor` per day, signature ≥2 sources, partial phone numbers, date continuity, and coordinate sanity mechanically — leaving you the judgement calls below.

## Self-Contained Assertions

- **Output mode**: the artifact type matches what was asked — markdown/chat for `planning-only`, markdown + HTML for `guide-redesign` / `existing-page-refactor`.
- **Trip prep** (international): visa + transit-visa status · payment method · SIM/eSIM · insurance · etiquette items · religious/festival overlap all present as named lines, not "check before you go". Accessibility captures from intake appear resolved by name.
- **Weather**: every assumption is visible (forecast vs seasonal average, stated which). If seasonal averages were used, the climate-shift disclaimer is present.
- **Fallback labels**: every incomplete-evidence spot carries a visible label — `approximate` · `verify locally` · `未能核实` · or a search advisory card. No silent gaps.
- **Hotels**: every card carries 8 fields — name+tier · area · transit · nightly rate range (with currency + source + date) · budget fit · why this tier · verdict · Hardware (renovation year, or recent-review proxy, or `未能核实`). Check-in/check-out times and luggage storage stated. A dated-hardware caution chip appears wherever the Hardware line is a Tier-2 proxy that reads negative.
- **Transport**: both outbound and return legs present. Every card carries 9 fields — mode and route · booking window · booking channel · schedule or frequency · seat class and price range · recommended arrival time · hard cutoff time · transfer details · backup option. Arrival day is anchored forward from realistic "available in the city" time; departure day is anchored backward from the hard cutoff.
- **Budget**: a named region band is cited; theme adjustment stated or explicitly "none"; hidden costs listed where triggered; refundable-vs-non decisions stated where the party mix triggers it; for cross-currency trips the assumed FX rate + rate date appear. If the total exceeds the stated budget by >15%, the confirmation happened before this draft.
- **Local context**: every bookable item states its booking lead time or current status. Every inter-activity gap carries a buffer matching its tier (nearby 15–20 min · cross-district 30–45 min · +10–15 min with luggage). Off-peak timing claims are cited or absent.
- **Dining**: every restaurant carries 4 required fields — cuisine category · platform rating · walking time from the day's anchor · per-person price band. Operating status was verified against the target date (not the typical week), with source + check date. Weekly closures cleared. Restaurant and its stated district/ward agree. Reservation channel + lead time present where the venue needs one. The destination's signature category occupies a slot before diversity is considered.
- **Attractions** (when present): every card carries 7 fields — name+category · booking (lead time + channel + status) · time slot or hours + last admission · target-date status · ticket price range · accessibility/child notes · verdict. Scheduled against last admission, not closing time. Exactly one lead anchor per day. Daily stop density matches the stated pace.
- **Self-drive** (when applicable): every driving day states distance · driving time · longest single segment · route-book app. Licence validity at the destination, driving side, and the intake driving-time ceiling are all respected — no day exceeds the ceiling.
- **Pace & theme**: daily stop count matches the stated pace. Theme conflicts were resolved before drafting, not papered over. Any high-intensity adventure activity is reconciled against the nominal pace, per day.
- **Intake carry-forward**: every capture taken at intake appears resolved downstream — origin city reflected in transport · chronic-medication generics as per-country legality flags · accessibility/medical needs (wheelchair · dialysis · cabin-O₂ · pregnancy · service animal) named in the transport/hotel/attraction cards they constrain · minors-with-one-parent documents raised where enforced · Greater-China crossings described as permits, never visas · thermal-immersion safety present wherever a hot spring appears alongside a vulnerable traveller · Ramadan/moveable-festival dates verified for the trip year.
- **Local etiquette**: every item reads *situation → specific action*. No generic "respect local customs".
- **Safety & emergency**: destination-real emergency numbers (not "911") · one named foreigner-friendly hospital with address · embassy with an after-hours line · insurer claim hotline · theft/loss step lists · destination risks each phrased *risk → trigger → action*. No partial phone numbers anywhere — a field is either complete or replaced by a fetch-before-departure line with the official URL.
- **Pre-trip recheck block**: present when the trip overlaps a destination peak period **or** a disaster/closure signal fired. Exactly **one** such block in the output, never two.
- **Specialties** (if present): every card carries 8 fields — item name · tier · what it is · where to buy · price range (with currency + source) · transport notes · best for · source + date. Season-bound items are flagged against the trip date. `signature` tier items each have ≥2 sources.
- **Knowledge layers**: every named entity (hotel · restaurant · shop · dish · attraction · price) either carries web evidence or has degraded to a search advisory card. No named entity rests on training data alone. Destination-inspiration answers use objective dimensions only, no named entities.
- **Data traceability**: every price, schedule, rating, and availability claim carries `(source, research date)`. Anything older than 3 months is flagged as such.
- **Content preservation**: for `existing-page-refactor`, every fact in the source is still present — moved, not deleted. When the source page carried a `trip-data` block, diff it against the new one; nothing may vanish without being restated in the prose.
