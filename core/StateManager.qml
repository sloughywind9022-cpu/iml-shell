
import QtQuick

QtObject {
    id: manager

    property var states: ({})

    signal stateChanged(string key, var value)
    signal stateRemoved(string key)

    function set(key, value) {
        let updated = Object.assign({}, states)
        updated[key] = value

        states = updated
        stateChanged(key, value)
    }

    function get(key, fallbackValue = null) {
        if (states[key] === undefined)
            return fallbackValue

        return states[key]
    }

    function has(key) {
        return states[key] !== undefined
    }

    function remove(key) {
        if (!has(key))
            return

        let updated = Object.assign({}, states)
        delete updated[key]

        states = updated
        stateRemoved(key)
    }

    function clear() {
        states = ({})
    }
}
