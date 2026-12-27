---
status: accepted
date: 2026-12-27
decision-makers: fsoaidev
---

# Search for the next message one byte at a time

## Context and Problem Statement

TCP and serial ports deliver a stream of bytes that must be cut into messages.
On a serial port, the stream can start in the middle of a message, and bytes can
be lost, changed or added. How does each framing strategy find the start of the
next message?

TCP is different: the stream starts at the first byte and TCP itself detects
losses. A wrong message boundary there means that the two sides disagree.

## Decision Drivers

- D1. Never lose intact messages because of a damaged one (FR-SER-005)
- D2. Do not deliver messages that were never sent
- D3. Bounded memory and work, whatever the bytes received (QR-SEC-001)
- D4. The same result however the bytes are grouped (FR-FRM-002)
- D5. Rules that a developer can understand and configure

## Considered Options

- Trust the framing: no recovery
- Close and open the port again after an error
- Skip the rejected message, then continue after it
- Search again from the byte that follows the rejected start

## Decision Outcome

Chosen option: "Search again from the byte that follows the rejected start", on
serial ports, because it is the option that loses the fewest intact messages.
On TCP, the connection is closed when a wrong marker or length shows that the
boundary is lost, but not after an incomplete message.

The project owner decided three points against the first proposal: a marker is
not mandatory, the first bytes after opening are not dropped, and an incomplete
message does not close a TCP connection.

### Terms

- **Marker**: optional fixed bytes at the start of every message.
- **Check**: optional function given by the developer, such as a checksum, that
  accepts or rejects a complete message.
- **Candidate**: bytes that may be a message, before all the rules accept them.

### Rules by strategy

| Strategy | On a serial port | On TCP |
|---|---|---|
| Length | Search for the marker, if there is one. Reject the candidate if its length is out of bounds or if the check fails. Search again from its second byte | Close the connection if the marker is wrong or the length is out of bounds |
| Fixed size | Search for the marker, if there is one. Reject the candidate if the check fails. Search again from its second byte | Close the connection if the marker is wrong |
| Delimiter, end only | Deliver from the first byte. After an error, continue after the next delimiter | Same |
| Delimiter, start and end | Drop everything up to a start delimiter. A start delimiter inside a message begins a new message | Same |
| Silence | Deliver from the first byte. After an error, continue after the next silence | Not recommended; same rule |
| Custom | The developer's rule says: message ready, more bytes needed, or drop *n* bytes, with *n* at least 1 | Same, or close the connection |

### Rules for all strategies

1. A marker, a check and a silence rule are all optional. "Length" and "fixed
   size" without any of them are accepted on a serial port. The documentation
   states the risk, and a warning is logged when the port opens.
2. An incomplete candidate is rejected after a configurable delay. The search
   starts again from its second byte, so messages swallowed by a wrong length
   are recovered. On TCP, the connection stays open and follows the serial rules
   until the next accepted message: late bytes of the abandoned message must not
   close the connection.
3. If a complete message fails the check on TCP, it is rejected and the
   connection stays open.
4. A message larger than the maximum size is rejected without storing it whole.
5. Rejected messages and dropped bytes are counted. Their content is never
   logged.
6. The documentation recommends a check for every serial link. Without one, a
   damaged message that keeps its shape is delivered.

### Consequences

- Good: with a check, a damaged message costs almost no intact one, with or
  without a marker
- Good: protocols without a marker are supported
- Good: no complete message is lost when the port opens
- Bad: the first message after opening a serial port can be truncated. A check
  rejects it; without a check, it is delivered. This is an exception to
  FR-TRC-002
- Bad: "fixed size" without marker, check or silence rule never recovers from a
  lost byte
- Bad: on TCP, a peer that stops in the middle of a message keeps its
  connection. The limit on connections (FR-TCP-003) bounds the effect
- Bad: bytes can be examined several times. The cost is bounded by the maximum
  message size
- Neutral: the delay of rule 2 and the silence rule depend on time, so D4 holds
  only when neither of them is triggered

### Confirmation

- FR-SER-005: streams cut at the start and in the middle, for each strategy.
- FR-FRM-002: same stream, random cuts, same messages.
- FR-TCP-004: the end of an abandoned message arrives late, then a valid message
  is delivered on the same connection.
- Property test: with a check, on random faults, intact messages lost stay under
  a threshold, set with the serial module.
- QR-SEC-001: fuzzing, and a stream made only of false starts.

## Simulation

A throwaway simulation compared the options on 2026-12-27. It sent 20,000
messages and damaged 1 % of them by losing, changing or adding one byte. The
content held many bytes equal to the marker, which is an unfavorable case. The
check was a 16-bit CRC. "Intact lost" counts undamaged messages that were not
delivered. "Wrong" counts damaged messages that were delivered. The two rows
"Fixed size" with a check and recovery leave out one message that was delivered
whole, because the added byte fell before it.

| Strategy | Check | Rule | Intact lost | Wrong |
|---|---|---|---|---|
| Length | No | Trust | 10,075 | 3,141 |
| Length | No | Skip | 75 | 197 |
| Length | No | Search again | 69 | 197 |
| Length | Yes | Trust | 9,822 | 0 |
| Length | Yes | Skip | 75 | 0 |
| Length | Yes | Search again | 0 | 0 |
| Fixed size | No | Trust | 17,698 | 17,906 |
| Fixed size | No | Skip or search again | 141 | 268 |
| Fixed size | Yes | Skip | 122 | 0 |
| Fixed size | Yes | Search again | 0 | 0 |
| Delimiter, end only | No | Next delimiter | 7 | 200 |
| Delimiter, end only | Yes | Next delimiter | 4 | 0 |

The same faults, without any marker:

| Strategy | Check | Intact lost | Wrong | Opening in the middle of a message, 20 messages follow |
|---|---|---|---|---|
| Length, 16 to 64 bytes | No | 192 | 354 | 1.4 lost, 1.2 wrong on average |
| Length, 16 to 64 bytes | Yes | 0 | 0 | No loss, none wrong |
| Fixed size | No | 18,615 | 18,816 | All lost, all wrong |
| Fixed size | Yes | 0 | 0 | 1 lost and 1 wrong over 2,000 trials |

What it shows:

- Without recovery, one lost byte can ruin the rest of the stream.
- The check matters more than the marker.
- Searching again matters mostly together with a check. Without a check, few
  candidates are rejected.
- A check reduces wrong messages but does not remove them. On about 60,000
  damaged messages per strategy, 14 passed with "delimiter" and none with
  "length".
- When an end delimiter is damaged, the next message is lost with it. A start
  delimiter is meant to avoid this; it was not simulated.
- Opening in the middle of a message, over 2,000 trials: the first part was
  always delivered as a wrong message with "delimiter, end only" and no check.
  With "length", a marker and a check, there was no loss and no wrong message.
- On a stream made only of false starts, the check read 23 bytes for each byte
  received with messages of up to 64 bytes, and 58 with a length of 170 bytes.

The simulation did not cover silence, the delay of rule 2, TCP, bursts of several
damaged bytes, or real serial noise.

## Pros and Cons of the Options

### Trust the framing: no recovery

- Good: simplest
- Bad: fails D1 and D2 after a single lost byte

### Close and open the port again after an error

- Good: right for TCP, where a new connection starts at a known point
- Bad: on a serial port, opening again gives no known point, and bytes are lost
  meanwhile

### Skip the rejected message, then continue after it

- Good: each byte is examined about once
- Bad: a wrong length also throws away the intact messages that follow

### Search again from the byte that follows the rejected start

- Good: best result for D1
- Bad: more work on hostile streams, bounded by the maximum message size

## More Information

- ADR 0002: framing strategies.
- ADR 0004: silence is measured by our code, not by the serial library.
