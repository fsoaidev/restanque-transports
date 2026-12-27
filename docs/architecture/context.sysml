/* The libraries in their environment. See docs/requirements/context.md. */
package TransportsContext {
    private import TransportsInterfaces::*;
    private import TransportsStructure::*;

    /* Actors */
    part def <'ACT-01'> ApplicationDeveloper { doc /* Configures a transport and writes the processing of messages. */ }
    part def <'ACT-02'> Operator { doc /* Sets addresses, ports and limits; watches states and counters. */ }
    part def <'ACT-03'> HostApplication {
        doc /* Opens and closes transports, receives and sends messages. */
        port control : ~ControlPort;
        port messages : ~ListenerPort;
        port sending : ~SendPort;
        port notifications : ~NotificationPort;
        port counters : ~CounterPort;
        port credentials : ~CredentialPort;
    }
    part def <'ACT-04'> RemotePeer {
        doc /* Sends or receives messages: device, simulator, other application. */
        port link : ~LinkPort;
    }

    part systemContext {
        part transports : Transports;
        part host : HostApplication;
        part udpPeer : RemotePeer[0..*];
        part tcpPeer : RemotePeer[0..*];
        part serialPeer : RemotePeer[0..*];

        interface host.control to transports.control;
        interface host.messages to transports.messages;
        interface host.sending to transports.sending;
        interface host.notifications to transports.notifications;
        interface host.counters to transports.counters;
        interface host.credentials to transports.credentials;
        interface udpPeer.link to transports.datagrams;
        interface tcpPeer.link to transports.streams;
        interface serialPeer.link to transports.line;
    }
}
