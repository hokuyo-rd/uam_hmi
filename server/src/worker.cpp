// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0

#include "uam_hmi/worker.hpp"

namespace uam {

namespace {

std::vector<StepRange> ranges(const std::vector<std::optional<StepRange>>& steps) {
  std::vector<StepRange> out;
  for (const auto& r : steps)
    if (r) out.push_back({r->start, std::min(r->end, kSteps - 1)});
  return out;
}

std::vector<StepRange> runs(const std::vector<int>& steps) {
  std::vector<StepRange> out;
  for (int s : steps) {
    if (!out.empty() && out.back().end == s - 1)
      out.back().end = s;
    else
      out.push_back({s, s});
  }
  return out;
}

}  // namespace

Worker::Worker(SensorFactory factory, std::string mode, AreaSource areas)
    : factory_(std::move(factory)), mode_(std::move(mode)), areas_(std::move(areas)), thread_([this] { loop(); }) {}

Worker::~Worker() {
  stop_ = true;
  cv_.notify_all();
  if (thread_.joinable()) thread_.join();
}

Snapshot Worker::latest() const {
  std::lock_guard<std::mutex> lock(mu_);
  return frame_;
}

void Worker::publishError(const std::string& msg) {
  std::lock_guard<std::mutex> lock(mu_);
  if (!frame_.connected && frame_.message == msg) return;
  Snapshot f;
  f.seq = frame_.seq + 1;
  f.message = msg;
  f.model = frame_.model;
  frame_ = f;
}

void Worker::publish(const std::string& model, const Scan& s) {
  Snapshot f;
  f.connected = true;
  f.model = model;
  f.scan = std::make_shared<Scan>(s);
  auto set = areas_();
  const area::Area* a = set->find(s.areaNumber);
  std::map<std::string, std::vector<int>> hits;
  if (a) {
    f.areaName = a->name;
    hits = area::intrusions(s.distances, *a, 3);
  }
  // Points to highlight: the scanner's own detection ranges (LPA/LECA), else geometry vs zones.
  if (!s.protectionSteps.empty() || !s.warningSteps.empty()) {
    f.protHits = ranges(s.protectionSteps);
    f.warnHits = ranges(s.warningSteps);
  } else {
    for (const auto& [k, h] : hits) {
      auto r = runs(h);
      auto& dst = k[0] == 'p' ? f.protHits : f.warnHits;
      dst.insert(dst.end(), r.begin(), r.end());
    }
  }
  if (a && s.operatingMode == 0 && a->zones.count("protection1") && !s.protection.empty())
    f.zoneMismatch = (hits.count("protection1") > 0) != s.protection[0];
  std::lock_guard<std::mutex> lock(mu_);
  f.seq = frame_.seq + 1;
  frame_ = std::move(f);
}

void Worker::run(const std::function<void(Sensor&)>& fn, std::chrono::milliseconds timeout) {
  std::packaged_task<void(Sensor*)> task([fn](Sensor* s) {
    if (!s) throw Error("スキャナに接続できていません");
    fn(*s);
  });
  auto result = task.get_future();
  {
    std::lock_guard<std::mutex> lock(mu_);
    jobs_.push_back(std::move(task));
  }
  cv_.notify_all();
  if (result.wait_for(timeout) != std::future_status::ready) throw Error("スキャナの応答がありません");
  result.get();
}

bool Worker::runJobs(Sensor* s) {
  for (;;) {
    std::packaged_task<void(Sensor*)> job;
    {
      std::lock_guard<std::mutex> lock(mu_);
      if (stop_) return false;
      if (jobs_.empty()) return true;
      job = std::move(jobs_.front());
      jobs_.pop_front();
    }
    job(s);
  }
}

bool Worker::jobsPending() const {
  std::lock_guard<std::mutex> lock(mu_);
  return !jobs_.empty();
}

// Waits d while serving jobs (with the sensor when connected, failing them otherwise).
void Worker::sleep(Sensor* s, std::chrono::milliseconds d) {
  auto until = std::chrono::steady_clock::now() + d;
  while (!stop_ && std::chrono::steady_clock::now() < until) {
    {
      std::unique_lock<std::mutex> lock(mu_);
      cv_.wait_until(lock, until, [&] { return stop_ || !jobs_.empty(); });
    }
    runJobs(s);
  }
}

void Worker::loop() {
  auto keepGoing = [this] { return !stop_.load(); };
  while (!stop_) {
    std::unique_ptr<Sensor> s = factory_();
    try {
      s->open(keepGoing);
    } catch (const std::exception& e) {
      if (stop_) return;
      publishError(explain(e));
      sleep(nullptr, std::chrono::seconds(1));
      continue;
    }
    const std::string model = modelName(s->version().kind);
    if (mode_ == "continuous")
      streamMode(*s, model);
    else
      poll(*s, model);
    s->close();
  }
}

// AR00 per frame; in auto mode, switch to AR02 if AR00 is refused for a reason other than the setup state.
void Worker::poll(Sensor& s, const std::string& model) {
  while (!stop_) {
    if (!runJobs(&s)) return;
    auto next = std::chrono::steady_clock::now() + std::chrono::milliseconds(60);
    try {
      publish(model, s.scan());
    } catch (const StatusError& e) {
      publishError(explain(e));
      if (e.code != 0x66 && e.code != 0x73 && mode_ == "auto") {
        streamMode(s, model);
        return;
      }
      sleep(&s, std::chrono::seconds(1));
      continue;
    } catch (const std::exception& e) {
      publishError(explain(e));
      sleep(nullptr, std::chrono::seconds(1));
      return;  // reconnect
    }
    sleep(&s, std::chrono::duration_cast<std::chrono::milliseconds>(next - std::chrono::steady_clock::now()));
  }
}

void Worker::streamMode(Sensor& s, const std::string& model) {
  // A stream owns the connection, so it stops whenever a job is waiting.
  auto keepGoing = [this] { return !stop_ && !jobsPending(); };
  while (!stop_) {
    try {
      s.stream(keepGoing, [&](const Scan& scan) { publish(model, scan); });
    } catch (const StatusError& e) {
      publishError(explain(e));
      sleep(&s, std::chrono::seconds(1));
      continue;
    } catch (const std::exception& e) {
      publishError(explain(e));
      sleep(nullptr, std::chrono::seconds(1));
      return;  // reconnect
    }
    if (!runJobs(&s)) return;
  }
}

}  // namespace uam
