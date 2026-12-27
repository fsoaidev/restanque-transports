---
status: accepted
date: 2026-12-27
decision-makers: fsoaidev
---

# Apply measurable quality rules to every build and release

## Context and Problem Statement

Coverage shows which code runs, not whether the tests would detect a fault. The
libraries also read untrusted bytes. Which quality rules should the project
enforce?

## Decision Drivers

- Measurable thresholds, checked without human judgment
- Untrusted input
- Same rules as the related project `wsgd-codec`

## Considered Options

- Coverage, mutation, comments and supply chain rules
- Line coverage only

## Decision Outcome

Chosen option: "Coverage, mutation, comments and supply chain rules", because
each one finds faults that the others miss.

| Rule | Threshold |
|---|---|
| Branches covered by tests | 90% overall, 95% in the core |
| Mutation score | 80% overall, 90% in the core |
| Comments | Every class and method |
| Dependencies | Bill of materials; no known vulnerability rated high or critical |
| Versions | Semantic Versioning |

"Core" means the packages where a fault loses or corrupts messages: `framing`,
`queue` and `delivery` of `restanque-transport-core`.

### Consequences

- Good: weak tests are found too
- Bad: mutation tests are slow, so they run before a release and not on each
  change
- Neutral: the tools are chosen when the build is set up

### Confirmation

Verified by QR-MNT-002 to QR-MNT-005 and QR-SEC-004.

## Pros and Cons of the Options

### Coverage, mutation, comments and supply chain rules

- Good: strong evidence
- Bad: longer builds

### Line coverage only

- Good: fast
- Bad: weak against unexpected input
