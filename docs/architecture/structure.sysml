/* Modules, their components, and the allowed dependencies. */
package TransportsStructure {
    private import TransportsInterfaces::*;

    /* restanque-transport-core */
    part def PublicContract {
        doc /* Public types: transport, listener, endpoint, message, options, states, counters. Depends on nothing. */
        port control : ControlPort;
        port messages : ListenerPort;
        port sending : SendPort;
        port notifications : NotificationPort;
        port counters : CounterPort;
    }
    part def TransportSupport {
        doc /* What a transport uses to respect the contract: life cycle, threads of each flow, closing. Open to other projects. */
    }
    part def FramingEngine {
        doc /* Cuts a stream into messages, and prepares messages to send. Keeps no thread. */
    }
    part def MessageQueue {
        doc /* Waiting messages of one flow, with a limit and the choice for a full queue. */
    }
    part def MessageDelivery {
        doc /* Calls the listener, one message at a time for each flow, and survives its failures. */
    }
    part def StateNotifier {
        doc /* Sends state changes and alerts to the application. */
    }
    part def CounterSet {
        doc /* Counts messages and discarded bytes. */
    }
    part def RetryPolicy {
        doc /* Gives the delay before the next attempt: growing, up to a maximum. */
    }
    part def TimeSource {
        doc /* Gives the time and the waits. Replaced by a simulated clock in tests. */
    }
    part def CoreModule {
        part contract : PublicContract;
        part support : TransportSupport;
        part framing : FramingEngine;
        part queue : MessageQueue;
        part delivery : MessageDelivery;
        part notifier : StateNotifier;
        part counters : CounterSet;
        part retry : RetryPolicy;
        part clock : TimeSource;

        /* Allowed dependencies. Any other one is a design fault; there is no cycle. */
        dependency from support to contract, framing, queue, delivery, notifier, counters, retry, clock;
        dependency from delivery to contract, queue, notifier, counters;
        dependency from queue to contract, notifier, counters;
        dependency from framing to contract, counters, clock;
        dependency from notifier to contract;
        dependency from counters to contract;
        dependency from retry to contract;
    }

    /* restanque-transport-udp */
    part def UdpTransport {
        doc /* Receives and sends datagrams: unicast, multicast, broadcast. */
        port link : LinkPort;
    }
    part def UdpModule { part transport : UdpTransport; }

    /* restanque-transport-tcp */
    part def TcpClient {
        doc /* Keeps one connection, and connects again after a loss of link. */
    }
    part def TcpServer {
        doc /* Accepts connections, up to a limit. */
    }
    part def TcpConnection {
        doc /* Reads and writes one connection, with its delays. */
        port link : LinkPort;
    }
    part def TlsSetup {
        doc /* Prepares TLS: certificates, names, authentication of the client. */
        port credentials : CredentialPort;
    }
    part def TcpModule {
        part client : TcpClient;
        part server : TcpServer;
        part link : TcpConnection[0..*];
        part tls : TlsSetup;

        dependency from client to link, tls;
        dependency from server to link, tls;
    }

    /* restanque-transport-serial */
    part def SerialTransport {
        doc /* Receives and sends on a port, and opens it again after a loss of link. */
    }
    part def SerialPortAccess {
        doc /* Internal interface to the serial library. The only component that uses jSerialComm. */
        port link : LinkPort;
    }
    part def SerialModule {
        part transport : SerialTransport;
        part access : SerialPortAccess;

        dependency from transport to access;
    }

    /* restanque-transport-testing */
    part def SimulatedTransport {
        doc /* Transport in memory: injects messages, errors and losses of link. */
    }
    part def SimulatedClock {
        doc /* Time that moves only when the test says so. */
    }
    part def ContractTests {
        doc /* Tests that every transport must pass. */
    }
    part def TestingModule {
        part simulated : SimulatedTransport;
        part clock : SimulatedClock;
        part contractTests : ContractTests;

        dependency from contractTests to simulated, clock;
    }

    /* Build and texts of the project. They satisfy requirements that no execution can verify. */
    part def ProjectBuild { doc /* Automated checks, tests, measurements and release. */ }
    part def ProjectDocumentation { doc /* README, Javadoc and user documentation. */ }

    part def Transports {
        doc /* The libraries, seen as a whole. An application takes only the modules that it needs. */
        port control : ControlPort;
        port messages : ListenerPort;
        port sending : SendPort;
        port notifications : NotificationPort;
        port counters : CounterPort;
        port credentials : CredentialPort;
        port datagrams : LinkPort;
        port streams : LinkPort[0..*];
        port line : LinkPort;

        part core : CoreModule;
        part udp : UdpModule;
        part tcp : TcpModule;
        part serial : SerialModule;
        part testing : TestingModule;

        bind control = core.contract.control;
        bind messages = core.contract.messages;
        bind sending = core.contract.sending;
        bind notifications = core.contract.notifications;
        bind counters = core.contract.counters;
        bind credentials = tcp.tls.credentials;
        bind datagrams = udp.transport.link;
        bind streams = tcp.link.link;
        bind line = serial.access.link;

        /* Between modules: only the public contract and the support of the core are visible. */
        dependency from udp to core::contract, core::support;
        dependency from tcp to core::contract, core::support;
        dependency from serial to core::contract, core::support;
        dependency from testing to core::contract, core::support;
    }

    part project {
        part transports : Transports;
        part build : ProjectBuild;
        part documentation : ProjectDocumentation;
    }
}
