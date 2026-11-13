// This is a generated file - do not edit.
//
// Generated from uam/v1/uam.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports
// ignore_for_file: unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use pointDescriptor instead')
const Point$json = {
  '1': 'Point',
  '2': [
    {'1': 'x', '3': 1, '4': 1, '5': 1, '10': 'x'},
    {'1': 'y', '3': 2, '4': 1, '5': 1, '10': 'y'},
  ],
};

/// Descriptor for `Point`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List pointDescriptor =
    $convert.base64Decode('CgVQb2ludBIMCgF4GAEgASgBUgF4EgwKAXkYAiABKAFSAXk=');

@$core.Deprecated('Use mountDescriptor instead')
const Mount$json = {
  '1': 'Mount',
  '2': [
    {'1': 'x', '3': 1, '4': 1, '5': 1, '10': 'x'},
    {'1': 'y', '3': 2, '4': 1, '5': 1, '10': 'y'},
    {'1': 'z', '3': 3, '4': 1, '5': 1, '10': 'z'},
    {'1': 'yaw_deg', '3': 4, '4': 1, '5': 1, '10': 'yawDeg'},
  ],
};

/// Descriptor for `Mount`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List mountDescriptor = $convert.base64Decode(
    'CgVNb3VudBIMCgF4GAEgASgBUgF4EgwKAXkYAiABKAFSAXkSDAoBehgDIAEoAVIBehIXCgd5YX'
    'dfZGVnGAQgASgBUgZ5YXdEZWc=');

@$core.Deprecated('Use scannerDescriptor instead')
const Scanner$json = {
  '1': 'Scanner',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'host', '3': 3, '4': 1, '5': 9, '10': 'host'},
    {'1': 'port', '3': 4, '4': 1, '5': 5, '10': 'port'},
    {'1': 'mode', '3': 5, '4': 1, '5': 9, '10': 'mode'},
    {'1': 'simulate', '3': 6, '4': 1, '5': 9, '10': 'simulate'},
    {
      '1': 'mount',
      '3': 7,
      '4': 1,
      '5': 11,
      '6': '.uam.v1.Mount',
      '10': 'mount'
    },
  ],
};

/// Descriptor for `Scanner`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List scannerDescriptor = $convert.base64Decode(
    'CgdTY2FubmVyEg4KAmlkGAEgASgJUgJpZBISCgRuYW1lGAIgASgJUgRuYW1lEhIKBGhvc3QYAy'
    'ABKAlSBGhvc3QSEgoEcG9ydBgEIAEoBVIEcG9ydBISCgRtb2RlGAUgASgJUgRtb2RlEhoKCHNp'
    'bXVsYXRlGAYgASgJUghzaW11bGF0ZRIjCgVtb3VudBgHIAEoCzINLnVhbS52MS5Nb3VudFIFbW'
    '91bnQ=');

@$core.Deprecated('Use robotDescriptor instead')
const Robot$json = {
  '1': 'Robot',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
    {
      '1': 'footprint',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.uam.v1.Point',
      '10': 'footprint'
    },
    {'1': 'height_mm', '3': 3, '4': 1, '5': 1, '10': 'heightMm'},
    {
      '1': 'model',
      '3': 4,
      '4': 1,
      '5': 11,
      '6': '.uam.v1.Model',
      '10': 'model'
    },
  ],
};

/// Descriptor for `Robot`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List robotDescriptor = $convert.base64Decode(
    'CgVSb2JvdBISCgRuYW1lGAEgASgJUgRuYW1lEisKCWZvb3RwcmludBgCIAMoCzINLnVhbS52MS'
    '5Qb2ludFIJZm9vdHByaW50EhsKCWhlaWdodF9tbRgDIAEoAVIIaGVpZ2h0TW0SIwoFbW9kZWwY'
    'BCABKAsyDS51YW0udjEuTW9kZWxSBW1vZGVs');

@$core.Deprecated('Use configDescriptor instead')
const Config$json = {
  '1': 'Config',
  '2': [
    {
      '1': 'robot',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.uam.v1.Robot',
      '10': 'robot'
    },
    {
      '1': 'scanners',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.uam.v1.Scanner',
      '10': 'scanners'
    },
    {
      '1': 'scanner_model',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.uam.v1.Model',
      '10': 'scannerModel'
    },
  ],
};

/// Descriptor for `Config`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List configDescriptor = $convert.base64Decode(
    'CgZDb25maWcSIwoFcm9ib3QYASABKAsyDS51YW0udjEuUm9ib3RSBXJvYm90EisKCHNjYW5uZX'
    'JzGAIgAygLMg8udWFtLnYxLlNjYW5uZXJSCHNjYW5uZXJzEjIKDXNjYW5uZXJfbW9kZWwYAyAB'
    'KAsyDS51YW0udjEuTW9kZWxSDHNjYW5uZXJNb2RlbA==');

@$core.Deprecated('Use modelPoseDescriptor instead')
const ModelPose$json = {
  '1': 'ModelPose',
  '2': [
    {'1': 'x', '3': 1, '4': 1, '5': 1, '10': 'x'},
    {'1': 'y', '3': 2, '4': 1, '5': 1, '10': 'y'},
    {'1': 'z', '3': 3, '4': 1, '5': 1, '10': 'z'},
    {'1': 'roll_deg', '3': 4, '4': 1, '5': 1, '10': 'rollDeg'},
    {'1': 'pitch_deg', '3': 5, '4': 1, '5': 1, '10': 'pitchDeg'},
    {'1': 'yaw_deg', '3': 6, '4': 1, '5': 1, '10': 'yawDeg'},
    {'1': 'scale', '3': 7, '4': 1, '5': 1, '10': 'scale'},
  ],
};

/// Descriptor for `ModelPose`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List modelPoseDescriptor = $convert.base64Decode(
    'CglNb2RlbFBvc2USDAoBeBgBIAEoAVIBeBIMCgF5GAIgASgBUgF5EgwKAXoYAyABKAFSAXoSGQ'
    'oIcm9sbF9kZWcYBCABKAFSB3JvbGxEZWcSGwoJcGl0Y2hfZGVnGAUgASgBUghwaXRjaERlZxIX'
    'Cgd5YXdfZGVnGAYgASgBUgZ5YXdEZWcSFAoFc2NhbGUYByABKAFSBXNjYWxl');

@$core.Deprecated('Use modelDescriptor instead')
const Model$json = {
  '1': 'Model',
  '2': [
    {'1': 'file_name', '3': 1, '4': 1, '5': 9, '10': 'fileName'},
    {'1': 'triangles', '3': 2, '4': 1, '5': 13, '10': 'triangles'},
    {
      '1': 'pose',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.uam.v1.ModelPose',
      '10': 'pose'
    },
    {'1': 'revision', '3': 4, '4': 1, '5': 4, '10': 'revision'},
  ],
};

/// Descriptor for `Model`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List modelDescriptor = $convert.base64Decode(
    'CgVNb2RlbBIbCglmaWxlX25hbWUYASABKAlSCGZpbGVOYW1lEhwKCXRyaWFuZ2xlcxgCIAEoDV'
    'IJdHJpYW5nbGVzEiUKBHBvc2UYAyABKAsyES51YW0udjEuTW9kZWxQb3NlUgRwb3NlEhoKCHJl'
    'dmlzaW9uGAQgASgEUghyZXZpc2lvbg==');

@$core.Deprecated('Use uploadModelRequestDescriptor instead')
const UploadModelRequest$json = {
  '1': 'UploadModelRequest',
  '2': [
    {'1': 'target', '3': 1, '4': 1, '5': 9, '10': 'target'},
    {'1': 'file_name', '3': 2, '4': 1, '5': 9, '10': 'fileName'},
    {'1': 'content', '3': 3, '4': 1, '5': 12, '10': 'content'},
  ],
};

/// Descriptor for `UploadModelRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List uploadModelRequestDescriptor = $convert.base64Decode(
    'ChJVcGxvYWRNb2RlbFJlcXVlc3QSFgoGdGFyZ2V0GAEgASgJUgZ0YXJnZXQSGwoJZmlsZV9uYW'
    '1lGAIgASgJUghmaWxlTmFtZRIYCgdjb250ZW50GAMgASgMUgdjb250ZW50');

@$core.Deprecated('Use removeModelRequestDescriptor instead')
const RemoveModelRequest$json = {
  '1': 'RemoveModelRequest',
  '2': [
    {'1': 'target', '3': 1, '4': 1, '5': 9, '10': 'target'},
  ],
};

/// Descriptor for `RemoveModelRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List removeModelRequestDescriptor =
    $convert.base64Decode(
        'ChJSZW1vdmVNb2RlbFJlcXVlc3QSFgoGdGFyZ2V0GAEgASgJUgZ0YXJnZXQ=');

@$core.Deprecated('Use getMeshRequestDescriptor instead')
const GetMeshRequest$json = {
  '1': 'GetMeshRequest',
  '2': [
    {'1': 'target', '3': 1, '4': 1, '5': 9, '10': 'target'},
  ],
};

/// Descriptor for `GetMeshRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getMeshRequestDescriptor = $convert
    .base64Decode('Cg5HZXRNZXNoUmVxdWVzdBIWCgZ0YXJnZXQYASABKAlSBnRhcmdldA==');

@$core.Deprecated('Use meshDescriptor instead')
const Mesh$json = {
  '1': 'Mesh',
  '2': [
    {'1': 'positions', '3': 1, '4': 1, '5': 12, '10': 'positions'},
    {'1': 'colors', '3': 2, '4': 1, '5': 12, '10': 'colors'},
    {'1': 'triangles', '3': 3, '4': 1, '5': 13, '10': 'triangles'},
  ],
};

/// Descriptor for `Mesh`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List meshDescriptor = $convert.base64Decode(
    'CgRNZXNoEhwKCXBvc2l0aW9ucxgBIAEoDFIJcG9zaXRpb25zEhYKBmNvbG9ycxgCIAEoDFIGY2'
    '9sb3JzEhwKCXRyaWFuZ2xlcxgDIAEoDVIJdHJpYW5nbGVz');

@$core.Deprecated('Use getConfigRequestDescriptor instead')
const GetConfigRequest$json = {
  '1': 'GetConfigRequest',
};

/// Descriptor for `GetConfigRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getConfigRequestDescriptor =
    $convert.base64Decode('ChBHZXRDb25maWdSZXF1ZXN0');

@$core.Deprecated('Use streamScansRequestDescriptor instead')
const StreamScansRequest$json = {
  '1': 'StreamScansRequest',
  '2': [
    {'1': 'scanner_ids', '3': 1, '4': 3, '5': 9, '10': 'scannerIds'},
    {'1': 'max_duration_ms', '3': 2, '4': 1, '5': 13, '10': 'maxDurationMs'},
  ],
};

/// Descriptor for `StreamScansRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List streamScansRequestDescriptor = $convert.base64Decode(
    'ChJTdHJlYW1TY2Fuc1JlcXVlc3QSHwoLc2Nhbm5lcl9pZHMYASADKAlSCnNjYW5uZXJJZHMSJg'
    'oPbWF4X2R1cmF0aW9uX21zGAIgASgNUg1tYXhEdXJhdGlvbk1z');

@$core.Deprecated('Use stepRangeDescriptor instead')
const StepRange$json = {
  '1': 'StepRange',
  '2': [
    {'1': 'start', '3': 1, '4': 1, '5': 5, '10': 'start'},
    {'1': 'end', '3': 2, '4': 1, '5': 5, '10': 'end'},
  ],
};

/// Descriptor for `StepRange`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List stepRangeDescriptor = $convert.base64Decode(
    'CglTdGVwUmFuZ2USFAoFc3RhcnQYASABKAVSBXN0YXJ0EhAKA2VuZBgCIAEoBVIDZW5k');

@$core.Deprecated('Use scanFrameDescriptor instead')
const ScanFrame$json = {
  '1': 'ScanFrame',
  '2': [
    {'1': 'scanner_id', '3': 1, '4': 1, '5': 9, '10': 'scannerId'},
    {'1': 'connected', '3': 2, '4': 1, '5': 8, '10': 'connected'},
    {'1': 'message', '3': 3, '4': 1, '5': 9, '10': 'message'},
    {'1': 'model', '3': 4, '4': 1, '5': 9, '10': 'model'},
    {'1': 'operating_mode', '3': 5, '4': 1, '5': 5, '10': 'operatingMode'},
    {'1': 'area_number', '3': 6, '4': 1, '5': 5, '10': 'areaNumber'},
    {'1': 'area_name', '3': 7, '4': 1, '5': 9, '10': 'areaName'},
    {'1': 'error', '3': 8, '4': 1, '5': 8, '10': 'error'},
    {'1': 'error_display', '3': 9, '4': 1, '5': 9, '10': 'errorDisplay'},
    {'1': 'lockout', '3': 10, '4': 1, '5': 8, '10': 'lockout'},
    {'1': 'protection', '3': 11, '4': 3, '5': 8, '10': 'protection'},
    {'1': 'warning', '3': 12, '4': 3, '5': 8, '10': 'warning'},
    {'1': 'contamination', '3': 13, '4': 1, '5': 8, '10': 'contamination'},
    {'1': 'laser_off', '3': 14, '4': 1, '5': 8, '10': 'laserOff'},
    {'1': 'timestamp', '3': 15, '4': 1, '5': 13, '10': 'timestamp'},
    {'1': 'distances', '3': 16, '4': 3, '5': 13, '10': 'distances'},
    {
      '1': 'protection_hits',
      '3': 17,
      '4': 3,
      '5': 11,
      '6': '.uam.v1.StepRange',
      '10': 'protectionHits'
    },
    {
      '1': 'warning_hits',
      '3': 18,
      '4': 3,
      '5': 11,
      '6': '.uam.v1.StepRange',
      '10': 'warningHits'
    },
    {'1': 'zone_mismatch', '3': 19, '4': 1, '5': 8, '10': 'zoneMismatch'},
  ],
};

/// Descriptor for `ScanFrame`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List scanFrameDescriptor = $convert.base64Decode(
    'CglTY2FuRnJhbWUSHQoKc2Nhbm5lcl9pZBgBIAEoCVIJc2Nhbm5lcklkEhwKCWNvbm5lY3RlZB'
    'gCIAEoCFIJY29ubmVjdGVkEhgKB21lc3NhZ2UYAyABKAlSB21lc3NhZ2USFAoFbW9kZWwYBCAB'
    'KAlSBW1vZGVsEiUKDm9wZXJhdGluZ19tb2RlGAUgASgFUg1vcGVyYXRpbmdNb2RlEh8KC2FyZW'
    'FfbnVtYmVyGAYgASgFUgphcmVhTnVtYmVyEhsKCWFyZWFfbmFtZRgHIAEoCVIIYXJlYU5hbWUS'
    'FAoFZXJyb3IYCCABKAhSBWVycm9yEiMKDWVycm9yX2Rpc3BsYXkYCSABKAlSDGVycm9yRGlzcG'
    'xheRIYCgdsb2Nrb3V0GAogASgIUgdsb2Nrb3V0Eh4KCnByb3RlY3Rpb24YCyADKAhSCnByb3Rl'
    'Y3Rpb24SGAoHd2FybmluZxgMIAMoCFIHd2FybmluZxIkCg1jb250YW1pbmF0aW9uGA0gASgIUg'
    '1jb250YW1pbmF0aW9uEhsKCWxhc2VyX29mZhgOIAEoCFIIbGFzZXJPZmYSHAoJdGltZXN0YW1w'
    'GA8gASgNUgl0aW1lc3RhbXASHAoJZGlzdGFuY2VzGBAgAygNUglkaXN0YW5jZXMSOgoPcHJvdG'
    'VjdGlvbl9oaXRzGBEgAygLMhEudWFtLnYxLlN0ZXBSYW5nZVIOcHJvdGVjdGlvbkhpdHMSNAoM'
    'd2FybmluZ19oaXRzGBIgAygLMhEudWFtLnYxLlN0ZXBSYW5nZVILd2FybmluZ0hpdHMSIwoNem'
    '9uZV9taXNtYXRjaBgTIAEoCFIMem9uZU1pc21hdGNo');

@$core.Deprecated('Use zoneDescriptor instead')
const Zone$json = {
  '1': 'Zone',
  '2': [
    {'1': 'kind', '3': 1, '4': 1, '5': 9, '10': 'kind'},
    {
      '1': 'points',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.uam.v1.Point',
      '10': 'points'
    },
  ],
};

/// Descriptor for `Zone`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List zoneDescriptor = $convert.base64Decode(
    'CgRab25lEhIKBGtpbmQYASABKAlSBGtpbmQSJQoGcG9pbnRzGAIgAygLMg0udWFtLnYxLlBvaW'
    '50UgZwb2ludHM=');

@$core.Deprecated('Use areaDescriptor instead')
const Area$json = {
  '1': 'Area',
  '2': [
    {'1': 'number', '3': 1, '4': 1, '5': 5, '10': 'number'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'zones', '3': 3, '4': 3, '5': 11, '6': '.uam.v1.Zone', '10': 'zones'},
    {'1': 'xml_index', '3': 4, '4': 1, '5': 5, '10': 'xmlIndex'},
  ],
};

/// Descriptor for `Area`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List areaDescriptor = $convert.base64Decode(
    'CgRBcmVhEhYKBm51bWJlchgBIAEoBVIGbnVtYmVyEhIKBG5hbWUYAiABKAlSBG5hbWUSIgoFem'
    '9uZXMYAyADKAsyDC51YW0udjEuWm9uZVIFem9uZXMSGwoJeG1sX2luZGV4GAQgASgFUgh4bWxJ'
    'bmRleA==');

@$core.Deprecated('Use areaSetDescriptor instead')
const AreaSet$json = {
  '1': 'AreaSet',
  '2': [
    {'1': 'model', '3': 1, '4': 1, '5': 9, '10': 'model'},
    {
      '1': 'mount',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.uam.v1.Mount',
      '10': 'mount'
    },
    {'1': 'areas', '3': 3, '4': 3, '5': 11, '6': '.uam.v1.Area', '10': 'areas'},
  ],
};

/// Descriptor for `AreaSet`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List areaSetDescriptor = $convert.base64Decode(
    'CgdBcmVhU2V0EhQKBW1vZGVsGAEgASgJUgVtb2RlbBIjCgVtb3VudBgCIAEoCzINLnVhbS52MS'
    '5Nb3VudFIFbW91bnQSIgoFYXJlYXMYAyADKAsyDC51YW0udjEuQXJlYVIFYXJlYXM=');

@$core.Deprecated('Use getAreasRequestDescriptor instead')
const GetAreasRequest$json = {
  '1': 'GetAreasRequest',
  '2': [
    {'1': 'scanner_id', '3': 1, '4': 1, '5': 9, '10': 'scannerId'},
  ],
};

/// Descriptor for `GetAreasRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getAreasRequestDescriptor = $convert.base64Decode(
    'Cg9HZXRBcmVhc1JlcXVlc3QSHQoKc2Nhbm5lcl9pZBgBIAEoCVIJc2Nhbm5lcklk');

@$core.Deprecated('Use saveAreasRequestDescriptor instead')
const SaveAreasRequest$json = {
  '1': 'SaveAreasRequest',
  '2': [
    {'1': 'scanner_id', '3': 1, '4': 1, '5': 9, '10': 'scannerId'},
    {
      '1': 'areas',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.uam.v1.AreaSet',
      '10': 'areas'
    },
  ],
};

/// Descriptor for `SaveAreasRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List saveAreasRequestDescriptor = $convert.base64Decode(
    'ChBTYXZlQXJlYXNSZXF1ZXN0Eh0KCnNjYW5uZXJfaWQYASABKAlSCXNjYW5uZXJJZBIlCgVhcm'
    'VhcxgCIAEoCzIPLnVhbS52MS5BcmVhU2V0UgVhcmVhcw==');

@$core.Deprecated('Use readAreasFromScannerRequestDescriptor instead')
const ReadAreasFromScannerRequest$json = {
  '1': 'ReadAreasFromScannerRequest',
  '2': [
    {'1': 'scanner_id', '3': 1, '4': 1, '5': 9, '10': 'scannerId'},
    {'1': 'numbers', '3': 2, '4': 3, '5': 5, '10': 'numbers'},
  ],
};

/// Descriptor for `ReadAreasFromScannerRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List readAreasFromScannerRequestDescriptor =
    $convert.base64Decode(
        'ChtSZWFkQXJlYXNGcm9tU2Nhbm5lclJlcXVlc3QSHQoKc2Nhbm5lcl9pZBgBIAEoCVIJc2Nhbm'
        '5lcklkEhgKB251bWJlcnMYAiADKAVSB251bWJlcnM=');

@$core.Deprecated('Use importAreaFileRequestDescriptor instead')
const ImportAreaFileRequest$json = {
  '1': 'ImportAreaFileRequest',
  '2': [
    {'1': 'content', '3': 1, '4': 1, '5': 12, '10': 'content'},
    {'1': 'model', '3': 2, '4': 1, '5': 9, '10': 'model'},
  ],
};

/// Descriptor for `ImportAreaFileRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List importAreaFileRequestDescriptor = $convert.base64Decode(
    'ChVJbXBvcnRBcmVhRmlsZVJlcXVlc3QSGAoHY29udGVudBgBIAEoDFIHY29udGVudBIUCgVtb2'
    'RlbBgCIAEoCVIFbW9kZWw=');

@$core.Deprecated('Use importAreaFileResponseDescriptor instead')
const ImportAreaFileResponse$json = {
  '1': 'ImportAreaFileResponse',
  '2': [
    {
      '1': 'areas',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.uam.v1.AreaSet',
      '10': 'areas'
    },
    {'1': 'source_xml', '3': 2, '4': 1, '5': 9, '10': 'sourceXml'},
  ],
};

/// Descriptor for `ImportAreaFileResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List importAreaFileResponseDescriptor =
    $convert.base64Decode(
        'ChZJbXBvcnRBcmVhRmlsZVJlc3BvbnNlEiUKBWFyZWFzGAEgASgLMg8udWFtLnYxLkFyZWFTZX'
        'RSBWFyZWFzEh0KCnNvdXJjZV94bWwYAiABKAlSCXNvdXJjZVhtbA==');

@$core.Deprecated('Use responseOptionDescriptor instead')
const ResponseOption$json = {
  '1': 'ResponseOption',
  '2': [
    {'1': 'on_delay_ms', '3': 1, '4': 1, '5': 5, '10': 'onDelayMs'},
    {'1': 'off_delay_ms', '3': 2, '4': 1, '5': 5, '10': 'offDelayMs'},
    {'1': 'min_width_mm', '3': 3, '4': 1, '5': 5, '10': 'minWidthMm'},
  ],
};

/// Descriptor for `ResponseOption`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List responseOptionDescriptor = $convert.base64Decode(
    'Cg5SZXNwb25zZU9wdGlvbhIeCgtvbl9kZWxheV9tcxgBIAEoBVIJb25EZWxheU1zEiAKDG9mZl'
    '9kZWxheV9tcxgCIAEoBVIKb2ZmRGVsYXlNcxIgCgxtaW5fd2lkdGhfbW0YAyABKAVSCm1pbldp'
    'ZHRoTW0=');

@$core.Deprecated('Use exportXmlRequestDescriptor instead')
const ExportXmlRequest$json = {
  '1': 'ExportXmlRequest',
  '2': [
    {
      '1': 'areas',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.uam.v1.AreaSet',
      '10': 'areas'
    },
    {'1': 'source_xml', '3': 2, '4': 1, '5': 9, '10': 'sourceXml'},
    {'1': 'only_area', '3': 3, '4': 1, '5': 5, '10': 'onlyArea'},
    {
      '1': 'option',
      '3': 4,
      '4': 1,
      '5': 11,
      '6': '.uam.v1.ResponseOption',
      '10': 'option'
    },
  ],
};

/// Descriptor for `ExportXmlRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List exportXmlRequestDescriptor = $convert.base64Decode(
    'ChBFeHBvcnRYbWxSZXF1ZXN0EiUKBWFyZWFzGAEgASgLMg8udWFtLnYxLkFyZWFTZXRSBWFyZW'
    'FzEh0KCnNvdXJjZV94bWwYAiABKAlSCXNvdXJjZVhtbBIbCglvbmx5X2FyZWEYAyABKAVSCG9u'
    'bHlBcmVhEi4KBm9wdGlvbhgEIAEoCzIWLnVhbS52MS5SZXNwb25zZU9wdGlvblIGb3B0aW9u');

@$core.Deprecated('Use exportXmlResponseDescriptor instead')
const ExportXmlResponse$json = {
  '1': 'ExportXmlResponse',
  '2': [
    {'1': 'xml', '3': 1, '4': 1, '5': 9, '10': 'xml'},
    {'1': 'notes', '3': 2, '4': 3, '5': 9, '10': 'notes'},
    {'1': 'blocked', '3': 3, '4': 1, '5': 8, '10': 'blocked'},
  ],
};

/// Descriptor for `ExportXmlResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List exportXmlResponseDescriptor = $convert.base64Decode(
    'ChFFeHBvcnRYbWxSZXNwb25zZRIQCgN4bWwYASABKAlSA3htbBIUCgVub3RlcxgCIAMoCVIFbm'
    '90ZXMSGAoHYmxvY2tlZBgDIAEoCFIHYmxvY2tlZA==');

@$core.Deprecated('Use exportJsonRequestDescriptor instead')
const ExportJsonRequest$json = {
  '1': 'ExportJsonRequest',
  '2': [
    {
      '1': 'areas',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.uam.v1.AreaSet',
      '10': 'areas'
    },
  ],
};

/// Descriptor for `ExportJsonRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List exportJsonRequestDescriptor = $convert.base64Decode(
    'ChFFeHBvcnRKc29uUmVxdWVzdBIlCgVhcmVhcxgBIAEoCzIPLnVhbS52MS5BcmVhU2V0UgVhcm'
    'Vhcw==');

@$core.Deprecated('Use exportJsonResponseDescriptor instead')
const ExportJsonResponse$json = {
  '1': 'ExportJsonResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `ExportJsonResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List exportJsonResponseDescriptor = $convert
    .base64Decode('ChJFeHBvcnRKc29uUmVzcG9uc2USEgoEanNvbhgBIAEoCVIEanNvbg==');

@$core.Deprecated('Use validateRequestDescriptor instead')
const ValidateRequest$json = {
  '1': 'ValidateRequest',
  '2': [
    {
      '1': 'areas',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.uam.v1.AreaSet',
      '10': 'areas'
    },
    {'1': 'only_area', '3': 2, '4': 1, '5': 5, '10': 'onlyArea'},
  ],
};

/// Descriptor for `ValidateRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List validateRequestDescriptor = $convert.base64Decode(
    'Cg9WYWxpZGF0ZVJlcXVlc3QSJQoFYXJlYXMYASABKAsyDy51YW0udjEuQXJlYVNldFIFYXJlYX'
    'MSGwoJb25seV9hcmVhGAIgASgFUghvbmx5QXJlYQ==');

@$core.Deprecated('Use issueDescriptor instead')
const Issue$json = {
  '1': 'Issue',
  '2': [
    {'1': 'level', '3': 1, '4': 1, '5': 9, '10': 'level'},
    {'1': 'text', '3': 2, '4': 1, '5': 9, '10': 'text'},
  ],
};

/// Descriptor for `Issue`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List issueDescriptor = $convert.base64Decode(
    'CgVJc3N1ZRIUCgVsZXZlbBgBIAEoCVIFbGV2ZWwSEgoEdGV4dBgCIAEoCVIEdGV4dA==');

@$core.Deprecated('Use validateResponseDescriptor instead')
const ValidateResponse$json = {
  '1': 'ValidateResponse',
  '2': [
    {
      '1': 'issues',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.uam.v1.Issue',
      '10': 'issues'
    },
    {
      '1': 'project_designer_settings',
      '3': 2,
      '4': 3,
      '5': 9,
      '10': 'projectDesignerSettings'
    },
  ],
};

/// Descriptor for `ValidateResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List validateResponseDescriptor = $convert.base64Decode(
    'ChBWYWxpZGF0ZVJlc3BvbnNlEiUKBmlzc3VlcxgBIAMoCzINLnVhbS52MS5Jc3N1ZVIGaXNzdW'
    'VzEjoKGXByb2plY3RfZGVzaWduZXJfc2V0dGluZ3MYAiADKAlSF3Byb2plY3REZXNpZ25lclNl'
    'dHRpbmdz');

@$core.Deprecated('Use diagnoseRequestDescriptor instead')
const DiagnoseRequest$json = {
  '1': 'DiagnoseRequest',
  '2': [
    {'1': 'host', '3': 1, '4': 1, '5': 9, '10': 'host'},
    {'1': 'port', '3': 2, '4': 1, '5': 5, '10': 'port'},
  ],
};

/// Descriptor for `DiagnoseRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List diagnoseRequestDescriptor = $convert.base64Decode(
    'Cg9EaWFnbm9zZVJlcXVlc3QSEgoEaG9zdBgBIAEoCVIEaG9zdBISCgRwb3J0GAIgASgFUgRwb3'
    'J0');

@$core.Deprecated('Use diagnoseStepDescriptor instead')
const DiagnoseStep$json = {
  '1': 'DiagnoseStep',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
    {'1': 'ok', '3': 2, '4': 1, '5': 8, '10': 'ok'},
    {'1': 'detail', '3': 3, '4': 1, '5': 9, '10': 'detail'},
  ],
};

/// Descriptor for `DiagnoseStep`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List diagnoseStepDescriptor = $convert.base64Decode(
    'CgxEaWFnbm9zZVN0ZXASEgoEbmFtZRgBIAEoCVIEbmFtZRIOCgJvaxgCIAEoCFICb2sSFgoGZG'
    'V0YWlsGAMgASgJUgZkZXRhaWw=');

@$core.Deprecated('Use diagnoseResponseDescriptor instead')
const DiagnoseResponse$json = {
  '1': 'DiagnoseResponse',
  '2': [
    {
      '1': 'steps',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.uam.v1.DiagnoseStep',
      '10': 'steps'
    },
    {'1': 'advice', '3': 2, '4': 1, '5': 9, '10': 'advice'},
  ],
};

/// Descriptor for `DiagnoseResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List diagnoseResponseDescriptor = $convert.base64Decode(
    'ChBEaWFnbm9zZVJlc3BvbnNlEioKBXN0ZXBzGAEgAygLMhQudWFtLnYxLkRpYWdub3NlU3RlcF'
    'IFc3RlcHMSFgoGYWR2aWNlGAIgASgJUgZhZHZpY2U=');
