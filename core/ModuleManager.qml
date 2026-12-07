
import QtQuick

QtObject {
    id: manager

    property var modules: ({})

    signal moduleRegistered(string name)
    signal moduleEnabled(string name)
    signal moduleDisabled(string name)
    signal moduleStatusChanged(string name, string status)

    function registerModule(name) {
        if (modules[name] !== undefined) {
            console.warn("[ImL][ModuleManager] Module already registered:", name)
            return false
        }

        let updated = Object.assign({}, modules)

        updated[name] = {
            enabled: false,
            status: "disabled"
        }

        modules = updated

        moduleRegistered(name)
        console.info("[ImL][ModuleManager] Registered:", name)

        return true
    }

    function enable(name) {
        if (modules[name] === undefined) {
            console.warn("[ImL][ModuleManager] Unknown module:", name)
            return false
        }

        if (modules[name].enabled)
            return true

        updateModule(name, true, "enabled")
        moduleEnabled(name)

        return true
    }

    function disable(name) {
        if (modules[name] === undefined)
            return false

        if (!modules[name].enabled)
            return true

        updateModule(name, false, "disabled")
        moduleDisabled(name)

        return true
    }

    function setStatus(name, status) {
        if (modules[name] === undefined)
            return false

        let updated = Object.assign({}, modules)

        updated[name] = Object.assign({}, updated[name], {
            status: status
        })

        modules = updated
        moduleStatusChanged(name, status)

        return true
    }

    function updateModule(name, enabled, status) {
        let updated = Object.assign({}, modules)

        updated[name] = {
            enabled: enabled,
            status: status
        }

        modules = updated
        moduleStatusChanged(name, status)
    }

    function isEnabled(name) {
        return modules[name]?.enabled ?? false
    }

    function getStatus(name) {
        return modules[name]?.status ?? "unregistered"
    }

    function getModules() {
        return Object.keys(modules)
    }
}

