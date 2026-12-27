/* States of a transport, and behaviour of reception, framing, sending and closing. */
package TransportsBehavior {
    private import ScalarValues::*;
    private import TransportsInterfaces::*;

    /* Events */
    attribute def OpenRequested;
    attribute def CloseRequested;
    attribute def LinkEstablished;
    attribute def LinkLost;
    attribute def BoundaryFound { doc /* A message has been accepted. */ }
    attribute def DelayExpired { doc /* A message stays incomplete. */ }
    attribute def BoundaryLost { doc /* A marker is wrong, or a length is out of bounds. */ }

    state def TransportLifeCycle {
        doc /* UDP and a TCP server stay in "opened": a server reports each connection with its endpoint.
               A TCP client goes from "opened" to "connected". A serial port is connected as soon as it opens. */
        entry; then closed;

        state closed;
        state opened { doc /* Resources are reserved: listening, or trying to connect. */ }
        state connected { doc /* The link with the peer works. */ }
        state interrupted { doc /* Link lost. New attempts, with a growing delay. */ }

        transition openIt first closed accept OpenRequested then opened;
        transition establish first opened accept LinkEstablished then connected;
        transition lose first connected accept LinkLost then interrupted;
        transition establishAgain first interrupted accept LinkEstablished then connected;
        transition closeOpened first opened accept CloseRequested then closed;
        transition closeConnected first connected accept CloseRequested then closed;
        transition closeInterrupted first interrupted accept CloseRequested then closed;
    }

    state def FramingMode {
        doc /* Mode of the framing engine for one TCP connection. A serial port has no such mode: it is always searching. */
        entry; then aligned;

        state aligned { doc /* TCP: the next byte is expected to start a message. */ }
        state searching { doc /* Any byte may start a message. A wrong candidate does not close the connection. */ }
        state ended { doc /* The connection is closed. */ }

        transition startSearch first aligned accept DelayExpired then searching;
        transition stopSearch first searching accept BoundaryFound then aligned;
        transition giveUp first aligned accept BoundaryLost then ended;
    }

    enum def Verdict {
        enum moreBytesNeeded;
        enum accepted;
        enum refused;
    }

    action def FrameStream {
        doc /* Handles the bytes of one read. Strategies "length" and "fixed size"; the others differ only in how they measure a candidate. */
        in item bytes : RawBytes;
        out item found : MessageContent[0..*] ordered;
        attribute verdict : Verdict;

        first start;
        then action storeBytes { doc /* Add the bytes to those that wait. Never more than the maximum size of a message, plus one read. */ }
        then merge nextCandidate;
        then action findStart { doc /* Go to the next marker, if there is one. Count the discarded bytes. */ }
        then action measureCandidate { doc /* Read the length, or use the fixed size. Out of bounds: refused, without reserving memory. */ }
        then action verifyCandidate { doc /* Complete: apply the check, if there is one. */ }
        then decide judge;
            if verdict == Verdict::accepted then giveMessage;
            if verdict == Verdict::refused then moveOneByte;
            if verdict == Verdict::moreBytesNeeded then keepRest;

        action giveMessage { doc /* Copy the message into its own buffer, and continue after it. */ }
        then nextCandidate;

        action moveOneByte { doc /* Search again from the second byte of the candidate. On TCP, when aligned: close the connection instead, unless only the check failed; then continue after the message. */ }
        then nextCandidate;

        action keepRest { doc /* Keep the bytes for the next read. Start the delay for an incomplete message. */ }
        then done;
    }

    action def ReceiveMessage {
        doc /* From the link to the listener. The first four steps run on the reading thread, the last two on the delivery thread. */
        in item bytes : RawBytes;
        out item delivered : ReceivedMessage[0..*] ordered;

        first start;
        then action readLink { doc /* Blocking read. A lost link changes the state. */ }
        then action cutMessages : FrameStream { doc /* Not used by UDP, which only refuses a datagram that is too large. */ }
        then action addSource { doc /* Add the endpoint and the time of reception. */ }
        then action enqueue { doc /* Full queue: block, or drop and count. Alert the application at the start of an overload. */ }
        then action callListener { doc /* One message at a time for each flow. */ }
        then action handleFailure { doc /* The listener failed: count and report, without the content. */ }
        then done;
    }

    action def SendOneMessage {
        in item outgoing : OutgoingMessage;
        out item failure : Failure[0..1];

        first start;
        then action checkDestination { doc /* Refuse a closed connection or a lost link. */ }
        then action prepareMessage { doc /* Apply the framing strategy: length, delimiters, escape rule. Not used by UDP. */ }
        then action writeLink { doc /* Write the whole message, alone on the link. A partial write is a failure. */ }
        then action countSent;
        then done;
    }

    action def CloseTransport {
        first start;
        then action stopReading { doc /* Close the link: every blocked read ends. */ }
        then action deliverWaiting { doc /* Deliver the waiting messages, until the closing delay. */ }
        then action dropRemaining { doc /* Interrupt the delivery; count the remaining messages as dropped. */ }
        then action reportClosed { doc /* Send the last change of state. */ }
        then done;
    }
}
