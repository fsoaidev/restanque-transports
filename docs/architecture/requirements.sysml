/* Requirements by identifier and short name.
 * The reference text, priority and acceptance criterion are in
 * docs/requirements; they are not copied here, to keep a single source. */
package TransportsRequirements {
    requirement common {
        doc /* Common contract */
        requirement <'FR-TRC-001'> commonContract;
        requirement <'FR-TRC-002'> wholeOwnedMessage;
        requirement <'FR-TRC-003'> sourceAndTime;
        requirement <'FR-TRC-004'> orderPerSource;
        requirement <'FR-TRC-005'> surviveListenerFailure;
        requirement <'FR-TRC-006'> notifyStates;
        requirement <'FR-TRC-007'> closeInTime;
        requirement <'FR-TRC-008'> boundedQueue;
        requirement <'FR-TRC-009'> countMessages;
        requirement <'FR-TRC-010'> openEndpointType;
        requirement <'FR-TRC-011'> alertOnOverload;
        requirement <'FR-TRC-012'> boundedQueueSize;
    }
    requirement datagrams {
        doc /* UDP */
        requirement <'FR-UDP-001'> receiveUnicast;
        requirement <'FR-UDP-002'> receiveMulticast;
        requirement <'FR-UDP-003'> receiveBroadcast;
        requirement <'FR-UDP-004'> rejectLargeDatagram;
    }
    requirement framing {
        doc /* Framing */
        requirement <'FR-FRM-001'> framingStrategies;
        requirement <'FR-FRM-002'> independentOfReads;
        requirement <'FR-FRM-003'> rejectLargeMessage;
        requirement <'FR-FRM-004'> customStrategy;
        requirement <'FR-FRM-005'> messageCheck;
        requirement <'FR-FRM-006'> countDiscardedBytes;
        requirement <'FR-FRM-007'> escapeRule;
    }
    requirement connections {
        doc /* TCP */
        requirement <'FR-TCP-001'> clientAndServer;
        requirement <'FR-TCP-002'> connectAgain;
        requirement <'FR-TCP-003'> limitConnections;
        requirement <'FR-TCP-004'> rejectIncomplete;
        requirement <'FR-TCP-005'> tls;
        requirement <'FR-TCP-006'> closeOnLostBoundary;
        requirement <'FR-TCP-007'> closeSilentConnection;
    }
    requirement serialPort {
        doc /* Serial port */
        requirement <'FR-SER-001'> configurePort;
        requirement <'FR-SER-002'> listPorts;
        requirement <'FR-SER-003'> openAgain;
        requirement <'FR-SER-004'> silenceStrategy;
        requirement <'FR-SER-005'> recover;
        requirement <'FR-SER-006'> notifyLineErrors;
    }
    requirement sending {
        doc /* Sending */
        requirement <'FR-SND-001'> sendMessage;
        requirement <'FR-SND-002'> doNotMixMessages;
        requirement <'FR-SND-003'> reportSendFailure;
        requirement <'FR-SND-004'> frameWhenSending;
    }
    requirement quality {
        doc /* Quality */
        requirement <'QR-PER-001'> measurePerformance;
        requirement <'QR-INT-001'> simpleReception;
        requirement <'QR-REL-001'> runForOneDay;
        requirement <'QR-SEC-001'> surviveHostileInput;
        requirement <'QR-SEC-002'> listenLocallyByDefault;
        requirement <'QR-SEC-003'> noSecretInTexts;
        requirement <'QR-SEC-004'> safeSupplyChain;
        requirement <'QR-SEC-005'> modernTls;
        requirement <'QR-SEC-006'> safeTexts;
        requirement <'QR-SEC-007'> privateNativeCode;
        requirement <'QR-MNT-001'> minimalDependencies;
        requirement <'QR-MNT-002'> branchCoverage;
        requirement <'QR-MNT-003'> mutationScore;
        requirement <'QR-MNT-004'> commentEverything;
        requirement <'QR-MNT-005'> semanticVersioning;
        requirement <'QR-POR-001'> supportedSystems;
        requirement <'QR-SAF-001'> stateLimitsOfUse;
    }
}
