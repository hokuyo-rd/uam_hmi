// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0

#include "uam_hmi/pdxml.hpp"

#include <algorithm>
#include <cctype>
#include <cmath>
#include <cstdlib>
#include <map>
#include <set>
#include <sstream>
#include <stdexcept>

#include "pugixml.hpp"

namespace area {

namespace {

const char* kEmptyXml =
    "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<UAMProjectDesigner>\n  <Areas>\n  </Areas>\n</UAMProjectDesigner>\n";
const std::map<std::string, std::string> kPdNames = {
    {"protection1", "Protection1"}, {"protection2", "Protection2"}, {"warning1", "Warning1"}, {"warning2", "Warning2"}};
const std::vector<std::string> kPdOrder = {"warning1", "warning2", "protection2", "protection1"};
const std::map<int, int> kPdWidth = {{30, 0}, {50, 1}, {70, 2}, {150, 3}, {40, 4}};
constexpr int kPdMinDistance = 90;
constexpr unsigned kParse = pugi::parse_full | pugi::parse_ws_pcdata;
constexpr double kPi = 3.14159265358979323846;

struct XmlZone {
  std::vector<Point> points;
  std::vector<int> prof;  // raw values from the file
};

struct XmlArea {
  int number = 0;
  std::string name;
  size_t index = 0;
  std::map<std::string, XmlZone> zones;
};

std::string pdKind(const std::string& type) {
  for (const auto& [k, v] : kPdNames)
    if (v == type) return k;
  return "";
}

std::vector<pugi::xml_node> allAreas(const pugi::xml_document& doc) {
  std::vector<pugi::xml_node> out;
  for (const auto& x : doc.select_nodes("//Area")) out.push_back(x.node());
  return out;
}

std::vector<pugi::xml_node> regionsOf(pugi::xml_node n) {
  std::vector<pugi::xml_node> out;
  for (const auto& x : n.select_nodes(".//Region")) out.push_back(x.node());
  return out;
}

std::vector<XmlArea> readAreas(const std::vector<pugi::xml_node>& nodes) {
  std::vector<XmlArea> out;
  for (size_t i = 0; i < nodes.size(); i++) {
    pugi::xml_node node = nodes[i];
    if (std::string(node.attribute("Type").value()) != "NormalArea") continue;
    XmlArea a;
    a.index = i;
    a.number = node.attribute("Id").as_int();
    a.name = node.child("AreaComment").text().get();
    for (pugi::xml_node r : regionsOf(node)) {
      std::string k = pdKind(r.attribute("Type").value());
      if (k.empty()) continue;
      std::vector<int> prof(kSteps, 0);
      std::stringstream ss(r.child("Points").text().get());
      std::string v;
      bool any = false;
      for (int j = 0; j < kSteps && std::getline(ss, v, ','); j++) {
        prof[j] = std::atoi(v.c_str());
        any = any || prof[j] > 0;
      }
      if (any) a.zones[k] = XmlZone{profileToPoints(prof), prof};
    }
    if (!a.zones.empty()) out.push_back(std::move(a));
  }
  return out;
}

void load(pugi::xml_document& doc, const std::string& text) {
  if (!doc.load_buffer(text.data(), text.size(), kParse, pugi::encoding_utf8)) throw std::runtime_error("XML の形式が正しくありません");
}

std::string pdComment(const std::string& name, int n) {
  const std::string fallback = "AREA" + std::to_string(n);
  std::string text;
  for (unsigned char c : name) {
    if (c > 127) return fallback;
    if (c >= 'a' && c <= 'z') c = static_cast<unsigned char>(c - 32);
    if ((c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9')) text += static_cast<char>(c);
  }
  if (text.empty()) return fallback;
  return text.substr(0, 64);
}

std::string join(const std::vector<int>& v) {
  std::string out;
  for (size_t i = 0; i < v.size(); i++) {
    if (i) out += ',';
    out += std::to_string(v[i]);
  }
  return out;
}

std::string vertexSteps(const std::vector<Point>& poly) {
  std::set<int> steps;
  for (const auto& p : poly) {
    if (std::hypot(p.x, p.y) < 1) continue;
    int st = static_cast<int>(std::lround(std::atan2(p.y, p.x) * 180 / kPi / 0.25 + 540));
    if (st >= 0 && st < kSteps) steps.insert(st);
  }
  return join(std::vector<int>(steps.begin(), steps.end()));
}

struct Profile {
  std::vector<int> prof;
  int changed = 0;
  bool near = false;
};

// Steps the edit did not touch keep their original value from the XML.
Profile zoneProfile(const Zone& z, const XmlZone* base) {
  const auto after = polygonToProfile(z.points);
  std::vector<int> before;
  if (base) before = polygonToProfile(base->points);
  Profile out;
  out.prof.assign(kSteps, 0);
  for (int i = 0; i < kSteps; i++) {
    if (base && after[i] == before[i]) {
      out.prof[i] = base->prof[i];
      continue;
    }
    out.changed++;
    out.near = out.near || (after[i] > 0 && after[i] < kPdMinDistance);
    if (after[i] >= kPdMinDistance) out.prof[i] = after[i];
  }
  return out;
}

std::string regionXml(const std::string& k, const Zone& z, const std::string& model, const std::optional<Option>& opt) {
  std::string s = "<Region Type=\"" + kPdNames.at(k) + "\">\n";
  if (opt && isProtection(k)) {
    s += "          <OnDelay>" + std::to_string(static_cast<int>(std::lround(opt->onDelayMs / 30.0))) + "</OnDelay>\n";
    s += "          <OffDelay>" + std::to_string(static_cast<int>(std::lround(opt->offDelayMs / 30.0))) + "</OffDelay>\n";
    if (model != "UAM-05LP") {
      auto it = kPdWidth.find(opt->minWidthMm);
      s += "          <MinDetectionWidth>" + std::to_string(it == kPdWidth.end() ? 2 : it->second) + "</MinDetectionWidth>\n";
    }
  }
  s += "          <Points>" + join(zoneProfile(z, nullptr).prof) + "</Points>\n";
  s += "          <Vertices>" + vertexSteps(z.points) + "</Vertices>\n        </Region>";
  return s;
}

std::string areaXml(const Area& a, const std::string& model, const std::optional<Option>& opt) {
  std::string s = "<Area Type=\"NormalArea\" Id=\"" + std::to_string(a.number) + "\">\n      <AreaComment>" + pdComment(a.name, a.number) +
                  "</AreaComment>\n      <ScanSkipCount>0</ScanSkipCount>\n      <Regions>\n";
  for (const auto& k : kPdOrder) {
    auto it = a.zones.find(k);
    if (it != a.zones.end()) s += "        " + regionXml(k, it->second, model, opt) + "\n";
  }
  return s + "      </Regions>\n    </Area>";
}

bool isWhitespace(pugi::xml_node n) {
  if (n.type() != pugi::node_pcdata) return false;
  for (const char* c = n.value(); *c; c++)
    if (!std::isspace(static_cast<unsigned char>(*c))) return false;
  return true;
}

void removeNode(pugi::xml_node n) {
  pugi::xml_node parent = n.parent(), prev = n.previous_sibling();
  if (isWhitespace(prev)) parent.remove_child(prev);
  parent.remove_child(n);
}

void addText(pugi::xml_node parent, pugi::xml_node before, const char* text) {
  pugi::xml_node t = before ? parent.insert_child_before(pugi::node_pcdata, before) : parent.append_child(pugi::node_pcdata);
  t.set_value(text);
}

// Parses s and copies its root element in front of `before` (or at the end).
pugi::xml_node insertParsed(pugi::xml_node parent, pugi::xml_node before, const std::string& s) {
  pugi::xml_document frag;
  load(frag, s);
  return before ? parent.insert_copy_before(frag.document_element(), before) : parent.append_copy(frag.document_element());
}

void setChildText(pugi::xml_node r, const char* tag, const std::string& text) {
  pugi::xml_node el = r.child(tag);
  if (!el) el = r.append_child(tag);
  el.text().set(text.c_str());
}

}  // namespace

Set parseXml(const std::string& text, const std::string& model) {
  pugi::xml_document doc;
  load(doc, text);
  auto loaded = readAreas(allAreas(doc));
  if (loaded.empty()) throw std::runtime_error("エリアが見つかりません");
  Set s;
  s.model = knownModel(model) ? model : "UAM-05LPA";
  for (auto& b : loaded) {
    Area a;
    a.number = b.number;
    a.name = b.name;
    a.xmlIndex = static_cast<int>(b.index);
    for (auto& [k, z] : b.zones) a.zones[k].points = z.points;
    s.areas.push_back(std::move(a));
  }
  s.sort();
  return s;
}

XmlResult exportXml(const Set& s, const std::string& source, int only, const std::optional<Option>& opt) {
  XmlResult res;
  auto& notes = res.notes;
  if (s.model != "UAM-05LECA" && operatingMode(s.selected(only)) == "mixed") {
    res.blocked = true;
    notes.push_back("出力していません：防護2と警告ゾーンが混在しており、Project Designer が受け付けません");
    return res;
  }
  pugi::xml_document doc;
  load(doc, source.empty() ? std::string(kEmptyXml) : source);
  const auto nodes = allAreas(doc);
  const auto loaded = readAreas(nodes);
  pugi::xml_node areasEl = doc.select_node("//Areas").node();
  if (!areasEl) throw std::runtime_error("XML に Areas 要素がありません");

  std::map<int, const XmlArea*> byIndex;
  for (const auto& b : loaded) byIndex[static_cast<int>(b.index)] = &b;
  std::set<int> current;
  for (const auto& a : s.areas) current.insert(a.xmlIndex);
  for (const auto& b : loaded) {
    if (!current.count(static_cast<int>(b.index))) {
      removeNode(nodes[b.index]);
      notes.push_back("エリア " + std::to_string(b.number) + "：削除しました");
    }
  }

  std::map<const Area*, pugi::xml_node> nodeOf;
  bool reorder = false, created = false;
  for (const auto& a : s.areas) {
    auto bit = byIndex.find(a.xmlIndex);
    const XmlArea* b = bit == byIndex.end() ? nullptr : bit->second;
    const std::string label = "エリア " + std::to_string(a.number), comment = pdComment(a.name, a.number);
    if (!b) {
      nodeOf[&a] = insertParsed(areasEl, pugi::xml_node(), areaXml(a, s.model, opt));
      reorder = created = true;
      if (comment != a.name) notes.push_back(label + "：コメントは「" + comment + "」で出力します（英大文字と数字のみ）");
      continue;
    }
    pugi::xml_node node = nodes[b->index];
    nodeOf[&a] = node;
    if (a.number != b->number) {
      node.attribute("Id").set_value(a.number);
      reorder = true;
      notes.push_back("エリア " + std::to_string(b->number) + "：番号を " + std::to_string(a.number) + " に変更しました");
    }
    if (a.name != b->name) {
      pugi::xml_node c = node.child("AreaComment");
      if (!c) c = node.prepend_child("AreaComment");
      c.text().set(comment.c_str());
      notes.push_back(label + "：コメントを「" + comment + "」に変更しました");
    }
    auto regionOf = [&](const std::string& k) {
      for (pugi::xml_node r : regionsOf(node))
        if (kPdNames.at(k) == r.attribute("Type").value()) return r;
      return pugi::xml_node();
    };
    for (const auto& k : kPdOrder) {
      if (b->zones.count(k) && !a.zones.count(k)) {
        removeNode(regionOf(k));
        notes.push_back(label + " " + kindLabel(k) + "：削除しました");
      }
    }
    for (size_t oi = 0; oi < kPdOrder.size(); oi++) {
      const std::string& k = kPdOrder[oi];
      auto zit = a.zones.find(k);
      if (zit == a.zones.end()) continue;
      auto bz = b->zones.find(k);
      const XmlZone* base = bz == b->zones.end() ? nullptr : &bz->second;
      if (base && zit->second.points == base->points) continue;
      pugi::xml_node r = regionOf(k);
      if (!r) {
        pugi::xml_node parent = node.child("Regions"), later;
        for (size_t j = oi + 1; j < kPdOrder.size() && !later; j++) later = regionOf(kPdOrder[j]);
        if (later) {
          insertParsed(parent, later, regionXml(k, zit->second, s.model, opt));
          addText(parent, later, "\n        ");
        } else {
          pugi::xml_node end = isWhitespace(parent.last_child()) ? parent.last_child() : pugi::xml_node();
          addText(parent, end, "\n        ");
          insertParsed(parent, end, regionXml(k, zit->second, s.model, opt));
        }
        created = true;
        notes.push_back(label + " " + kindLabel(k) + "：追加しました");
        continue;
      }
      Profile p = zoneProfile(zit->second, base);
      setChildText(r, "Points", join(p.prof));
      setChildText(r, "Vertices", vertexSteps(zit->second.points));
      notes.push_back(label + " " + kindLabel(k) + "：" + std::to_string(p.changed) + " ステップを更新しました");
    }
  }

  for (const auto& a : s.areas) {
    auto bit = byIndex.find(a.xmlIndex);
    const XmlArea* b = bit == byIndex.end() ? nullptr : bit->second;
    for (const auto& k : kKinds) {
      auto zit = a.zones.find(k);
      if (zit == a.zones.end()) continue;
      const std::string label = "エリア " + std::to_string(a.number) + " " + kindLabel(k);
      if (!kPdNames.count(k)) {
        notes.push_back(label + "：XML 形式に定義がないため出力しません");
        continue;
      }
      const XmlZone* base = nullptr;
      if (b && b->zones.count(k)) base = &b->zones.at(k);
      if (base && zit->second.points == base->points) continue;
      if (zoneProfile(zit->second, base).near) notes.push_back(label + "：90 mm 未満のステップは 0 になります（XML 形式の規定）");
    }
  }

  if (only != 0)
    for (const auto& a : s.areas)
      if (a.number != only) removeNode(nodeOf[&a]);

  if (reorder) {
    std::vector<pugi::xml_node> list;
    for (pugi::xml_node c : areasEl.children())
      if (c.type() == pugi::node_element) list.push_back(c);
    std::stable_sort(list.begin(), list.end(),
                     [](pugi::xml_node x, pugi::xml_node y) { return x.attribute("Id").as_int() < y.attribute("Id").as_int(); });
    for (pugi::xml_node c = areasEl.first_child(); c;) {
      pugi::xml_node next = c.next_sibling();
      if (isWhitespace(c)) areasEl.remove_child(c);
      c = next;
    }
    for (pugi::xml_node n : list) {
      addText(areasEl, pugi::xml_node(), "\n    ");
      areasEl.append_move(n);
    }
    addText(areasEl, pugi::xml_node(), "\n  ");
  }

  if (created && !opt) notes.push_back("新しいゾーンには応答時間と最小検出幅が入っていません。Project Designer の確認画面で確かめてください");
  if (notes.empty()) notes.push_back(source.empty() ? "エリアがありません" : "修正はありません。元の内容のまま出力しました");

  std::ostringstream os;
  doc.save(os, "", pugi::format_raw | pugi::format_no_declaration, pugi::encoding_utf8);
  res.xml = os.str();
  // format_raw writes the parsed declaration node as-is; add one only when the file had none
  if (res.xml.rfind("<?xml", 0) != 0) {
    res.xml = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" + res.xml;
  } else {
    // ...but not the line break after it, which is outside any element: copy the source's own.
    const size_t s = source.find("?>"), o = res.xml.find("?>");
    if (s != std::string::npos && o != std::string::npos) {
      const size_t e = source.find_first_not_of(" \t\r\n", s + 2);
      const size_t r = res.xml.find_first_not_of(" \t\r\n", o + 2);
      if (e != std::string::npos && r == o + 2) res.xml.insert(o + 2, source, s + 2, e - (s + 2));
    } else if (s == std::string::npos && o != std::string::npos && res.xml.compare(o + 2, 1, "<") == 0) {
      res.xml.insert(o + 2, "\n");  // a new file: the template's declaration
    }
  }
  // Same for whatever followed the root element (usually the file's final line break).
  const size_t tail = source.find_last_not_of(" \t\r\n");
  if (tail != std::string::npos && res.xml.find_last_not_of(" \t\r\n") == res.xml.size() - 1) res.xml += source.substr(tail + 1);
  return res;
}

}  // namespace area
