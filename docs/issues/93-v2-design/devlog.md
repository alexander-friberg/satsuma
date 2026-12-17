# #93 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-17 — spec written

**What happened:** Alex added `v2/` with 7 mockups and asked for a design document
and issues. Read the spec panels at full resolution. Measured what the panels
don't say on the 2× images: the name tag (22 high, radius 4, 8 above the hover
circle), the arc icons' height (38 above the arc vertically at x 720…1200, which
matches the circle through the chord), the sound card's placement (12 above the
pills, right edge clamped to margin 32), and the status battery (one fill bar).

**Why / decision:** Ambiguities in the panels became agent decisions in the spec:
rest baseline y 1064 vs "12 above the edge"; "dim to 62 %" read as brightness;
quick-settings padding 4; mail count hidden at 0; plain-radius chips (no squircle);
one Hyprland blur strength; battery low keeps v1's colour. Design-rule questions
(card controls, warmth slider, window frame, lock screen) went to Alex as Q1–Q4.

The card sheets show the v1 bar and frame behind the cards: treated as backdrop.

**Follow-up:** #94–#101
