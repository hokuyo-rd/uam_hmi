// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0

#include "uam_hmi/sim.hpp"

#include <algorithm>
#include <cmath>
#include <limits>
#include <random>
#include <thread>

namespace uam {

namespace {
constexpr double kPi = 3.14159265358979323846;
}

Sim::Sim(std::string kind, area::Mount mount, std::function<std::shared_ptr<const area::Set>()> areas)
    : kind_(std::move(kind)), mount_(mount), areas_(std::move(areas)) {}

Version Sim::version() const { return Version{modelName(kind_) + "-SIM", "sim", "SIM", kind_}; }

std::vector<int> Sim::raycast(double t) {
  struct Circle {
    double x, y, r;
  };
  const Circle obstacles[] = {{2200 + 1500 * std::cos(t * 0.6), 1600 * std::sin(t * 0.6), 200}, {3500, -1500, 150}};
  static thread_local std::mt19937 rng{std::random_device{}()};
  std::normal_distribution<double> noise(0, 8);
  std::vector<int> out(kSteps);
  const double yaw = mount_.yawDeg * kPi / 180, mx = mount_.x, my = mount_.y;
  for (int i = 0; i < kSteps; i++) {
    double a = (i - 540) * 0.25 * kPi / 180 + yaw, c = std::cos(a), s = std::sin(a);
    double d = std::numeric_limits<double>::infinity();
    auto wall = [&](double limit, double origin, double dir) {
      if (dir != 0) {
        double k = (limit - origin) / dir;
        if (k > 0) d = std::min(d, k);
      }
    };
    wall(5000, mx, c);
    wall(-3000, mx, c);
    wall(2500, my, s);
    wall(-2500, my, s);
    for (const auto& o : obstacles) {
      double px = o.x - mx, py = o.y - my, b = px * c + py * s, disc = b * b - (px * px + py * py - o.r * o.r);
      if (disc >= 0 && b > 0) d = std::min(d, b - std::sqrt(disc));
    }
    out[i] = static_cast<int>(std::max(20.0, std::min(39999.0, d + noise(rng))));
  }
  return out;
}

Scan Sim::scan() {
  double t = std::chrono::duration<double>(std::chrono::steady_clock::now() - t0_).count();
  auto set = areas_();
  Scan s;
  s.kind = kind_;
  s.timestamp = static_cast<uint32_t>(t * 1000);
  if (!set->areas.empty()) s.areaNumber = set->areas[static_cast<size_t>(t / 4) % set->areas.size()].number;
  s.distances = raycast(t);
  std::map<std::string, std::vector<int>> hits;
  if (const area::Area* a = set->find(s.areaNumber)) hits = area::intrusions(s.distances, *a, 3);
  auto span = [&](const std::string& k) -> std::optional<StepRange> {
    auto it = hits.find(k);
    if (it == hits.end()) return std::nullopt;
    return StepRange{it->second.front(), it->second.back()};
  };
  const Limits& lim = zoneLimits(kind_);
  for (int i = 1; i <= lim.protection; i++) {
    const std::string k = "protection" + std::to_string(i);
    s.protection.push_back(hits.count(k) > 0);
    if (kind_ != "LP") s.protectionSteps.push_back(span(k));
  }
  for (int i = 1; i <= lim.warning; i++) {
    const std::string k = "warning" + std::to_string(i);
    s.warning.push_back(hits.count(k) > 0);
    if (kind_ != "LP") s.warningSteps.push_back(span(k));
  }
  return s;
}

void Sim::stream(const std::function<bool()>& keepGoing, const std::function<void(const Scan&)>& fn) {
  while (keepGoing()) {
    fn(scan());
    std::this_thread::sleep_for(std::chrono::milliseconds(33));
  }
}

std::shared_ptr<const area::Set> sampleAreas(const std::string& model) {
  auto rect = [](double f, double l, double r) { return std::vector<area::Point>{{0, -r}, {f, -r}, {f, l}, {0, l}}; };
  struct Example {
    int number;
    const char* name;
    std::vector<area::Point> protection, warning;
  };
  auto s = std::make_shared<area::Set>();
  s->model = model;
  for (const Example& e : {Example{1, "例：低速", rect(600, 450, 450), rect(1500, 600, 600)},
                           Example{2, "例：中速", rect(1500, 450, 450), rect(3000, 700, 700)},
                           Example{3, "例：高速", rect(2500, 500, 500), rect(4500, 800, 800)}}) {
    area::Area a;
    a.number = e.number;
    a.name = e.name;
    a.zones["protection1"].points = e.protection;
    a.zones["warning1"].points = e.warning;
    s->areas.push_back(a);
  }
  return s;
}

std::vector<int> Sim::readZone(int number, const std::string& kind) {
  auto set = areas_();
  const area::Area* a = set->find(number);
  if (!a) throw StatusError("YR", 0x55, true);
  auto it = a->zones.find(kind);
  if (it == a->zones.end()) throw StatusError("YR", 0x81, true);
  return it->second.profile();
}

}  // namespace uam
