/* Use cases of the libraries. */
package TransportsUseCases {
    private import TransportsStructure::*;
    private import TransportsContext::*;

    use case def <'UC-01'> ReceiveMessages {
        subject transports : Transports;
        actor host : HostApplication;
        actor peer : RemotePeer;
        objective { doc /* Obtain each message whole, with its source, even after an error or a loss of link. */ }
    }
    use case def <'UC-02'> SendMessage {
        subject transports : Transports;
        actor host : HostApplication;
        actor peer : RemotePeer;
        objective { doc /* Give a message to a peer, or learn that it could not be sent. */ }
    }
    use case def <'UC-03'> ConfigureTransport {
        subject transports : Transports;
        actor developer : ApplicationDeveloper;
        actor operator : Operator;
        objective { doc /* Set the endpoint, the framing rule, the limits and the security of a transport. */ }
    }
    use case def <'UC-04'> MonitorTransport {
        subject transports : Transports;
        actor operator : Operator;
        objective { doc /* Know the state of the links, and whether messages are rejected or dropped. */ }
    }
    use case def <'UC-05'> TestWithoutHardware {
        subject transports : Transports;
        actor developer : ApplicationDeveloper;
        objective { doc /* Test an application with the simulated transport and clock. */ }
    }
    use case def <'UC-06'> AddTransport {
        subject transports : Transports;
        actor developer : ApplicationDeveloper;
        objective { doc /* Write a transport in another project, and prove that it respects the contract. */ }
        include use case testing : TestWithoutHardware;
    }
}
