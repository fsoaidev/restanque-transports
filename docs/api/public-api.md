# Public Java API of `restanque-transport-core`

Status: accepted. Version: 0.0.1.

Signatures and contracts only. The Javadoc of the code will carry these
contracts. The UDP, TCP and serial modules add their own endpoints, options and
factories on top of this API.

## 1. Overview

| Item | Value |
|---|---|
| Maven coordinates | `io.github.fsoaidev.restanque:restanque-transport-core` |
| Package for applications | `io.github.fsoaidev.restanque.transport` |
| Package for authors of transports | `io.github.fsoaidev.restanque.transport.spi` |
| Java version | 25 |

Receiving messages and answering them:

```java
// example application
static <E extends Endpoint> void answer(Transport<E> transport) {
    transport.open(message -> transport.send(message.content(), message.source()));
}
```

The same code works with every transport. All other packages are internal.

## 2. Rules that apply to the whole API

- **`null` arguments** give a `NullPointerException`.
- **Failures** of an operation give a `TransportException`, with a code. See
  [ADR 0013](../adr/0013-errors-and-logs.md).
- **Wrong options** give an `IllegalArgumentException` when they are created,
  not when the transport opens.
- **Threads.** A `Transport` can be used by several threads. Options, endpoints,
  states and counters are immutable. A buffer belongs to one user at a time.
- **Logs** go through `System.Logger`, under the name of the package. They never
  hold the content of a message, nor the text of an exception thrown by the
  application, which could hold some. They never hold a private key or a
  password. In texts that come from outside, control characters are escaped.
- **Evolution.** A minor version may add enum constants, and methods with a
  default implementation. A `switch` on an enum needs a `default` branch.

## 3. Transport

```java
// transport/Transport.java
/** Receives and sends messages. Can be opened again after it is closed. */
public interface Transport<E extends Endpoint> extends AutoCloseable {

    /** Opens, and gives each message to the listener. States and alerts go to the log only. */
    default void open(MessageListener<E> listener) {
        open(listener, new TransportObserver<>() {});
    }

    /** Opens, and gives each message to the listener, states and alerts to the observer. */
    void open(MessageListener<E> listener, TransportObserver<E> observer);

    /** Sends one message, and returns when it is handed over to the operating system. */
    void send(ByteBuffer content, E destination);

    /** Reads an endpoint from its text form. */
    E parse(String endpoint);

    /** Current state. */
    TransportState state();

    /** Values counted since the creation of this object. */
    TransportCounters counters();

    /** Stops the reception, delivers the waiting messages within the closing delay, and releases everything. */
    @Override
    void close();
}
```

### 3.1 `open`

| Point | Contract |
|---|---|
| Before | The transport is closed. Otherwise: `ALREADY_OPEN` |
| After success | The resources are reserved. A client does not wait for its connection: the observer is notified when the link works |
| After failure | `OPEN_FAILED`, with the cause. The transport stays closed and holds no resource |
| Listener | Ready before the first message. Exactly one, until `close` |
| Requirements | FR-TRC-001, FR-TRC-006, QR-SEC-002 |

### 3.2 `send`

| Point | Contract |
|---|---|
| Content | The bytes between the position and the limit. The position is at the limit after success, unchanged after a failure. The buffer can be used again when the call returns |
| Success | The operating system has accepted the whole message. This does not prove that the peer received it |
| Simultaneous calls | Allowed. Messages for the same link are never mixed |
| From the listener | Allowed |
| Failure | `NOT_OPEN`, `NOT_CONNECTED`, `UNKNOWN_DESTINATION`, `MESSAGE_TOO_LARGE`, `MESSAGE_REFUSED`, `WRITE_FAILED` |
| Requirements | FR-SND-001 to FR-SND-004 |

After `WRITE_FAILED` on a stream, a part of the message may have been sent. The
transport then treats the link as lost, because the peer could not find the next
message.

### 3.3 `close`

| Point | Contract |
|---|---|
| Repeated calls | No effect |
| Duration | At most the closing delay, then the listener is interrupted and the remaining messages are counted as dropped |
| From the listener | Allowed. Does not wait for the thread that calls it |
| Failure | Never throws. Problems are logged |
| Requirements | FR-TRC-007 |

A listener that ignores the interruption keeps its thread, but receives no other
message.

## 4. Messages and endpoints

```java
// transport/Endpoint.java
/** Where a message comes from, or where it goes. Immutable, with equals and hashCode. */
public interface Endpoint {

    /** Stable text form, accepted by {@link Transport#parse}. */
    String text();
}
```

```java
// transport/ReceivedMessage.java
/** A complete message, its source, and the time when its last byte was read. */
public record ReceivedMessage<E extends Endpoint>(ByteBuffer content, E source, Instant receivedAt) {}
```

```java
// transport/MessageListener.java
/** Processes received messages. */
@FunctionalInterface
public interface MessageListener<E extends Endpoint> {

    /** Called once per message. May block, and may throw any exception. */
    void onMessage(ReceivedMessage<E> message) throws Exception;
}
```

| Point | Contract |
|---|---|
| `content` | Belongs to the receiver. Heap buffer, position 0, limit equal to the size, big endian |
| Order | Messages of one flow arrive one at a time, in order |
| Threads | On a TCP server, several threads call the listener at the same time, one per connection |
| Exception | Counted, given to the observer. The next message is delivered |
| Requirements | FR-TRC-002 to FR-TRC-005, FR-TRC-010 |

What `content` holds is decided in
[ADR 0014](../adr/0014-delivered-content.md): all the bytes of the message, with
its marker, length and check bytes, but without delimiters and escapes.

## 5. States, alerts and counters

```java
// transport/TransportState.java
/** State of a transport, or of one connection of a server. */
public enum TransportState { CLOSED, OPENED, CONNECTED, INTERRUPTED }
```

```java
// transport/TransportObserver.java
/** Learns what happens to a transport. Every method does nothing by default. */
public interface TransportObserver<E extends Endpoint> {

    /** The transport has a new state. */
    default void onState(TransportState state) {}

    /** A connection of a server is CONNECTED or CLOSED. The state of the server does not change. */
    default void onConnection(E peer, TransportState state) {}

    /** Messages start to be dropped. Called once per overload. */
    default void onOverload(E source) {}

    /** The listener failed on a message of this source. */
    default void onListenerFailure(E source, Exception failure) {}

    /** The link reported a problem that does not close it, such as a parity error. */
    default void onLinkProblem(E source, String problem) {}
}
```

```java
// transport/TransportCounters.java
/** Values counted by a transport. */
public record TransportCounters(
        long received, long sent, long rejected, long dropped, long discardedBytes, long listenerFailures) {}
```

| Point | Contract |
|---|---|
| Observer | Called one call at a time, in order. Must return quickly: it delays the transport. An exception is logged, then ignored |
| `onOverload` | The source is the one of the first dropped message |
| `received` | Whole and accepted messages, including those that are dropped later |
| `rejected` | Messages refused by a rule: size, length, check or delay |
| `dropped` | Accepted messages abandoned because the queue is full or the transport closes |
| Requirements | FR-TRC-006, FR-TRC-009, FR-TRC-011, FR-FRM-006, FR-SER-006, QR-SEC-003 |

## 6. Options

```java
// transport/TransportOptions.java
/** Options common to all transports. */
public record TransportOptions(
        int maximumSize, QueueOptions queue, Duration closingDelay, Optional<StreamOptions> stream) {

    /** For datagrams: 65,507 bytes, 10,000 messages and 64 MiB, drop the oldest, closing within 5 seconds. */
    public static TransportOptions forDatagrams();

    /** For a stream: 65,536 bytes, closing within 5 seconds. */
    public static TransportOptions forStream(Framing framing, QueueOptions queue);

    /** Copy with another maximum size, in bytes. */
    public TransportOptions withMaximumSize(int bytes);

    /** Copy with another queue. */
    public TransportOptions withQueue(QueueOptions newQueue);

    /** Copy with another closing delay. */
    public TransportOptions withClosingDelay(Duration delay);

    /** Copy with other stream options. */
    public TransportOptions withStream(StreamOptions options);
}
```

```java
// transport/QueueOptions.java
/** Limits of waiting messages for each flow, in number and in total size, and what to do beyond them. */
public record QueueOptions(int limit, long maximumBytes, FullQueue whenFull) {

    /** With a total size of 64 MiB. */
    public static QueueOptions of(int limit, FullQueue whenFull) {
        return new QueueOptions(limit, 64L * 1024 * 1024, whenFull);
    }
}
```

The queue is full as soon as one of the two limits is reached. The total size
must be at least the maximum size of a message: otherwise, creating the options
fails.

```java
// transport/FullQueue.java
/** What happens when the queue is full. */
public enum FullQueue { BLOCK, DROP_OLDEST, DROP_NEWEST }
```

```java
// transport/StreamOptions.java
/** How to cut a stream into messages. */
public record StreamOptions(
        Framing framing, Optional<MessageCheck> check, Duration incompleteDelay, Optional<Duration> silence) {

    /** No check, 5 seconds for an incomplete message, no silence rule. */
    public static StreamOptions of(Framing framing);

    /** Copy with a check. */
    public StreamOptions withCheck(MessageCheck newCheck);

    /** Copy with another delay for an incomplete message. */
    public StreamOptions withIncompleteDelay(Duration delay);

    /** Copy with a silence that ends the current candidate, for a serial port. */
    public StreamOptions withSilence(Duration newSilence);
}
```

```java
// transport/MessageCheck.java
/** Accepts or refuses a complete message, for example by its checksum. */
@FunctionalInterface
public interface MessageCheck {

    /** True to accept. The view is read-only and must not be kept. Must not throw. */
    boolean accepts(ByteBuffer content);
}
```

A check is also applied when sending: a message that it refuses is not sent
(`MESSAGE_REFUSED`). If a check throws an exception, the message is refused and
the failure is logged.

Requirements: FR-TRC-008, FR-TRC-012, FR-FRM-003, FR-FRM-005, FR-TCP-004.

## 7. Framing

```java
// transport/Framing.java
/** Rule that cuts a stream into messages. */
public sealed interface Framing
        permits LengthFraming, FixedSizeFraming, DelimiterFraming, SilenceFraming, CustomFraming {

    /** The field at this offset holds the size of the whole message, in 1 to 4 bytes, big endian. */
    static LengthFraming length(int offset, int size) {
        return new LengthFraming(offset, size, ByteOrder.BIG_ENDIAN, 0, Marker.NONE);
    }

    /** All messages have this size. */
    static FixedSizeFraming fixedSize(int size) {
        return new FixedSizeFraming(size, Marker.NONE);
    }

    /** These bytes end each message. */
    static DelimiterFraming delimiter(byte... end) {
        return new DelimiterFraming(Marker.NONE, new Marker(end), Optional.empty());
    }

    /** A pause of this duration ends each message. */
    static SilenceFraming silence(Duration pause) {
        return new SilenceFraming(pause);
    }

    /** The rule is given by the developer. */
    static CustomFraming custom(FramingStrategy strategy) {
        return new CustomFraming(strategy);
    }
}
```

```java
// transport/LengthFraming.java
/** Size of the message = value of the field + adjustment. The field is unsigned. */
public record LengthFraming(int offset, int size, ByteOrder order, int adjustment, Marker marker)
        implements Framing {

    /** Copy with another byte order. */
    public LengthFraming withOrder(ByteOrder newOrder);

    /** Copy with a value to add to the field, for example the size of a header that it does not count. */
    public LengthFraming withAdjustment(int bytes);

    /** Copy with a marker at the start of each message. */
    public LengthFraming withMarker(byte... bytes);
}
```

```java
// transport/FixedSizeFraming.java
/** All messages have the same size, marker included. */
public record FixedSizeFraming(int size, Marker marker) implements Framing {

    /** Copy with a marker at the start of each message. */
    public FixedSizeFraming withMarker(byte... bytes);
}
```

```java
// transport/DelimiterFraming.java
/** Bytes end each message and, if they are given, other bytes start it. */
public record DelimiterFraming(Marker start, Marker end, Optional<EscapeRule> escape) implements Framing {

    /** Copy with a start delimiter. */
    public DelimiterFraming withStart(byte... bytes);

    /** Copy with an escape rule. */
    public DelimiterFraming withEscape(EscapeRule rule);
}
```

```java
// transport/SilenceFraming.java
/** A pause ends each message. */
public record SilenceFraming(Duration pause) implements Framing {}
```

```java
// transport/CustomFraming.java
/** Rule given by the developer. */
public record CustomFraming(FramingStrategy strategy) implements Framing {}
```

```java
// transport/Marker.java
/** Fixed bytes. Immutable: the array is copied when it enters and when it leaves. Equality compares the bytes. */
public record Marker(byte[] bytes) {

    /** No byte. */
    public static final Marker NONE = new Marker(new byte[0]);
}
```

```java
// transport/EscapeRule.java
/** Lets the content of a message hold the bytes of a delimiter. */
public interface EscapeRule {

    /** Content as it travels. */
    ByteBuffer escape(ByteBuffer content);

    /** Original content, or empty if the escapes are wrong: the message is then rejected. */
    Optional<ByteBuffer> unescape(ByteBuffer escaped);

    /** One byte announces an escape; the next one, combined by XOR with the mask, gives the original byte. */
    static EscapeRule xor(byte escapeByte, byte mask, byte... escapedBytes);
}
```

| Point | Contract |
|---|---|
| Sending, "length" and "fixed size" | The content already holds its marker and its length. If they do not match its size, it is not sent: `MESSAGE_REFUSED` |
| Sending, "delimiter" | The transport adds the delimiters and applies the escape rule. Without an escape rule, a content that holds a delimiter is not sent: `MESSAGE_REFUSED` |
| Sending, "silence" | The transport waits for the pause after each message |
| Requirements | FR-FRM-001 to FR-FRM-007, FR-SER-004, FR-SND-004 |

### 7.1 Custom strategy

```java
// transport/FramingStrategy.java
/** Framing rule written by the developer. Holds no state between two calls. */
public interface FramingStrategy {

    /** Looks at the waiting bytes, of which there is at least one, and says what to do. */
    FramingStep next(ByteBuffer waiting);

    /** Bytes to send for this content. */
    ByteBuffer frame(ByteBuffer content);
}
```

```java
// transport/FramingStep.java
/** Answer of a framing strategy. */
public sealed interface FramingStep {

    /** A message is ready. The transport removes this number of waiting bytes, at least 1. */
    record Ready(ByteBuffer content, int consumed) implements FramingStep {}

    /** More bytes are needed. */
    record MoreNeeded() implements FramingStep {}

    /** These bytes, at least 1, belong to no message. */
    record Discard(int count) implements FramingStep {}

    /** The boundary is lost. TCP closes the connection; a serial port discards one byte. */
    record BoundaryLost() implements FramingStep {}
}
```

The view of the waiting bytes is read-only. An answer that breaks these rules,
or an exception, is treated as `BoundaryLost`. A strategy that asks for more bytes
than the maximum size loses the candidate: it is rejected, and the search goes
on.

## 8. Errors

```java
// transport/TransportException.java
/** Failure of an operation of a transport. The text never holds the content of a message. */
public final class TransportException extends RuntimeException {

    /** Creates a failure. The cause may be null. */
    public TransportException(TransportError error, String text, Throwable cause);

    /** Stable code. */
    public TransportError error();
}
```

```java
// transport/TransportError.java
/** Stable codes of failures. */
public enum TransportError {
    /** The transport is already open. */ ALREADY_OPEN,
    /** The transport is closed. */ NOT_OPEN,
    /** Resources cannot be reserved, for example a port in use. */ OPEN_FAILED,
    /** The link does not work now. */ NOT_CONNECTED,
    /** No open connection has this endpoint, or the transport cannot reach it. */ UNKNOWN_DESTINATION,
    /** The message exceeds the maximum size. */ MESSAGE_TOO_LARGE,
    /** The framing rule or the check refuses the message. */ MESSAGE_REFUSED,
    /** The operating system refused the bytes, or a part of them. */ WRITE_FAILED,
    /** The text is not an endpoint of this transport. */ INVALID_ENDPOINT
}
```

## 9. Writing a transport

This package is for authors of transports. An application does not need it. The
author writes a `Link`; the core adds the queue, the delivery, the framing, the
counters, the states and the closing.

```java
// transport/spi/Link.java
/** Access to one means of communication. Written by the author of a transport. */
public interface Link<E extends Endpoint> {

    /** Reserves the resources and starts the reading tasks, without waiting for a peer. */
    void open(LinkContext<E> context) throws IOException;

    /** Writes all the bytes. Never called by two threads at the same time for one destination. */
    void write(ByteBuffer bytes, E destination) throws IOException;

    /** Releases everything, and ends every blocked read. Called once for each open, even a failed one. */
    void close() throws IOException;

    /** Reads an endpoint from its text form, or fails with an IllegalArgumentException. */
    E parse(String text);
}
```

```java
// transport/spi/LinkContext.java
/** What the core offers to a link while it is open. */
public interface LinkContext<E extends Endpoint> {

    /** Starts a task. If it ends with an exception while the transport is open, the exception is logged. */
    void start(String name, ThreadKind kind, LinkTask task);

    /** Reads datagrams until the transport closes. Blocks. */
    void readDatagrams(DatagramReader<E> reader) throws IOException;

    /** Reads one stream until its end, or until the transport closes. Blocks. */
    StreamEnd readStream(E peer, StreamReader reader) throws IOException;

    /** Changes the state of the transport, and notifies the observer. No effect if the state is the same. */
    void state(TransportState state);

    /** Notifies the observer of a connection of a server. */
    void connection(E peer, TransportState state);

    /** Notifies the observer of a problem that does not close the link. */
    void problem(E source, String text);

    /** True as soon as closing starts. */
    boolean closing();

    /** Waits, or returns false at once if the transport closes. */
    boolean pause(Duration duration);

    /** Source of time, simulated in tests. */
    TimeSource time();
}
```

```java
// transport/spi/LinkTask.java
/** Task of a link, run on its own thread. */
@FunctionalInterface
public interface LinkTask {

    /** Runs until the link closes. */
    void run() throws IOException;
}
```

```java
// transport/spi/ThreadKind.java
/** Kind of thread. PLATFORM is for native reads that would hold the carrier of a virtual thread. */
public enum ThreadKind { VIRTUAL, PLATFORM }
```

```java
// transport/spi/DatagramReader.java
/** Reads one datagram. */
@FunctionalInterface
public interface DatagramReader<E extends Endpoint> {

    /** Blocks, fills the buffer from its position, and returns the source. The buffer has room for one byte more than the maximum size. */
    E read(ByteBuffer into) throws IOException;
}
```

```java
// transport/spi/StreamReader.java
/** Reads a part of a stream. */
@FunctionalInterface
public interface StreamReader {

    /** Blocks at most this long. Returns the number of bytes added, 0 if none came, or -1 at the end of the stream. */
    int read(ByteBuffer into, Duration atMost) throws IOException;
}
```

```java
// transport/spi/StreamEnd.java
/** Why the reading of a stream stopped. After BOUNDARY_LOST, the link closes the connection. */
public enum StreamEnd { END_OF_STREAM, BOUNDARY_LOST, CLOSING }
```

```java
// transport/spi/RetryDelays.java
/** Delays between attempts: doubled each time, from the first one up to the maximum. */
public final class RetryDelays {

    /** Creates a sequence of delays. */
    public RetryDelays(Duration first, Duration maximum);

    /** Next delay. */
    public Duration next();

    /** Starts again from the first delay, after a success. */
    public void reset();
}
```

```java
// transport/spi/TimeSource.java
/** Source of time. */
public interface TimeSource {

    /** Date and time, for received messages. */
    Instant now();

    /** Steady time in nanoseconds, for delays. Only differences have a meaning. */
    long nanos();
}
```

```java
// transport/spi/Transports.java
/** Builds a transport from a link. */
public final class Transports {

    /** Transport with the time of the system. */
    public static <E extends Endpoint> Transport<E> of(Link<E> link, TransportOptions options);

    /** Transport with another source of time, for tests. */
    public static <E extends Endpoint> Transport<E> of(Link<E> link, TransportOptions options, TimeSource time);
}
```

| Point | Contract |
|---|---|
| Reading a stream | The core asks `StreamReader` for short waits when a delay or a silence is running |
| Exception of a read | Ends `readStream` or `readDatagrams`. The link decides: try again, or let the task end |
| Lost link while sending | An exception of `write` gives `WRITE_FAILED` to the caller. The link then ends the stream |
| Requirements | FR-TRC-010, FR-TCP-002, FR-SER-003 |

### 9.1 Example: a client that connects again

```java
// example link
/** Shows how a link uses the context. */
final class ExampleClient implements Link<ExampleEndpoint> {
    private final ExampleEndpoint server;
    private volatile Socket socket = new Socket();

    ExampleClient(ExampleEndpoint server) {
        this.server = server;
    }

    @Override
    public void open(LinkContext<ExampleEndpoint> context) {
        context.start("example-reader", ThreadKind.VIRTUAL, () -> run(context));
    }

    private void run(LinkContext<ExampleEndpoint> context) {
        RetryDelays delays = new RetryDelays(Duration.ofMillis(100), Duration.ofSeconds(30));
        do {
            try (Socket current = new Socket(server.address(), server.port())) {
                socket = current;
                delays.reset();
                readUntilLost(context, current);
            } catch (IOException refusedOrLost) {
                // The next attempt follows.
            }
        } while (context.pause(delays.next()));
    }

    private void readUntilLost(LinkContext<ExampleEndpoint> context, Socket current) throws IOException {
        context.state(TransportState.CONNECTED);
        try {
            context.readStream(server, (into, atMost) -> readSome(current, into, atMost));
        } finally {
            if (!context.closing()) {
                context.state(TransportState.INTERRUPTED);
            }
        }
    }

    private static int readSome(Socket from, ByteBuffer into, Duration atMost) throws IOException {
        from.setSoTimeout((int) Math.max(1, atMost.toMillis()));
        try {
            int count = from.getInputStream().read(into.array(), into.arrayOffset() + into.position(), into.remaining());
            if (count > 0) {
                into.position(into.position() + count);
            }
            return count;
        } catch (SocketTimeoutException nothing) {
            return 0;
        }
    }

    @Override
    public void write(ByteBuffer bytes, ExampleEndpoint destination) throws IOException {
        byte[] copy = new byte[bytes.remaining()];
        bytes.get(copy);
        socket.getOutputStream().write(copy);
    }

    @Override
    public void close() throws IOException {
        socket.close();
    }

    @Override
    public ExampleEndpoint parse(String text) {
        String[] parts = text.split(" ");
        if (parts.length != 2) {
            throw new IllegalArgumentException("Expected: address port");
        }
        return new ExampleEndpoint(parts[0], Integer.parseInt(parts[1]));
    }
}

/** Endpoint of the example. */
record ExampleEndpoint(String address, int port) implements Endpoint {
    @Override
    public String text() {
        return address + " " + port;
    }
}
```

This contract was run once, on 2026-12-27, with a throwaway engine limited to
messages of fixed size: late server, loss of link, second connection, failure of
the listener, closing from the listener and opening again. The other parts were
compiled only.

The example is short on purpose: closing during a connection attempt, for
instance, needs more care.

## 10. Packages and components

| Component of the model | Package below `io.github.fsoaidev.restanque.transport` |
|---|---|
| `PublicContract` | The package itself |
| `TransportSupport`, `RetryPolicy`, `TimeSource` | `spi` |
| `FramingEngine` | `internal.framing` |
| `MessageQueue` | `internal.queue` |
| `MessageDelivery` | `internal.delivery` |
| `StateNotifier` | `internal.state` |
| `CounterSet` | `internal.counter` |
