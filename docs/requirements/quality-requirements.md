# Quality requirements

Status: accepted. Version: 0.0.1.

Classified by the product quality characteristics of ISO/IEC 25010. The
conventions are those of the [functional requirements](functional-requirements.md).

"Core" means the packages where a fault loses or corrupts messages: `framing`,
`queue` and `delivery` of `restanque-transport-core`.

## 1. Performance efficiency

| ID | Requirement | Rationale | Source | Priority | Acceptance criterion |
|---|---|---|---|---|---|
| QR-PER-001 | The rate and the delay of reception shall be measured at each minor version, on a documented reference machine. | Detect a slower version | STK-02 | Must | The results are published with the version. Thresholds are set after the first measurement. |

## 2. Interaction capability

| ID | Requirement | Rationale | Source | Priority | Acceptance criterion |
|---|---|---|---|---|---|
| QR-INT-001 | Creating a transport, opening it and processing its messages shall take at most ten Java statements. | Simple to adopt | STK-02 | Should | The example of the README, run as a test. |

## 3. Reliability

| ID | Requirement | Rationale | Source | Priority | Acceptance criterion |
|---|---|---|---|---|---|
| QR-REL-001 | The libraries shall run for 24 hours under load without a steady growth of memory. | Unattended operation | G-03, STK-04 | Must | Memory used after collection, over the last 12 hours, shows no upward trend. |

## 4. Security

| ID | Requirement | Rationale | Source | Priority | Acceptance criterion |
|---|---|---|---|---|---|
| QR-SEC-001 | No received byte shall stop a transport or cause an allocation or a computation without a limit. | CWE-400, CWE-770, CWE-789 | G-05, IF-02 | Must | Fuzzing of each strategy finds no unexpected error and no hang. A stream made only of false starts stays within the bound of ADR 0008. |
| QR-SEC-002 | Without explicit configuration, a transport shall listen on the local address only. | CWE-1327 | G-05 | Must | With the default configuration, a connection from another address fails. |
| QR-SEC-003 | Logs, alerts and errors shall not contain the content of messages, private keys or passwords. | CWE-532 | IF-05, IF-06 | Must | A known value sent in valid and damaged messages appears in no text. A known password neither, even after a failure to read the key. |
| QR-SEC-004 | Each release shall come with a software bill of materials, and shall have no dependency with a known vulnerability rated high or critical. | CWE-1395 | G-05, ADR-0012 | Must | The release build fails on such a vulnerability and publishes the bill of materials. |
| QR-SEC-005 | The TCP module shall refuse versions of TLS older than 1.2, and shall end a negotiation that exceeds a configurable delay. | CWE-327, CWE-400 | IF-05, ADR-0003 | Must | A client limited to TLS 1.1 is refused. A silent client frees its place after the delay. |
| QR-SEC-006 | In logs and errors, texts that come from outside shall have control characters escaped, and shall be cut at 200 characters. | CWE-117 | IF-06 | Must | A name that holds a line break gives one line. |
| QR-SEC-007 | The serial module shall load native code only from a folder that other users of the machine cannot change. | CWE-379, CWE-427 | IF-07, ADR-0004 | Must | On Linux, the folder that holds the loaded file can be written by the current user only. |

## 5. Maintainability

| ID | Requirement | Rationale | Source | Priority | Acceptance criterion |
|---|---|---|---|---|---|
| QR-MNT-001 | `restanque-transport-core` shall have no third-party dependency at run time. | Small attack surface, easy to adopt | CON-01, ADR-0001, ADR-0013 | Must | A check at build time refuses any dependency. |
| QR-MNT-002 | Tests shall cover at least 90% of branches overall, and 95% in the core. | Find untested behaviour | ADR-0012 | Must | The build fails below either threshold. |
| QR-MNT-003 | The mutation score shall be at least 80% overall, and 90% in the core. | Check that tests detect faults | ADR-0012 | Must | The build of a release fails below either threshold. |
| QR-MNT-004 | Every class and method, public or not, shall have a comment in English. | Project rule | ADR-0012, CON-06 | Must | Static analysis reports no missing comment. |
| QR-MNT-005 | Versions shall follow Semantic Versioning. | Predictable upgrades | ADR-0012 | Must | From 1.0.0, an API comparison finds no incompatible change without a new major version. |

## 6. Flexibility

| ID | Requirement | Rationale | Source | Priority | Acceptance criterion |
|---|---|---|---|---|---|
| QR-POR-001 | The libraries shall work on Linux x86-64, Windows x86-64 and Linux ARM 64-bit. | Target systems | CON-02 | Must | The tests pass on the three systems. On Windows, those of the serial module run on a local machine before each version that changes it. |

## 7. Safety

| ID | Requirement | Rationale | Source | Priority | Acceptance criterion |
|---|---|---|---|---|---|
| QR-SAF-001 | The README and the main page of the Javadoc shall state that the libraries are neither designed nor qualified for critical use, and that integrators carry out their own safety analysis. | Integrators must know the limit | ASM-04, ADR-0011 | Must | Both texts are present in the released version. |

## 8. Open points

| Subject | To decide |
|---|---|
| Thresholds of QR-PER-001 | After the first measurement |
| Compatibility, without a requirement today | If a need appears |
