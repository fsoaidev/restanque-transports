/* Items exchanged with the libraries, and the ports that carry them. */
package TransportsInterfaces {
    private import ScalarValues::*;

    /* Endpoints. Another project may add its own type: see ADR 0010. */
    abstract item def Endpoint {
        doc /* Source or destination of a message. */
        attribute text : String;
    }
    item def UdpEndpoint :> Endpoint {
        attribute address : String;
        attribute portNumber : Positive;
    }
    item def TcpEndpoint :> Endpoint {
        doc /* On a server, designates one open connection. */
        attribute address : String;
        attribute portNumber : Positive;
    }
    item def SerialEndpoint :> Endpoint {
        attribute portName : String;
    }

    /* Messages */
    item def RawBytes {
        doc /* Bytes as they travel: one datagram, or a part of a stream of any length. */
        attribute size : Natural;
    }
    item def MessageContent {
        doc /* The bytes of one message, in a buffer that belongs to its receiver. */
        attribute size : Natural;
    }
    item def ReceivedMessage {
        item content : MessageContent;
        item source : Endpoint;
        attribute receivedAt : String { doc /* Instant, in UTC. */ }
    }
    item def OutgoingMessage {
        item content : MessageContent;
        item destination : Endpoint;
    }

    /* Configuration */
    enum def FramingKind { enum length; enum delimiter; enum fixedSize; enum silence; enum custom; }
    enum def FullQueueChoice { enum block; enum dropOldest; enum dropNewest; }
    item def FramingOptions {
        doc /* Not used by UDP, where a datagram is a message. */
        attribute kind : FramingKind;
        attribute hasMarker : Boolean;
        attribute hasCheck : Boolean;
        attribute hasEscapeRule : Boolean;
        attribute silenceMillis : Positive[0..1];
        attribute incompleteDelayMillis : Positive[0..1];
    }
    item def TransportOptions {
        item localEndpoint : Endpoint[0..1];
        item remoteEndpoint : Endpoint[0..1];
        item framing : FramingOptions[0..1];
        attribute maximumSize : Positive;
        attribute queueLimit : Positive;
        attribute queueMaximumBytes : Positive;
        attribute whenFull : FullQueueChoice;
        attribute closingDelayMillis : Positive;
        attribute silentConnectionMillis : Positive[0..1] { doc /* TCP server only. Absent: a silent connection stays open. */ }
    }

    /* Reporting. No item holds the content of a message. */
    enum def StateKind { enum opened; enum connected; enum interrupted; enum closed; }
    item def StateChange {
        attribute newState : StateKind;
        item concerned : Endpoint[0..1] { doc /* On a TCP server, the connection concerned. */ }
    }
    item def OverloadAlert {
        doc /* Messages start to be dropped. Sent once per overload. */
        item concerned : Endpoint[0..1];
    }
    item def LineError {
        doc /* Parity or framing error reported by the driver of a serial port. */
    }
    item def Failure {
        doc /* Reason of a failed operation, or of a failed processing. */
        attribute text : String;
    }
    item def CounterValues {
        attribute received : Natural;
        attribute sent : Natural;
        attribute rejected : Natural;
        attribute dropped : Natural;
        attribute discardedBytes : Natural;
        attribute listenerFailures : Natural;
    }
    item def TlsCredentials {
        doc /* Trusted certificates and, if needed, own certificate and private key. Never logged. */
    }

    /* Ports */
    port def ControlPort {
        doc /* Open and close. */
        in item options : TransportOptions;
        out item failure : Failure[0..1];
    }
    port def ListenerPort { out item received : ReceivedMessage; }
    port def SendPort {
        in item outgoing : OutgoingMessage;
        out item failure : Failure[0..1];
    }
    port def NotificationPort {
        out item change : StateChange;
        out item alert : OverloadAlert;
        out item lineError : LineError;
        out item failure : Failure;
    }
    port def CounterPort { out item values : CounterValues; }
    port def CredentialPort { in item credentials : TlsCredentials; }
    port def LinkPort {
        doc /* The network or the serial line. Everything received here is untrusted. */
        inout item bytes : RawBytes;
    }
}
