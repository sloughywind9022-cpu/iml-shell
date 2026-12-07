
import QtQuick
import Quickshell.Services.UPower

QtObject {
    id: service

    readonly property var device:
        UPower.displayDevice

    readonly property bool available:
        device !== null && device.ready && device.isLaptopBattery

    // Battery information
    readonly property real percentage:
        available ? device.percentage * 100 : 0

    readonly property int percentageInt:
        Math.round(percentage)

    readonly property real energy:
        available ? device.energy : 0

    readonly property real capacity:
        available ? device.energyCapacity : 0

    // Power state
    readonly property bool onBattery:
        UPower.onBattery

    readonly property real changeRate:
        available ? device.changeRate : 0

    readonly property real timeToEmpty:
        available ? device.timeToEmpty : 0

    readonly property real timeToFull:
        available ? device.timeToFull : 0

    readonly property string status: {
        if (!available)
            return "Unavailable"

        if (device.state === UPowerDeviceState.Charging)
            return "Charging"

        if (device.state === UPowerDeviceState.Discharging)
            return "Discharging"

        if (device.state === UPowerDeviceState.FullyCharged)
            return "Fully charged"

        return "Unknown"
    }

    readonly property string displayText:
        available
            ? percentageInt + "% · " + status
            : "No battery"
}
