---
status: accepted
date: 2026-12-27
decision-makers: fsoaidev
---

# Describe source and destination with one type per transport

## Context and Problem Statement

Each received message carries its source (FR-TRC-003), and each sent message
needs a destination. These take a different form for each transport: address and
port, serial port, CAN identifier, topic. A new transport must define its own
form without changing `restanque-transport-core` (FR-TRC-010). Which form should
the common contract use? A later change would break every transport.

## Decision Drivers

- D1. A transport from another project can define its own form
- D2. Mistakes are found by the compiler when possible
- D3. Generic code, such as `restanque-bridge`, works without knowing the
  transport
- D4. A destination can be written in a configuration file
- D5. The source of a message can be used as the destination of the answer
- D6. A source can be compared, counted and logged

## Considered Options

- Common interface, with one type per transport
- Text, in the form of a URI
- Map of attributes

## Decision Outcome

Chosen option: "Common interface, with one type per transport", because it is
the only option that meets D2, and it meets the others when each type also has a
text form.

```java
/** Where a message comes from, or where it goes. */
public interface Endpoint {
    /** Returns the stable text form, accepted by {@link Transport#parse}. */
    String text();
}

/** A complete message, its source and its time of reception. */
public record ReceivedMessage<E extends Endpoint>(
        ByteBuffer content, E source, Instant receivedAt) {}

/** Only the part that concerns endpoints. */
public interface Transport<E extends Endpoint> {
    /** Returns the endpoint written in a configuration file. */
    E parse(String text);
}
```

The transport is a type parameter `E`: sending to a serial port through UDP does
not compile. `send` will take an `E` too.

| Transport | Type | Content | Text form |
|---|---|---|---|
| UDP | `UdpEndpoint` | IP address, port | `udp://192.0.2.1:5000` |
| TCP | `TcpEndpoint` | IP address, port of the remote side | `tcp://192.0.2.1:5000` |
| Serial | `SerialEndpoint` | Name of the port | `serial:/dev/ttyUSB0`, `serial:COM3` |
| Example for FR-TRC-010 | `CanEndpoint` | Identifier | `can:1a` |

### Rules

1. The interface is open, not `sealed`, so that other projects can implement it.
2. An endpoint is immutable and implements `equals` and `hashCode`. A record is
   the usual choice.
3. `parse(e.text())` returns an endpoint equal to `e`.
4. The text form looks like a URI but is not parsed as one: the Windows name
   `\\.\COM10` is not a valid URI.
5. An endpoint holds an IP address, never a host name to resolve. Writing a log
   must not cause a DNS query.
6. IPv6 network interfaces are part of the comparison. Java ignores them:
   `fe80::1%1` and `fe80::1%2` are equal for `Inet6Address`, although they can be
   two devices.
7. For a TCP server, an endpoint designates an open connection. Once it is
   closed, sending to it fails (FR-SND-003).
8. A source is not a proof of identity: a UDP address can be forged. It must not
   be used alone to grant access.
9. The core keeps no unbounded table of sources, because forged addresses could
   fill it.
10. After 1.0.0, a method can be added to `Endpoint` only with a default
    implementation.

### Consequences

- Good: a new transport adds a type and changes nothing in the core
- Good: an answer goes to `message.source()` without conversion
- Bad: generic code carries the type parameter `E`
- Bad: an application that uses several transports handles several types
- Neutral: the group address of a multicast message is not in the source. If a
  need appears, it will be added to the UDP type only

### Confirmation

- FR-TRC-010: an example transport, outside the core, with `CanEndpoint`.
- Contract tests, run on every transport: rules 2 and 3.
- UDP and TCP tests: rules 5 and 6.

A throwaway check was compiled with Java 25 on 2026-12-27. Generic code answered
a message through `CanEndpoint` without knowing it, the compiler refused a UDP
endpoint on a CAN transport, and the facts in rules 4 and 6 were observed.

## Pros and Cons of the Options

### Common interface, with one type per transport

- Good: the compiler checks destinations
- Good: direct access to the address, the port or the identifier
- Bad: more types to write and to document

### Text, in the form of a URI

- Good: simplest contract, ready for configuration files
- Bad: mistakes appear only at run time
- Bad: every use needs parsing, and two texts can name the same endpoint
- Bad: some port names are not valid URIs

### Map of attributes

- Good: any content, without a new type
- Bad: names and types of the attributes are only a convention
- Bad: no natural text form, and mistakes appear only at run time

## More Information

- ADR 0005: form of the reception, which will use `ReceivedMessage`.
- FR-TRC-003, FR-TRC-010, FR-SND-001, FR-SND-003.
