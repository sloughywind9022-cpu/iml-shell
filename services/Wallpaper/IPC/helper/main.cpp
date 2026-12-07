
#include "hyprpaper_core-client.hpp"
#include <hyprwire/hyprwire.hpp>

#include <cerrno>
#include <chrono>
#include <cstdint>
#include <cstdlib>
#include <iostream>
#include <poll.h>
#include <string>
#include <utility>

using namespace Hyprutils::Memory;

int main(int argc, char *argv[]) {
  // Arguments
  if (argc != 5 || std::string(argv[1]) != "apply") {
    std::cerr << "Usage: hyprpaper-ipc apply <path> <monitor> <fit_mode>\n";
    return 1;
  }

  const std::string wallpaperPath = argv[2];
  const std::string monitorName = argv[3];
  const std::string fitMode = argv[4];

  hyprpaperCoreWallpaperFitMode mode;

  if (fitMode == "stretch")
    mode = HYPRPAPER_CORE_WALLPAPER_FIT_MODE_STRETCH;
  else if (fitMode == "cover")
    mode = HYPRPAPER_CORE_WALLPAPER_FIT_MODE_COVER;
  else if (fitMode == "contain")
    mode = HYPRPAPER_CORE_WALLPAPER_FIT_MODE_CONTAIN;
  else if (fitMode == "tile")
    mode = HYPRPAPER_CORE_WALLPAPER_FIT_MODE_TILE;
  else {
    std::cerr << "invalid_fit_mode\n";
    return 1;
  }

  // Hyprland environment
  const char *runtimeDir = std::getenv("XDG_RUNTIME_DIR");
  const char *instance = std::getenv("HYPRLAND_INSTANCE_SIGNATURE");

  if (!runtimeDir || !instance) {
    std::cerr << "Missing Hyprland environment\n";
    return 1;
  }

  const std::string socketPath =
      std::string(runtimeDir) + "/hypr/" + instance + "/.iml-hyprpaper.sock";

  // Connect backend
  auto socket = Hyprwire::IClientSocket::open(socketPath);

  if (!socket) {
    std::cerr << "backend_unavailable\n";
    return 2;
  }

  auto implementation = makeShared<CCHyprpaperCoreImpl>(2);
  socket->addImplementation(implementation);

  if (!socket->waitForHandshake()) {
    std::cerr << "handshake_failed\n";
    return 3;
  }

  auto spec = socket->getSpec("hyprpaper_core");

  if (!spec) {
    std::cerr << "protocol_unavailable\n";
    return 4;
  }

  auto managerObject = socket->bindProtocol(implementation->protocol(), 2);

  if (!managerObject) {
    std::cerr << "protocol_bind_failed\n";
    return 5;
  }

  auto manager =
      makeShared<CCHyprpaperCoreManagerObject>(std::move(managerObject));

  auto wallpaperObject = manager->sendGetWallpaperObject();

  if (!wallpaperObject) {
    std::cerr << "wallpaper_object_failed\n";
    return 5;
  }

  auto wallpaper =
      makeShared<CCHyprpaperWallpaperObject>(std::move(wallpaperObject));

  // Apply result
  bool completed = false;
  bool succeeded = false;

  wallpaper->setSuccess([&]() {
    std::cout << "WALLPAPER APPLY: SUCCESS\n";
    succeeded = true;
    completed = true;
  });

  wallpaper->setFailed([&](uint32_t error) {
    std::cerr << "WALLPAPER APPLY: FAILED, error=" << error << '\n';
    completed = true;
  });

  // Send wallpaper configuration
  wallpaper->sendPath(wallpaperPath.c_str());
  wallpaper->sendFitMode(mode);
  wallpaper->sendMonitorName(monitorName.c_str());
  wallpaper->sendApply();

  std::cout << "APPLY REQUEST SENT\n";

  // Flush requests and process immediately available events.
  socket->roundtrip();

  // Wait for server response.
  if (!completed) {
    const int fd = socket->extractLoopFD();

    if (fd < 0) {
      std::cerr << "invalid_socket_fd\n";
      return 8;
    }

    pollfd pfd{};
    pfd.fd = fd;
    pfd.events = POLLIN;

    const auto deadline =
        std::chrono::steady_clock::now() + std::chrono::seconds(5);

    while (!completed) {
      const auto now = std::chrono::steady_clock::now();

      if (now >= deadline) {
        std::cerr << "apply_timeout\n";
        return 7;
      }

      const auto remaining =
          std::chrono::duration_cast<std::chrono::milliseconds>(deadline - now)
              .count();

      const int result = poll(&pfd, 1, static_cast<int>(remaining));

      if (result < 0) {
        if (errno == EINTR)
          continue;

        std::cerr << "poll_failed\n";
        return 9;
      }

      if (result == 0) {
        std::cerr << "apply_timeout\n";
        return 7;
      }

      if (pfd.revents & (POLLERR | POLLHUP | POLLNVAL)) {
        std::cerr << "backend_connection_lost\n";
        return 10;
      }

      if (pfd.revents & POLLIN) {
        if (!socket->dispatchEvents()) {
          std::cerr << "dispatch_failed\n";
          return 11;
        }
      }

      pfd.revents = 0;
    }
  }

  return succeeded ? 0 : 6;
}
