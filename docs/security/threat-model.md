# Threat model

Status: accepted. Version: 0.0.1.

Scope: the libraries, as bounded in the [context](../requirements/context.md).
Method: data flows and trust boundaries, then threats classified with STRIDE and
linked to CWE entries and to requirements.

## 1. Assets

| ID | Asset | Need |
|---|---|---|
| AS-01 | Availability of the host application: memory, processor time, threads, connections | Availability |
| AS-02 | Messages between the peer and the application | Integrity, availability; confidentiality with TLS |
| AS-03 | Private keys and passwords given for TLS | Confidentiality |
| AS-04 | Account and machine that run the application | Integrity |
| AS-05 | Logs and counters read by operators | Integrity, no message content |
| AS-06 | Released libraries and their dependencies | Integrity |

## 2. Threat agents

| ID | Agent | Controls |
|---|---|---|
| AG-01 | Anyone who can reach the port on the network | Datagrams, connections, false source addresses (IF-02, IF-03) |
| AG-02 | Someone between the peer and the application | Reads and changes the traffic |
| AG-03 | Faulty or hostile device on a serial line | Bytes of the line (IF-02) |
| AG-04 | Person who supplies a part of the content of a message | Bytes inside valid messages |
| AG-05 | Other user of the same machine | Shared folders |
| AG-06 | Attacker of the supply chain | Dependencies and build tools |

The code of the host application is trusted: listener, check, custom strategy
and links of other projects included. An attacker who can run code in the same
virtual machine is out of scope.

## 3. Data flows and trust boundaries

```mermaid
flowchart LR
  subgraph U["Untrusted"]
    N["Network"]
    S["Serial line"]
    F["Shared folders<br/>of the machine"]
  end
  subgraph L["restanque-transports"]
    R["Links: UDP, TCP, serial"]
    G["Framing"]
    Q["Queue and delivery"]
  end
  subgraph H["Host application"]
    A["Listener"]
    O["Observer, logs, counters"]
    K["Options, keys"]
  end
  N -->|"TB-1"| R
  S -->|"TB-2"| R
  F -->|"TB-3"| R
  R --> G --> Q --> A
  R -->|"TB-4"| O
  Q -->|"TB-4"| O
  K --> R
```

| ID | Boundary | Rule |
|---|---|---|
| TB-1 | Network | Every size is checked before memory is reserved. Every number of things is limited |
| TB-2 | Serial line | Same rules. The start of a message is never assumed |
| TB-3 | Machine | Native code comes only from a place that other users cannot change |
| TB-4 | Reports | Codes, sizes and endpoints only: no message content, no key |

The main risk is exhaustion: a sender decides how many bytes, messages and
connections arrive, and when.

## 4. Threats

Likelihood and impact before treatment: L (low), M (medium), H (high). Test
types are those of the [traceability matrix](../requirements/traceability-matrix.md).
A requirement in *italics* comes from this analysis: see section 5.

| ID | Boundary | Agent | Threat | STRIDE | CWE | Likelihood | Impact | Requirements | Tests |
|---|---|---|---|---|---|---|---|---|---|
| TH-01 | TB-1, TB-2 | AG-01, AG-03 | An announced length triggers a huge allocation | D | CWE-789 | H | H | FR-FRM-003, QR-SEC-001 | U, F |
| TH-02 | TB-1, TB-2 | AG-01, AG-03 | Bytes that never complete a message fill the memory | D | CWE-770 | H | H | FR-FRM-003, FR-TCP-004 | U, F |
| TH-03 | TB-1, TB-2 | AG-01, AG-03 | False starts make the search examine the same bytes again and again | D | CWE-407 | M | M | QR-SEC-001 | F |
| TH-04 | TB-1 | AG-01 | A flood of messages exceeds the pace of the listener | D | CWE-400 | H | M | FR-TRC-008, FR-TRC-011 | U, C |
| TH-05 | TB-1 | AG-01 | Few but large messages fill the memory below the limit in number: 10,000 datagrams of the largest size take 655 MB | D | CWE-770 | H | H | *FR-TRC-012* | U, C |
| TH-06 | TB-1 | AG-01 | Many connections exhaust threads and memory | D | CWE-770 | H | H | FR-TCP-003 | I |
| TH-07 | TB-1 | AG-01 | Silent connections take every place, and real peers are refused | D | CWE-400 | H | H | FR-TCP-003, *FR-TCP-007* | I |
| TH-08 | TB-1 | AG-01 | A TLS negotiation that never ends holds a place | D | CWE-400 | M | M | *QR-SEC-005* | I |
| TH-09 | TB-1, TB-2 | AG-01, AG-03 | Unexpected bytes raise an error that stops the reception | D | CWE-248 | H | H | QR-SEC-001, FR-TRC-005 | F, C |
| TH-10 | TB-1 | AG-01 | A false source address passes for a known device | S | CWE-290 | H | H | None for UDP: RR-01. FR-TCP-005 for TCP | I |
| TH-11 | TB-1 | AG-01 | The application answers a false address, and floods a victim | D | CWE-406 | M | M | None: RR-02 | - |
| TH-12 | TB-1 | AG-02 | Traffic is read or changed on the way | T, I | CWE-319 | M | H | FR-TCP-005. None for UDP and serial: RR-01 | I |
| TH-13 | TB-1 | AG-02 | A valid certificate of another server is accepted. Java does not check the name unless asked | S, I | CWE-297 | M | H | FR-TCP-005 | I |
| TH-14 | TB-1 | AG-02 | An old version of TLS is negotiated | T, I | CWE-327 | L | H | *QR-SEC-005* | I |
| TH-15 | TB-1 | AG-01 | The port is open to the whole network without the developer knowing | I, T | CWE-1327 | H | M | QR-SEC-002 | U, I |
| TH-16 | TB-1, TB-2 | AG-04 | Content holds a complete false message. After some damage, the search finds it and delivers it | T, S | CWE-436 | L | H | FR-FRM-005, FR-FRM-007: partial, see RR-03 | U, P |
| TH-17 | Sending | AG-04 | Content holds a delimiter, and the peer reads two messages | T | CWE-140 | M | H | FR-FRM-007, FR-SND-004 | U, P |
| TH-18 | Sending | Internal | Two messages sent at the same time are mixed | T | CWE-362 | M | H | FR-SND-002 | C, I |
| TH-19 | TB-1, TB-2 | AG-01, AG-03 | A message changes after its delivery, because its buffer is used again | T, I | CWE-362 | L | H | FR-TRC-002 | C |
| TH-20 | TB-4 | AG-01, AG-04 | Message content reaches the logs | I | CWE-532 | M | M | QR-SEC-003 | U, F, C |
| TH-21 | TB-4 | Internal | A private key or its password reaches the logs or an error | I | CWE-532 | L | H | *QR-SEC-003, extended* | U |
| TH-22 | TB-4 | AG-01 | Text of a certificate, or of the system, forges lines in the logs | T, R | CWE-117 | M | L | *QR-SEC-006* | U |
| TH-23 | TB-4 | AG-01 | Repeated failures flood the logs | D | CWE-779 | M | M | [ADR 0013](../adr/0013-errors-and-logs.md), rule 3 | U |
| TH-24 | TB-3 | AG-05 | Another user of the machine replaces native code between its extraction and its loading | E, T | CWE-379, CWE-427 | M | H | *QR-SEC-007* | I |
| TH-25 | TB-2 | AG-03 | A fault in the native code stops the whole virtual machine | D | CWE-248 | L | H | None: RR-04 | - |
| TH-26 | Build | AG-06 | A dependency is vulnerable, abandoned or tampered with | T, E | CWE-1395 | M | H | QR-SEC-004, QR-MNT-001 | R |

STRIDE letters: S spoofing, T tampering, R repudiation, I information
disclosure, D denial of service, E elevation of privilege.

## 5. Requirements that come from this analysis

The reference text is in [docs/requirements](../requirements/functional-requirements.md).

| ID | Requirement | Answers | Acceptance criterion |
|---|---|---|---|
| FR-TRC-012 | The libraries shall also limit the total size of the waiting messages of each flow. Beyond it, the choice of FR-TRC-008 applies. Default: 64 MiB | TH-05 | Large messages reach the limit in size before the limit in number. Memory stays within it |
| FR-TCP-007 | The developer shall be able to set a delay after which the server closes a connection that has sent nothing. Off by default | TH-07 | A silent connection is closed after the delay, and gives its place. Without the option, it stays open |
| QR-SEC-005 | The TCP module shall refuse versions of TLS older than 1.2, and shall end a negotiation that exceeds a configurable delay | TH-08, TH-14 | A client limited to TLS 1.1 is refused. A silent client frees its place after the delay |
| QR-SEC-006 | In logs and errors, texts that come from outside shall have control characters escaped, and shall be cut at 200 characters | TH-22 | A name that holds a line break gives one line |
| QR-SEC-007 | The serial module shall load native code only from a folder that other users of the machine cannot change | TH-24 | On Linux, the folder that holds the loaded file can be written by the current user only |
| QR-SEC-003, extended | Logs, alerts and errors shall not contain the content of messages, private keys or passwords | TH-21 | A known password appears in no text, even after a failure to read the key |

FR-TCP-007 does not change the handling of an incomplete message (ADR 0008): it
only concerns a connection that sends nothing at all.

## 6. Residual risks

| ID | Risk that remains | Owner | Advice |
|---|---|---|---|
| RR-01 | UDP and serial lines have no authentication and no encryption | Host application | Use TLS over TCP, or a protected network. Never trust a UDP source alone |
| RR-02 | An application that answers every datagram can be used against a victim | Host application | Answer known sources only. Never send an answer larger than the request |
| RR-03 | A valid message placed inside another one can be delivered after some damage | Host application | Prefer delimiters with an escape rule when the content comes from others. Verify the meaning of messages |
| RR-04 | Native code is outside the protections of Java | Maintainer, host application | Follow the updates of the library. Use a separate process if a stop is not acceptable |
| RR-05 | One sender can use all the allowed connections | Host application | Filter addresses with a firewall; require client certificates |
| RR-06 | A check such as a CRC detects accidents, not attacks | Host application | Use TLS, or a signature inside the message |
| RR-07 | Messages lost by the network or by the operating system are not seen | Host application | Number the messages |
| RR-08 | The content of messages may hold anything | Host application | Check it before display, storage or use in a command |

## 7. Review

This model is reviewed when a transport, an option or a dependency is added, and
before each minor version.
