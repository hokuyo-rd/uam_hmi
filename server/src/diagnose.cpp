// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0

#include "uam_hmi/diagnose.hpp"

#include <algorithm>
#include <chrono>
#include <map>
#include <optional>

#include "uam_hmi/client.hpp"
#include "uam_hmi/socket.hpp"

namespace uam {

namespace {

const std::map<int, std::string> kAdvice = {
    {0x66, "スキャナに確定済みの設定がありません。UAM Project Designer で設定を書き込んで確定し、電源を入れ直してください。"},
    {0x73, "スキャナが設定モードです。Project Designer のセッションを終了してください。"},
    {0x37, "CRC エラーです。回線のノイズか、別のソフトがスキャナと通信している可能性があります。"},
};

std::string summarize(const Scan& s) {
  int valid = 0;
  for (int d : s.distances) valid += (d > 0 && d < kSpecialMin);
  return s.kind + " 形式、有効 " + std::to_string(valid) + "/" + std::to_string(s.distances.size()) + " ステップ、エリア " +
         std::to_string(s.areaNumber);
}

}  // namespace

v1::DiagnoseResponse diagnose(const std::string& host, int port) {
  if (port == 0) port = kDefaultPort;
  v1::DiagnoseResponse out;
  auto step = [&](const char* name, bool ok, const std::string& detail) {
    auto* s = out.add_steps();
    s->set_name(name);
    s->set_ok(ok);
    s->set_detail(detail);
  };
  auto fail = [&](const char* name, const std::exception& e) {
    step(name, false, e.what());
    auto* se = dynamic_cast<const StatusError*>(&e);
    if (se && out.advice().empty() && kAdvice.count(se->code)) out.set_advice(kAdvice.at(se->code));
  };

  try {
    TcpSocket probe;
    probe.connect(host, port, 3000);
    step("TCP 接続", true, host + ":" + std::to_string(port));
  } catch (const std::exception& e) {
    step("TCP 接続", false, e.what());
    out.set_advice("IP アドレス、PC の固定 IP、ケーブル、電源を確認し、スキャナと通信中の他のソフトを閉じてください。");
    return out;
  }

  Client c(host, port, 2000, 1);
  try {
    c.open([] { return true; });
    const Version v = c.version();
    step("VR00 バージョン", true, "機種 " + v.model + "、ファームウェア " + v.firmware + "、シリアル " + v.serial + " → " + v.kind + " 形式");
  } catch (const std::exception& e) {
    fail("VR00 バージョン", e);
    return out;  // the scanner refuses everything else in this state
  }

  try {
    step("AR00 単発取得", true, summarize(c.scan()));
  } catch (const std::exception& e) {
    fail("AR00 単発取得", e);
  }

  try {
    std::optional<Scan> first;
    const auto until = std::chrono::steady_clock::now() + std::chrono::seconds(3);
    c.stream([&] { return !first && std::chrono::steady_clock::now() < until; }, [&](const Scan& s) { first = s; });
    step("AR02 連続取得", first.has_value(), first ? summarize(*first) : "データが届きません");
  } catch (const std::exception& e) {
    fail("AR02 連続取得", e);
  }

  try {
    const auto prof = c.readZone(1, "protection1");
    int n = 0, max = 0;
    for (int d : prof) {
      if (d > 0 && d < kSpecialMin) {
        n++;
        max = std::max(max, d);
      }
    }
    step("YR エリア1 防護1", true, std::to_string(prof.size()) + " ステップ、0 以外 " + std::to_string(n) + "、最大 " + std::to_string(max) + " mm");
  } catch (const std::exception& e) {
    fail("YR エリア1 防護1", e);
  }
  return out;
}

}  // namespace uam
