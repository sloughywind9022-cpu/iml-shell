import QtQuick
import Quickshell.Io

QtObject {
    id: service
    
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
        state: service.state
        library: service.library
        apply: service.apply
    }
    
    // Main manager
    property WallpaperManager manager: WallpaperManager {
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
            service.generateBackendConfig();
            return true;
        }
        
        function refreshLibrary(): bool {
            service.manager.refreshLibrary();
            return true;
        }
        function randomWallpaper(): bool {
            return service.random.randomWallpaper("eDP-1");
        }
    }
    
    
    property bool initialized: false
    
    function generateBackendConfig() {
        backendConfig.setAssignments({
            "eDP-1": config.libraryDirectory
            + "/1794987180658.png"
        });
        
        backendConfig.write();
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