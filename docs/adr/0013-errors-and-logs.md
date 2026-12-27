---
status: accepted
date: 2026-12-27
decision-makers: fsoaidev
---

# Throw one unchecked exception with codes, and log with the JDK

## Context and Problem Statement

An operation can fail, and events happen while no caller waits. How do the
libraries report both, without a third-party dependency (QR-MNT-001) and without
showing the content of messages (QR-SEC-003)?

## Decision Drivers

- D1. Programs need stable codes
- D2. Usable in lambdas, such as a listener that sends an answer
- D3. No dependency at run time
- D4. Logs go to the tool already used by the application

## Considered Options

- One unchecked exception with a code; logs with `System.Logger`
- `IOException`; logs with `System.Logger`
- One unchecked exception with a code; logs with SLF4J

## Decision Outcome

Chosen option: "One unchecked exception with a code; logs with `System.Logger`",
because it meets the four drivers, and follows the choice of unchecked
exceptions made for `wsgd-codec`.

- An operation that fails throws `TransportException`, with a `TransportError`.
- An event without a caller goes to the observer: loss of link, overload,
  failure of the listener.
- `System.Logger` is part of the JDK. Bridges to SLF4J and Log4j exist, and
  Quarkus reads it too.

### Rules

1. A log gives states, endpoints, sizes and codes. It never gives the content of
   a message.
2. When the listener fails, the log gives the class of the exception but not its
   text, which could hold a part of the message. The observer receives the whole
   exception.
3. A repeated event is logged when it starts and when it ends, not each time.

### Consequences

- Good: the core has no third-party dependency at all
- Bad: the compiler does not force the caller of `send` to handle a failure. The
  documentation insists on it
- Bad: without a bridge, logs go to the logger of the JDK

### Confirmation

Verified by the tests of FR-SND-003, QR-MNT-001 and QR-SEC-003.

## Pros and Cons of the Options

### One unchecked exception with a code; logs with `System.Logger`

- Good: short code in listeners
- Bad: a failure can be forgotten

### `IOException`; logs with `System.Logger`

- Good: handling is forced, usual for input and output
- Bad: awkward in lambdas; no code

### One unchecked exception with a code; logs with SLF4J

- Good: best known by Java developers
- Bad: contradicts D3
