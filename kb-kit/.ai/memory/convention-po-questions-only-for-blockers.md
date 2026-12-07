---
name: convention-po-questions-only-for-blockers
description: When checking a delivery against its tracker tickets, raise product-owner questions only for real blockers, ticket by ticket, and put everything else in ticket-wise risks
type: convention
layer: kb
added: YYYY-MM-DD
---

When a requirement's delivery is checked against its tickets (work items in the team's tracker), add questions to plan §6 only for what blocks a ticket, labelled with the ticket. List everything else as risks in plan §7, grouped by ticket. If nothing blocks, add no questions.

**Why:** Every question costs the product owner a round trip and holds the plan at its gate. Most findings of such a check are risks the team can carry, not decisions it needs.

**How to apply:** a blocker is something without which a ticket's acceptance criterion can't be met or the ticket can't merge, e.g. a criterion the plan excluded, or a named review gate.
- Start each question with the ticket key in bold and give our proposal.
- Open questions on an `Approved` plan fail the validator, so a new round sets Status back to `Draft`, bumps the version and adds a §8 row. Only the human re-approves.
- In §7 group the risks by ticket (one table per ticket, plus one for risks that span several), keep existing risk IDs, and mark the ones already mitigated.
