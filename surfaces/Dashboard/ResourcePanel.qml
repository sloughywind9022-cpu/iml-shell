// surfaces/Dashboard/ResourcePanel.qml
import QtQuick
import QtQuick.Layouts
import "../../config"
import "../../config/IconPolicy.js" as IconPolicy

Flickable {
    id: root
    property var runtime: null
    property bool samplingActive: false
    onSamplingActiveChanged: {
        if (!samplingActive) {
            cpuHistory = []
            memHistory = []
            gpuHistory = []
        } else Qt.callLater(function() {
            if (root.samplingActive) {
                cpuCanvas.requestPaint()
                memCanvas.requestPaint()
                gpuCanvas.requestPaint()
            }
        })
    }
    
    contentWidth: width
    contentHeight: contentCol.implicitHeight
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    
    property var cpuHistory: []
    property var memHistory: []
    property var gpuHistory: []
    
    readonly property real cpuUsage: Number(runtime?.cpu?.usage ?? 0)
    readonly property real memUsage: Number(runtime?.memory?.usage ?? 0)
    readonly property real gpuUsage: Number(runtime?.gpu?.usage ?? 0)
    
    function paintSparkline(canvas, history, strokeColor) {
        var ctx = canvas.getContext("2d")
        ctx.reset()
        if (history.length < 2) return
        
        var grad = ctx.createLinearGradient(0, 0, 0, canvas.height)
        grad.addColorStop(0, Qt.rgba(strokeColor.r, strokeColor.g, strokeColor.b, 0.25))
        grad.addColorStop(1, Qt.rgba(strokeColor.r, strokeColor.g, strokeColor.b, 0.0))
        
        ctx.beginPath()
        var step = canvas.width / 29
        var maxVal = Math.max(10, ...history)
        
        ctx.moveTo(0, canvas.height - (history[0] / maxVal * (canvas.height - 6)))
        for (let i = 1; i < history.length; i++) {
            ctx.lineTo(i * step, canvas.height - (history[i] / maxVal * (canvas.height - 6)))
        }
        
        ctx.strokeStyle = strokeColor
        ctx.lineWidth = 1.8
        ctx.stroke()
        
        ctx.lineTo((history.length - 1) * step, canvas.height)
        ctx.lineTo(0, canvas.height)
        ctx.closePath()
        ctx.fillStyle = grad
        ctx.fill()
    }
    
    Timer {
        interval: 1000
        running: root.samplingActive && root.visible
        repeat: true
        onTriggered: {
            let cList = root.runtime?.cpu?.available ? [...root.cpuHistory, root.cpuUsage] : []
            if (cList.length > 30) cList.shift()
            root.cpuHistory = cList
            
            let mList = root.runtime?.memory?.available ? [...root.memHistory, root.memUsage] : []
            if (mList.length > 30) mList.shift()
            root.memHistory = mList
            
            let gList = root.runtime?.gpu?.usageAvailable ? [...root.gpuHistory, root.gpuUsage] : []
            if (gList.length > 30) gList.shift()
            root.gpuHistory = gList
            
            cpuCanvas.requestPaint()
            memCanvas.requestPaint()
            gpuCanvas.requestPaint()
        }
    }
    
    ColumnLayout {
        id: contentCol
        width: root.width
        spacing: 12
        
        // 1. CPU Card (Model, Usage %, Sparkline, GHz, Cores/Threads, Temp)
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 112
            radius: 14
            color: Theme.surface
            border.width: 1
            border.color: Theme.borderSubtle
            
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 6
                
                Text {
                    Layout.fillWidth: true
                    text: root.runtime?.cpu?.model || "CPU"
                    color: Theme.foreground
                    font.pixelSize: 12
                    font.bold: true
                    elide: Text.ElideRight
                }
                
                RowLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 10
                    
                    Column {
                        Layout.preferredWidth: 82
                        spacing: 2
                        Text {
                            text: root.runtime?.cpu?.available ? root.cpuUsage.toFixed(1) + "%" : "N/A"
                            color: Theme.coral
                            font.pixelSize: 20
                            font.bold: true
                        }
                        Text {
                            text: root.runtime?.cpu?.frequencyAvailable ? root.runtime.cpu.frequencyGHz.toFixed(2) + " GHz" : "N/A"
                            color: Theme.foregroundMuted
                            font.pixelSize: 11
                        }
                        Text {
                            text: {
                                const temp = root.runtime?.temperature
                                const tempStr = temp?.available && Number.isFinite(temp.cpu)
                                ? temp.cpu.toFixed(1) + "°C"
                                : "N/A"
                                return `${root.runtime?.cpu?.coreCount || "?"}C/${root.runtime?.cpu?.threadCount || "?"}T · ${tempStr}`
                            }
                            color: Theme.coralLight
                            font.pixelSize: 10
                        }
                    }
                    
                    Canvas {
                        id: cpuCanvas
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        antialiasing: true
                        onPaint: root.paintSparkline(cpuCanvas, root.cpuHistory, Theme.coral)
                    }
                }
            }
        }
        
        // 2. Memory Card (Used / Total GB, % used, available GB, Sparkline)
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 104
            radius: 14
            color: Theme.surfaceAlt
            border.width: 1
            border.color: Theme.borderSubtle
            
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 6
                
                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: "Memory"
                        color: Theme.foreground
                        font.pixelSize: 12
                        font.bold: true
                    }
                    Item { Layout.fillWidth: true }
                    Text {
                        text: root.runtime?.memory?.available ? `${root.runtime.memory.used.toFixed(1)} / ${root.runtime.memory.total.toFixed(1)} GB` : "N/A"
                        color: Theme.foregroundMuted
                        font.pixelSize: 11
                    }
                }
                
                RowLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 10
                    
                    Column {
                        Layout.preferredWidth: 82
                        spacing: 2
                        Text {
                            text: root.runtime?.memory?.available ? root.memUsage.toFixed(1) + "%" : "N/A"
                            color: Theme.blue
                            font.pixelSize: 20
                            font.bold: true
                        }
                        Text {
                            text: root.runtime?.memory?.available ? root.runtime.memory.availableMemory.toFixed(1) + " GB free" : "No memory data"
                            color: Theme.muted
                            font.pixelSize: 10
                        }
                    }
                    
                    Canvas {
                        id: memCanvas
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        antialiasing: true
                        onPaint: root.paintSparkline(memCanvas, root.memHistory, Theme.blue)
                    }
                }
            }
        }
        
        // 3. GPU Card (Name, Usage %, Sparkline, VRAM, Temp, Power)
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 112
            radius: 14
            color: Theme.surfaceAlt
            border.width: 1
            border.color: Theme.borderSubtle
            
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 6
                
                Text {
                    Layout.fillWidth: true
                    text: root.runtime?.gpu?.name || "GPU"
                    color: Theme.foreground
                    font.pixelSize: 12
                    font.bold: true
                    elide: Text.ElideRight
                }
                
                RowLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 10
                    
                    Column {
                        Layout.preferredWidth: 96
                        spacing: 2
                        Text {
                            text: root.runtime?.gpu?.usageAvailable ? root.gpuUsage.toFixed(0) + "%" : "N/A"
                            color: Theme.purple
                            font.pixelSize: 20
                            font.bold: true
                        }
                        Text {
                            text: root.runtime?.gpu?.memoryAvailable ? `VRAM ${(root.runtime.gpu.memoryUsed / 1024).toFixed(1)}/${(root.runtime.gpu.memoryTotal / 1024).toFixed(1)}G` : "VRAM N/A"
                            color: Theme.foregroundMuted
                            font.pixelSize: 10
                        }
                        Text {
                            text: (root.runtime?.gpu?.temperatureAvailable ? root.runtime.gpu.temperature.toFixed(1) + "°C" : "N/A") + " · " + (root.runtime?.gpu?.powerAvailable ? root.runtime.gpu.power.toFixed(1) + "W" : "N/A")
                            color: Theme.foregroundMuted
                            font.pixelSize: 10
                        }
                    }
                    
                    Canvas {
                        id: gpuCanvas
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        antialiasing: true
                        onPaint: root.paintSparkline(gpuCanvas, root.gpuHistory, Theme.purple)
                    }
                }
            }
        }
        
        // 4. Storage Card (Giữ nguyên Repeater partitions gốc)
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: storageCol.implicitHeight + 24
            radius: 14
            color: Theme.surfaceAlt
            border.width: 1
            border.color: Theme.borderSubtle
            
            ColumnLayout {
                id: storageCol
                anchors {
                    fill: parent
                    margins: 12
                }
                spacing: 10
                
                Text {
                    text: "Storage"
                    color: Theme.foreground
                    font.pixelSize: 12
                    font.bold: true
                }
                
                Text {
                    visible: !root.runtime?.storage?.available
                    text: "Storage unavailable"
                    color: Theme.foregroundMuted
                    font.pixelSize: 11
                }
                Repeater {
                    model: root.runtime?.storage?.available ? root.runtime.storage.partitions : []
                    
                    delegate: ColumnLayout {
                        id: partitionDelegate
                        required property var modelData
                        Layout.fillWidth: true
                        spacing: 4
                        
                        RowLayout {
                            Layout.fillWidth: true
                            Text {
                                Layout.fillWidth: true
                                text: partitionDelegate.modelData.mount
                                color: Theme.foreground
                                font.pixelSize: 12
                                font.bold: true
                                elide: Text.ElideRight
                            }
                            Text {
                                text: `${partitionDelegate.modelData.usage.toFixed(1)}%`
                                color: partitionDelegate.modelData.usage >= 90 ? Theme.coralLight : Theme.foregroundMuted
                                font.pixelSize: 11
                                font.bold: true
                            }
                        }
                        
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 6
                            radius: 3
                            color: Theme.borderSubtle
                            
                            Rectangle {
                                width: parent.width * Math.max(0, Math.min(100, partitionDelegate.modelData.usage)) / 100
                                height: parent.height
                                radius: 3
                                color: partitionDelegate.modelData.usage >= 90 ? Theme.coralLight : Theme.coral
                            }
                        }
                        
                        Text {
                            text: `${(partitionDelegate.modelData.used / 1073741824).toFixed(1)} / ${(partitionDelegate.modelData.size / 1073741824).toFixed(1)} GB (Free ${(partitionDelegate.modelData.available / 1073741824).toFixed(1)} GB)`
                            color: Theme.foregroundMuted
                            font.pixelSize: 10
                        }
                    }
                }
            }
        }
        
        // 5. Battery Card (Giữ nguyên logic Charging/Discharging & Watt gốc)
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 42
            radius: 12
            color: Theme.surfaceAlt
            border.width: 1
            border.color: Theme.borderSubtle
            
            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 8
                
                ImLIcon {
                    name: IconPolicy.batteryIcon(root.runtime?.battery?.available ?? false, root.runtime?.battery?.percentageInt ?? 0, root.runtime?.battery?.status ?? "")
                    color: Theme.coralLight
                    size: 20
                }
                
                Text {
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                    text: {
                        const battery = root.runtime?.battery
                        if (!battery?.available)
                        return "Battery unavailable"
                        
                        const power = Math.abs(battery.changeRate).toFixed(1)
                        if (battery.status === "Charging")
                        return `${battery.percentageInt}% · Charging · Input ${power} W`
                        if (battery.status === "Discharging")
                        return `${battery.percentageInt}% · Discharging · Output ${power} W`
                        return `${battery.percentageInt}% · ${battery.status}`
                    }
                    color: Theme.foreground
                    font.pixelSize: 11
                }
            }
        }
    }
}
