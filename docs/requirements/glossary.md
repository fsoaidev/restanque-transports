# Glossary

Status: accepted. Version: 0.0.1.

One term has one meaning across requirements, architecture, API and code.
Synonyms to avoid are listed where confusion is likely.

## 1. Transports

| Term | Definition | Avoid |
|---|---|---|
| Transport | A component that opens a means of communication, receives and sends messages, and closes it. | Connector, driver |
| Endpoint | The source or the destination of a message, in the form of its transport. | Address |
| Flow | What is read in order: a UDP socket, one TCP connection, or a serial port. | Channel |
| Listener | The function, given by the application, that processes each message. | Handler, callback |
| State | The situation of a transport: open, connected, interrupted or closed. | Status |
| Loss of link | The end of a TCP connection, or the disappearance of a serial port, that the application did not ask for. | |
| Simulated transport | A transport in memory, used in tests. | Mock |

## 2. Messages

| Term | Definition | Avoid |
|---|---|---|
| Message | One complete unit of data, as the remote peer sent it. | Frame, packet |
| Datagram | The unit of data of UDP. One datagram holds one message. | Packet |
| Stream | Bytes received in order, without message boundaries. | |
| Maximum size | The largest message accepted, set by configuration. | |

## 3. Framing

| Term | Definition | Avoid |
|---|---|---|
| Framing | Cutting a stream into messages, or preparing a message so that the peer can do it. | Parsing |
| Framing strategy | The rule used for framing: length, delimiter, fixed size, silence or custom. | |
| Delimiter | Bytes that mark the end of a message and, if configured, its start. | Separator |
| Escape rule | The rule that lets the bytes of a delimiter appear in the content of a message. | |
| Silence | A pause in the stream, longer than a configured time. | Gap, idle |
| Marker | Optional fixed bytes at the start of every message, used to find it. | Header, magic number |
| Check | Optional function that accepts or rejects a complete message, such as a checksum. | Validation |
| Candidate | Bytes that may be a message, before all the rules accept them. | |
| Incomplete message | A candidate whose end has not arrived within the configured delay. | |
| Recovery | Finding the next message after an error. | Resynchronization, in requirements |

## 4. Results

| Term | Definition | Avoid |
|---|---|---|
| Rejected message | A candidate or a datagram refused by a rule: size, length, check or delay. | Lost message |
| Dropped message | A complete and valid message abandoned because the queue is full, or because the transport closed. | Rejected message |
| Discarded bytes | Bytes that belong to no delivered, rejected or dropped message. | |
| Overload | The time between the first dropped message and the moment when the queue is empty again. | |
| Alert | A notification to the application that messages start to be dropped. | |
