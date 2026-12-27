---
status: accepted
date: 2026-12-27
decision-makers: fsoaidev
---

# Use jSerialComm for serial ports

## Context and Problem Statement

The Java platform has no serial port API. `restanque-transport-serial` needs
one on Linux x86-64, Windows x86-64 and Linux ARM 64-bit. No hardware is
available, so tests rely on virtual ports created by `socat`. Which library
should the module use, and does it work with these ports?

## Decision Drivers

- D1. License that adds no obligation to users of an Apache 2.0 library
- D2. The three target systems, without anything to install
- D3. Opens `socat` ports, so that tests can run in continuous integration
- D4. Reports a lost port and allows it to be opened again (FR-SER-003)
- D5. Closing always ends a pending read (FR-TRC-007)
- D6. Detects a silence of a few tens of milliseconds (FR-SER-004)
- D7. Maintained

## Considered Options

- jSerialComm 2.11.4
- jSSC 2.10.4
- Own implementation with the Java Foreign Function and Memory API

## Decision Outcome

Chosen option: "jSerialComm 2.11.4", because it is the only library studied
that is available under Apache 2.0, and it passed the checks that matter most
for D3, D4 and D5. It stays behind an internal interface, so it can be replaced
without changing the public API.

### Rules for the implementation

These rules follow from the prototype.

1. Do not use the read timeout of the library to detect silence. On Linux it is
   rounded up to the next 100 ms. Wait for data with `bytesAvailable()` or a
   listener, and measure the silence in our code.
2. Close the port on the first disconnection event. Until then, the listener
   repeats the event without pause.
3. Use one platform thread per open port. A blocked native read holds the
   carrier of a virtual thread: with as many reads as cores, no other virtual
   thread runs.
4. Treat a write that returns less than the requested length, 0 included, as a
   failure.
5. Document the option `--enable-native-access`. Java 25 prints a warning
   without it, and announces that a later version will block the call.
6. Place the native code in a folder that only the current user can change, and
   give this folder to the library before its first use (QR-SEC-007). This was
   tried with success on Linux x86-64.

### Consequences

- Good: users keep a single, permissive license
- Good: tests with virtual ports are possible on Linux
- Bad: the library rests on one main author, and had no commit on its default
  branch between 2025-11-07 and 2026-12-27
- Bad: applications need a JVM option to avoid a warning
- Neutral: if the library is abandoned, the fallback is our own implementation,
  behind the same internal interface

### Confirmation

- An architecture test checks that only one package uses jSerialComm.
- The tests of FR-SER-001 to FR-SER-005 run on `socat` ports, on Linux x86-64
  and ARM 64-bit. For FR-SER-001, they cover speed and stop bits only. Data
  bits, parity and flow control stay "not verified on hardware".
- The same tests run on Windows with `com0com` before each version that changes
  the serial module.
- Maintenance is reviewed before each minor version of the serial module.

## Prototype

Run on 2026-12-27 with Java 25.0.5, `socat` 1.8.0.0 and the JAR files published
on GitHub by both projects. The code is not kept in this repository.

| Check on Linux x86-64 | jSerialComm 2.11.4 | jSSC 2.10.4 |
|---|---|---|
| Open a `socat` port, by link or real path | Yes | Yes |
| Result of the configuration call | Success | Reports a failure, although 115200 and 9600 baud are applied |
| Non-standard speed, 250000 baud | Accepted | Not applied |
| 64 KiB with all byte values, both directions | Identical | Identical |
| Read timeout of 20 ms | 104 ms | No native timeout used; the test polls |
| 200 messages separated by 50 ms, silence of 20 ms | 200 found when polling or with a listener; none with the read timeout | 200 found when polling |
| Second opening of the same port | Refused | Refused, but accepted for root |
| Port lost during a blocked read | Error after 4 ms | Read still blocked after 5 s |
| Close during a blocked read | Read ends after 3 ms | Read still blocked after 5 s |
| Open again after the port returns | Yes | Yes |
| `socat` ports in the list of ports | Yes | No |
| Other virtual threads during blocked reads | Blocked | Blocked |

On Linux ARM 64-bit, emulated with QEMU, both libraries load, open the port and
exchange 2 KiB without error.

### What the prototype does not prove

- Nothing was run on Windows, on a real ARM machine or on a real serial port.
- A virtual port ignores parity and the number of data bits. Asked for 7 data
  bits and even parity, the port still reported 8 bits and no parity, while the
  library reported success. Reading the configuration back on a virtual port
  can only check speed and stop bits.
- Parity and framing errors were not tested. The code of the library reads the
  error counters of the Linux driver.

## Pros and Cons of the Options

### jSerialComm 2.11.4

- Good: Apache 2.0 or LGPL 3.0, at the choice of the user
- Good: native code for the three systems is inside the JAR file
- Good: no other dependency
- Bad: see the rules above
- Bad: last release on 2025-11-01

### jSSC 2.10.4

- Good: more active, with a release on 2026-08-24 and commits in November 2026
- Good: native code for the three systems is inside the JAR file
- Bad: LGPL 3.0 only, which adds obligations when users distribute an
  application
- Bad: a blocked read does not end when the port is lost or closed. Polling
  avoids this
- Bad: the configuration result cannot be trusted on a virtual port
- Bad: brings two more dependencies, a native code loader and SLF4J

### Own implementation with the Foreign Function and Memory API

- Good: no third-party library, full control of delays and errors
- Bad: two implementations to write, Linux and Windows, with no hardware to test
  them
- Bad: needs the same JVM option
- Not prototyped: kept as the fallback

## More Information

- ADR 0003: virtual threads suit UDP and TCP, but not serial reads.
- ADR 0008: silence detection belongs to our code, not to the library.
- [jSerialComm](https://github.com/Fazecast/jSerialComm), SHA-256 of the JAR
  file tested:
  `1770f0607d366efe75efd59b953c0628eaba45eb898395ce14aa23f098a51bd5`
- [jSSC](https://github.com/java-native/jssc), SHA-256 of the JAR file tested:
  `82a773ef88fddd3c23eb14b02f344f6c7b7403eaa20be3874c92c4749d9b31d0`
