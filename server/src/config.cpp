// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0

#include "uam_hmi/config.hpp"

#include <stdexcept>
#include <utility>

#include "nlohmann/json.hpp"
#include "uam_hmi/convert.hpp"
#include "uam_hmi/file_io.hpp"

namespace uam {

namespace {

using json = nlohmann::json;
using ojson = nlohmann::ordered_json;

v1::Model modelFromJson(const json& j) {
  v1::Model m;
  m.set_file_name(j.value("file_name", ""));
  m.set_triangles(j.value("triangles", 0u));
  m.set_revision(j.value("revision", uint64_t{0}));
  const json& p = j.value("pose", json::object());
  auto* q = m.mutable_pose();
  q->set_x(p.value("x", 0.0));
  q->set_y(p.value("y", 0.0));
  q->set_z(p.value("z", 0.0));
  q->set_roll_deg(p.value("roll_deg", 0.0));
  q->set_pitch_deg(p.value("pitch_deg", 0.0));
  q->set_yaw_deg(p.value("yaw_deg", 0.0));
  q->set_scale(p.value("scale", 1.0));
  return m;
}

ojson modelToJson(const v1::Model& m) {
  const auto& p = m.pose();
  return {{"file_name", m.file_name()},
          {"triangles", m.triangles()},
          {"revision", m.revision()},
          {"pose",
           {{"x", p.x()},
            {"y", p.y()},
            {"z", p.z()},
            {"roll_deg", p.roll_deg()},
            {"pitch_deg", p.pitch_deg()},
            {"yaw_deg", p.yaw_deg()},
            {"scale", p.scale() == 0 ? 1.0 : p.scale()}}}};
}

v1::Config fromJson(const json& j) {
  v1::Config c;
  const json& r = j.value("robot", json::object());
  auto* robot = c.mutable_robot();
  robot->set_name(r.value("name", ""));
  robot->set_height_mm(r.value("height_mm", 1500.0));
  for (const auto& p : r.value("footprint", json::array())) {
    auto* q = robot->add_footprint();
    q->set_x(p.at(0).get<double>());
    q->set_y(p.at(1).get<double>());
  }
  if (r.contains("model")) *robot->mutable_model() = modelFromJson(r["model"]);
  if (j.contains("scanner_model")) *c.mutable_scanner_model() = modelFromJson(j["scanner_model"]);
  for (const auto& s : j.value("scanners", json::array())) {
    auto* sc = c.add_scanners();
    sc->set_id(s.value("id", ""));
    sc->set_name(s.value("name", ""));
    sc->set_host(s.value("host", ""));
    sc->set_port(s.value("port", 0));
    sc->set_mode(s.value("mode", "auto"));
    sc->set_simulate(s.value("simulate", ""));
    const json& m = s.value("mount", json::object());
    *sc->mutable_mount() = mountOf(m.value("x", 0.0), m.value("y", 0.0), m.value("z", 0.0), m.value("yaw_deg", 0.0));
  }
  return c;
}

ojson toJson(const v1::Config& c) {
  ojson j;
  auto fp = ojson::array();
  for (const auto& p : c.robot().footprint()) fp.push_back({p.x(), p.y()});
  j["robot"] = {{"name", c.robot().name()}, {"height_mm", c.robot().height_mm()}, {"footprint", fp}};
  if (c.robot().has_model()) j["robot"]["model"] = modelToJson(c.robot().model());
  if (c.has_scanner_model()) j["scanner_model"] = modelToJson(c.scanner_model());
  j["scanners"] = ojson::array();
  for (const auto& s : c.scanners()) {
    ojson e{{"id", s.id()}, {"name", s.name()}};
    if (!s.host().empty()) e["host"] = s.host();
    if (s.port()) e["port"] = s.port();
    e["mode"] = s.mode().empty() ? "auto" : s.mode();
    if (!s.simulate().empty()) e["simulate"] = s.simulate();
    e["mount"] = {{"x", s.mount().x()}, {"y", s.mount().y()}, {"z", s.mount().z()}, {"yaw_deg", s.mount().yaw_deg()}};
    j["scanners"].push_back(e);
  }
  return j;
}

}  // namespace

v1::Config defaultConfig() {
  v1::Config c;
  auto* r = c.mutable_robot();
  r->set_name("作業ロボット（仮の形状）");
  r->set_height_mm(1500);
  for (auto [x, y] : {std::pair{700.0, 500.0}, {700.0, -500.0}, {-700.0, -500.0}, {-700.0, 500.0}}) {
    auto* p = r->add_footprint();
    p->set_x(x);
    p->set_y(y);
  }
  struct S {
    const char *id, *name;
    v1::Mount mount;
  };
  for (const S& s : {S{"front_left", "左前 UAM", mountOf(700, 500, 200, 45)}, S{"rear_right", "右後 UAM", mountOf(-700, -500, 200, -135)}}) {
    auto* sc = c.add_scanners();
    sc->set_id(s.id);
    sc->set_name(s.name);
    sc->set_mode("auto");
    sc->set_simulate("LPA");
    *sc->mutable_mount() = s.mount;
  }
  return c;
}

v1::Config loadConfig(const std::string& path) {
  auto text = readFile(path);
  if (!text) {
    v1::Config c = defaultConfig();
    saveConfig(path, c);
    return c;
  }
  try {
    return fromJson(json::parse(*text));
  } catch (const std::exception& e) {
    throw std::runtime_error(path + " を読み込めません: " + e.what());
  }
}

void saveConfig(const std::string& path, const v1::Config& cfg) { writeFileAtomic(path, toJson(cfg).dump(2)); }

}  // namespace uam
