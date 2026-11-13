// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0
// The HMI configuration (robot, scanners, 3D models), stored as hand-editable JSON.
#pragma once

#include <string>

#include "uam/v1/uam.pb.h"

namespace uam {

// Two simulated scanners on a placeholder robot: runs without hardware.
v1::Config defaultConfig();

// Reads the file, creating it from defaultConfig() when it does not exist. Throws
// std::runtime_error with a Japanese message.
v1::Config loadConfig(const std::string& path);

void saveConfig(const std::string& path, const v1::Config& cfg);

}  // namespace uam
