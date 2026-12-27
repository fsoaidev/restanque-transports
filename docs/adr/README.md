# Architecture decision records

Format: [MADR](https://adr.github.io/madr/). A record is never deleted; a new one
replaces it.

| Number | Decision | Status |
|---|---|---|
| [0001](0001-pure-java-libraries.md) | Provide pure Java libraries, without Quarkus | accepted |
| [0002](0002-framing-strategies.md) | Let the developer choose the framing strategy | accepted |
| [0003](0003-network-technique.md) | Use blocking input and output on virtual threads | accepted |
| [0004](0004-serial-library.md) | Use jSerialComm for serial ports | accepted |
| [0005](0005-reception-form.md) | Deliver messages to one listener, with one delivery thread per flow | accepted |
| [0006](0006-full-queue.md) | Let the developer choose what happens when the queue is full | accepted |
| [0007](0007-buffer-ownership.md) | Give each message its own buffer | accepted |
| [0008](0008-resynchronization.md) | Search for the next message one byte at a time | accepted |
| [0009](0009-simulated-transport.md) | Publish the simulated transport in its own test module | accepted |
| [0010](0010-endpoint-form.md) | Describe source and destination with one type per transport | accepted |
| [0011](0011-no-critical-use.md) | Exclude critical use | accepted |
| [0012](0012-quality-rules.md) | Apply measurable quality rules to every build and release | accepted |
| [0013](0013-errors-and-logs.md) | Throw one unchecked exception with codes, and log with the JDK | accepted |
| [0014](0014-delivered-content.md) | Deliver messages as they travel, without delimiters and escapes | accepted |
