
import QtQuick
import Quickshell
import Quickshell.Io
import "."
import "../config" as ImLConfig
import "../services/Hyprland"
import "../services/Network"
import "../services/Audio"
import "../services/Battery"
import "../services/System"
import "../services/Bluetooth"
import "../services/Power"
import "../services/Media"
import "../services/Notifications"
import "../services/Wallpaper"
import "../services/Bridge"

QtObject {
	id: shell
	
	property ImLConfig.Settings settings: ImLConfig.Settings {}
	property Logger logger: Logger {}
	property ErrorHandler errorHandler: ErrorHandler {}
	property StateManager stateManager: StateManager {}
	property bool initialized: false
    property bool dashboardActive: false
    property bool resourcesActive: false
    property bool mediaActive: false
	property ModuleManager moduleManager: ModuleManager {}
	property SessionManager sessionManager: SessionManager {}
	property Hyprland hyprland: Hyprland {}
	property Workspace workspace: Workspace { syncService: shell.hyprland; outputService: shell.monitor }
	property Window window: Window { syncService: shell.hyprland }
	property Monitor monitor: Monitor { syncService: shell.hyprland }
	property Network network: Network { foreground: shell.dashboardActive }
	property Audio audio: Audio {}
	property Battery battery: Battery {}
	property Brightness brightness: Brightness {}
	property Bluetooth bluetooth: Bluetooth {}
	property Power power: Power {}
	property PowerActions powerActions: PowerActions {}
	property CPU cpu: CPU { foreground: shell.resourcesActive }
	property Memory memory: Memory { foreground: shell.resourcesActive }
	property GPU gpu: GPU { foreground: shell.resourcesActive }
	property Temperature temperature: Temperature { foreground: shell.resourcesActive }
	property Storage storage: Storage { foreground: shell.resourcesActive }
	property Media media: Media { foreground: shell.mediaActive }
	property Notifications notifications: Notifications {}
	property Uptime uptime: Uptime { foreground: shell.dashboardActive }
	property SystemIdentity systemIdentity: SystemIdentity {}
	property Inhibit inhibit: Inhibit {}
	property WallpaperService wallpaper: WallpaperService { outputService: shell.monitor }
	property Bridge bridge: Bridge {}
	
	
	function reportError(source, message) {
		errorHandler.report(source, message)
	}
	
	function reportWarning(source, message) {
		errorHandler.warn(source, message)
	}
	
	Component.onCompleted: {
		
		logger.info("Core", "ImL Shell initialized")
		logger.info("Core", "StateManager ready")
		logger.info("Core", "ErrorHandler ready")
		logger.info("Core", "ModuleManager ready")
		logger.info("Core", "SessionManager ready")
		logger.info("Audio", "Device: " + audio.deviceName)
		logger.info("Audio", "Status: " + audio.status)	
		logger.info("Battery", "Status: " + battery.status)
		logger.info("Battery", "Charge: " + battery.percentageInt + "%")
		logger.info("Battery", "Power: " + battery.changeRate + " W")
		logger.info("CPU", "Model: " + cpu.model)
		logger.info("CPU", "Physical cores: " + cpu.coreCount)
		logger.info("CPU", "Logical threads: " + cpu.threadCount)
		logger.info("Media", "Service initialized")
		logger.info("Media", "Detected players: " + media.playerCount)
		logger.info("Media", "Active player: " + media.playerName)
		logger.info("Media", "Status: " + media.status)
		logger.info("Bridge", "Running: " + bridge.running)
		
		initialized = true
		
		moduleManager.registerModule("TopBar")
		moduleManager.registerModule("Launcher")
		moduleManager.registerModule("ControlCenter")
		moduleManager.registerModule("MediaCenter")
		
		logger.info(
		"Core",
		"Registered modules: " + moduleManager.getModules().join(", ")
		)
		
		moduleManager.enable("TopBar")
		
		sessionManager.initialize()
		
		logger.info(
		"Hyprland",
		"Focused workspace: " +
		(hyprland.focusedWorkspace?.name ?? "None")
		)
		
		logger.info(
		"Hyprland",
		"Focused monitor: " +
		(hyprland.focusedMonitor?.name ?? "None")
		)
		
		logger.info(
		"Hyprland",
		"Active window: " +
		(hyprland.activeWindow?.title ?? "Desktop")
		)
		logger.info(
		"Workspace",
		"Focused: " + workspace.focusedName
		)
		
		logger.info(
		"Window",
		"Active: " + window.title
		)
		
		logger.info(
		"Monitor",
		"Focused: " + monitor.focusedName
		)
		logger.info(
		"Network",
		"Status: " + network.status
		)
		
		logger.info(
		"Network",
		"SSID: " + network.networkName
		)
		
		logger.info(
		"Network",
		"Signal: " + network.signalPercent + "%"
		)
		logger.info(
		"Power",
		"Current profile: " + power.profile
		)
		
		logger.info("Wallpaper", "Service initialized: " + wallpaper.initialized)
		
		initialized = true
	}
	
	property Process bridgeProcess: Process {
		readonly property string homeDir: Quickshell.env("HOME") ?? ""
		command: ["python3", homeDir + "/.local/bin/iml-bridge.py"]
		running: homeDir !== ""
	}
}
