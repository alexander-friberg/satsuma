# #57 — devlog

Newest entry first.

---

## 2026-12-16 — `^` was already safe on jq 1.8

**What happened:** The #55 reviewer noted that jq's `^` matches at every line start.
On the installed jq 1.8.2 it doesn't: `"a\nQuestions for Alex" | test("^Questions")`
is `false`. Switched to `\A` anyway: it means "start of string" under every regex
syntax, so the script doesn't depend on jq's default. Tested: a reply whose second line
starts "Questions for Alex" is not picked; the live run gives the same result as in #55.

**Why / decision:** The allow rule is Alex's request ("add to allow list"); in #55 the
agent wasn't allowed to add it on its own.

**Follow-up:** none
