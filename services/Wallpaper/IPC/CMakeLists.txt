cmake_minimum_required(VERSION 3.20)
project(iml_wallpaper_ipc LANGUAGES CXX)
find_package(PkgConfig REQUIRED)
pkg_check_modules(HYPRWIRE REQUIRED IMPORTED_TARGET hyprwire)
pkg_check_modules(HYPRUTILS REQUIRED IMPORTED_TARGET hyprutils>=0.2.4)

# Client only. The legacy Wayland-generated pair and server bindings are not linked.
# The checked-in client bindings are generated from hyprpaper_core.xml.
add_executable(hyprpaper-ipc helper/main.cpp generated/hyprpaper_core-client.cpp)
target_compile_features(hyprpaper-ipc PRIVATE cxx_std_23)
target_include_directories(hyprpaper-ipc PRIVATE generated)
target_link_libraries(hyprpaper-ipc PRIVATE PkgConfig::HYPRWIRE PkgConfig::HYPRUTILS)
install(TARGETS hyprpaper-ipc RUNTIME DESTINATION lib/iml-shell)
