// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0

#include "uam_hmi/convert.hpp"

namespace uam {

namespace {

void addRange(google::protobuf::RepeatedPtrField<v1::StepRange>* out, const StepRange& r) {
  auto* p = out->Add();
  p->set_start(r.start);
  p->set_end(r.end);
}

}  // namespace

v1::Mount mountOf(double x, double y, double z, double yawDeg) {
  v1::Mount m;
  m.set_x(x);
  m.set_y(y);
  m.set_z(z);
  m.set_yaw_deg(yawDeg);
  return m;
}

area::Set fromProto(const v1::AreaSet& p) {
  area::Set s;
  s.model = area::knownModel(p.model()) ? p.model() : "UAM-05LPA";
  s.mount = {p.mount().x(), p.mount().y(), p.mount().yaw_deg()};
  for (const auto& pa : p.areas()) {
    area::Area a;
    a.number = pa.number();
    a.name = pa.name();
    a.xmlIndex = pa.xml_index();
    for (const auto& pz : pa.zones()) {
      auto& z = a.zones[pz.kind()];
      for (const auto& q : pz.points()) z.points.push_back({q.x(), q.y()});
    }
    s.areas.push_back(std::move(a));
  }
  s.sort();
  return s;
}

v1::AreaSet toProto(const area::Set& s) {
  v1::AreaSet out;
  out.set_model(s.model);
  *out.mutable_mount() = mountOf(s.mount.x, s.mount.y, 0, s.mount.yawDeg);
  for (const auto& a : s.areas) {
    auto* pa = out.add_areas();
    pa->set_number(a.number);
    pa->set_name(a.name);
    pa->set_xml_index(a.xmlIndex);
    for (const auto& k : area::kKinds) {
      auto it = a.zones.find(k);
      if (it == a.zones.end()) continue;
      auto* pz = pa->add_zones();
      pz->set_kind(k);
      for (const auto& p : it->second.points) {
        auto* q = pz->add_points();
        q->set_x(p.x);
        q->set_y(p.y);
      }
    }
  }
  return out;
}

v1::ScanFrame toProto(const std::string& scannerId, const Snapshot& f) {
  v1::ScanFrame out;
  out.set_scanner_id(scannerId);
  out.set_connected(f.connected);
  out.set_message(f.message);
  out.set_model(f.model);
  out.set_area_name(f.areaName);
  out.set_zone_mismatch(f.zoneMismatch);
  if (!f.scan) return out;
  const Scan& s = *f.scan;
  out.set_operating_mode(s.operatingMode);
  out.set_area_number(s.areaNumber);
  out.set_error(s.error);
  out.set_error_display(s.errorDisplay);
  out.set_lockout(s.lockout);
  for (bool v : s.protection) out.add_protection(v);
  for (bool v : s.warning) out.add_warning(v);
  out.set_contamination(s.contamination);
  out.set_laser_off(s.laserOff);
  out.set_timestamp(s.timestamp);
  out.mutable_distances()->Reserve(static_cast<int>(s.distances.size()));
  for (int d : s.distances) out.add_distances(static_cast<uint32_t>(d));
  for (const auto& r : f.protHits) addRange(out.mutable_protection_hits(), r);
  for (const auto& r : f.warnHits) addRange(out.mutable_warning_hits(), r);
  return out;
}

}  // namespace uam
