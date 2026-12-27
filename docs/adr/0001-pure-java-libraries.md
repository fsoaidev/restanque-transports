---
status: accepted
date: 2026-12-27
decision-makers: fsoaidev
---

# Provide pure Java libraries, without Quarkus

## Context and Problem Statement

Applications need to receive and send binary messages over UDP, TCP and serial
ports. Should the transports be plain libraries, or extensions of an application
framework?

## Decision Drivers

- Usable alone, in any Java application
- Few dependencies (QR-MNT-001)
- Tests that start quickly

## Considered Options

- Plain Java libraries, one module per transport
- Quarkus extensions
- One library with all transports

## Decision Outcome

Chosen option: "Plain Java libraries, one module per transport", because they
work in every Java application, and an application only takes the transports it
uses. The language level is Java 25. The modules know neither the rest of
Restanque nor `wsgd-codec`.

### Consequences

- Good: no framework is imposed
- Good: the serial library is a dependency of the serial module only
- Bad: configuration and injection are left to the application, or to
  `restanque-quarkus`
- Bad: applications must run on Java 25 or later

### Confirmation

A check at build time refuses any dependency on Quarkus, on other Restanque
modules outside this repository, or on `wsgd-codec`. It also verifies
QR-MNT-001.

## Pros and Cons of the Options

### Plain Java libraries, one module per transport

- Good: smallest dependency for each use
- Bad: several modules to publish

### Quarkus extensions

- Good: configuration and life cycle are provided
- Bad: excludes other applications

### One library with all transports

- Good: a single module to publish
- Bad: every application receives the serial library and its native code
