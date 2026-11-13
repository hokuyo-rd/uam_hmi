// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0
// Conversions between the API messages and the internal types.
#pragma once

#include <string>

#include "uam/v1/uam.pb.h"
#include "uam_hmi/area.hpp"
#include "uam_hmi/worker.hpp"

namespace uam {

v1::Mount mountOf(double x, double y, double z, double yawDeg);

area::Set fromProto(const v1::AreaSet& p);  // unknown models become UAM-05LPA; areas sorted
v1::AreaSet toProto(const area::Set& s);
v1::ScanFrame toProto(const std::string& scannerId, const Snapshot& f);

}  // namespace uam
