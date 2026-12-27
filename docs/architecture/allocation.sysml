/* Allocation of requirements and of behaviour to the structure. */
package TransportsAllocation {
    private import TransportsStructure::*;
    private import TransportsBehavior::*;
    private import TransportsRequirements::*;

    /* Common contract */
    satisfy common.commonContract by project.transports.core.contract;
    satisfy common.commonContract by project.transports.core.support;
    satisfy common.commonContract by project.transports.testing.contractTests;
    satisfy common.wholeOwnedMessage by project.transports.core.framing;
    satisfy common.wholeOwnedMessage by project.transports.core.delivery;
    satisfy common.sourceAndTime by project.transports.core.contract;
    satisfy common.sourceAndTime by project.transports.core.support;
    satisfy common.orderPerSource by project.transports.core.queue;
    satisfy common.orderPerSource by project.transports.core.delivery;
    satisfy common.surviveListenerFailure by project.transports.core.delivery;
    satisfy common.notifyStates by project.transports.core.support;
    satisfy common.notifyStates by project.transports.core.notifier;
    satisfy common.closeInTime by project.transports.core.support;
    satisfy common.boundedQueue by project.transports.core.queue;
    satisfy common.countMessages by project.transports.core.counters;
    satisfy common.openEndpointType by project.transports.core.contract;
    satisfy common.openEndpointType by project.transports.core.support;
    satisfy common.openEndpointType by project.transports.testing.simulated;
    satisfy common.alertOnOverload by project.transports.core.queue;
    satisfy common.alertOnOverload by project.transports.core.notifier;
    satisfy common.boundedQueueSize by project.transports.core.queue;

    /* UDP */
    satisfy datagrams.receiveUnicast by project.transports.udp.transport;
    satisfy datagrams.receiveMulticast by project.transports.udp.transport;
    satisfy datagrams.receiveBroadcast by project.transports.udp.transport;
    satisfy datagrams.rejectLargeDatagram by project.transports.udp.transport;
    satisfy datagrams.rejectLargeDatagram by project.transports.core.counters;

    /* Framing */
    satisfy framing.framingStrategies by project.transports.core.framing;
    satisfy framing.independentOfReads by project.transports.core.framing;
    satisfy framing.rejectLargeMessage by project.transports.core.framing;
    satisfy framing.customStrategy by project.transports.core.contract;
    satisfy framing.customStrategy by project.transports.core.framing;
    satisfy framing.messageCheck by project.transports.core.contract;
    satisfy framing.messageCheck by project.transports.core.framing;
    satisfy framing.countDiscardedBytes by project.transports.core.framing;
    satisfy framing.countDiscardedBytes by project.transports.core.counters;
    satisfy framing.escapeRule by project.transports.core.framing;

    /* TCP */
    satisfy connections.clientAndServer by project.transports.tcp.client;
    satisfy connections.clientAndServer by project.transports.tcp.server;
    satisfy connections.connectAgain by project.transports.tcp.client;
    satisfy connections.connectAgain by project.transports.core.retry;
    satisfy connections.limitConnections by project.transports.tcp.server;
    satisfy connections.rejectIncomplete by project.transports.core.framing;
    satisfy connections.rejectIncomplete by project.transports.tcp.link;
    satisfy connections.rejectIncomplete by project.transports.core.clock;
    satisfy connections.tls by project.transports.tcp.tls;
    satisfy connections.tls by project.transports.tcp.link;
    satisfy connections.closeOnLostBoundary by project.transports.core.framing;
    satisfy connections.closeOnLostBoundary by project.transports.tcp.link;
    satisfy connections.closeSilentConnection by project.transports.tcp.server;
    satisfy connections.closeSilentConnection by project.transports.tcp.link;

    /* Serial port */
    satisfy serialPort.configurePort by project.transports.serial.transport;
    satisfy serialPort.configurePort by project.transports.serial.access;
    satisfy serialPort.listPorts by project.transports.serial.access;
    satisfy serialPort.openAgain by project.transports.serial.transport;
    satisfy serialPort.openAgain by project.transports.core.retry;
    satisfy serialPort.silenceStrategy by project.transports.core.framing;
    satisfy serialPort.silenceStrategy by project.transports.core.clock;
    satisfy serialPort.recover by project.transports.core.framing;
    satisfy serialPort.notifyLineErrors by project.transports.serial.access;
    satisfy serialPort.notifyLineErrors by project.transports.core.notifier;

    /* Sending */
    satisfy sending.sendMessage by project.transports.core.support;
    satisfy sending.sendMessage by project.transports.udp.transport;
    satisfy sending.sendMessage by project.transports.tcp.link;
    satisfy sending.sendMessage by project.transports.serial.transport;
    satisfy sending.doNotMixMessages by project.transports.core.support;
    satisfy sending.reportSendFailure by project.transports.core.contract;
    satisfy sending.reportSendFailure by project.transports.core.support;
    satisfy sending.frameWhenSending by project.transports.core.framing;

    /* Quality */
    satisfy quality.measurePerformance by project.build;
    satisfy quality.simpleReception by project.transports.core.contract;
    satisfy quality.simpleReception by project.documentation;
    satisfy quality.runForOneDay by project.build;
    satisfy quality.surviveHostileInput by project.transports.core.framing;
    satisfy quality.surviveHostileInput by project.transports.core.queue;
    satisfy quality.surviveHostileInput by project.transports.tcp.server;
    satisfy quality.listenLocallyByDefault by project.transports.udp.transport;
    satisfy quality.listenLocallyByDefault by project.transports.tcp.server;
    satisfy quality.noSecretInTexts by project.transports.core.delivery;
    satisfy quality.noSecretInTexts by project.transports.core.notifier;
    satisfy quality.noSecretInTexts by project.transports.core.framing;
    satisfy quality.noSecretInTexts by project.transports.tcp.tls;
    satisfy quality.safeSupplyChain by project.build;
    satisfy quality.modernTls by project.transports.tcp.tls;
    satisfy quality.modernTls by project.transports.tcp.link;
    satisfy quality.safeTexts by project.transports.core.notifier;
    satisfy quality.safeTexts by project.transports.core.support;
    satisfy quality.privateNativeCode by project.transports.serial.access;
    satisfy quality.minimalDependencies by project.build;
    satisfy quality.branchCoverage by project.build;
    satisfy quality.mutationScore by project.build;
    satisfy quality.commentEverything by project.build;
    satisfy quality.semanticVersioning by project.build;
    satisfy quality.supportedSystems by project.build;
    satisfy quality.stateLimitsOfUse by project.documentation;

    /* Steps performed by each component */
    action runReceive : ReceiveMessage;
    allocate runReceive.readLink to project.transports.udp.transport;
    allocate runReceive.readLink to project.transports.tcp.link;
    allocate runReceive.readLink to project.transports.serial.access;
    allocate runReceive.cutMessages to project.transports.core.framing;
    allocate runReceive.addSource to project.transports.core.support;
    allocate runReceive.enqueue to project.transports.core.queue;
    allocate runReceive.callListener to project.transports.core.delivery;
    allocate runReceive.handleFailure to project.transports.core.delivery;
    action runFrame : FrameStream;
    allocate runFrame.storeBytes to project.transports.core.framing;
    allocate runFrame.findStart to project.transports.core.framing;
    allocate runFrame.measureCandidate to project.transports.core.framing;
    allocate runFrame.verifyCandidate to project.transports.core.framing;
    allocate runFrame.giveMessage to project.transports.core.framing;
    allocate runFrame.moveOneByte to project.transports.core.framing;
    allocate runFrame.keepRest to project.transports.core.framing;
    action runSend : SendOneMessage;
    allocate runSend.checkDestination to project.transports.core.support;
    allocate runSend.prepareMessage to project.transports.core.framing;
    allocate runSend.writeLink to project.transports.udp.transport;
    allocate runSend.writeLink to project.transports.tcp.link;
    allocate runSend.writeLink to project.transports.serial.access;
    allocate runSend.countSent to project.transports.core.counters;
    action runClose : CloseTransport;
    allocate runClose.stopReading to project.transports.core.support;
    allocate runClose.deliverWaiting to project.transports.core.delivery;
    allocate runClose.dropRemaining to project.transports.core.queue;
    allocate runClose.reportClosed to project.transports.core.notifier;
}
