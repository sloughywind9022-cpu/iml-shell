
import QtQuick

QtObject {
    id: logger

    function info(source, message) {
        console.info("[ImL][" + source + "] " + message)
    }

    function warn(source, message) {
        console.warn("[ImL][" + source + "] " + message)
    }

    function error(source, message) {
        console.error("[ImL][" + source + "] " + message)
    }

    function debug(source, message) {
        console.debug("[ImL][" + source + "] " + message)
    }
}
