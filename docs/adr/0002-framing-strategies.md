---
status: accepted
date: 2026-12-27
decision-makers: fsoaidev
---

# Let the developer choose the framing strategy

## Context and Problem Statement

With UDP, a datagram is a message. TCP and serial ports deliver a stream of
bytes that must be cut into messages. The rule depends on the protocol of the
remote device, which the developer does not choose. Which rules should be
provided?

## Decision Drivers

- Works with existing devices
- No code for the usual cases
- Rare cases remain possible

## Considered Options

- Several strategies, and an extension point
- Length only
- Extension point only

## Decision Outcome

Chosen option: "Several strategies, and an extension point", because no single
rule fits existing devices.

| Strategy | Principle | TCP | Serial |
|---|---|---|---|
| Length | A field of the header gives the size | Yes | Yes |
| Delimiter | Bytes mark the end and, if needed, the start | Yes | Yes |
| Fixed size | All messages have the same size | Yes | Yes |
| Silence | A pause marks the end | Not recommended | Yes |
| Custom | The developer gives the rule | Yes | Yes |

Recovery after an error is described in ADR 0008.

### Consequences

- Good: usual protocols need configuration only
- Bad: five strategies to test, on two transports
- Bad: silence is unreliable on TCP, where the network creates and removes
  pauses

### Confirmation

Verified by the tests of FR-FRM-001 to FR-FRM-006, FR-SER-004 and FR-SER-005.

## Pros and Cons of the Options

### Several strategies, and an extension point

- Good: covers usual and rare cases
- Bad: more code

### Length only

- Good: simplest to build and to secure
- Bad: excludes many serial devices

### Extension point only

- Good: smallest library
- Bad: each developer writes and secures the same code again
