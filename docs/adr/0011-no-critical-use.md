---
status: accepted
date: 2026-12-27
decision-makers: fsoaidev
---

# Exclude critical use

## Context and Problem Statement

A lost, late or wrong message could have serious effects in some systems. Which
uses does the project accept to support?

## Decision Drivers

- Honest statement of what has been verified
- No safety process in this project
- No test on serial hardware

## Considered Options

- Exclude critical use and say so
- Qualify the libraries
- Say nothing

## Decision Outcome

Chosen option: "Exclude critical use and say so", because the libraries are
neither designed nor qualified for cases where an error could put people in
danger. Integrators carry out their own safety analysis.

### Consequences

- Good: the limit appears in the README and in the Javadoc
- Bad: some users must look elsewhere

### Confirmation

Verified by the test of QR-SAF-001.

## Pros and Cons of the Options

### Exclude critical use and say so

- Good: clear for integrators

### Qualify the libraries

- Good: wider use
- Bad: effort out of reach of the project

### Say nothing

- Good: no effort
- Bad: integrators could assume a guarantee that does not exist
