import QtQuick
import Quickshell.Io

QtObject {
    id: service
    
    property var outputService: null

    // Core components
    property WallpaperConfig config: WallpaperConfig {}
    
    property WallpaperLibrary library: WallpaperLibrary {
        config: service.config
    }
    
    property WallpaperState state: WallpaperState {
        config: service.config
    }
    
    property WallpaperBackendConfig backendConfig:
    WallpaperBackendConfig {
        config: service.config
    }
    
    property WallpaperBackend backend: WallpaperBackend {
        config: service.config
    }
    
    // Operation components
    property WallpaperApply apply: WallpaperApply {
        outputService: service.outputService
        config: service.config
        library: service.library
        state: service.state
        backendConfig: service.backendConfig
        backend: service.backend
        
    }
    
    property WallpaperRandom random: WallpaperRandom {
        config: service.config
        library: service.library
        state: service.state
        apply: service.apply
    }
    
    property WallpaperMonitor monitor: WallpaperMonitor {
        monitors: (service.outputService?.all?.values ?? []).filter(m => m && service.outputService.hasOutput(m.name))
        state: service.state
        library: service.library
        apply: service.apply
    }
    
    // Main manager
    property WallpaperManager manager: WallpaperManager {
        outputService: service.outputService
        config: service.config
        library: service.library
        state: service.state
        backendConfig: service.backendConfig
        backend: service.backend
        apply: service.apply
    }
    
    
    property IpcHandler ipc: IpcHandler {
        target: "iml-wallpaper"
        
        function apply(path: string, monitorName: string): bool {
            return service.manager.setWallpaper(path, monitorName);
        }
        
        function getReady(): bool {
            return service.manager.ready;
        }
        
        function generateConfig(): bool {
            return service.generateBackendConfig();
        }
        
        function refreshLibrary(): bool {
            service.manager.refreshLibrary();
            return true;
        }
        function randomWallpaper(): bool {
            return service.random.randomWallpaper(service.outputService?.selectedMonitorName ?? "");
        }
    }
    
    
    property bool initialized: false
    
    function generateBackendConfig() {
        // Do not race an in-flight apply/config write or invent an assignment.
        if (!outputService || !state.loaded || library.scanning || apply.applying || backendConfig.writing)
            return false;
        const assignments = {};
        for (const name of outputService.names) {
            const path = state.monitorWallpapers[name];
            if (path && library.contains(path)) assignments[name] = path;
        }
        backendConfig.setAssignments(assignments);
        backendConfig.write();
        return true;
    }
    Component.onCompleted: {
        initialized = manager.initialize();
        
        if (initialized) {
            console.info("[WallpaperService] Initialized");
        } else {
            console.error(
            "[WallpaperService] Initialization failed:",
            manager.error
            );
        }
    }
}