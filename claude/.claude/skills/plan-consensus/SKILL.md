---
name: plan-consensus
description: Procedure for building a plan of work by consensus of 3 independent Plan agents, each with a different lens, then tabling where they agree and disagree. Presents the merged plan and stops for "go?". Never implements. Load on /plan-consensus, or when asked for a consensus plan, a multi-agent plan, or a second opinion on a plan.
---

# Plan by consensus of 3 agents

Planning only. No file edits, no implementation. The output is a merged
plan the user reviews, and it is not approval to implement.

## Steps

1. **Brief.** Write one task brief: the goal, constraints, and the files or
   areas already known to matter. Use the same brief for all 3 agents. If
   the goal is ambiguous, ask ONE question first.

2. **Fan out.** Spawn exactly 3 `Plan` agents in a single message so they
   run in parallel. They must not see each other's output. Each gets the
   brief plus one lens:
   - **A, minimal change:** smallest diff that meets the goal.
   - **B, risk and rollout:** safest order, failure modes, rollback.
   - **C, test-first and verification:** how each step is proven done.

   Agents may read the codebase. Tell each one to cite the file and line
   evidence behind every claim and to keep assumptions separate from facts.

3. **Required output from each agent.** Same fields every time:
   - Steps (ordered)
   - Files touched
   - Risks
   - Assumptions
   - Evidence (file:line)

4. **Compare.** Build one table of steps, grouped by agreement:

   | Group | Meaning | Treatment |
   |---|---|---|
   | 3/3 | All agents include it | Goes into the plan as-is |
   | 2/3 | Majority includes it | Goes in, flagged with who dissented and why |
   | 1/3 | Only one agent includes it | Surfaced for the user to decide |
   | Conflict | Agents contradict each other | Surfaced as (a)/(b)/(c) with tradeoffs and a recommendation |

   Also table any file-list differences and any assumption an agent made
   that the others did not.

5. **Verify disputed evidence.** For any claim in a 1/3 or conflict row,
   check the cited file and line yourself before presenting it. Drop
   claims that do not hold.

6. **Present and stop.** Show the merged plan, the comparison table, and
   the open decisions. End with "go?" and wait. Do not run a second debate
   round unless the user asks.

## Rules

- Agreement is evidence, not proof. All 3 agents share the same model and
  blind spots, so say so when 3/3 rests on an unverified assumption.
- Numbers, not adjectives: report counts (e.g. "9 steps, 6 at 3/3, 2 at
  2/3, 1 conflict").
- Surface decisions, do not make them. The user picks on conflicts.
- No em-dashes. No unsolicited offers beyond the final "go?".
