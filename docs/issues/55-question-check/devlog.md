# #55 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-16 — review fix: checker can't run commands at all

**What happened:** Reviewer FAIL: the checker had Bash, so "read-only" was only prose
in a Haiku prompt, while settings.json allows `gh issue edit/comment`, `git commit`
and `git push` without asking.

**Why / decision:** Split it. `scripts/open-questions.sh` does the deterministic part
with read-only `gh` (PR match on branch `/<n>-` or title `(#<n>)`, finding the
question comment, MERGE PENDING / NOT ASKED / WAITING / REPLIED). The checker now
has only Read and gets the REPLIED blocks in its prompt, so it can't change anything,
and it runs only when someone replied (cheaper too). Per-issue verdicts (ALL /
PARTLY / NOT ANSWERED) decide the label. Script output on the live repo: #34 MERGE
PENDING (PR #54), #20 REPLIED, #9 #21 #31 #32 NOT ASKED. New checker prompt on Haiku
with #20's block → ALL ANSWERED, Q1 and Q5 with Alex's words quoted. (The
`question-checker` agent type registered in this session still had the old Bash
version, so the test ran the new prompt through a Haiku agent instead.)

settings.json is unchanged: adding an allow rule for the script was blocked for the
agent, so the first run of the script in a session asks Alex. Alex can add
`Bash(scripts/open-questions.sh)` to the allow list for unattended runs.

**Follow-up:** none

## 2026-12-16 — checker tested on the live issues

**What happened:** Alex asked in chat for a per-run check of open questions on a cheap
model. Ran the checker prompt on Haiku against the real repo: #20 → Q1 and Q5
ANSWERED ("Ok to both."), #34 → MERGE PENDING (PR #54), #9, #21, #31, #32 →
no question comment (they carry `needs-alex` for §6 questions in their bodies).
No write commands were run. ~35k tokens, 4 tool calls.

**Why / decision:** Added a NOT ASKED state for that last case, so they aren't
reported as WAITING forever; autopilot lists them for Alex rather than posting
questions on its own. Questions get a fixed `**Questions for Alex**` header because
questions and replies both post from Alex's GitHub account. Quoted replies (`>`)
are explicitly not question comments (Alex's #20 reply quotes the question).

**Follow-up:** #20's answers are recorded (devlog + §6) when #20 is started.

<!-- visual-check entries use:
## YYYY-MM-DD — visual check
Compared: <screenshots> vs <mockup>
Matches: …
Differences: <each: fixed / intentional (why) / needs Alex>
-->
