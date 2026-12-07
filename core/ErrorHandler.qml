
import QtQuick

QtObject {
    id: handler

    signal errorReported(string source, string message)
    signal warningReported(string source, string message)

    function report(source, message) {
        console.error(
            "[ImL][Error][" + source + "] " + message
        )

        errorReported(source, message)
    }

    function warn(source, message) {
        console.warn(
            "[ImL][Warning][" + source + "] " + message
        )

        warningReported(source, message)
    }
}
