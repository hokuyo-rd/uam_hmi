// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0
// UamService: configuration, zone files, 3D models and one worker per scanner. Independent of
// the transport; grpc_web.cpp exposes it to the browser.
#pragma once

#include <map>
#include <memory>
#include <mutex>
#include <stdexcept>
#include <string>
#include <vector>

#include "uam/v1/uam.pb.h"
#include "uam_hmi/area.hpp"
#include "uam_hmi/worker.hpp"

namespace uam {

// gRPC status codes used here.
enum class Code { kInvalidArgument = 3, kNotFound = 5, kUnimplemented = 12, kInternal = 13, kUnavailable = 14 };

class RpcError : public std::runtime_error {
 public:
  RpcError(Code c, const std::string& msg) : std::runtime_error(msg), code(c) {}
  Code code;
};

class Service {
 public:
  // Creates configPath with two simulated scanners when it does not exist.
  Service(std::string configPath, std::string dataDir);
  ~Service();

  v1::Config getConfig();
  v1::Config updateConfig(const v1::Config& cfg);
  v1::AreaSet getAreas(const v1::GetAreasRequest& req);
  v1::AreaSet saveAreas(const v1::SaveAreasRequest& req);
  v1::AreaSet readAreasFromScanner(const v1::ReadAreasFromScannerRequest& req);
  v1::ImportAreaFileResponse importAreaFile(const v1::ImportAreaFileRequest& req);
  v1::ExportXmlResponse exportXml(const v1::ExportXmlRequest& req);
  v1::ExportJsonResponse exportJson(const v1::ExportJsonRequest& req);
  v1::ValidateResponse validate(const v1::ValidateRequest& req);
  v1::DiagnoseResponse diagnose(const v1::DiagnoseRequest& req);
  v1::Config uploadModel(const v1::UploadModelRequest& req);  // tessellates; may take a while
  v1::Config removeModel(const v1::RemoveModelRequest& req);
  v1::Mesh getMesh(const v1::GetMeshRequest& req);

  // Frames that changed since `seen` (scanner id -> seq), for StreamScans.
  std::vector<v1::ScanFrame> changedFrames(const std::vector<std::string>& ids, std::map<std::string, uint64_t>& seen);

 private:
  void apply(const v1::Config& cfg);  // replaces the workers; caller holds mu_
  void persist();                     // writes cfg_; caller holds mu_
  std::shared_ptr<Worker> worker(const std::string& id);
  std::shared_ptr<const area::Set> currentAreas(const std::string& id);
  std::shared_ptr<const area::Set> loadAreas(const v1::Scanner& sc);
  std::string areaPath(const std::string& id) const;
  std::string modelPath(const std::string& target, const char* ext) const;

  std::string configPath_, dataDir_;
  std::mutex mu_;
  v1::Config cfg_;
  std::map<std::string, std::shared_ptr<const area::Set>> areas_;
  std::map<std::string, std::shared_ptr<Worker>> workers_;
};

}  // namespace uam
