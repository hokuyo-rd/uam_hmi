// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0

#pragma once

#include <functional>
#include <memory>
#include <string>
#include <vector>

#include "uam_hmi/protocol.hpp"

namespace uam {

// Where scans come from. Client talks to a real scanner and Sim simulates one; another source
// (for example a ROS topic) can be added as a further implementation.
class Sensor {
 public:
  virtual ~Sensor() = default;
  // keepGoing returns false when the caller wants to give up (shutdown).
  virtual void open(const std::function<bool()>& keepGoing) = 0;
  virtual void close() = 0;
  virtual Version version() const = 0;
  virtual Scan scan() = 0;
  // Delivers scans until keepGoing returns false.
  virtual void stream(const std::function<bool()>& keepGoing, const std::function<void(const Scan&)>& fn) = 0;
  // Configured boundary of one zone (YR), 1081 distances in mm, 0 = no zone. area is 1-based.
  virtual std::vector<int> readZone(int area, const std::string& zone) = 0;
};

class TcpSocket;

// TCP connection to one scanner. Not safe for concurrent use.
class Client : public Sensor {
 public:
  Client(std::string host, int port = kDefaultPort, int timeoutMs = 2000, int retries = 4);
  ~Client() override;

  // Connects and reads the version. The LPA resets its Ethernet PHY every 10 s while idle,
  // so connection failures are retried; a refusal by the scanner (e.g. 0x66) is not.
  void open(const std::function<bool()>& keepGoing) override;
  void close() override;
  Version version() const override { return version_; }
  Scan scan() override;
  void stream(const std::function<bool()>& keepGoing, const std::function<void(const Scan&)>& fn) override;
  std::vector<int> readZone(int area, const std::string& zone) override;

 private:
  void send(const std::string& command);
  Frame recv();
  Frame request(const std::string& command);
  void stopStream();

  std::string host_;
  int port_, timeoutMs_, retries_;
  std::unique_ptr<TcpSocket> sock_;
  std::string buf_;
  Version version_;
};

// Reply payload after the status field; throws StatusError when the status is not 0.
std::string checkStatus(const std::string& cmd, const Frame& f, size_t offset = 0, bool yr = false);

}  // namespace uam
