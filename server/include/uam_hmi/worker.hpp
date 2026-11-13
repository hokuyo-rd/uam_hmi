// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0
// One connection per scanner; any number of viewers read the latest frame, so more browser tabs
// never add load on a scanner.
#pragma once

#include <atomic>
#include <condition_variable>
#include <deque>
#include <functional>
#include <future>
#include <memory>
#include <mutex>
#include <thread>

#include "uam_hmi/area.hpp"
#include "uam_hmi/client.hpp"

namespace uam {

// Latest state of a scanner. seq changes whenever the content does.
struct Snapshot {
  uint64_t seq = 0;
  bool connected = false;
  std::string message, model, areaName;
  std::shared_ptr<const Scan> scan;
  std::vector<StepRange> protHits, warnHits;
  bool zoneMismatch = false;
};

class Worker {
 public:
  using SensorFactory = std::function<std::unique_ptr<Sensor>()>;
  using AreaSource = std::function<std::shared_ptr<const area::Set>()>;

  // mode = "auto", "single" or "continuous"
  Worker(SensorFactory factory, std::string mode, AreaSource areas);
  ~Worker();  // stops the thread

  Snapshot latest() const;
  // Runs fn on the worker's connection between scans. Throws on failure or timeout.
  void run(const std::function<void(Sensor&)>& fn, std::chrono::milliseconds timeout = std::chrono::seconds(30));

 private:
  void loop();
  void poll(Sensor& s, const std::string& model);
  void streamMode(Sensor& s, const std::string& model);
  void publish(const std::string& model, const Scan& s);
  void publishError(const std::string& msg);
  bool runJobs(Sensor* s);  // false when stopping
  bool jobsPending() const;
  void sleep(Sensor* s, std::chrono::milliseconds d);

  SensorFactory factory_;
  std::string mode_;
  AreaSource areas_;

  mutable std::mutex mu_;
  Snapshot frame_;
  std::condition_variable cv_;
  std::deque<std::packaged_task<void(Sensor*)>> jobs_;
  std::atomic<bool> stop_{false};
  std::thread thread_;
};

}  // namespace uam
