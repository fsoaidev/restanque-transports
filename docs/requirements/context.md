# Context, stakeholders and actors

Status: accepted. Version: 0.0.1.

Terms in *italics* on first use are defined in the [glossary](glossary.md).

## 1. Purpose

`restanque-transports` is a set of Java libraries that receive and send binary
*messages* over UDP, TCP and serial ports, RS232 included. All *transports*
share one contract. Each message is delivered whole, in a `ByteBuffer`, ready to
be decoded.

The libraries do not read the content of the messages. They are part of the
Restanque family but can be used alone.

## 2. Goals

| ID | Goal | Evidence of success |
|---|---|---|
| G-01 | Offer one contract for every transport | The same contract tests pass on each transport |
| G-02 | Deliver whole messages from a stream of bytes | Messages do not depend on how the bytes are grouped |
| G-03 | Keep receiving when something fails | After a damaged message, a failed processing or a lost link, the next messages are delivered |
| G-04 | Never hide a loss | Every message dropped by the libraries is counted, and the application is notified |
| G-05 | Stay safe on untrusted input | No received byte causes a stop, or memory use without a limit |
| G-06 | Accept transports written by others | A new transport needs no change in `restanque-transport-core` |

## 3. System boundary

```mermaid
flowchart LR
  Dev["ApplicationDeveloper"] -->|"configures, gives a listener"| Host["HostApplication"]
  Op["Operator"] -->|"addresses, ports, limits"| Host
  Host -->|"open, send, close"| Lib["restanque-transports"]
  Lib -->|"messages, states, alerts, counters"| Host
  Peer["RemotePeer"] <-->|"UDP, TCP, serial line"| Lib
```

### 3.1 In scope

- Opening and closing a transport.
- Receiving and sending messages.
- Cutting a stream into messages, and recovering after an error.
- Connecting again after a loss.
- States, alerts and counters.
- Test support for applications and for other transports.

### 3.2 Out of scope

| Item | Reason |
|---|---|
| Decoding the content of messages | Owned by the host application or by a codec |
| Application protocols, such as HTTP, MQTT or Modbus | Each one deserves its own library |
| Delivery guarantees beyond those of the transport | UDP and serial lines have none |
| Reading a configuration file | Owned by the host application |
| macOS and 32-bit ARM | Not supported by this project |

### 3.3 External interfaces

| ID | Interface | Direction | Trust |
|---|---|---|---|
| IF-01 | Java API | Both | Calling code is trusted |
| IF-02 | Bytes received from the network or from a serial line | In | Untrusted |
| IF-03 | Source address of a UDP datagram | In | Untrusted: it can be forged |
| IF-04 | Bytes sent | Out | Not applicable |
| IF-05 | TLS certificates and private keys | In | Certificates of peers are untrusted; private keys are sensitive |
| IF-06 | States, alerts, counters and logs | Out | Read by operators: no message content |
| IF-07 | Native code of the serial library | Both | Trusted third-party code |

## 4. Stakeholders

| ID | Stakeholder | Interest | Influence |
|---|---|---|---|
| STK-01 | Project owner and maintainer (`fsoaidev`) | Scope, architecture, quality, releases | Decides |
| STK-02 | Application developers | Small, stable and documented API | High |
| STK-03 | Authors of other transports | Clear contract, and tests to prove that they respect it | Medium |
| STK-04 | Operators | Bounded resources, visible losses, useful logs | Medium |
| STK-05 | Security reviewers | Threat model, limits, vulnerability handling | Medium |
| STK-06 | Contributors | Readable structure, tests without hardware | Medium |

## 5. Actors

Names are the ones used in the model and, where relevant, in the code. Human and
system actors take part in normal use. Attackers are covered by the threat
model, not here.

| ID | Actor | Kind | Role |
|---|---|---|---|
| ACT-01 | `ApplicationDeveloper` | Human | Configures a transport and writes the processing of messages |
| ACT-02 | `Operator` | Human | Sets addresses, ports and limits; watches states and counters |
| ACT-03 | `HostApplication` | System | Opens and closes transports, receives and sends messages |
| ACT-04 | `RemotePeer` | System | Sends or receives messages: device, simulator, other application |

## 6. Constraints

| ID | Constraint | Origin |
|---|---|---|
| CON-01 | Pure Java libraries built for JDK 25, without an application framework | ADR 0001 |
| CON-02 | Linux x86-64, Windows x86-64 and Linux ARM 64-bit | Project decision |
| CON-03 | Maven groupId is `io.github.fsoaidev.restanque` | Project decision |
| CON-04 | Released under Apache License 2.0; dependencies must be compatible | Project decision |
| CON-05 | No dependency on other Restanque modules or on `wsgd-codec` | Project decision |
| CON-06 | File names and repository content are in English | Project decision |
| CON-07 | No serial hardware is available: tests use virtual ports | Project decision |

## 7. Assumptions

| ID | Assumption | Consequence if false |
|---|---|---|
| ASM-01 | A virtual serial port behaves like a real one for opening, exchanging bytes and losing the link | The serial module may fail on real hardware. It stays experimental until a test on hardware |
| ASM-02 | The developer knows the framing rule of the remote device | Messages are cut at the wrong place |
| ASM-03 | The listener is, on average, fast enough for the messages received | Messages are lost with UDP and serial ports; the sender is slowed down with TCP |
| ASM-04 | The libraries are not put to critical use: they are neither designed nor qualified for cases where an error could put people in danger | A lost or wrong message could contribute to harm that this project has not analysed |

ASM-04 follows from [ADR 0011](../adr/0011-no-critical-use.md).

## 8. Sources

| ID | Source | Date |
|---|---|---|
| SRC-01 | Project owner decisions, recorded in [docs/adr](../adr/README.md) | 2026-12-27 |
| SRC-02 | Prototype of the serial libraries, [ADR 0004](../adr/0004-serial-library.md) | 2026-12-27 |
| SRC-03 | Simulation of recovery rules, [ADR 0008](../adr/0008-resynchronization.md) | 2026-12-27 |
| SRC-04 | Measurements of reception, ADR [0003](../adr/0003-network-technique.md), [0005](../adr/0005-reception-form.md), [0006](../adr/0006-full-queue.md) and [0007](../adr/0007-buffer-ownership.md) | 2026-12-27 |
