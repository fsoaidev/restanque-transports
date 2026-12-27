---
status: accepted
date: 2026-12-27
decision-makers: fsoaidev
---

# Publish the simulated transport in its own test module

## Context and Problem Statement

Level 2 of the test strategy uses a transport in memory, also useful to the
users of the library and to `restanque-bridge`. The contract tests must run on
every transport (FR-TRC-001), including those written by other projects. Where
should this test code be published?

## Decision Drivers

- D1. Never present in production by mistake
- D2. Easy to add to a test
- D3. Usable by transports from other projects

## Considered Options

- Separate module `restanque-transport-testing`
- Test variant (`test-jar`) of `restanque-transport-core`
- Inside `restanque-transport-core`

## Decision Outcome

Chosen option: "Separate module `restanque-transport-testing`", because it meets
the three drivers with an ordinary Maven dependency in the `test` scope.

| Content | Use |
|---|---|
| Simulated transport, with its own endpoint type | Inject messages, look at sent ones, cause errors, losses and state changes |
| Simulated clock | Delays and silence without waiting |
| Contract tests | A transport extends them to prove that it respects the contract |

### Rules

1. The module depends on `restanque-transport-core`. JUnit is an optional
   dependency, needed only for the contract tests.
2. `restanque-transport-core` does not use this module in its own tests: Maven
   would refuse the circular dependency. The contract tests run on the simulated
   transport inside this module.
3. The simulated transport goes through the same queue and delivery code as the
   real ones. Otherwise its tests would prove nothing.
4. The module is published with the others, with the same version.

### Consequences

- Good: other projects can prove that their transport respects the contract
- Good: `restanque-bridge` can be tested without a network
- Bad: a fifth module to publish and to document
- Bad: a new contract test can make the transport of another project fail. The
  changelog announces it

### Confirmation

- The contract tests run on the simulated, UDP, TCP and serial transports.
- FR-TRC-010: the simulated endpoint has neither address nor port.
- A check at build time: no module depends on this one outside the `test`
  scope.

## Pros and Cons of the Options

### Separate module `restanque-transport-testing`

- Good: clear name, ordinary dependency
- Bad: one more module

### Test variant (`test-jar`) of `restanque-transport-core`

- Good: no new module
- Bad: its own dependencies are not passed on to users, who must add them by
  hand
- Bad: mixes the internal tests with code meant for users

### Inside `restanque-transport-core`

- Good: nothing to add
- Bad: test code present in production, against D1

## More Information

- ADR 0005: queue and delivery. ADR 0010: endpoint types.
