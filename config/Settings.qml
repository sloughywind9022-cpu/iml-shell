import QtQuick
import Quickshell
import Quickshell.Io
import "SettingsSchema.js" as Schema

QtObject {
    id: service

    readonly property string home: Quickshell.env("HOME") || ""
    readonly property string configHome: {
        const xdg = Quickshell.env("XDG_CONFIG_HOME") || ""
        return xdg.startsWith("/") ? xdg : (home ? home + "/.config" : "")
    }
    readonly property string settingsPath: configHome ? configHome + "/iml-shell/settings.json" : ""
    property var values: Schema.defaults()
    property bool ready: false
    property bool writable: false
    property bool saving: false
    property string status: "loading"
    property string lastError: ""
    property var pendingValues: null

    readonly property int volumeStep: values.controls.volumeStep
    readonly property int brightnessStep: values.controls.brightnessStep
    readonly property int hoverCloseDelayMs: values.behavior.hoverCloseDelayMs

    function ingest(text) {
        if (saving) return
        const result = Schema.parse(text)
        ready = true
        writable = result.ok
        if (!result.ok) {
            status = "invalid"
            lastError = result.error
            console.warn("[Settings]", lastError)
            return
        }
        values = result.value
        status = result.migrated ? "migrated-in-memory" : "ready"
        lastError = ""
    }

    function setValue(key, valueText) {
        if (saving) return "busy"
        if (!ready || !writable || !settingsPath) return "read-only"
        const result = Schema.update(values, key, valueText)
        if (!result.ok) return "invalid: " + result.error
        pendingValues = result.value
        saving = true
        status = "saving"
        lastError = ""
        settingsFile.setText(JSON.stringify(pendingValues, null, 2) + "\n")
        return "accepted"
    }

    function snapshot() {
        return JSON.stringify({status: status, writable: writable, error: lastError,
            path: settingsPath, values: values})
    }

    function reloadSettings() {
        if (saving) return "busy"
        if (!settingsPath) return "unavailable"
        writable = false
        status = "loading"
        settingsFile.reload()
        return "accepted"
    }

    Component.onCompleted: {
        if (!settingsPath) {
            ready = true
            status = "unavailable"
            lastError = "No configuration directory"
        }
    }

    property FileView settingsFile: FileView {
        path: service.settingsPath
        preload: true
        watchChanges: true
        atomicWrites: true
        printErrors: false
        onLoaded: service.ingest(text())
        onFileChanged: {
            if (!service.saving) service.reloadSettings()
        }
        onLoadFailed: error => {
            if (service.saving) return
            service.ready = true
            if (error === FileViewError.FileNotFound) {
                service.values = Schema.defaults()
                service.writable = !!service.settingsPath
                service.status = "defaults"
                service.lastError = ""
            } else {
                service.writable = false
                service.status = "read-error"
                service.lastError = "FileView: " + error
                console.warn("[Settings]", service.lastError)
            }
        }
        onSaved: {
            if (!service.saving || !service.pendingValues) return
            service.values = service.pendingValues
            service.pendingValues = null
            service.saving = false
            service.reloadSettings()
        }
        onSaveFailed: error => {
            service.pendingValues = null
            service.saving = false
            service.writable = false
            service.status = "save-error"
            service.lastError = "FileView: " + error
            console.warn("[Settings]", service.lastError)
        }
    }
}
