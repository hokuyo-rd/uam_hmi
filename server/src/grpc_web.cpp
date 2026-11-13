// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0

#include "httplib_config.hpp"  // must come first: sets the thread pool size

#include "uam_hmi/grpc_web.hpp"

#include <chrono>
#include <functional>
#include <map>
#include <thread>

#include "uam_hmi/service.hpp"

namespace uam {

namespace {

constexpr auto kStreamPeriod = std::chrono::milliseconds(66);
// A browser keeps every byte of one gRPC-Web response in memory, so a stream ends after this
// and the client calls again (see StreamScans in uam.proto).
constexpr auto kStreamLifetime = std::chrono::seconds(20);
const char* kContentType = "application/grpc-web+proto";

template <class Req, class Res>
std::function<std::string(const std::string&)> unary(Service& s, Res (Service::*fn)(const Req&)) {
  return [&s, fn](const std::string& payload) {
    Req req;
    if (!req.ParseFromString(payload)) throw RpcError(Code::kInvalidArgument, "要求を解釈できません");
    return (s.*fn)(req).SerializeAsString();
  };
}

}  // namespace

std::string grpcWebFrame(const std::string& message, bool trailer) {
  std::string out(5, '\0');
  out[0] = static_cast<char>(trailer ? 0x80 : 0x00);
  const uint32_t n = static_cast<uint32_t>(message.size());
  for (int i = 0; i < 4; i++) out[1 + i] = static_cast<char>((n >> (24 - 8 * i)) & 0xFF);
  return out + message;
}

std::string percentEncode(const std::string& s) {
  static const char* hex = "0123456789ABCDEF";
  std::string out;
  for (unsigned char c : s) {
    if (c >= 0x20 && c <= 0x7E && c != '%') {
      out += static_cast<char>(c);
    } else {
      out += '%';
      out += hex[c >> 4];
      out += hex[c & 15];
    }
  }
  return out;
}

std::string grpcWebTrailer(int status, const std::string& message) {
  std::string t = "grpc-status:" + std::to_string(status) + "\r\n";
  if (!message.empty()) t += "grpc-message:" + percentEncode(message) + "\r\n";
  return grpcWebFrame(t, true);
}

bool grpcWebPayload(const std::string& body, std::string* out) {
  if (body.size() < 5 || (static_cast<uint8_t>(body[0]) & 0x80)) return false;
  uint32_t n = 0;
  for (int i = 1; i < 5; i++) n = (n << 8) | static_cast<uint8_t>(body[i]);
  if (body.size() < 5 + static_cast<size_t>(n)) return false;
  *out = body.substr(5, n);
  return true;
}

void registerGrpcWeb(httplib::Server& server, Service& svc) {
  using v1::Config;
  auto handlers = std::make_shared<std::map<std::string, std::function<std::string(const std::string&)>>>();
  auto& h = *handlers;
  h["GetConfig"] = [&svc](const std::string&) { return svc.getConfig().SerializeAsString(); };
  h["UpdateConfig"] = unary<Config, Config>(svc, &Service::updateConfig);
  h["GetAreas"] = unary(svc, &Service::getAreas);
  h["SaveAreas"] = unary(svc, &Service::saveAreas);
  h["ReadAreasFromScanner"] = unary(svc, &Service::readAreasFromScanner);
  h["ImportAreaFile"] = unary(svc, &Service::importAreaFile);
  h["ExportXml"] = unary(svc, &Service::exportXml);
  h["ExportJson"] = unary(svc, &Service::exportJson);
  h["Validate"] = unary(svc, &Service::validate);
  h["Diagnose"] = unary(svc, &Service::diagnose);
  h["UploadModel"] = unary(svc, &Service::uploadModel);
  h["RemoveModel"] = unary(svc, &Service::removeModel);
  h["GetMesh"] = unary(svc, &Service::getMesh);

  server.Post(R"(/uam\.v1\.UamService/(\w+))", [handlers, &svc](const httplib::Request& req, httplib::Response& res) {
    const std::string method = req.matches[1];
    res.set_header("grpc-accept-encoding", "identity");
    std::string payload;
    if (req.get_header_value("Content-Type").find("grpc-web-text") != std::string::npos) {
      res.set_content(grpcWebTrailer(static_cast<int>(Code::kUnimplemented), "grpc-web-text には対応していません"), kContentType);
      return;
    }
    if (!grpcWebPayload(req.body, &payload)) {
      res.set_content(grpcWebTrailer(static_cast<int>(Code::kInvalidArgument), "gRPC-Web の要求ではありません"), kContentType);
      return;
    }

    if (method == "StreamScans") {
      v1::StreamScansRequest sreq;
      if (!sreq.ParseFromString(payload)) {
        res.set_content(grpcWebTrailer(static_cast<int>(Code::kInvalidArgument), "要求を解釈できません"), kContentType);
        return;
      }
      std::vector<std::string> ids(sreq.scanner_ids().begin(), sreq.scanner_ids().end());
      auto seen = std::make_shared<std::map<std::string, uint64_t>>();
      auto lifetime = std::chrono::duration_cast<std::chrono::milliseconds>(kStreamLifetime);
      if (sreq.max_duration_ms() > 0) lifetime = std::min(lifetime, std::chrono::milliseconds(sreq.max_duration_ms()));
      const auto end = std::chrono::steady_clock::now() + lifetime;
      // Every call sends the current frames first, so even a very short call carries data.
      res.set_chunked_content_provider(kContentType, [&svc, ids, seen, end](size_t, httplib::DataSink& sink) {
        std::string out;
        for (const auto& f : svc.changedFrames(ids, *seen)) out += grpcWebFrame(f.SerializeAsString());
        if (!out.empty() && !sink.write(out.data(), out.size())) return false;
        const auto now = std::chrono::steady_clock::now();
        if (now >= end || !sink.is_writable()) {
          std::string t = grpcWebTrailer(0, "");
          sink.write(t.data(), t.size());
          sink.done();
          return true;
        }
        std::this_thread::sleep_for(std::min<std::chrono::steady_clock::duration>(kStreamPeriod, end - now));
        return true;
      });
      return;
    }

    auto it = handlers->find(method);
    if (it == handlers->end()) {
      res.set_content(grpcWebTrailer(static_cast<int>(Code::kUnimplemented), method + " はありません"), kContentType);
      return;
    }
    try {
      res.set_content(grpcWebFrame(it->second(payload)) + grpcWebTrailer(0, ""), kContentType);
    } catch (const RpcError& e) {
      res.set_content(grpcWebTrailer(static_cast<int>(e.code), e.what()), kContentType);
    } catch (const std::exception& e) {
      res.set_content(grpcWebTrailer(static_cast<int>(Code::kInternal), e.what()), kContentType);
    }
  });
}

}  // namespace uam
