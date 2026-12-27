# Architecture

Status: accepted. Version: 0.0.1.

The model is written in the textual notation of SysML v2. The `.sysml` files are
the reference; this page helps to read them. In case of a difference, the model
is right.

## 1. Files

| File | Content |
|---|---|
| [interfaces.sysml](interfaces.sysml) | Data exchanged with the libraries, and ports |
| [structure.sysml](structure.sysml) | Modules, components and allowed dependencies |
| [context.sysml](context.sysml) | Actors and systems around the libraries |
| [use-cases.sysml](use-cases.sysml) | Six use cases |
| [behavior.sysml](behavior.sysml) | States of a transport; framing, reception, sending and closing |
| [requirements.sysml](requirements.sysml) | Identifiers and short names of all requirements |
| [allocation.sysml](allocation.sysml) | Which component satisfies each requirement and performs each step |

Tools must load the files in this order. The model was checked on 2026-12-27
with the SysML v2 pilot implementation, kernel 0.64.0, without error or warning.

The text of the requirements stays in [docs/requirements](../requirements/functional-requirements.md).
The model holds only their identifiers and names, to avoid two versions of the
same text.

## 2. Modules

An arrow means "depends on".

```mermaid
flowchart TB
  app["Host application"]
  udp["restanque-transport-udp"]
  tcp["restanque-transport-tcp"]
  serial["restanque-transport-serial"]
  testing["restanque-transport-testing<br/>tests only"]
  core["restanque-transport-core"]
  jsc["jSerialComm"]
  app --> udp & tcp & serial
  app -.-> testing
  udp & tcp & serial & testing --> core
  serial --> jsc
```

Other modules see only two parts of the core: the public contract, and the
support for writing a transport. A transport from another project uses the same
two parts, so it gets the queue, the delivery and the counters without writing
them again.

## 3. Components of the core

```mermaid
flowchart TB
  contract["PublicContract"]
  support["TransportSupport"]
  framing["FramingEngine"]
  delivery["MessageDelivery"]
  queue["MessageQueue"]
  notifier["StateNotifier"]
  counters["CounterSet"]
  retry["RetryPolicy"]
  clock["TimeSource"]
  support --> framing & delivery & queue & retry & clock
  delivery --> queue
  queue --> notifier & counters
  framing --> counters & clock
  notifier & counters & retry --> contract
```

Links that follow from others are left out of the diagram, such as those from
`TransportSupport` to `CounterSet`. Dependencies form no cycle. The build will
check these rules.

## 4. States of a transport

```mermaid
stateDiagram-v2
  [*] --> closed
  closed --> opened: open
  opened --> connected: link established
  connected --> interrupted: link lost
  interrupted --> connected: link established
  opened --> closed: close
  connected --> closed: close
  interrupted --> closed: close
```

| Transport | States used |
|---|---|
| UDP | Closed, opened |
| TCP client | All |
| TCP server | Closed, opened. The changes of each connection are notified with its endpoint |
| Serial | All. The port is connected as soon as it opens |

## 5. From the link to the listener

```mermaid
flowchart LR
  subgraph reading["Reading thread"]
    A["Read the link"] --> B["Cut messages<br/>TCP and serial"] --> C["Add source<br/>and time"] --> D["Add to<br/>the queue"]
  end
  subgraph deliver["Delivery thread"]
    E["Call the<br/>listener"] --> F["Report a<br/>failure"]
  end
  D --> E
```

Each flow has these two threads and its own queue.

## 6. Framing

```mermaid
flowchart TB
  A["Store the bytes"] --> B["Find the start"]
  B --> C["Measure the candidate"] --> D["Apply the check"] --> E{"Verdict"}
  E -->|"accepted"| F["Give the message"] --> B
  E -->|"refused"| G["Move one byte"] --> B
  E -->|"more bytes needed"| H["Keep the rest"]
```

On TCP, a wrong marker or length closes the connection, unless the engine is
already searching after an incomplete message. See
[ADR 0008](../adr/0008-resynchronization.md).

## 7. Principles

- **One path for every transport.** The simulated transport uses the same queue
  and the same delivery as the real ones.
- **No content in reports.** No state, alert, failure or counter holds bytes of
  a message.
- **One place for the serial library.** Only `SerialPortAccess` uses
  jSerialComm.
- **One source of time.** Delays and silences go through `TimeSource`, so that
  tests do not wait.

## 8. Decisions behind the model

| Point | Decision |
|---|---|
| Modules, without a framework | [ADR 0001](../adr/0001-pure-java-libraries.md), [ADR 0009](../adr/0009-simulated-transport.md) |
| Threads | [ADR 0003](../adr/0003-network-technique.md), [ADR 0005](../adr/0005-reception-form.md) |
| `SerialPortAccess` | [ADR 0004](../adr/0004-serial-library.md) |
| `MessageQueue` | [ADR 0006](../adr/0006-full-queue.md) |
| Buffer of a message | [ADR 0007](../adr/0007-buffer-ownership.md) |
| `FramingEngine` | [ADR 0002](../adr/0002-framing-strategies.md), [ADR 0008](../adr/0008-resynchronization.md) |
| `Endpoint` | [ADR 0010](../adr/0010-endpoint-form.md) |
