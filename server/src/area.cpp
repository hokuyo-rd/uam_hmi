// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0

#include "uam_hmi/area.hpp"

#include <algorithm>
#include <cmath>
#include <cstdarg>
#include <cstdio>
#include <limits>
#include <set>
#include <stdexcept>

#include "nlohmann/json.hpp"
#include "uam_hmi/file_io.hpp"

namespace area {

namespace {

constexpr int kCenterStep = 540;
constexpr double kStepDeg = 0.25, kFovHalfDeg = 135.0, kPi = 3.14159265358979323846;
constexpr int kProtectionMax = 5000, kSpecialMin = 0xFFFC;

const std::map<std::string, Limit> kLimits = {
    {"UAM-05LP", {20000, 32, 2, 2}}, {"UAM-05LPA", {30000, 128, 2, 2}}, {"UAM-05LECA", {30000, 176, 5, 4}}};

double stepAngle(int i) { return (i - kCenterStep) * kStepDeg * kPi / 180; }

std::string format(const char* fmt, ...) {
  char buf[512];
  va_list ap;
  va_start(ap, fmt);
  std::vsnprintf(buf, sizeof buf, fmt, ap);
  va_end(ap);
  return buf;
}

std::vector<Point> rdp(const std::vector<Point>& pts, double tol) {
  if (pts.size() < 3) return pts;
  std::vector<bool> keep(pts.size(), false);
  keep.front() = keep.back() = true;
  auto segDist = [](const Point& p, const Point& a, const Point& b) {
    double dx = b.x - a.x, dy = b.y - a.y, l2 = dx * dx + dy * dy;
    if (l2 < 1e-12) return std::hypot(p.x - a.x, p.y - a.y);
    double t = std::max(0.0, std::min(1.0, ((p.x - a.x) * dx + (p.y - a.y) * dy) / l2));
    return std::hypot(p.x - a.x - t * dx, p.y - a.y - t * dy);
  };
  std::vector<std::pair<size_t, size_t>> stack{{0, pts.size() - 1}};
  while (!stack.empty()) {
    auto [i, j] = stack.back();
    stack.pop_back();
    double best = -1;
    size_t idx = 0;
    for (size_t k = i + 1; k < j; k++) {
      double d = segDist(pts[k], pts[i], pts[j]);
      if (d > best) best = d, idx = k;
    }
    if (best > tol) {
      keep[idx] = true;
      stack.push_back({i, idx});
      stack.push_back({idx, j});
    }
  }
  std::vector<Point> out;
  for (size_t k = 0; k < pts.size(); k++)
    if (keep[k]) out.push_back(pts[k]);
  return out;
}

std::vector<int> runsAtLeast(const std::vector<int>& steps, size_t n) {
  std::vector<int> out, run;
  for (int s : steps) {
    if (!run.empty() && s != run.back() + 1) {
      if (run.size() >= n) out.insert(out.end(), run.begin(), run.end());
      run.clear();
    }
    run.push_back(s);
  }
  if (run.size() >= n) out.insert(out.end(), run.begin(), run.end());
  return out;
}

}  // namespace

const std::vector<std::string> kKinds = {"protection1", "protection2", "warning1",    "warning2", "protection3",
                                         "protection4", "protection5", "warning3", "warning4"};

const Limit& limitOf(const std::string& model) {
  auto it = kLimits.find(model);
  return it == kLimits.end() ? kLimits.at("UAM-05LPA") : it->second;
}

bool knownModel(const std::string& model) { return kLimits.count(model) > 0; }

bool isProtection(const std::string& k) { return !k.empty() && k[0] == 'p'; }

std::vector<std::string> kindsFor(const std::string& model) {
  const Limit& l = limitOf(model);
  std::vector<std::string> out;
  for (const auto& k : kKinds)
    if (k.back() - '0' <= (isProtection(k) ? l.protection : l.warning)) out.push_back(k);
  return out;
}

std::string kindLabel(const std::string& k) { return (isProtection(k) ? "防護" : "警告") + k.substr(k.size() - 1); }

double r1(double v) { return std::round(v * 10) / 10; }

Point stepXY(int i, double d) {
  double a = stepAngle(i);
  return {d * std::cos(a), d * std::sin(a)};
}

bool validDistance(int d) { return d > 0 && d < kSpecialMin; }

bool pointInPolygon(double x, double y, const std::vector<Point>& poly) {
  bool inside = false;
  for (size_t i = 0, j = poly.size() - 1; i < poly.size(); j = i++) {
    const Point &p = poly[i], &q = poly[j];
    if ((p.y > y) != (q.y > y) && x < p.x + (y - p.y) * (q.x - p.x) / (q.y - p.y)) inside = !inside;
  }
  return inside;
}

std::vector<int> polygonToProfile(const std::vector<Point>& poly) {
  std::vector<int> out(kSteps, 0);
  if (poly.size() < 3) return out;
  const double tilt = 0.01 * kPi / 180;  // a ray exactly on a zone edge counts as inside (conservative)
  for (int i = 0; i < kSteps; i++) {
    double a = stepAngle(i);
    bool inside = false;
    for (double d : {0.0, -tilt, tilt}) inside = inside || pointInPolygon(std::cos(a + d), std::sin(a + d), poly);
    if (!inside) continue;
    double dx = std::cos(a), dy = std::sin(a), best = std::numeric_limits<double>::infinity();
    for (size_t k = 0; k < poly.size(); k++) {
      const Point &p = poly[k], &q = poly[(k + 1) % poly.size()];
      double ex = q.x - p.x, ey = q.y - p.y, den = dx * ey - dy * ex;
      if (std::fabs(den) < 1e-12) continue;
      double t = (p.x * ey - p.y * ex) / den, u = (p.x * dy - p.y * dx) / den;
      if (t > 1e-9 && u >= -1e-9 && u <= 1 + 1e-9) best = std::min(best, t);
    }
    if (std::isfinite(best)) out[i] = static_cast<int>(std::lround(best));
  }
  return out;
}

std::vector<Point> profileToPoints(const std::vector<int>& prof) {
  std::vector<Point> pts{{0, 0}};
  for (size_t i = 0; i < prof.size(); i++) {
    if (validDistance(prof[i])) {
      Point p = stepXY(static_cast<int>(i), prof[i]);
      pts.push_back({r1(p.x), r1(p.y)});
    } else if (pts.back() != Point{0, 0}) {
      pts.push_back({0, 0});  // gap in the zone -> return to origin
    }
  }
  if (pts.size() <= 2) return {};
  auto out = rdp(pts, 2);
  if (out.size() > 1 && out.back() == Point{0, 0}) out.pop_back();
  return out;
}

const std::vector<int>& Zone::profile() const {
  if (!prof_) prof_ = polygonToProfile(points);
  return *prof_;
}

const Area* Set::find(int number) const {
  for (const auto& a : areas)
    if (a.number == number) return &a;
  return nullptr;
}

void Set::sort() {
  std::stable_sort(areas.begin(), areas.end(), [](const Area& a, const Area& b) { return a.number < b.number; });
}

std::vector<const Area*> Set::selected(int only) const {
  std::vector<const Area*> out;
  for (const auto& a : areas)
    if (only == 0 || a.number == only) out.push_back(&a);
  return out;
}

Set parseJson(const std::string& text) {
  nlohmann::json j;
  try {
    j = nlohmann::json::parse(text);
  } catch (const std::exception&) {
    throw std::runtime_error("JSON の形式が正しくありません");
  }
  if (j.contains("format") && j["format"] != "uam-area/1")
    throw std::runtime_error("対応していない形式です: " + j["format"].dump());
  if (!j.contains("areas") || !j["areas"].is_array()) throw std::runtime_error("エリアが見つかりません");
  Set s;
  const auto& sensor = j.value("sensor", nlohmann::json::object());
  s.model = sensor.value("model", "UAM-05LPA");
  if (!knownModel(s.model)) s.model = "UAM-05LPA";
  const auto& m = sensor.value("mount", nlohmann::json::object());
  s.mount = {m.value("x", 0.0), m.value("y", 0.0), m.value("yaw_deg", 0.0)};
  int i = 0;
  for (const auto& ja : j["areas"]) {
    Area a;
    a.number = ja.value("number", 0);
    if (a.number == 0) a.number = i + 1;
    a.name = ja.value("name", "");
    if (ja.contains("zones") && ja["zones"].is_object()) {
      for (const auto& [k, z] : ja["zones"].items()) {
        if (std::find(kKinds.begin(), kKinds.end(), k) == kKinds.end() || !z.contains("points")) continue;
        Zone zone;
        for (const auto& p : z["points"])
          if (p.is_array() && p.size() >= 2) zone.points.push_back({p[0].get<double>(), p[1].get<double>()});
        a.zones[k] = zone;
      }
    }
    s.areas.push_back(a);
    i++;
  }
  s.sort();
  return s;
}

Set loadFile(const std::string& path) {
  auto text = uam::readFile(path);
  if (!text) throw std::runtime_error(path + " を開けません");
  return parseJson(*text);
}

std::string Set::toJson() const {
  nlohmann::ordered_json j;
  j["format"] = "uam-area/1";
  j["sensor"] = {{"model", model}, {"mount", {{"x", mount.x}, {"y", mount.y}, {"yaw_deg", mount.yawDeg}}}};
  j["areas"] = nlohmann::ordered_json::array();
  for (const auto& a : areas) {
    nlohmann::ordered_json ja{{"number", a.number}, {"name", a.name}, {"zones", nlohmann::ordered_json::object()}};
    for (const auto& k : kKinds) {
      auto it = a.zones.find(k);
      if (it == a.zones.end()) continue;
      auto pts = nlohmann::ordered_json::array();
      for (const auto& p : it->second.points) pts.push_back({r1(p.x), r1(p.y)});
      ja["zones"][k] = {{"points", pts}};
    }
    j["areas"].push_back(ja);
  }
  return j.dump(1);
}

void Set::saveFile(const std::string& path) const { uam::writeFileAtomic(path, toJson()); }

std::map<std::string, std::vector<int>> intrusions(const std::vector<int>& distances, const Area& a, int minRun) {
  std::map<std::string, std::vector<int>> out;
  for (const auto& [k, z] : a.zones) {
    const auto& prof = z.profile();
    std::vector<int> hits;
    for (size_t i = 0; i < distances.size() && i < prof.size(); i++)
      if (validDistance(distances[i]) && prof[i] > 0 && distances[i] <= prof[i]) hits.push_back(static_cast<int>(i));
    hits = runsAtLeast(hits, minRun);
    if (!hits.empty()) out[k] = hits;
  }
  return out;
}

std::string operatingMode(const std::vector<const Area*>& areas) {
  bool p2 = false, w = false;
  for (const Area* a : areas)
    for (const auto& kv : a->zones) {
      p2 = p2 || kv.first == "protection2";
      w = w || kv.first[0] == 'w';
    }
  if (p2 && w) return "mixed";
  if (p2) return "dual";
  if (w) return "warning";
  return "protection-only";
}

std::vector<std::string> projectDesignerSettings(const std::vector<const Area*>& areas) {
  int top = 1;
  for (const Area* a : areas) top = std::max(top, a->number);
  static const std::map<std::string, std::string> mode = {
      {"warning", "動作モード：防護領域1＋警告領域1,2"},
      {"dual", "動作モード：防護領域1,2"},
      {"protection-only", "動作モード：どちらでも可（防護領域1のみ使用）"},
      {"mixed", "動作モード：設定できません（防護領域2と警告領域が混在）"},
  };
  std::vector<std::string> out{mode.at(operatingMode(areas)), format("エリア数：%d 以上", top)};
  if (top > 32) out.push_back("エリア入力モード：固定入力（33 エリア以上）");
  return out;
}

std::vector<Issue> Set::validate() const {
  std::vector<Issue> out;
  auto bad = [&](const std::string& t) { out.push_back({"bad", t}); };
  const Limit& lim = limitOf(model);
  if (model != "UAM-05LECA" && operatingMode(selected(0)) == "mixed")
    bad("動作モードはスキャナ全体で共通です。防護2を使うエリアと警告ゾーンを使うエリアは、1台のスキャナに混在できません");
  if (static_cast<int>(areas.size()) > lim.areas)
    bad(format("エリア数 %d は %s の上限 %d を超えています", static_cast<int>(areas.size()), model.c_str(), lim.areas));
  auto allowed = kindsFor(model);
  std::set<int> seen;
  for (const auto& a : areas) {
    if (!seen.insert(a.number).second) bad(format("エリア番号 %d が重複しています", a.number));
    if (a.number < 1 || a.number > lim.areas) bad(format("エリア %d：番号が 1〜%d の範囲外です", a.number, lim.areas));
    if (!a.zones.count("protection1")) bad(format("エリア %d：防護1がありません", a.number));
    for (const auto& k : kKinds) {
      auto it = a.zones.find(k);
      if (it == a.zones.end()) continue;
      const auto& pts = it->second.points;
      const std::string nm = kindLabel(k);
      if (std::find(allowed.begin(), allowed.end(), k) == allowed.end())
        bad(format("エリア %d %s：このゾーンは %s にはありません", a.number, nm.c_str(), model.c_str()));
      if (pts.size() < 3) {
        bad(format("エリア %d %s：頂点が 3 個未満です", a.number, nm.c_str()));
        continue;
      }
      double max = isProtection(k) ? kProtectionMax : lim.warningMax, far = 0;
      bool blind = false;
      for (const auto& p : pts) {
        double r = std::hypot(p.x, p.y);
        far = std::max(far, r);
        blind = blind || (r > 1 && std::fabs(std::atan2(p.y, p.x) * 180 / kPi) > kFovHalfDeg + 0.01);
      }
      if (far > max + 0.5) bad(format("エリア %d %s：%.0f mm まで届いています（上限 %.0f mm）", a.number, nm.c_str(), far, max));
      if (blind) bad(format("エリア %d %s：スキャナ後方 90° の死角に頂点があります", a.number, nm.c_str()));
      bool contains = false;
      for (double d = -kFovHalfDeg; d <= kFovHalfDeg && !contains; d += 5)
        contains = pointInPolygon(std::cos(d * kPi / 180), std::sin(d * kPi / 180), pts);
      if (!contains) bad(format("エリア %d %s：ゾーンがスキャナの原点を含んでいません", a.number, nm.c_str()));
    }
    auto p1 = a.zones.find("protection1"), w1 = a.zones.find("warning1");
    if (p1 != a.zones.end() && w1 != a.zones.end()) {
      for (const auto& p : p1->second.points) {
        if (std::hypot(p.x, p.y) > 1 && !pointInPolygon(p.x * 0.999, p.y * 0.999, w1->second.points)) {
          out.push_back({"info", format("エリア %d：防護1が警告1の外にはみ出しています（方向によっては警告なしで停止します）", a.number)});
          break;
        }
      }
    }
  }
  return out;
}

}  // namespace area
