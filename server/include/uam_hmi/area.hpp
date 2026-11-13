// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0
// Safety-area model: the "uam-area/1" file format, validation, polygon <-> 1081-step profile
// conversion and the intrusion check used for display.
//
// Coordinates are millimetres in the sensor frame: origin at the optical centre, +x forward,
// +y left, step i at angle (i - 540) * 0.25 deg.
//
// For visualisation and planning only. NOT a safety function: the certified zones are the ones
// written to the scanner with UAM Project Designer.
#pragma once

#include <map>
#include <optional>
#include <string>
#include <vector>

namespace area {

constexpr int kSteps = 1081;

struct Limit {
  int warningMax, areas, protection, warning;
};
const Limit& limitOf(const std::string& model);
bool knownModel(const std::string& model);

extern const std::vector<std::string> kKinds;  // every zone kind, in display order
std::vector<std::string> kindsFor(const std::string& model);
std::string kindLabel(const std::string& kind);  // "protection1" -> "防護1"
bool isProtection(const std::string& kind);

struct Point {
  double x = 0, y = 0;
  bool operator==(const Point& o) const { return x == o.x && y == o.y; }
  bool operator!=(const Point& o) const { return !(*this == o); }
};

struct Zone {
  std::vector<Point> points;
  const std::vector<int>& profile() const;  // rasterised boundary, cached

 private:
  mutable std::optional<std::vector<int>> prof_;
};

struct Area {
  int number = 1;
  std::string name;
  std::map<std::string, Zone> zones;
  int xmlIndex = -1;  // position in the opened XML, -1 if new
};

struct Mount {
  double x = 0, y = 0, yawDeg = 0;
};

struct Set {
  std::string model = "UAM-05LPA";
  Mount mount;
  std::vector<Area> areas;

  const Area* find(int number) const;
  void sort();
  std::vector<const Area*> selected(int only) const;  // all areas, or the one numbered only
  std::string toJson() const;
  void saveFile(const std::string& path) const;  // via a temporary file
  std::vector<struct Issue> validate() const;
};

Set parseJson(const std::string& text);  // throws std::runtime_error with a Japanese message
Set loadFile(const std::string& path);

struct Issue {
  std::string level;  // "bad" or "info"
  std::string text;
};

Point stepXY(int step, double dist);
bool validDistance(int d);
bool pointInPolygon(double x, double y, const std::vector<Point>& poly);
std::vector<int> polygonToProfile(const std::vector<Point>& poly);
// Polygon closing through the scanner, simplified with a 2 mm tolerance.
std::vector<Point> profileToPoints(const std::vector<int>& prof);
double r1(double v);

// Steps inside each zone. minRun filters isolated hits, a rough stand-in for the scanner's minimum
// detection width; the scanner's own state is authoritative.
std::map<std::string, std::vector<int>> intrusions(const std::vector<int>& distances, const Area& a, int minRun);

// "warning", "dual", "mixed" (invalid on LP/LPA) or "protection-only".
std::string operatingMode(const std::vector<const Area*>& areas);
std::vector<std::string> projectDesignerSettings(const std::vector<const Area*>& areas);

}  // namespace area
