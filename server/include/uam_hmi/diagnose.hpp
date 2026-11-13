// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0

#pragma once

#include <string>

#include "uam/v1/uam.pb.h"

namespace uam {

// Checks a scanner with read-only commands (VR00, AR00, AR02/AR03, YR), one at a time, on its
// own connection, and suggests what to do about the first known failure.
v1::DiagnoseResponse diagnose(const std::string& host, int port);

}  // namespace uam
