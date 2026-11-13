// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0

#include "uam_hmi/client.hpp"

#include <chrono>
#include <cstdio>
#include <thread>

#include "uam_hmi/socket.hpp"

namespace uam {

std::string checkStatus(const std::string& cmd, const Frame& f, size_t offset, bool yr) {
  if (f.body.size() < offset + 2) throw Error(cmd + " の応答が短すぎます");
  int code = hexInt(f.body, offset, 2);
  if (code != 0) throw StatusError(cmd, code, yr);
  return f.body.substr(offset + 2);
}

Client::Client(std::string host, int port, int timeoutMs, int retries)
    : host_(std::move(host)), port_(port ? port : kDefaultPort), timeoutMs_(timeoutMs), retries_(retries) {}

Client::~Client() { close(); }

void Client::open(const std::function<bool()>& keepGoing) {
  std::string last;
  for (int i = 0; i < retries_ && keepGoing(); i++) {
    try {
      sock_ = std::make_unique<TcpSocket>();
      sock_->connect(host_, port_, timeoutMs_);
      buf_.clear();
      // spec: send VR before measurement commands
      Frame f = request("VR00");
      std::string data = checkStatus("VR00", f);
      std::vector<std::string> parts;
      size_t start = 0;
      for (size_t p; (p = data.find(',', start)) != std::string::npos; start = p + 1) parts.push_back(data.substr(start, p - start));
      parts.push_back(data.substr(start));
      auto field = [&](size_t k) {
        if (k >= parts.size()) return std::string();
        std::string v = parts[k];
        while (!v.empty() && v.back() == ' ') v.pop_back();
        while (!v.empty() && v.front() == ' ') v.erase(v.begin());
        return v;
      };
      version_ = Version{field(0), field(1), field(5), kindOf(field(0))};
      return;
    } catch (const StatusError&) {
      close();
      throw;  // the scanner refused; retrying cannot help
    } catch (const std::exception& e) {
      last = e.what();
      close();
      std::this_thread::sleep_for(std::chrono::seconds(1));
    }
  }
  throw Error(host_ + ":" + std::to_string(port_) + " に接続できません: " + last);
}

void Client::close() { sock_.reset(); }

void Client::send(const std::string& command) {
  if (!sock_) throw Error("接続されていません");
  sock_->sendAll(buildFrame(command));
}

Frame Client::recv() {
  char tmp[65536];
  for (;;) {
    size_t start = buf_.find('\x02');
    if (start != std::string::npos) {
      size_t end = buf_.find('\x03', start);
      if (end != std::string::npos) {
        std::string raw = buf_.substr(start, end - start + 1);
        buf_.erase(0, end + 1);
        return parseFrame(raw);
      }
    }
    int n = sock_->recvSome(tmp, sizeof tmp, timeoutMs_);
    if (n == 0) throw Error("スキャナとの接続が切れました");
    if (n < 0) throw Error("応答待ちがタイムアウトしました");
    buf_.append(tmp, n);
  }
}

Frame Client::request(const std::string& command) {
  send(command);
  for (int i = 0; i < 5; i++) {  // skip stray frames (e.g. late stream data)
    Frame f = recv();
    if (f.header + f.sub == command.substr(0, 4)) return f;
  }
  throw Error(command.substr(0, 4) + " の応答がありません");
}

Scan Client::scan() { return parseScan(checkStatus("AR00", request("AR00"))); }

void Client::stream(const std::function<bool()>& keepGoing, const std::function<void(const Scan&)>& fn) {
  checkStatus("AR02", request("AR02"));  // the first reply carries only the status
  struct Stop {
    Client* c;
    ~Stop() { c->stopStream(); }
  } stop{this};
  while (keepGoing()) {
    Frame f = recv();
    if (f.header != "AR" || f.sub != "02") continue;
    fn(parseScan(checkStatus("AR02", f)));
  }
}

void Client::stopStream() {
  try {
    send("AR03");
    auto deadline = std::chrono::steady_clock::now() + std::chrono::seconds(2);
    while (std::chrono::steady_clock::now() < deadline) {
      Frame f = recv();
      if (f.header == "AR" && f.sub == "03") return;
    }
  } catch (...) {
  }
}

std::vector<int> Client::readZone(int area, const std::string& zone) {
  const std::string& kind = version_.kind;
  const Limits& lim = zoneLimits(kind);
  int n = zone.back() - '0', ztype;
  if (zone.rfind("protection", 0) == 0 && n <= lim.protection) {
    ztype = n - 1;
  } else if (zone.rfind("warning", 0) == 0 && n <= lim.warning) {
    ztype = kind == "LECA" ? n + 4 : n + 1;
  } else {
    throw Error(zone + " は " + modelName(kind) + " にはありません");
  }
  char cmd[32];
  // LP/LPA: YR + zone type + area;  LECA: YR + area + zone type  (specs 6.5)
  if (kind == "LECA")
    std::snprintf(cmd, sizeof cmd, "YR%02X%02X%04X%04X01", area - 1, ztype, 0, kSteps - 1);
  else
    std::snprintf(cmd, sizeof cmd, "YR%02X%02X%04X%04X01", ztype, area - 1, 0, kSteps - 1);
  // reply: YR + echo of the 14 parameter chars (first 2 are in f.sub) + status + data
  std::string hexv = checkStatus(cmd, request(cmd), 12, true);
  std::vector<int> vals(kSteps, 0);
  for (int i = 0; i < kSteps; i++) {
    if (static_cast<size_t>(i * 4 + 4) <= hexv.size()) {
      int v = hexInt(hexv, i * 4, 4);
      // The MSB is a flag, not part of the distance (documented as reserved in the LECA spec;
      // observed on UAM-05LPA too, set on the steps at zone corners).
      vals[i] = v < kSpecialMin ? (v & 0x7FFF) : v;
    } else if (i > 0) {
      vals[i] = vals[i - 1];
    }
  }
  return vals;
}

}  // namespace uam
