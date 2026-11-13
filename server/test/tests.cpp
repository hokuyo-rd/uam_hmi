// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0
// Tests without a framework, so they build the same with or without ROS.
#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <fstream>
#include <functional>
#include <map>
#include <optional>
#include <sstream>
#include <string>
#include <vector>

#include "pugixml.hpp"
#include "uam_hmi/area.hpp"
#include "uam_hmi/grpc_web.hpp"
#include "uam_hmi/model.hpp"
#include "uam_hmi/pdxml.hpp"
#include "uam_hmi/protocol.hpp"

namespace {

int g_failures = 0;

#define CHECK(cond)                                                    \
  do {                                                                 \
    if (!(cond)) {                                                     \
      std::printf("  FAILED %s:%d: %s\n", __FILE__, __LINE__, #cond); \
      g_failures++;                                                    \
    }                                                                  \
  } while (0)

std::string hex4(int v) {
  char b[8];
  std::snprintf(b, sizeof b, "%04X", v);
  return b;
}

std::string repeat(const std::string& s, int n) {
  std::string out;
  for (int i = 0; i < n; i++) out += s;
  return out;
}

void frameRoundTrip() {
  std::string raw = uam::buildFrame("VR0000OK");
  auto f = uam::parseFrame(raw);
  CHECK(f.header == "VR" && f.sub == "00" && f.body == "00OK");
  raw[6] ^= 1;
  bool threw = false;
  try {
    uam::parseFrame(raw);
  } catch (const uam::Error&) {
    threw = true;
  }
  CHECK(threw);
}

void parseLpa() {
  std::string blk = std::string("0") + "02" + "0" + "00" + "0" + "11" + "01" + "00" + "00" + "0000" + "0000" + "00000064" + "0" + "1" + "0" +
                    "0000" + "0" + hex4(10) + hex4(20) + "FFFFFFFF" + "FFFFFFFF" + hex4(30) + hex4(40);
  CHECK(blk.size() == 71);
  auto s = uam::parseScan(blk + repeat("03E8", uam::kSteps));
  CHECK(s.kind == "LPA" && s.areaNumber == 3);
  CHECK(s.protection[0] && !s.protection[1] && !s.warning[0] && s.warning[1]);
  CHECK(s.timestamp == 100 && s.contamination && s.distances[1080] == 1000);
  CHECK(s.protectionSteps[0] && s.protectionSteps[0]->start == 10 && !s.protectionSteps[1]);
  CHECK(s.warningSteps[1] && s.warningSteps[1]->end == 40);
}

void grpcWebFraming() {
  std::string payload;
  CHECK(uam::grpcWebPayload(uam::grpcWebFrame("abc"), &payload) && payload == "abc");
  CHECK(!uam::grpcWebPayload(uam::grpcWebTrailer(0, ""), &payload));
  CHECK(uam::percentEncode("a b%") == "a b%25");
  CHECK(uam::percentEncode("防") == "%E9%98%B2");
}

void profileRoundTrip() {
  std::vector<area::Point> sq{{0, -450}, {1000, -450}, {1000, 450}, {0, 450}};
  auto prof = area::polygonToProfile(sq);
  CHECK(prof[540] == 1000);
  CHECK(prof[0] == 0);  // straight back: outside the zone
  auto pts = area::profileToPoints(prof);
  CHECK(pts.size() >= 4 && pts.size() < 20);
}

std::string readSample() {
  std::ifstream f(UAM_SAMPLE_XML, std::ios::binary);
  if (!f) return "";
  std::stringstream ss;
  ss << f.rdbuf();
  std::string s = ss.str();
  // a richer export: response times, a non-normal area and an unknown element
  for (size_t p = 0; (p = s.find("<Region Type=\"Protection1\">", p)) != std::string::npos; p += 10)
    s.insert(p + 27, "<OnDelay>9</OnDelay><OffDelay>2</OffDelay>");
  s.replace(s.find("  </Areas>"), 10, "    <Area Type=\"SpecialArea\" Id=\"99\"><AreaComment>KEEPME</AreaComment></Area>\n  </Areas>\n  <Extra>keep</Extra>");
  return s;
}

std::map<std::string, std::string> regionPoints(const std::string& xml) {
  pugi::xml_document d;
  d.load_string(xml.c_str());
  std::map<std::string, std::string> out;
  for (auto r : d.select_nodes("//Region"))
    out[std::string(r.node().parent().parent().attribute("Id").value()) + "/" + r.node().attribute("Type").value()] =
        r.node().child("Points").text().get();
  return out;
}

void xmlUnchanged(const std::string& src) {
  auto s = area::parseXml(src, "UAM-05LPA");
  auto r = area::exportXml(s, src, 0, std::nullopt);
  CHECK(!r.blocked);
  CHECK(r.xml.find("KEEPME") != std::string::npos && r.xml.find("<Extra>keep</Extra>") != std::string::npos);
  CHECK(regionPoints(r.xml) == regionPoints(src));
  CHECK(r.xml.rfind("<?xml", 0) == 0);
  CHECK(r.xml == src);  // byte for byte, including the line break after the declaration
}

void xmlEditOnlyAffected(const std::string& src) {
  auto s = area::parseXml(src, "UAM-05LPA");
  auto& z = s.areas[0].zones["protection1"].points;
  size_t far = 0;
  for (size_t i = 0; i < z.size(); i++)
    if (z[i].x > z[far].x) far = i;
  z[far].x += 100;
  auto r = area::exportXml(s, src, 0, std::nullopt);
  CHECK(r.notes.size() == 1);
  auto a = regionPoints(src), b = regionPoints(r.xml);
  for (const auto& [k, v] : a) CHECK((k == "1/Protection1") != (v == b[k]));
  CHECK(r.xml.find("<OnDelay>9</OnDelay>") != std::string::npos);
}

void xmlStructural(const std::string& src) {
  auto s = area::parseXml(src, "UAM-05LPA");
  s.areas.erase(s.areas.begin());  // delete area 1
  auto at = [&](int n) -> area::Area& {
    for (auto& a : s.areas)
      if (a.number == n) return a;
    return s.areas.front();
  };
  at(2).number = 20;
  at(3).name = "RENAMED";
  at(4).zones.erase("warning1");
  at(5).zones["warning2"].points = {{0, -500}, {2000, -500}, {2000, 500}, {0, 500}};
  area::Area n;
  n.number = 6;
  n.name = "new one";
  n.zones["protection1"].points = {{0, -450}, {1000, -450}, {1000, 450}, {0, 450}};
  s.areas.push_back(n);
  auto r = area::exportXml(s, src, 0, std::nullopt);
  auto re = area::parseXml(r.xml, "UAM-05LPA");
  std::vector<int> nums;
  for (const auto& a : re.areas) nums.push_back(a.number);
  CHECK((nums == std::vector<int>{3, 4, 5, 6, 20}));
  CHECK(re.find(3)->name == "RENAMED" && re.find(6)->name == "NEWONE");
  CHECK(!re.find(4)->zones.count("warning1") && re.find(5)->zones.count("warning2"));
  CHECK(r.xml.find("KEEPME") != std::string::npos);
}

void xmlMixedBlocked() {
  area::Set s;
  area::Area a;
  a.zones["protection2"].points = {{0, -450}, {1000, -450}, {1000, 450}, {0, 450}};
  a.zones["warning1"].points = a.zones["protection2"].points;
  s.areas.push_back(a);
  CHECK(area::exportXml(s, "", 0, std::nullopt).blocked);
}

void jsonRoundTrip() {
  area::Set s;
  area::Area a;
  a.number = 2;
  a.name = "日本語";
  a.zones["protection1"].points = {{0, -450}, {1000.04, -450}, {1000, 450}, {0, 450}};
  s.areas.push_back(a);
  auto back = area::parseJson(s.toJson());
  CHECK(back.areas.size() == 1 && back.areas[0].name == "日本語" && back.areas[0].zones.at("protection1").points[1].x == 1000);
}

}  // namespace

// Set UAM_TEST_STEP to a STEP file to check the tessellation (skipped otherwise).
// A fine grid of quads (20000 triangles) must come down to the budget, keeping colours and
// the overall size.
void meshSimplify() {
  uam::MeshData m;
  const int n = 100;
  for (int i = 0; i < n; i++)
    for (int j = 0; j < n; j++) {
      const float x0 = i * 10.0f, y0 = j * 10.0f, x1 = x0 + 10, y1 = y0 + 10;
      for (float v : {x0, y0, 0.0f, x1, y0, 0.0f, x1, y1, 0.0f, x0, y0, 0.0f, x1, y1, 0.0f, x0, y1, 0.0f}) m.positions.push_back(v);
      for (int k = 0; k < 2; k++) m.colors.insert(m.colors.end(), {10, 20, 30});
    }
  uam::simplifyMesh(m, 1000);
  CHECK(m.triangles() > 100 && m.triangles() <= 1000);
  CHECK(m.positions.size() == m.triangles() * 9 && m.colors[0] == 10 && m.colors[2] == 30);
  float hi = 0;
  for (size_t i = 0; i < m.positions.size(); i += 3) hi = std::max(hi, m.positions[i]);
  CHECK(hi > 900);  // still spans the grid
  uam::MeshData small = m;
  uam::simplifyMesh(small, 100000);  // under the budget: untouched
  CHECK(small.positions == m.positions);
}

void stepModel() {
  const char* path = std::getenv("UAM_TEST_STEP");
  if (!uam::stepSupported() || !path) {
    std::printf("  skipped (%s)\n", uam::stepSupported() ? "UAM_TEST_STEP not set" : "built without OpenCASCADE");
    return;
  }
  auto m = uam::tessellateStep(path, 8000);
  std::printf("  %zu triangles\n", m.triangles());
  CHECK(m.triangles() > 100);
  CHECK(m.positions.size() == m.triangles() * 9);
  float lo = 1e9f, hi = -1e9f;
  for (float v : m.positions) lo = std::min(lo, v), hi = std::max(hi, v);
  std::printf("  coordinates %.1f .. %.1f mm\n", lo, hi);
  std::map<int, size_t> colors;
  for (size_t i = 0; i + 2 < m.colors.size(); i += 3) colors[m.colors[i] << 16 | m.colors[i + 1] << 8 | m.colors[i + 2]]++;
  std::printf("  %zu colours:", colors.size());
  for (const auto& [c, n] : colors) std::printf(" #%06X(%zu)", c, n);
  std::printf("\n");
  CHECK(hi - lo > 10 && hi - lo < 10000);  // a scanner-sized part, in mm
}

int main() {
  const std::vector<std::pair<const char*, std::function<void()>>> tests = {
      {"meshSimplify", meshSimplify}, {"stepModel", stepModel},
      {"frameRoundTrip", frameRoundTrip}, {"parseLpa", parseLpa},       {"grpcWebFraming", grpcWebFraming},
      {"profileRoundTrip", profileRoundTrip}, {"xmlMixedBlocked", xmlMixedBlocked}, {"jsonRoundTrip", jsonRoundTrip},
  };
  for (const auto& [name, fn] : tests) {
    std::printf("%s\n", name);
    fn();
  }
  std::string src = readSample();
  if (src.empty()) {
    std::printf("sample XML not found (%s): XML tests skipped\n", UAM_SAMPLE_XML);
  } else {
    std::printf("xml tests\n");
    xmlUnchanged(src);
    xmlEditOnlyAffected(src);
    xmlStructural(src);
  }
  std::printf(g_failures ? "%d FAILED\n" : "all passed\n", g_failures);
  return g_failures ? 1 : 0;
}
