// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0

#pragma once

#include <optional>
#include <string>

namespace uam {

// Whole file, or nullopt when it cannot be opened.
std::optional<std::string> readFile(const std::string& path);

// Writes through a temporary file and renames it, so a crash never leaves a half-written file.
// Throws std::runtime_error with a Japanese message.
void writeFileAtomic(const std::string& path, const std::string& data);

}  // namespace uam
