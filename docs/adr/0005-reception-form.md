---
status: accepted
date: 2026-12-27
decision-makers: fsoaidev
---

# Deliver messages to one listener, with one delivery thread per flow

## Context and Problem Statement

How does an application receive messages, and on which thread? The contract must
keep the order of each source (FR-TRC-004), survive an error in the processing
of a message (FR-TRC-005) and stay easy to connect to `restanque-bridge`.

A **flow** is what is read in order: a UDP socket, one TCP connection, or a
serial port.

## Decision Drivers

- D1. Simple for the developer, who writes only the processing
- D2. Order kept for each source
- D3. A slow or failing processing does not stop the reception
- D4. A slow TCP peer does not delay the others
- D5. No dependency at run time (QR-MNT-001)

## Considered Options

- Listener called by the transport
- `Flow.Publisher` from the JDK
- Queue read by the application

## Decision Outcome

Chosen option: "Listener called by the transport", because it needs the least
code from the developer and keeps the threads under the control of the
transport.

```java
/** Processes received messages. */
@FunctionalInterface
public interface MessageListener<E extends Endpoint> {
    /** Called once per message. May block: this does not stop the reception. */
    void onMessage(ReceivedMessage<E> message) throws Exception;
}
```

### Rules

1. A transport has exactly one listener, given before it opens. No message can
   arrive before the listener is ready.
2. Each flow has one reading thread, one bounded queue (ADR 0006) and one
   delivery thread. Messages of a flow are delivered one at a time, in order.
3. A TCP server has one flow per connection, so its listener can be called by
   several threads at the same time. The listener must then be thread-safe. UDP,
   a TCP client and a serial port have a single flow.
4. An exception thrown by the listener is counted and reported with the source,
   without the content of the message. The next message is delivered.
5. `VirtualMachineError`, such as a lack of memory, is not hidden: the transport
   closes and reports it.
6. Closing stops the reading, then delivers the waiting messages until the
   configured delay (FR-TRC-007). After it, the delivery thread is interrupted
   and the remaining messages are counted as lost.
7. The listener may close the transport. Closing does not wait for the thread
   that called it.
8. Threads are virtual, except the reading thread of a serial port (ADR 0004).

### Consequences

- Good: one lambda is enough to receive messages
- Good: `restanque-bridge` is a listener like any other
- Bad: the developer must know that a TCP server calls the listener from several
  threads
- Bad: no built-in filtering or transformation
- Neutral: an adapter to `Flow.Publisher` can be written on top of the listener,
  without changing the contract

### Confirmation

- Contract tests, run on every transport: rules 1, 2, 4, 6 and 7.
- TCP test: a slow connection does not delay another one.

## Measurements

Throwaway program, Java 25 on Linux x86-64 with 2 cores, 2026-12-27.

| Check | Result |
|---|---|
| Ten messages of 100 ms wait on a connection; another connection receives one message, one delivery thread for all | Waits 1,006 ms |
| Same, one delivery thread per connection | Waits less than 1 ms |
| 50 blocked UDP receptions on virtual threads | Other virtual threads still run |

The first two rows model the connections with task queues, without a network.

## Pros and Cons of the Options

### Listener called by the transport

- Good: known by every Java developer
- Bad: the transport must manage the delivery threads

### `Flow.Publisher` from the JDK

- Good: standard, and the subscriber controls the pace
- Bad: the rules of the specification are hard to follow without a library, on
  both sides
- Bad: UDP and serial ports cannot slow down the sender, so messages are lost
  anyway

### Queue read by the application

- Good: the application chooses its threads
- Bad: each application writes the same loop, with its errors and its end

## More Information

- ADR 0003: threads. ADR 0006: full queue. ADR 0007: buffers.
- FR-TRC-004, FR-TRC-005, FR-TRC-007.
