# Functional requirements

Status: accepted. Version: 0.0.1.

## 1. Conventions

- Identifiers are stable. A removed requirement keeps its number, marked as
  withdrawn.
- "Shall" states a binding requirement. Terms are those of the
  [glossary](glossary.md).
- **Source** refers to: `ADR-xxxx`, a record of [docs/adr](../adr/README.md);
  `G-xx`, `CON-xx`, `ASM-xx`, `IF-xx` and `STK-xx`, the [context](context.md).
- **Priority** is MoSCoW, for version 1.0.0.
- "The libraries" means the module concerned, together with
  `restanque-transport-core`.
- "Hardware" in a criterion means that a virtual port cannot verify it. The
  requirement stays "not verified on hardware" until a test on a real port.

Quality requirements are in [quality requirements](quality-requirements.md).

## 2. Common contract

| ID | Requirement | Rationale | Source | Priority | Acceptance criterion |
|---|---|---|---|---|---|
| FR-TRC-001 | The libraries shall offer the same contract for every transport: open, receive, send, close. | An application can change transport | G-01, ADR-0009 | Must | The same contract tests pass on the simulated, UDP, TCP and serial transports. |
| FR-TRC-002 | The libraries shall deliver each message whole, in a `ByteBuffer` that belongs to the receiver. Exception: without a check, the first message after a serial port opens may be truncated. | The message can be kept and decoded later | G-02, ADR-0007, ADR-0008 | Must | A message that is kept is not changed by the next ones. |
| FR-TRC-003 | The libraries shall give the source endpoint and the time of reception with each message. | Tell senders apart, and answer them | G-01, ADR-0010 | Must | Messages from two senders carry their own source. The time lies between the sending and the delivery. |
| FR-TRC-004 | The libraries shall deliver the messages of one source in the order of reception. | Order often carries meaning | G-01, ADR-0005 | Must | Numbered messages arrive in order, on every transport. |
| FR-TRC-005 | When the listener fails on a message, the libraries shall count and report the failure, then deliver the next message. | One bad message must not stop the service | G-03, ADR-0005 | Must | A listener throws an exception on one message; the next one is delivered, and the failure is counted. |
| FR-TRC-006 | The libraries shall notify the application of each change of state: open, connected, interrupted, closed. | Operators need to see a loss of link | G-03, STK-04 | Must | Opening, losing the link, connecting again and closing give the expected sequence. |
| FR-TRC-007 | Closing shall release every resource within a configurable delay, even when a read is blocked or when the listener asks for it. | Clean stop of the application | ADR-0003, ADR-0005 | Must | The same port opens again at once. Closing from the listener ends. |
| FR-TRC-008 | The libraries shall limit the number of waiting messages of each flow and, when the limit is reached, apply the configured choice: block, drop the oldest, or drop the newest. | Bounded memory | G-05, ADR-0006 | Must | With a slow listener, each choice gives the expected messages. Without configuration, TCP blocks; UDP and serial ports drop the oldest beyond 10,000 messages. |
| FR-TRC-009 | The libraries shall count the messages received, sent, rejected and dropped. | A loss is never hidden | G-04 | Must | The counters match a known exchange that holds damaged and dropped messages. |
| FR-TRC-010 | The contract shall let a transport define its own type of endpoint, without a change in `restanque-transport-core`. | New transports | G-06, ADR-0010 | Must | An example transport, outside the core, uses an endpoint without address or port. |
| FR-TRC-011 | When messages start to be dropped, the libraries shall alert the application, once per overload. | The application can react | G-04, ADR-0006 | Must | One alert when the overload starts. Another one only after the queue has been empty. |
| FR-TRC-012 | The libraries shall also limit the total size of the waiting messages of each flow. Beyond it, the choice of FR-TRC-008 applies. | Few large messages can fill the memory: CWE-770 | G-05, ADR-0006 | Must | Large messages reach the limit in size before the limit in number, and memory stays within it. Without configuration, the limit is 64 MiB. |

## 3. UDP

| ID | Requirement | Rationale | Source | Priority | Acceptance criterion |
|---|---|---|---|---|---|
| FR-UDP-001 | The UDP module shall receive unicast datagrams. | Core function | G-01 | Must | A datagram sent to the port is delivered. |
| FR-UDP-002 | The UDP module shall receive multicast datagrams on a configurable network interface. | Common for measurements | G-01, ADR-0003 | Must | A datagram sent to the group is delivered; without joining the group, it is not. |
| FR-UDP-003 | The UDP module shall receive broadcast datagrams. | Used by some devices | G-01 | Should | A datagram sent to the broadcast address is delivered. |
| FR-UDP-004 | When a datagram exceeds the maximum size, the UDP module shall reject and count it, without delivering a truncated message. | A truncated message can be decoded wrongly | G-02, G-04, ADR-0007 | Must | A datagram of the maximum size is delivered. One byte more is rejected and counted. |

## 4. Framing

| ID | Requirement | Rationale | Source | Priority | Acceptance criterion |
|---|---|---|---|---|---|
| FR-FRM-001 | The libraries shall offer the strategies "length", "delimiter" and "fixed size" on TCP and serial ports. | They cover most devices | G-02, ADR-0002 | Must | For each strategy, a stream of known messages gives these messages. |
| FR-FRM-002 | The result of framing shall not depend on how the bytes are grouped by the reads. Exception: when a rule of time applies, that is a silence or the delay of an incomplete message. | Networks group bytes freely | G-02, ADR-0008 | Must | The same stream, cut at random places, always gives the same messages. |
| FR-FRM-003 | When a message exceeds the maximum size, the libraries shall reject it, without allocating the announced size. | CWE-789 | G-05, ADR-0008 | Must | An announced length of 2 GB is rejected without a matching allocation. |
| FR-FRM-004 | The developer shall be able to provide a custom strategy. | Rare protocols | G-06, ADR-0002 | Should | An example strategy, outside the libraries, passes the framing tests. |
| FR-FRM-005 | The developer shall be able to provide a check that accepts or rejects a complete message. | Most effective protection against damaged messages | G-03, ADR-0008 | Must | A damaged message is rejected and counted; the next one is delivered. |
| FR-FRM-006 | The libraries shall count the discarded bytes. | Shows a bad line or a wrong configuration | G-04, ADR-0008 | Must | The counter matches a stream with known damage. |
| FR-FRM-007 | The developer shall be able to give an escape rule to the strategy "delimiter". | Binary content can hold the bytes of the delimiter | G-02 | Should | A message that contains the delimiter is received whole, then sent again with the same bytes. |

## 5. TCP

| ID | Requirement | Rationale | Source | Priority | Acceptance criterion |
|---|---|---|---|---|---|
| FR-TCP-001 | The TCP module shall work as a client and as a server. | Devices take either role | G-01 | Must | A client and a server of the module exchange messages. |
| FR-TCP-002 | After a loss of link, the client shall connect again without help, with a delay that grows up to a configurable maximum. | Unattended operation | G-03 | Must | The server stops, then starts again: messages are delivered again. The delays grow, then stay at the maximum. |
| FR-TCP-003 | The server shall limit the number of simultaneous connections. | CWE-770 | G-05 | Must | At the limit, one more connection is refused and the others keep working. |
| FR-TCP-004 | When a message stays incomplete beyond a configurable delay, the TCP module shall reject it, keep the connection open and search for the next message. | A late peer must not lose its connection | G-03, ADR-0008 | Must | A peer stops in the middle of a message, sends the end late, then a valid message: the last one is delivered on the same connection. |
| FR-TCP-005 | The TCP module shall support TLS, with verification of the server certificate and its name by the client, and optional verification of the client certificate by the server. | CWE-295, CWE-297, CWE-319 | IF-05 | Must | Valid certificates are accepted. Certificates that are expired, unknown or issued for another name are refused. |
| FR-TCP-006 | When a marker is wrong or a length is out of bounds, the TCP module shall close the connection, except while it searches for a message after an incomplete one. | The two sides disagree on the boundaries | G-05, ADR-0008 | Must | A wrong marker closes the connection. The late end of an incomplete message does not. |
| FR-TCP-007 | The developer shall be able to set a delay after which the server closes a connection that has sent nothing. | Silent connections must not take every place: CWE-400 | G-05 | Must | A silent connection is closed after the delay, and gives its place. Without this option, it stays open. |

## 6. Serial port

| ID | Requirement | Rationale | Source | Priority | Acceptance criterion |
|---|---|---|---|---|---|
| FR-SER-001 | The serial module shall set the speed, the data bits, the parity, the stop bits and the flow control. | Must match the device | G-01, ADR-0004 | Must | Speed and stop bits are read back on a virtual port. Data bits, parity and flow control: hardware. |
| FR-SER-002 | The serial module shall list the available ports. | Helps configuration | STK-04 | Should | A virtual port is in the list on Linux. |
| FR-SER-003 | After a loss of link, the serial module shall open the port again when it returns. | Adapters are unplugged | G-03, ADR-0004 | Must | A virtual port is removed, then created again: messages are delivered again. |
| FR-SER-004 | The serial module shall offer the strategy "silence". | Some protocols have no other boundary | ADR-0002, ADR-0004 | Must | Messages separated by a pause are told apart, first with a simulated clock, then on a virtual port. |
| FR-SER-005 | The serial module shall deliver the next intact messages after a port opens in the middle of a message, and after bytes are lost, changed or added, by the rules of ADR 0008. Exception: "fixed size" without marker, check or silence rule. | Serial lines are not protected | G-03, ADR-0008 | Must | For each strategy, streams cut at the start and damaged in the middle give the intact messages that the rules promise. |
| FR-SER-006 | The serial module shall notify the application of parity and framing errors reported by the driver. | Shows a wrong configuration or a bad line | G-04 | Should | Hardware. |

## 7. Sending

| ID | Requirement | Rationale | Source | Priority | Acceptance criterion |
|---|---|---|---|---|---|
| FR-SND-001 | The libraries shall send a message to an endpoint on every transport. | Core function | G-01, ADR-0010 | Must | A message sent by each transport is received unchanged. |
| FR-SND-002 | The libraries shall not mix the bytes of two messages sent at the same time on the same link. | The peer could not read them | G-02 | Must | Several threads send numbered messages; all are received whole. |
| FR-SND-003 | When a message cannot be sent, the libraries shall report the failure to the caller. | The caller decides what to do | G-04 | Must | Sending during a loss of link, or to a closed connection, gives an error. |
| FR-SND-004 | The libraries shall apply the configured framing strategy when sending. | The peer uses the same rule | G-02, ADR-0002 | Must | For each strategy, a message sent is received unchanged. |
