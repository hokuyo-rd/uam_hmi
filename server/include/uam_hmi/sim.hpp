// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0

#pragma once

#include <chrono>
#include <functional>
#include <memory>

#include "uam_hmi/area.hpp"
#include "uam_hmi/client.hpp"

namespace uam {

// Simulated scanner: an 8 m x 5 m room around the robot, a person walking a loop and a fixed
// pillar, with the active area cycling every 4 s. Detections are computed from the zones.
class Sim : public Sensor {
 public:
  // mount = x, y, yaw_deg of the scanner in the robot frame
  Sim(std::string kind, area::Mount mount, std::function<std::shared_ptr<const area::Set>()> areas);

  void open(const std::function<bool()>&) override { t0_ = std::chrono::steady_clock::now(); }
  void close() override {}
  Version version() const override;
  Scan scan() override;
  void stream(const std::function<bool()>& keepGoing, const std::function<void(const Scan&)>& fn) override;
  std::vector<int> readZone(int area, const std::string& zone) override;

 private:
  std::vector<int> raycast(double t);
  std::string kind_;
  area::Mount mount_;
  std::function<std::shared_ptr<const area::Set>()> areas_;
  std::chrono::steady_clock::time_point t0_ = std::chrono::steady_clock::now();
};

// Three example areas for a simulated scanner that has no zone file yet.
std::shared_ptr<const area::Set> sampleAreas(const std::string& model);

}  // namespace uam
