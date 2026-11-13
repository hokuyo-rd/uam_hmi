// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0

#include "uam_hmi/protocol.hpp"

#include <cstdio>
#include <map>

namespace uam {

namespace {

const std::map<std::string, Limits> kLimits = {
    {"LP", {2, 2, 32}}, {"LPA", {2, 2, 128}}, {"LECA", {5, 4, 176}}};

// Safety-block length (chars between status and distance data) per model, from the specs.
const std::map<size_t, std::string> kBlockKind = {{39, "LP"}, {71, "LPA"}, {119, "LECA"}};

// Reply status codes (spec chapter 7, common to LPA and LECA).
const std::map<int, std::string> kStatusText = {
    {0x00, "正常"},
    {0x12, "コマンドの長さが不正です"},
    {0x31, "STX がありません"},
    {0x34, "不明なヘッダーです"},
    {0x35, "不明な文字が含まれています"},
    {0x36, "長さフィールドが一致しません"},
    {0x37, "CRC が一致しません"},
    {0x41, "不明なコマンドです"},
    {0x42, "不明なコマンドです"},
    {0x44, "サブヘッダーが範囲外です"},
    {0x45, "サブヘッダーが数値ではありません"},
    {0x66, "スキャナの設定が完了していません（UAM Project Designer で設定を完了してください）"},
    {0x73, "設定モード中のため連続取得を拒否しました"},
    {0x92, "UDP 接続数の上限を超えています"},
    {0x93, "TCP 通信中のため UDP を開始できません"},
    {0x94, "TCP 通信のため UDP を中断しました"},
};

const std::map<int, std::string> kYrStatusText = {
    {0x44, "グループまたはゾーン種別が範囲外です"},
    {0x52, "開始・終了ステップが範囲外です"},
    {0x54, "エリア番号が範囲外です"},
    {0x55, "エリア番号が設定済みのエリア数を超えています"},
    {0x81, "防護2が設定されていません"},
    {0x82, "警告1が設定されていません"},
    {0x83, "警告2が設定されていません"},
};

std::string statusMessage(const std::string& cmd, int code, bool yr) {
  std::string text;
  if (yr && kYrStatusText.count(code)) text = kYrStatusText.at(code);
  if (text.empty() && kStatusText.count(code)) text = kStatusText.at(code);
  if (text.empty()) text = "内部エラー";
  char buf[64];
  std::snprintf(buf, sizeof buf, "%s: ステータス 0x%02X（", cmd.c_str(), code);
  return buf + text + "）";
}

bool flag(char c) { return c == '1'; }

std::vector<std::optional<StepRange>> parseSteps(const std::string& s, size_t pos, int n) {
  std::vector<std::optional<StepRange>> out(n);
  for (int i = 0; i < n; i++) {
    int a = hexInt(s, pos + i * 8, 4), b = hexInt(s, pos + i * 8 + 4, 4);
    if (a != 0xFFFF && b != 0xFFFF) out[i] = StepRange{a, b};
  }
  return out;
}

}  // namespace

const Limits& zoneLimits(const std::string& kind) {
  auto it = kLimits.find(kind);
  return it == kLimits.end() ? kLimits.at("LPA") : it->second;
}

StatusError::StatusError(const std::string& cmd, int c, bool yr)
    : Error(statusMessage(cmd, c, yr)), command(cmd), code(c) {}

std::string explain(const std::exception& e) {
  if (auto se = dynamic_cast<const StatusError*>(&e)) {
    if (se->code == 0x66)
      return "スキャナの設定が完了していません（0x66）。UAM Project Designer で設定を書き込んで確定し、電源を入れ直してください。";
    if (se->code == 0x73)
      return "スキャナが設定モードです（0x73）。Project Designer の設定セッションを閉じてください。";
  }
  return e.what();
}

int hexInt(const std::string& s, size_t pos, size_t len) {
  int v = 0;
  for (size_t i = pos; i < pos + len && i < s.size(); i++) {
    char c = s[i];
    int d = (c >= '0' && c <= '9') ? c - '0' : (c >= 'A' && c <= 'F') ? c - 'A' + 10 : (c >= 'a' && c <= 'f') ? c - 'a' + 10 : -1;
    if (d < 0) throw Error("応答に16進数以外の文字があります");
    v = v * 16 + d;
  }
  return v;
}

uint16_t crc16Kermit(const char* data, size_t n) {
  uint16_t crc = 0;
  for (size_t i = 0; i < n; i++) {
    crc ^= static_cast<uint8_t>(data[i]);
    for (int k = 0; k < 8; k++) crc = (crc & 1) ? (crc >> 1) ^ 0x8408 : crc >> 1;
  }
  return crc;
}

std::string buildFrame(const std::string& command) {
  char size[8], crc[8];
  std::snprintf(size, sizeof size, "%04X", static_cast<unsigned>(1 + 4 + command.size() + 4 + 1));
  std::string body = size + command;
  std::snprintf(crc, sizeof crc, "%04X", crc16Kermit(body.data(), body.size()));
  return std::string(1, '\x02') + body + crc + '\x03';
}

Frame parseFrame(const std::string& raw) {
  if (raw.size() < 14 || raw.front() != '\x02' || raw.back() != '\x03')
    throw Error("不正なフレームです（" + std::to_string(raw.size()) + " バイト）");
  std::string inner = raw.substr(1, raw.size() - 2);
  if (static_cast<size_t>(hexInt(inner, 0, 4)) != raw.size())
    throw Error("長さフィールド " + inner.substr(0, 4) + " がフレーム長 " + std::to_string(raw.size()) + " と一致しません");
  if (crc16Kermit(inner.data(), inner.size() - 4) != hexInt(inner, inner.size() - 4, 4))
    throw Error("応答の CRC が一致しません");
  std::string text = inner.substr(0, inner.size() - 4);
  return Frame{text.substr(4, 2), text.substr(6, 2), text.substr(8)};
}

std::string modelName(const std::string& kind) { return "UAM-05" + kind; }

std::string kindOf(const std::string& model) {
  std::string m;
  for (char c : model) m += static_cast<char>(c >= 'a' && c <= 'z' ? c - 32 : c);
  if (m.find("LEC") != std::string::npos) return "LECA";
  if (m.find("LPA") != std::string::npos) return "LPA";
  return "LP";
}

Scan parseScan(const std::string& data) {
  constexpr size_t distChars = kSteps * 4;
  if (data.size() < distChars || !kBlockKind.count(data.size() - distChars))
    throw Error("スキャン応答の長さが想定外です（" + std::to_string(data.size()) + " 文字）");
  const size_t n = data.size() - distChars;
  const std::string blk = data.substr(0, n);
  Scan s;
  s.kind = kBlockKind.at(n);
  s.operatingMode = hexInt(blk, 0, 1);
  s.areaNumber = hexInt(blk, 1, 2) + 1;
  s.error = flag(blk[3]);
  char disp[8];
  std::snprintf(disp, sizeof disp, "%02X", hexInt(blk, 4, 2) + 0x40);
  s.errorDisplay = disp;
  s.lockout = flag(blk[6]);
  s.distances.resize(kSteps);
  for (int i = 0; i < kSteps; i++) s.distances[i] = hexInt(data, n + i * 4, 4);
  if (s.kind != "LECA") {
    s.protection = {flag(blk[7]) || flag(blk[8]), flag(blk[11]) || flag(blk[12])};
    s.warning = {flag(blk[9]), flag(blk[10])};
    s.encoderSpeed = hexInt(blk, 19, 4);
    s.timestamp = static_cast<uint32_t>(hexInt(blk, 23, 8));
    s.laserOff = flag(blk[31]);
    s.contamination = flag(blk[32]);
    if (s.kind == "LPA") {
      auto st = parseSteps(blk, 39, 4);
      s.protectionSteps.assign(st.begin(), st.begin() + 2);
      s.warningSteps.assign(st.begin() + 2, st.end());
    }
    return s;
  }
  for (int i = 7; i < 12; i++) s.protection.push_back(flag(blk[i]));
  for (int i = 12; i < 16; i++) s.warning.push_back(flag(blk[i]));
  s.encoderSpeed = hexInt(blk, 28, 4);
  s.laserOff = flag(blk[36]);
  s.contamination = flag(blk[37]);
  auto st = parseSteps(blk, 38, 9);
  s.protectionSteps.assign(st.begin(), st.begin() + 5);
  s.warningSteps.assign(st.begin() + 5, st.end());
  s.timestamp = static_cast<uint32_t>(hexInt(blk, 110, 8));
  return s;
}

}  // namespace uam
