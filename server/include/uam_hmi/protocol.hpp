// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0
// Read-only protocol for UAM-05LP, UAM-05LPA and UAM-05LECA (Ethernet, TCP).
//
// Implements only commands from the Hokuyo communication specifications
// (UAM-05LPA: C-64-00132, UAM-05LECA: C-64-00204): VR00, AR00, AR02/AR03 and YR.
//
// Zone flags are true when an object is DETECTED in that zone. For LP/LPA, protection[0] is the
// OSSD1/2 status and protection[1] the OSSD3/4 status; a detection means that OSSD pair is OFF.
// Data from this library must not be used to control machines for safety purposes (spec, ch.1).
#pragma once

#include <cstdint>
#include <optional>
#include <stdexcept>
#include <string>
#include <vector>

namespace uam {

constexpr int kSteps = 1081;
constexpr int kDefaultPort = 10940;
constexpr int kSpecialMin = 0xFFFC;  // 0xFFFC..0xFFFF are sentinels, not distances

struct Limits {
  int protection, warning, areas;
};
// kind = "LP", "LPA" or "LECA"
const Limits& zoneLimits(const std::string& kind);

// Communication failure (timeouts, broken frames, lost connection).
class Error : public std::runtime_error {
 public:
  using std::runtime_error::runtime_error;
};

// A refusal reported by the scanner itself.
class StatusError : public Error {
 public:
  StatusError(const std::string& command, int code, bool yr = false);
  std::string command;
  int code;
};

// Message shown to the operator, in Japanese.
std::string explain(const std::exception& e);

uint16_t crc16Kermit(const char* data, size_t n);
// command = header + sub-header + parameters, e.g. "AR00".
std::string buildFrame(const std::string& command);

struct Frame {
  std::string header, sub;
  std::string body;  // everything after header+sub, before CRC (status included)
};
Frame parseFrame(const std::string& raw);

struct Version {
  std::string model, firmware, serial;
  std::string kind;  // "LP", "LPA" or "LECA"
};
std::string modelName(const std::string& kind);  // "LPA" -> "UAM-05LPA"
std::string kindOf(const std::string& model);

struct StepRange {
  int start, end;
};

struct Scan {
  std::string kind;
  int operatingMode = 0;  // 0 normal, 1 setting
  int areaNumber = 1;     // 1-based, as on the display
  bool error = false;
  std::string errorDisplay = "40";  // error number as shown on the display (hex, raw + 0x40)
  bool lockout = false;
  std::vector<bool> protection, warning;
  bool contamination = false, laserOff = false;
  uint32_t timestamp = 0;
  int encoderSpeed = 0;
  // Span of the detected object per zone, empty if nothing; LPA/LECA only.
  std::vector<std::optional<StepRange>> protectionSteps, warningSteps;
  std::vector<int> distances;
};

// data = AR00/AR02 reply after the status field: safety block + 4324 distance chars.
// The reply layout decides the parser, so all three models are read by the same code.
Scan parseScan(const std::string& data);

int hexInt(const std::string& s, size_t pos, size_t len);

}  // namespace uam
