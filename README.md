# restanque-transports

Java libraries that receive and send binary messages over UDP, TCP and serial
ports, RS232 included, behind a single contract. Each message is delivered
whole, in a `ByteBuffer`, ready to be decoded.

Status: architecture only (0.0.1). There is no code yet.

## What it will offer

- One contract for every transport: open, receive, send, close.
- Whole messages from a stream: by length, delimiter, fixed size, silence, or
  your own rule.
- Reception that goes on after a damaged message, a failed processing or a lost
  link.
- Limits on everything that a sender controls, and a count of every message
  dropped.
- A way to write your own transport, and tests to prove that it respects the
  contract.

The libraries do not decode the content of messages. They belong to the
Restanque family, but work alone and in any Java application.

## Modules

| Module | Role |
|---|---|
| `restanque-transport-core` | Common contract, framing, queue, delivery, counters |
| `restanque-transport-udp` | Unicast, multicast and broadcast |
| `restanque-transport-tcp` | Client and server, with TLS |
| `restanque-transport-serial` | Serial ports. Experimental |
| `restanque-transport-testing` | For tests: transport in memory, simulated clock, contract tests |

Target systems: Linux x86-64, Windows x86-64 and Linux ARM 64-bit, with Java 25.

## Limits of use

`restanque-transports` is not intended for critical use. It is neither designed
nor qualified for cases where an error could put people in danger. Integrators
must carry out their own safety analysis.

- The serial module stays experimental until it is tested on real hardware. So
  far, tests rely on virtual ports only.
- UDP and serial lines have no authentication, no encryption and no guarantee of
  delivery. Use TCP with TLS when you need them.

## Documentation

- [Context, stakeholders and actors](docs/requirements/context.md)
- [Glossary](docs/requirements/glossary.md)
- [Functional requirements](docs/requirements/functional-requirements.md)
- [Quality requirements](docs/requirements/quality-requirements.md)
- [Traceability matrix](docs/requirements/traceability-matrix.md)
- [Architecture](docs/architecture/README.md)
- [Architecture decisions](docs/adr/README.md)
- [Public API](docs/api/public-api.md)
- [Threat model](docs/security/threat-model.md)

See [CONTRIBUTING.md](CONTRIBUTING.md) to take part, and
[SECURITY.md](SECURITY.md) to report a vulnerability.

## License

[Apache License 2.0](LICENSE).
