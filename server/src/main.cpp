// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0
// uam_hmi: serves the UAM safety-area HMI (the Flutter web build) and the UamService API
// (gRPC-Web) on one port. Display and planning only; it never writes to a scanner.
#include "httplib_config.hpp"

#include <csignal>
#include <cstdio>
#include <cstdlib>
#include <filesystem>
#include <iostream>
#include <string>

#include "uam_hmi/grpc_web.hpp"
#include "uam_hmi/service.hpp"

#ifdef _WIN32
#include <windows.h>
#endif

namespace {

httplib::Server* g_server = nullptr;

void onSignal(int) {
  if (g_server) g_server->stop();
}

void usage() {
  std::cout << "uam_hmi [--listen 127.0.0.1] [--port 8080] [--config config.json] [--data data] [--web web]\n"
               "  --listen 0.0.0.0  accept connections from other machines\n"
               "  --config          created with two simulated scanners when missing\n"
               "  --web             folder of the Flutter web build (default: web next to the executable)\n";
}

}  // namespace

int main(int argc, char** argv) {
#ifdef _WIN32
  SetConsoleOutputCP(CP_UTF8);
#endif
  namespace fs = std::filesystem;
  std::string host = "127.0.0.1", config = "config.json", data = "data";
  int port = 8080;
  fs::path web = fs::absolute(fs::path(argv[0])).parent_path() / "web";
  for (int i = 1; i < argc; i++) {
    std::string a = argv[i];
    auto next = [&]() -> std::string {
      if (i + 1 >= argc) {
        usage();
        std::exit(2);
      }
      return argv[++i];
    };
    if (a == "--listen") host = next();
    else if (a == "--port") port = std::atoi(next().c_str());
    else if (a == "--config") config = next();
    else if (a == "--data") data = next();
    else if (a == "--web") web = next();
    else {
      usage();
      return a == "--help" || a == "-h" ? 0 : 2;
    }
  }

  try {
    fs::create_directories(data);
    uam::Service service(config, data);
    httplib::Server server;
    uam::registerGrpcWeb(server, service);
    server.set_file_extension_and_mimetype_mapping("mjs", "text/javascript");
    server.set_file_extension_and_mimetype_mapping("wasm", "application/wasm");
    if (!fs::exists(web / "index.html")) {
      std::cerr << "画面のファイルがありません: " << web.string() << "（build.ps1 / build.sh でビルドするか --web で指定してください）\n";
    } else {
      server.set_mount_point("/", web.string());
    }
    g_server = &server;
    std::signal(SIGINT, onSignal);
    std::signal(SIGTERM, onSignal);
    std::cout << "UAM HMI: http://" << (host == "0.0.0.0" ? "localhost" : host) << ":" << port << "/" << std::endl;
    if (!server.listen(host, port)) {
      std::cerr << host << ":" << port << " で待ち受けできません（他のプログラムが使用中の可能性があります）\n";
      return 1;
    }
  } catch (const std::exception& e) {
    std::cerr << e.what() << "\n";
    return 1;
  }
  return 0;
}
