# Traceability matrix

Status: accepted. Version: 0.0.1.

One row for each of the 57 requirements: the components that satisfy it, the
decisions behind it, and the planned tests. Components come from
[allocation.sysml](../architecture/allocation.sysml), and decisions from
[docs/adr](../adr/README.md). The [threat model](../security/threat-model.md)
links each threat to its requirements.

## 1. Test types

| Code | Type | Use | Requirements |
|---|---|---|---|
| U | Unit | One rule, on bytes in memory and with a simulated clock | 23 |
| P | Property | A rule that must hold for generated streams | 6 |
| F | Fuzzing | Behaviour on hostile input | 3 |
| C | Contract | The same test on every transport, the simulated one included | 16 |
| I | Integration | Local network, or virtual serial ports | 25 |
| R | Automated check, measurement or review | Requirements on the build, on the texts, or on the libraries as a whole | 10 |
| H | Hardware | Not possible today: no serial hardware is available | 2 |

A requirement may have several types. Tests cite the identifier of the
requirement they verify, so that this matrix can be checked against the code. A
dash means that no specific decision applies.

## 2. Common contract

| Requirement | Name | Priority | Components | ADR | Tests |
|---|---|---|---|---|---|
| FR-TRC-001 | commonContract | Must | `core.contract`, `core.support`, `testing.contractTests` | 0009 | C |
| FR-TRC-002 | wholeOwnedMessage | Must | `core.framing`, `core.delivery` | 0007, 0008 | C |
| FR-TRC-003 | sourceAndTime | Must | `core.contract`, `core.support` | 0010 | C |
| FR-TRC-004 | orderPerSource | Must | `core.queue`, `core.delivery` | 0005 | C |
| FR-TRC-005 | surviveListenerFailure | Must | `core.delivery` | 0005 | C |
| FR-TRC-006 | notifyStates | Must | `core.support`, `core.notifier` | - | C |
| FR-TRC-007 | closeInTime | Must | `core.support` | 0003, 0005 | C, I |
| FR-TRC-008 | boundedQueue | Must | `core.queue` | 0006 | U, C |
| FR-TRC-009 | countMessages | Must | `core.counters` | 0006 | U, C |
| FR-TRC-010 | openEndpointType | Must | `core.contract`, `core.support`, `testing.simulated` | 0010 | C |
| FR-TRC-011 | alertOnOverload | Must | `core.queue`, `core.notifier` | 0006 | U, C |
| FR-TRC-012 | boundedQueueSize | Must | `core.queue` | 0006 | U, C |

## 3. UDP

| Requirement | Name | Priority | Components | ADR | Tests |
|---|---|---|---|---|---|
| FR-UDP-001 | receiveUnicast | Must | `udp.transport` | 0003 | I |
| FR-UDP-002 | receiveMulticast | Must | `udp.transport` | 0003 | I |
| FR-UDP-003 | receiveBroadcast | Should | `udp.transport` | 0003 | I |
| FR-UDP-004 | rejectLargeDatagram | Must | `udp.transport`, `core.counters` | 0007 | I |

## 4. Framing

| Requirement | Name | Priority | Components | ADR | Tests |
|---|---|---|---|---|---|
| FR-FRM-001 | framingStrategies | Must | `core.framing` | 0002 | U, P |
| FR-FRM-002 | independentOfReads | Must | `core.framing` | 0008 | P |
| FR-FRM-003 | rejectLargeMessage | Must | `core.framing` | 0008 | U, F |
| FR-FRM-004 | customStrategy | Should | `core.contract`, `core.framing` | 0002 | U |
| FR-FRM-005 | messageCheck | Must | `core.contract`, `core.framing` | 0008 | U, P |
| FR-FRM-006 | countDiscardedBytes | Must | `core.framing`, `core.counters` | 0008 | U |
| FR-FRM-007 | escapeRule | Should | `core.framing` | 0002 | U, P |

## 5. TCP

| Requirement | Name | Priority | Components | ADR | Tests |
|---|---|---|---|---|---|
| FR-TCP-001 | clientAndServer | Must | `tcp.client`, `tcp.server` | 0003 | I |
| FR-TCP-002 | connectAgain | Must | `tcp.client`, `core.retry` | - | U, I |
| FR-TCP-003 | limitConnections | Must | `tcp.server` | 0003 | I |
| FR-TCP-004 | rejectIncomplete | Must | `core.framing`, `tcp.link`, `core.clock` | 0003, 0008 | U, I |
| FR-TCP-005 | tls | Must | `tcp.tls`, `tcp.link` | 0003 | I |
| FR-TCP-006 | closeOnLostBoundary | Must | `core.framing`, `tcp.link` | 0008 | U, I |
| FR-TCP-007 | closeSilentConnection | Must | `tcp.server`, `tcp.link` | - | U, I |

## 6. Serial port

| Requirement | Name | Priority | Components | ADR | Tests |
|---|---|---|---|---|---|
| FR-SER-001 | configurePort | Must | `serial.transport`, `serial.access` | 0004 | I, H |
| FR-SER-002 | listPorts | Should | `serial.access` | 0004 | I |
| FR-SER-003 | openAgain | Must | `serial.transport`, `core.retry` | 0004 | U, I |
| FR-SER-004 | silenceStrategy | Must | `core.framing`, `core.clock` | 0002, 0004 | U, I |
| FR-SER-005 | recover | Must | `core.framing` | 0008 | U, P, I |
| FR-SER-006 | notifyLineErrors | Should | `serial.access`, `core.notifier` | 0004 | H |

## 7. Sending

| Requirement | Name | Priority | Components | ADR | Tests |
|---|---|---|---|---|---|
| FR-SND-001 | sendMessage | Must | `core.support`, `udp.transport`, `tcp.link`, `serial.transport` | 0010 | C, I |
| FR-SND-002 | doNotMixMessages | Must | `core.support` | - | C, I |
| FR-SND-003 | reportSendFailure | Must | `core.contract`, `core.support` | 0010 | C, I |
| FR-SND-004 | frameWhenSending | Must | `core.framing` | 0002 | U, P, I |

## 8. Quality

| Requirement | Name | Priority | Components | ADR | Tests |
|---|---|---|---|---|---|
| QR-PER-001 | measurePerformance | Must | `build` | 0003, 0007 | R |
| QR-INT-001 | simpleReception | Should | `core.contract`, `documentation` | - | U |
| QR-REL-001 | runForOneDay | Must | `build` | 0007 | R |
| QR-SEC-001 | surviveHostileInput | Must | `core.framing`, `core.queue`, `tcp.server` | 0006, 0008 | U, F |
| QR-SEC-002 | listenLocallyByDefault | Must | `udp.transport`, `tcp.server` | - | U, I |
| QR-SEC-003 | noSecretInTexts | Must | `core.delivery`, `core.notifier`, `core.framing`, `tcp.tls` | 0005, 0008, 0013 | U, F, C |
| QR-SEC-004 | safeSupplyChain | Must | `build` | 0012 | R |
| QR-SEC-005 | modernTls | Must | `tcp.tls`, `tcp.link` | 0003 | I |
| QR-SEC-006 | safeTexts | Must | `core.notifier`, `core.support` | 0013 | U |
| QR-SEC-007 | privateNativeCode | Must | `serial.access` | 0004 | I |
| QR-MNT-001 | minimalDependencies | Must | `build` | 0001, 0013 | R |
| QR-MNT-002 | branchCoverage | Must | `build` | 0012 | R |
| QR-MNT-003 | mutationScore | Must | `build` | 0012 | R |
| QR-MNT-004 | commentEverything | Must | `build` | 0012 | R |
| QR-MNT-005 | semanticVersioning | Must | `build` | 0012 | R |
| QR-POR-001 | supportedSystems | Must | `build` | 0003, 0004 | I, R |
| QR-SAF-001 | stateLimitsOfUse | Must | `documentation` | 0011 | R |
