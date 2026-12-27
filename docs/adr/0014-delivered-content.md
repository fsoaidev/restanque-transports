---
status: accepted
date: 2026-12-27
decision-makers: fsoaidev
---

# Deliver messages as they travel, without delimiters and escapes

## Context and Problem Statement

Framing uses bytes of the message: marker, length, check, delimiters. Which of
them does the application receive, and which ones does it give when it sends?

## Decision Drivers

- D1. A decoder that describes the whole message, header included, works without
  adaptation. This is the case of WSGD descriptions
- D2. Sending back a received message gives the same bytes
- D3. The libraries never change the content of a message

## Considered Options

- Everything, except delimiters and escapes
- Useful data only
- Everything, delimiters and escapes included

## Decision Outcome

Chosen option: "Everything, except delimiters and escapes", because marker,
length and check bytes belong to the header or the end of the message in most
descriptions, while delimiters and escapes exist only for the journey.

| Strategy | The application receives | When sending, the library |
|---|---|---|
| Length | The whole message, with marker, length and check bytes | Verifies that the length and the marker are right |
| Fixed size | The whole message, with marker and check bytes | Verifies the size and the marker |
| Delimiter | The content, without delimiters, escapes undone, with its check bytes | Applies the escapes and adds the delimiters |
| Silence | The whole message | Waits for the pause after the message |
| UDP | The whole datagram | Adds nothing |

The configured check is also applied when sending. A message that breaks a rule
is refused, and never corrected.

### Consequences

- Good: a codec that computes lengths and checksums keeps this role
- Good: an error is found by the sender, not by the peer
- Bad: an application without a codec must write the length itself
- Bad: a protocol that computes its checksum on the escaped bytes, or on the
  delimiters, needs a custom strategy

### Confirmation

Verified by the tests of FR-FRM-001, FR-FRM-005, FR-FRM-007 and FR-SND-004: a
message received, then sent, gives the same bytes. With an escape rule that
allows several forms, only the content is the same.

## Pros and Cons of the Options

### Everything, except delimiters and escapes

- Good: meets the three drivers
- Bad: two behaviours to remember

### Useful data only

- Good: simple for an application without a codec
- Bad: contradicts D1. The library would have to compute lengths and checksums

### Everything, delimiters and escapes included

- Good: a single rule
- Bad: each application must undo the escapes
