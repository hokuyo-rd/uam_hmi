// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0

#include "uam_hmi/service.hpp"

#include <algorithm>
#include <chrono>
#include <cstdio>
#include <optional>
#include <set>

#include "uam_hmi/config.hpp"
#include "uam_hmi/convert.hpp"
#include "uam_hmi/diagnose.hpp"
#include "uam_hmi/file_io.hpp"
#include "uam_hmi/model.hpp"
#include "uam_hmi/pdxml.hpp"
#include "uam_hmi/sim.hpp"

namespace uam {

namespace {

// Triangle budgets: a panel browser draws every triangle of the 3D view.
size_t maxTriangles(const std::string& target) { return target == "robot" ? 40000 : 8000; }

void checkTarget(const std::string& target) {
  if (target != "robot" && target != "scanner") throw RpcError(Code::kInvalidArgument, "target は robot か scanner を指定してください");
}

bool unplaced(const v1::ModelPose& p) {
  return p.x() == 0 && p.y() == 0 && p.z() == 0 && p.roll_deg() == 0 && p.pitch_deg() == 0 && p.yaw_deg() == 0;
}

// Hokuyo's UAM CAD data has y up, z towards the front and the origin at the centre of the base.
// This turns it into the scanner frame (x front, z up) with the optical centre roughly at the
// middle of the window; check the scan-plane height against the outline drawing.
v1::ModelPose hokuyoScannerPose() {
  v1::ModelPose p;
  p.set_roll_deg(90);
  p.set_yaw_deg(90);
  p.set_z(-65);
  p.set_scale(1);
  return p;
}

v1::Model* modelOf(v1::Config& c, const std::string& target) {
  checkTarget(target);
  return target == "robot" ? c.mutable_robot()->mutable_model() : c.mutable_scanner_model();
}

}  // namespace

Service::Service(std::string configPath, std::string dataDir) : configPath_(std::move(configPath)), dataDir_(std::move(dataDir)) {
  v1::Config cfg = loadConfig(configPath_);
  std::lock_guard<std::mutex> lock(mu_);
  apply(cfg);
}

Service::~Service() {
  std::map<std::string, std::shared_ptr<Worker>> old;
  {
    std::lock_guard<std::mutex> lock(mu_);
    old.swap(workers_);
  }
  // old is destroyed here, outside the lock: a stopping worker may still read its areas
}

std::string Service::areaPath(const std::string& id) const { return dataDir_ + "/areas_" + id + ".json"; }

std::string Service::modelPath(const std::string& target, const char* ext) const { return dataDir_ + "/model_" + target + ext; }

void Service::persist() {
  try {
    saveConfig(configPath_, cfg_);
  } catch (const std::exception& e) {
    throw RpcError(Code::kInternal, e.what());
  }
}

std::shared_ptr<const area::Set> Service::loadAreas(const v1::Scanner& sc) {
  try {
    return std::make_shared<const area::Set>(area::loadFile(areaPath(sc.id())));
  } catch (const std::exception&) {
  }
  if (!sc.simulate().empty()) return sampleAreas(modelName(sc.simulate()));
  return std::make_shared<const area::Set>();
}

std::shared_ptr<const area::Set> Service::currentAreas(const std::string& id) {
  std::lock_guard<std::mutex> lock(mu_);
  auto it = areas_.find(id);
  return it != areas_.end() ? it->second : std::make_shared<const area::Set>();
}

std::shared_ptr<Worker> Service::worker(const std::string& id) {
  std::lock_guard<std::mutex> lock(mu_);
  auto it = workers_.find(id);
  if (it == workers_.end()) throw RpcError(Code::kNotFound, "スキャナ " + id + " は設定にありません");
  return it->second;
}

void Service::apply(const v1::Config& cfg) {
  cfg_ = cfg;
  auto old = std::move(areas_);
  areas_.clear();
  workers_.clear();  // a replaced worker stops when the last holder (e.g. a running job) lets go
  for (const auto& sc : cfg.scanners()) {
    auto it = old.find(sc.id());
    areas_[sc.id()] = it != old.end() ? it->second : loadAreas(sc);
    const std::string id = sc.id();
    auto areas = [this, id] { return currentAreas(id); };
    auto sensor = [sc, areas]() -> std::unique_ptr<Sensor> {
      if (!sc.simulate().empty())
        return std::make_unique<Sim>(sc.simulate(), area::Mount{sc.mount().x(), sc.mount().y(), sc.mount().yaw_deg()}, areas);
      return std::make_unique<Client>(sc.host(), sc.port());
    };
    workers_[id] = std::make_shared<Worker>(sensor, sc.mode().empty() ? "auto" : sc.mode(), areas);
  }
}

// ---------- configuration

v1::Config Service::getConfig() {
  std::lock_guard<std::mutex> lock(mu_);
  return cfg_;
}

v1::Config Service::updateConfig(const v1::Config& cfg) {
  std::set<std::string> seen;
  for (const auto& sc : cfg.scanners()) {
    const std::string& id = sc.id();
    if (id.empty() || !seen.insert(id).second || id.find_first_of("/\\:.") != std::string::npos)
      throw RpcError(Code::kInvalidArgument, "スキャナ ID「" + id + "」は使えません（空・重複・記号は不可）");
    if (sc.simulate().empty() && sc.host().empty()) throw RpcError(Code::kInvalidArgument, sc.name() + "：IP アドレスを入力してください");
  }
  std::map<std::string, std::shared_ptr<Worker>> old;
  {
    std::lock_guard<std::mutex> lock(mu_);
    // Only the poses of the models come from the client; the files change through UploadModel.
    v1::Config next = cfg;
    for (const char* target : {"robot", "scanner"}) {
      v1::Model* dst = modelOf(next, target);
      const v1::Model& cur = *modelOf(cfg_, target);
      dst->set_file_name(cur.file_name());
      dst->set_triangles(cur.triangles());
      dst->set_revision(cur.revision());
    }
    try {
      saveConfig(configPath_, next);  // before switching, so a failed save changes nothing
    } catch (const std::exception& e) {
      throw RpcError(Code::kInternal, e.what());
    }
    old = workers_;
    apply(next);
  }
  old.clear();  // joins the old threads outside the lock
  return getConfig();
}

// ---------- scans and areas

std::vector<v1::ScanFrame> Service::changedFrames(const std::vector<std::string>& ids, std::map<std::string, uint64_t>& seen) {
  std::map<std::string, std::shared_ptr<Worker>> workers;
  {
    std::lock_guard<std::mutex> lock(mu_);
    workers = workers_;
  }
  std::vector<v1::ScanFrame> out;
  for (const auto& [id, w] : workers) {
    if (!ids.empty() && std::find(ids.begin(), ids.end(), id) == ids.end()) continue;
    const Snapshot f = w->latest();
    auto it = seen.find(id);
    if (it != seen.end() && it->second == f.seq) continue;
    seen[id] = f.seq;
    out.push_back(toProto(id, f));
  }
  return out;
}

v1::AreaSet Service::getAreas(const v1::GetAreasRequest& req) { return toProto(*currentAreas(req.scanner_id())); }

v1::AreaSet Service::saveAreas(const v1::SaveAreasRequest& req) {
  auto set = std::make_shared<area::Set>(fromProto(req.areas()));
  for (auto& a : set->areas) a.xmlIndex = -1;  // no longer tied to an opened XML
  std::lock_guard<std::mutex> lock(mu_);
  if (!workers_.count(req.scanner_id())) throw RpcError(Code::kNotFound, "スキャナが設定にありません");
  try {
    set->saveFile(areaPath(req.scanner_id()));
  } catch (const std::exception& e) {
    throw RpcError(Code::kInternal, e.what());
  }
  areas_[req.scanner_id()] = set;
  return toProto(*set);
}

v1::AreaSet Service::readAreasFromScanner(const v1::ReadAreasFromScannerRequest& req) {
  std::shared_ptr<Worker> w = worker(req.scanner_id());
  area::Set set;
  try {
    w->run([&](Sensor& sensor) {
      set.model = modelName(sensor.version().kind);
      for (int n : req.numbers()) {
        area::Area a;
        a.number = n;
        a.name = "エリア " + std::to_string(n) + "（スキャナから読出し）";
        for (const auto& k : area::kindsFor(set.model)) {
          std::vector<int> prof;
          try {
            prof = sensor.readZone(n, k);
          } catch (const StatusError& e) {
            if (e.code == 0x54 || e.code == 0x55) break;  // no such area
            continue;                                     // zone not configured
          }
          for (int& d : prof)
            if (!area::validDistance(d)) d = 0;
          auto pts = area::profileToPoints(prof);
          if (!pts.empty()) a.zones[k].points = pts;
        }
        if (!a.zones.empty()) set.areas.push_back(std::move(a));
      }
    });
  } catch (const std::exception& e) {
    throw RpcError(Code::kUnavailable, explain(e));
  }
  return toProto(set);
}

// ---------- files

v1::ImportAreaFileResponse Service::importAreaFile(const v1::ImportAreaFileRequest& req) {
  std::string content = req.content();
  if (content.rfind("\xEF\xBB\xBF", 0) == 0) content.erase(0, 3);  // UTF-8 BOM
  const size_t start = content.find_first_not_of(" \t\r\n");
  v1::ImportAreaFileResponse out;
  try {
    if (start != std::string::npos && content[start] == '<') {
      *out.mutable_areas() = toProto(area::parseXml(content, req.model()));
      out.set_source_xml(content);
    } else {
      *out.mutable_areas() = toProto(area::parseJson(content));
    }
  } catch (const std::exception& e) {
    throw RpcError(Code::kInvalidArgument, e.what());
  }
  return out;
}

v1::ExportXmlResponse Service::exportXml(const v1::ExportXmlRequest& req) {
  std::optional<area::Option> opt;
  if (req.has_option()) opt = area::Option{req.option().on_delay_ms(), req.option().off_delay_ms(), req.option().min_width_mm()};
  const area::Set set = fromProto(req.areas());
  area::XmlResult r;
  try {
    r = area::exportXml(set, req.source_xml(), req.only_area(), opt);
  } catch (const std::exception& e) {
    throw RpcError(Code::kInvalidArgument, e.what());
  }
  v1::ExportXmlResponse out;
  out.set_xml(r.xml);
  out.set_blocked(r.blocked);
  if (!r.blocked)
    for (const auto& i : set.validate())
      if (i.level == "bad") out.add_notes("要確認：" + i.text);
  for (const auto& n : r.notes) out.add_notes(n);
  return out;
}

v1::ExportJsonResponse Service::exportJson(const v1::ExportJsonRequest& req) {
  v1::ExportJsonResponse out;
  out.set_json(fromProto(req.areas()).toJson());
  return out;
}

v1::ValidateResponse Service::validate(const v1::ValidateRequest& req) {
  const area::Set set = fromProto(req.areas());
  v1::ValidateResponse out;
  for (const auto& l : area::projectDesignerSettings(set.selected(req.only_area()))) out.add_project_designer_settings(l);
  for (const auto& i : set.validate()) {
    auto* p = out.add_issues();
    p->set_level(i.level);
    p->set_text(i.text);
  }
  return out;
}

v1::DiagnoseResponse Service::diagnose(const v1::DiagnoseRequest& req) { return uam::diagnose(req.host(), req.port()); }

// ---------- 3D models

v1::Config Service::uploadModel(const v1::UploadModelRequest& req) {
  checkTarget(req.target());
  if (!stepSupported()) throw RpcError(Code::kUnimplemented, "このサーバーは STEP 読込なし（OpenCASCADE なし）でビルドされています");
  if (req.content().empty()) throw RpcError(Code::kInvalidArgument, "ファイルが空です");
  // Stored under a fixed ASCII name: the original may contain characters the CAD reader rejects.
  const std::string step = modelPath(req.target(), ".step");
  MeshData m;
  try {
    writeFileAtomic(step, req.content());
    m = tessellateStep(step, maxTriangles(req.target()));
  } catch (const std::exception& e) {
    std::remove(step.c_str());
    throw RpcError(Code::kInvalidArgument, e.what());
  }
  v1::Mesh mesh;
  mesh.set_positions(std::string(reinterpret_cast<const char*>(m.positions.data()), m.positions.size() * sizeof(float)));
  mesh.set_colors(std::string(m.colors.begin(), m.colors.end()));
  mesh.set_triangles(static_cast<uint32_t>(m.triangles()));
  try {
    writeFileAtomic(modelPath(req.target(), ".mesh"), mesh.SerializeAsString());
  } catch (const std::exception& e) {
    throw RpcError(Code::kInternal, e.what());
  }

  std::lock_guard<std::mutex> lock(mu_);
  v1::Model* model = modelOf(cfg_, req.target());
  model->set_file_name(req.file_name());
  model->set_triangles(mesh.triangles());
  model->set_revision(static_cast<uint64_t>(std::chrono::system_clock::now().time_since_epoch().count()));
  if (model->pose().scale() == 0) model->mutable_pose()->set_scale(1);
  if (req.target() == "scanner" && unplaced(model->pose())) *model->mutable_pose() = hokuyoScannerPose();
  persist();
  return cfg_;
}

v1::Config Service::removeModel(const v1::RemoveModelRequest& req) {
  std::lock_guard<std::mutex> lock(mu_);
  v1::Model* model = modelOf(cfg_, req.target());
  model->clear_file_name();
  model->clear_triangles();
  model->set_revision(model->revision() + 1);
  std::remove(modelPath(req.target(), ".mesh").c_str());
  std::remove(modelPath(req.target(), ".step").c_str());
  persist();
  return cfg_;
}

v1::Mesh Service::getMesh(const v1::GetMeshRequest& req) {
  checkTarget(req.target());
  const auto data = readFile(modelPath(req.target(), ".mesh"));
  v1::Mesh mesh;
  if (!data || !mesh.ParseFromString(*data)) throw RpcError(Code::kNotFound, "モデルがありません");
  return mesh;
}

}  // namespace uam
