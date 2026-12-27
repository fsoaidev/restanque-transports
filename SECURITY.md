# Security policy

## Reporting a vulnerability

Do not open a public issue.

1. Use [private vulnerability reporting](https://github.com/fsoaidev/restanque-transports/security/advisories/new)
   on GitHub.
2. If you cannot, write to <fsoaidev@gmail.com>.

Please give the version, the transport and its options, the bytes that cause the
problem, and what happens. Send only data that you may share, and no private
key.

You will be told whether the report is accepted, and when a corrected version is
published. This is a personal project: there is no guaranteed delay.

A vulnerability in a dependency, such as jSerialComm, should also be reported to
its authors.

## Supported versions

Only the latest version receives corrections.

## Scope

Everything received from the network or from a serial line is untrusted input.
The [threat model](docs/security/threat-model.md) lists the threats, the planned
protections and the risks that remain with the application.

`restanque-transports` is neither designed nor qualified for critical use: see
the [README](README.md).
