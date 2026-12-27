---
status: accepted
date: 2026-12-27
decision-makers: fsoaidev
---

# Give each message its own buffer

## Context and Problem Statement

The receiver of a message may keep it after the delivery (FR-TRC-002). Who owns
the `ByteBuffer`, and is it reused?

## Decision Drivers

- D1. A message that is kept never changes
- D2. No rule that the developer can forget
- D3. Memory in proportion to the messages really received
- D4. Low cost per message

## Considered Options

- Copy each message into a new buffer
- Pool of buffers, given back by the receiver
- Buffer valid only during the call of the listener

## Decision Outcome

Chosen option: "Copy each message into a new buffer", because it is the only
option that meets D1 and D2 together, at a cost that is low compared with the
reception itself.

### Rules

1. The buffer belongs to the receiver, who may read it, change it and keep it.
   The transport never touches it again.
2. It is a heap buffer with a position of 0, a limit and a capacity equal to the
   size of the message, and big-endian order, the default in Java.
3. The transport reads into its own buffer, reused for the whole flow. For UDP,
   its size is the maximum message size plus one byte, to detect a datagram that
   is too large (FR-UDP-004).
4. Reading moves the position of the buffer. A listener that gives the message
   to several users gives each one a `duplicate()`.

### Consequences

- Good: no leak and no use after release are possible
- Good: a queue of small messages uses little memory, even when the maximum size
  is large
- Bad: one allocation per message, left to the garbage collector
- Neutral: a pool can be added later as an option, without changing the default,
  if a measurement justifies it

### Confirmation

- FR-TRC-002: a kept message is not changed by the next ones, on every
  transport.
- QR-REL-001 and QR-PER-001: memory and throughput, at each minor version.

## Measurements

Throwaway program, Java 25 on Linux x86-64, 2026-12-27: allocation of a heap
buffer and copy from the reading buffer, best of 5 series.

| Message size | Time per message |
|---|---|
| 64 bytes | 23 ns |
| 512 bytes | 87 ns |
| 1,472 bytes | 208 ns |
| 8,192 bytes | 1.3 µs |
| 65,507 bytes | 9.8 µs |

At 100,000 messages of 1,472 bytes per second, the copy takes about 2 % of one
core. Garbage collection pauses were not measured.

## Pros and Cons of the Options

### Copy each message into a new buffer

- Good: nothing to learn, nothing to give back
- Bad: a copy that a very high rate could make visible

### Pool of buffers, given back by the receiver

- Good: no allocation per message
- Bad: a forgotten release is a leak, and an early one corrupts data

### Buffer valid only during the call of the listener

- Good: no copy when the message is decoded at once
- Bad: contradicts FR-TRC-002
- Bad: the queue between reading and delivery needs a copy anyway

## More Information

- ADR 0005: reading and delivery are separate threads.
- FR-TRC-002, FR-UDP-004, QR-REL-001, QR-PER-001.
