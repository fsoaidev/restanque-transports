---
status: accepted
date: 2026-12-27
decision-makers: fsoaidev
---

# Use blocking input and output on virtual threads

## Context and Problem Statement

A TCP server handles many connections, and each flow has a reading thread
(ADR 0005). Which network technique should UDP and TCP use?

## Decision Drivers

- D1. Code that is easy to read and to test
- D2. No dependency at run time (QR-MNT-001)
- D3. Closing ends every read within the configured delay (FR-TRC-007)
- D4. A delay for incomplete messages (FR-TCP-004)
- D5. TLS (FR-TCP-005)

## Considered Options

- Virtual threads with blocking input and output
- Non-blocking channels and a selector (NIO)
- Netty

## Decision Outcome

Chosen option: "Virtual threads with blocking input and output", because the
code reads from top to bottom, needs no dependency, and handled the connections
tested without difficulty.

| Transport | JDK class | Reason |
|---|---|---|
| UDP | `DatagramChannel`, in blocking mode | Multicast on a chosen network interface |
| TCP | `ServerSocket` and `Socket` | Read timeout for D4, and `SSLSocket` offers the same use for D5 |
| Serial | jSerialComm, on one platform thread per port | ADR 0004: a blocked serial read holds the carrier of a virtual thread |

### Rules

1. A read is ended by closing the socket, not only by interrupting the thread.
2. The TLS handshake has its own delay, and runs on the thread of the
   connection, so that a slow peer does not stop new connections.
3. No lock is held during a read or a write that would prevent closing.

### Consequences

- Good: one simple loop per flow
- Good: moving to TLS does not change the structure of the code
- Bad: a very large number of connections uses more memory than with a selector.
  FR-TCP-003 sets a limit

### Confirmation

- FR-TRC-007, FR-TCP-003 and FR-TCP-004, on the three systems.
- QR-PER-001: throughput and delay at each minor version.

## Measurements

Throwaway program, Java 25 on Linux x86-64 with 2 cores, 2026-12-27, on the
local machine.

| Check | Result |
|---|---|
| 2,000 open connections, one byte sent on each | All received in 32 ms, with 10 platform threads in the process |
| Closing while the 2,000 reads are blocked | All reads end in 61 ms |
| Opening the same port again at once | Accepted |
| Read timeouts of 20, 100 and 500 ms | 22, 100 and 500 ms |
| Reading after a timeout | Works |

TLS, multicast and Windows were not tested.

## Pros and Cons of the Options

### Virtual threads with blocking input and output

- Good: simple code, useful stack traces
- Bad: one thread per connection, even if it is light

### Non-blocking channels and a selector (NIO)

- Good: least memory per connection
- Bad: state machines that are hard to test; TLS needs `SSLEngine`, which is
  complex

### Netty

- Good: proven, fast, with framing and TLS included
- Bad: contradicts D2 and brings its own buffers and threads
- Bad: its own security fixes to follow

## More Information

- ADR 0004: serial reads. ADR 0005: threads of a flow.
