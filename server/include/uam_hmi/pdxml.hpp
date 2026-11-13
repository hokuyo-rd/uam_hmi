// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0
// UAM Project Designer XML (format: XMLFileFormat_jp.pdf bundled with Project Designer 4.2.0).
// Saving an opened XML edits that document in place, so anything not touched stays as it was:
// other areas, response times, minimum detection width, unknown elements.
#pragma once

#include <optional>
#include <string>
#include <vector>

#include "uam_hmi/area.hpp"

namespace area {

// Written into newly created protection zones.
struct Option {
  int onDelayMs = 270, offDelayMs = 60, minWidthMm = 70;
};

// NormalArea entries only; xmlIndex records each area's position in the file.
Set parseXml(const std::string& text, const std::string& model);

struct XmlResult {
  std::string xml;
  std::vector<std::string> notes;
  bool blocked = false;  // nothing produced: Project Designer would reject it
};

// source = the XML that was opened ("" for a new file); only = one area number, 0 = all.
XmlResult exportXml(const Set& s, const std::string& source, int only, const std::optional<Option>& opt);

}  // namespace area
