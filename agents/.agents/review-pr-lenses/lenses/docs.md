# Docs and PR body

Your prompt carries the merged review findings and the PR body. Find every sentence that is out of date:

1. **Outdated by the diff**: sentences in the repo's documents (`README*`, `docs/**`, `AGENTS.md`, `CLAUDE.md`, ADRs, API schema descriptions) and in the PR body that the diff contradicts.
2. **Outdated by the fixes**: sentences that a finding's fix will contradict once applied. Name the finding's location and lens.

Location for PR body findings: `PR body`, with the quoted sentence as the snippet. The fix gives the replacement sentence.
