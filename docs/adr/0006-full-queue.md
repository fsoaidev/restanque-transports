---
status: accepted
date: 2026-12-27
decision-makers: fsoaidev
---

# Let the developer choose what happens when the queue is full

## Context and Problem Statement

When messages arrive faster than the listener processes them, the queue of the
flow becomes full (FR-TRC-008). Should the transport stop reading, or lose
messages, and which ones?

## Decision Drivers

- D1. Losses are counted (FR-TRC-009)
- D2. Memory is bounded (QR-SEC-001)
- D3. No loss when the transport can slow down the sender
- D4. For repeated measurements, the most recent value matters most

## Considered Options

- Block the reading
- Drop the oldest message
- Drop the newest message
- Queue without a limit

## Decision Outcome

Chosen option: the first three, at the choice of the developer, with a default
per transport.

| Transport | Default | Reason |
|---|---|---|
| TCP | Block | TCP slows down the sender: nothing is lost |
| UDP | Drop the oldest | Blocking moves the loss to the operating system, where it is not counted. The most recent message is kept |
| Serial | Drop the oldest | Same reason. When flow control is active on both sides, blocking is the better choice |

### Rules

1. The limit is a number of messages per flow, configurable, at least 1. The
   default is 10,000 for UDP and serial ports, so that losses stay exceptional:
   at 1,000 messages per second, the queue absorbs a pause of 10 seconds. The
   default for TCP will be set with the TCP module; it can be small, because
   blocking loses nothing.
2. A second limit applies to the total size of the waiting messages of a flow,
   64 MiB by default (FR-TRC-012). Without it, 10,000 datagrams of the largest
   size would take 655 MB. The queue is full when either limit is reached. The
   memory used is at most: number of flows × total size. The documentation gives
   this formula.
3. Only whole messages are dropped, after framing. A drop never causes a loss of
   synchronization.
4. Each dropped message is counted. When losses start, the application is
   notified and a warning is logged. This happens once, not for each message,
   and again only after the queue has been empty.
5. While reading is blocked, the delay for an incomplete message (FR-TCP-004)
   does not run.
6. The documentation states that messages lost by the network or by the
   operating system are not counted.
7. The documentation says which choice to make when no message may be lost: TCP,
   or a serial port with flow control and the choice "block". UDP never
   guarantees delivery, whatever the queue.

### Consequences

- Good: with the defaults, a loss caused by a slow listener is counted
- Good: the application sees recent values after an overload
- Bad: dropping the oldest does not suit messages that must all be processed,
  such as commands. Rule 7 applies to them
- Neutral: under a very high rate, the operating system can still lose messages
  before they are read

### Confirmation

- FR-TRC-008: slow listener, one test per choice and per transport.
- FR-TRC-011: one notification when losses start, one more after the queue has
  been empty and losses start again.
- FR-TRC-009: sent = delivered + counted losses, at a moderate rate on the local
  machine.

## Measurements

Throwaway program, Java 25 on Linux x86-64 with 2 cores, 2026-12-27. One run of
20,000 datagrams of 1,000 bytes in one second, a listener able to process fewer
than 2,000 per second, and a queue of 256 messages.

| Choice | Delivered | Losses counted | Losses not counted | Last message sent |
|---|---|---|---|---|
| Block | 1,850 | 0 | 18,150 | Not delivered |
| Drop the newest | 1,802 | 18,166 | 32 | Not delivered |
| Drop the oldest | 1,922 | 18,078 | 0 | Delivered after 167 ms |

The queue was small on purpose. The three choices deliver about the same number
of messages: the listener sets the limit. They differ in what is known about the
losses, and in the age of the messages delivered. The serial port and TCP were
not measured.

## Pros and Cons of the Options

### Block the reading

- Good: no loss with TCP
- Bad: hidden losses with UDP. On a serial port, bytes are lost in the middle of
  messages

### Drop the oldest message

- Good: recent values, losses counted
- Bad: messages can disappear from the middle of a sequence

### Drop the newest message

- Good: messages already accepted are always delivered
- Bad: delivers old values during an overload

### Queue without a limit

- Good: no message is dropped by the transport
- Bad: if the listener stays too slow, memory fills until the application stops,
  and every waiting message is lost. A hostile sender can cause it. Excluded by
  QR-SEC-001

## More Information

- ADR 0005: one queue per flow.
- FR-TRC-008, FR-TRC-009, FR-TRC-011, FR-TCP-003, QR-SEC-001.
