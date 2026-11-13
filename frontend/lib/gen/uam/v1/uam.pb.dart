// This is a generated file - do not edit.
//
// Generated from uam/v1/uam.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:protobuf/protobuf.dart' as $pb;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class Point extends $pb.GeneratedMessage {
  factory Point({
    $core.double? x,
    $core.double? y,
  }) {
    final result = Point._();
    if (x != null) result.x = x;
    if (y != null) result.y = y;
    return result;
  }

  Point._();

  factory Point.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Point()..mergeFromBuffer(data, registry);
  factory Point.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Point()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Point',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'uam.v1'),
      createEmptyInstance: Point.$_createMessage)
    ..aD(1, _omitFieldNames ? '' : 'x')
    ..aD(2, _omitFieldNames ? '' : 'y')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Point clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Point copyWith(void Function(Point) updates) =>
      super.copyWith((message) => updates(message as Point)) as Point;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Point() / Point.new instead')
  static Point create() => Point._();
  static $pb.GeneratedMessage $_createMessage() => Point._();
  @$core.override
  Point createEmptyInstance() => Point._();
  @$core.pragma('dart2js:noInline')
  static Point getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Point>(Point.$_createMessage);
  static Point? _defaultInstance;

  @$pb.TagNumber(1)
  $core.double get x => $_getN(0);
  @$pb.TagNumber(1)
  set x($core.double value) => $_setDouble(0, value);
  @$pb.TagNumber(1)
  $core.bool hasX() => $_has(0);
  @$pb.TagNumber(1)
  void clearX() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.double get y => $_getN(1);
  @$pb.TagNumber(2)
  set y($core.double value) => $_setDouble(1, value);
  @$pb.TagNumber(2)
  $core.bool hasY() => $_has(1);
  @$pb.TagNumber(2)
  void clearY() => $_clearField(2);
}

/// Scanner pose in the robot frame (x forward, y left, z up).
class Mount extends $pb.GeneratedMessage {
  factory Mount({
    $core.double? x,
    $core.double? y,
    $core.double? z,
    $core.double? yawDeg,
  }) {
    final result = Mount._();
    if (x != null) result.x = x;
    if (y != null) result.y = y;
    if (z != null) result.z = z;
    if (yawDeg != null) result.yawDeg = yawDeg;
    return result;
  }

  Mount._();

  factory Mount.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Mount()..mergeFromBuffer(data, registry);
  factory Mount.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Mount()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Mount',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'uam.v1'),
      createEmptyInstance: Mount.$_createMessage)
    ..aD(1, _omitFieldNames ? '' : 'x')
    ..aD(2, _omitFieldNames ? '' : 'y')
    ..aD(3, _omitFieldNames ? '' : 'z')
    ..aD(4, _omitFieldNames ? '' : 'yawDeg')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Mount clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Mount copyWith(void Function(Mount) updates) =>
      super.copyWith((message) => updates(message as Mount)) as Mount;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Mount() / Mount.new instead')
  static Mount create() => Mount._();
  static $pb.GeneratedMessage $_createMessage() => Mount._();
  @$core.override
  Mount createEmptyInstance() => Mount._();
  @$core.pragma('dart2js:noInline')
  static Mount getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Mount>(Mount.$_createMessage);
  static Mount? _defaultInstance;

  @$pb.TagNumber(1)
  $core.double get x => $_getN(0);
  @$pb.TagNumber(1)
  set x($core.double value) => $_setDouble(0, value);
  @$pb.TagNumber(1)
  $core.bool hasX() => $_has(0);
  @$pb.TagNumber(1)
  void clearX() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.double get y => $_getN(1);
  @$pb.TagNumber(2)
  set y($core.double value) => $_setDouble(1, value);
  @$pb.TagNumber(2)
  $core.bool hasY() => $_has(1);
  @$pb.TagNumber(2)
  void clearY() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.double get z => $_getN(2);
  @$pb.TagNumber(3)
  set z($core.double value) => $_setDouble(2, value);
  @$pb.TagNumber(3)
  $core.bool hasZ() => $_has(2);
  @$pb.TagNumber(3)
  void clearZ() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.double get yawDeg => $_getN(3);
  @$pb.TagNumber(4)
  set yawDeg($core.double value) => $_setDouble(3, value);
  @$pb.TagNumber(4)
  $core.bool hasYawDeg() => $_has(3);
  @$pb.TagNumber(4)
  void clearYawDeg() => $_clearField(4);
}

class Scanner extends $pb.GeneratedMessage {
  factory Scanner({
    $core.String? id,
    $core.String? name,
    $core.String? host,
    $core.int? port,
    $core.String? mode,
    $core.String? simulate,
    Mount? mount,
  }) {
    final result = Scanner._();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (host != null) result.host = host;
    if (port != null) result.port = port;
    if (mode != null) result.mode = mode;
    if (simulate != null) result.simulate = simulate;
    if (mount != null) result.mount = mount;
    return result;
  }

  Scanner._();

  factory Scanner.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Scanner()..mergeFromBuffer(data, registry);
  factory Scanner.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Scanner()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Scanner',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'uam.v1'),
      createEmptyInstance: Scanner.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOS(3, _omitFieldNames ? '' : 'host')
    ..aI(4, _omitFieldNames ? '' : 'port')
    ..aOS(5, _omitFieldNames ? '' : 'mode')
    ..aOS(6, _omitFieldNames ? '' : 'simulate')
    ..aOM<Mount>(7, _omitFieldNames ? '' : 'mount',
        subBuilder: Mount.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Scanner clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Scanner copyWith(void Function(Scanner) updates) =>
      super.copyWith((message) => updates(message as Scanner)) as Scanner;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Scanner() / Scanner.new instead')
  static Scanner create() => Scanner._();
  static $pb.GeneratedMessage $_createMessage() => Scanner._();
  @$core.override
  Scanner createEmptyInstance() => Scanner._();
  @$core.pragma('dart2js:noInline')
  static Scanner getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Scanner>(Scanner.$_createMessage);
  static Scanner? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get host => $_getSZ(2);
  @$pb.TagNumber(3)
  set host($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasHost() => $_has(2);
  @$pb.TagNumber(3)
  void clearHost() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get port => $_getIZ(3);
  @$pb.TagNumber(4)
  set port($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPort() => $_has(3);
  @$pb.TagNumber(4)
  void clearPort() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get mode => $_getSZ(4);
  @$pb.TagNumber(5)
  set mode($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasMode() => $_has(4);
  @$pb.TagNumber(5)
  void clearMode() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get simulate => $_getSZ(5);
  @$pb.TagNumber(6)
  set simulate($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasSimulate() => $_has(5);
  @$pb.TagNumber(6)
  void clearSimulate() => $_clearField(6);

  @$pb.TagNumber(7)
  Mount get mount => $_getN(6);
  @$pb.TagNumber(7)
  set mount(Mount value) => $_setField(7, value);
  @$pb.TagNumber(7)
  $core.bool hasMount() => $_has(6);
  @$pb.TagNumber(7)
  void clearMount() => $_clearField(7);
  @$pb.TagNumber(7)
  Mount ensureMount() => $_ensure(6);
}

class Robot extends $pb.GeneratedMessage {
  factory Robot({
    $core.String? name,
    $core.Iterable<Point>? footprint,
    $core.double? heightMm,
    Model? model,
  }) {
    final result = Robot._();
    if (name != null) result.name = name;
    if (footprint != null) result.footprint.addAll(footprint);
    if (heightMm != null) result.heightMm = heightMm;
    if (model != null) result.model = model;
    return result;
  }

  Robot._();

  factory Robot.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Robot()..mergeFromBuffer(data, registry);
  factory Robot.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Robot()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Robot',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'uam.v1'),
      createEmptyInstance: Robot.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..pPM<Point>(2, _omitFieldNames ? '' : 'footprint',
        subBuilder: Point.$_createMessage)
    ..aD(3, _omitFieldNames ? '' : 'heightMm')
    ..aOM<Model>(4, _omitFieldNames ? '' : 'model',
        subBuilder: Model.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Robot clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Robot copyWith(void Function(Robot) updates) =>
      super.copyWith((message) => updates(message as Robot)) as Robot;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Robot() / Robot.new instead')
  static Robot create() => Robot._();
  static $pb.GeneratedMessage $_createMessage() => Robot._();
  @$core.override
  Robot createEmptyInstance() => Robot._();
  @$core.pragma('dart2js:noInline')
  static Robot getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Robot>(Robot.$_createMessage);
  static Robot? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<Point> get footprint => $_getList(1);

  @$pb.TagNumber(3)
  $core.double get heightMm => $_getN(2);
  @$pb.TagNumber(3)
  set heightMm($core.double value) => $_setDouble(2, value);
  @$pb.TagNumber(3)
  $core.bool hasHeightMm() => $_has(2);
  @$pb.TagNumber(3)
  void clearHeightMm() => $_clearField(3);

  @$pb.TagNumber(4)
  Model get model => $_getN(3);
  @$pb.TagNumber(4)
  set model(Model value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasModel() => $_has(3);
  @$pb.TagNumber(4)
  void clearModel() => $_clearField(4);
  @$pb.TagNumber(4)
  Model ensureModel() => $_ensure(3);
}

class Config extends $pb.GeneratedMessage {
  factory Config({
    Robot? robot,
    $core.Iterable<Scanner>? scanners,
    Model? scannerModel,
  }) {
    final result = Config._();
    if (robot != null) result.robot = robot;
    if (scanners != null) result.scanners.addAll(scanners);
    if (scannerModel != null) result.scannerModel = scannerModel;
    return result;
  }

  Config._();

  factory Config.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Config()..mergeFromBuffer(data, registry);
  factory Config.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Config()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Config',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'uam.v1'),
      createEmptyInstance: Config.$_createMessage)
    ..aOM<Robot>(1, _omitFieldNames ? '' : 'robot',
        subBuilder: Robot.$_createMessage)
    ..pPM<Scanner>(2, _omitFieldNames ? '' : 'scanners',
        subBuilder: Scanner.$_createMessage)
    ..aOM<Model>(3, _omitFieldNames ? '' : 'scannerModel',
        subBuilder: Model.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Config clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Config copyWith(void Function(Config) updates) =>
      super.copyWith((message) => updates(message as Config)) as Config;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Config() / Config.new instead')
  static Config create() => Config._();
  static $pb.GeneratedMessage $_createMessage() => Config._();
  @$core.override
  Config createEmptyInstance() => Config._();
  @$core.pragma('dart2js:noInline')
  static Config getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Config>(Config.$_createMessage);
  static Config? _defaultInstance;

  @$pb.TagNumber(1)
  Robot get robot => $_getN(0);
  @$pb.TagNumber(1)
  set robot(Robot value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasRobot() => $_has(0);
  @$pb.TagNumber(1)
  void clearRobot() => $_clearField(1);
  @$pb.TagNumber(1)
  Robot ensureRobot() => $_ensure(0);

  @$pb.TagNumber(2)
  $pb.PbList<Scanner> get scanners => $_getList(1);

  /// One UAM shape for every scanner, placed in each scanner's frame (origin = optical centre,
  /// x forward, y left, z up).
  @$pb.TagNumber(3)
  Model get scannerModel => $_getN(2);
  @$pb.TagNumber(3)
  set scannerModel(Model value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasScannerModel() => $_has(2);
  @$pb.TagNumber(3)
  void clearScannerModel() => $_clearField(3);
  @$pb.TagNumber(3)
  Model ensureScannerModel() => $_ensure(2);
}

/// Where a model sits: p' = R(roll, pitch, yaw) * (p * scale) + (x, y, z), in mm and degrees.
class ModelPose extends $pb.GeneratedMessage {
  factory ModelPose({
    $core.double? x,
    $core.double? y,
    $core.double? z,
    $core.double? rollDeg,
    $core.double? pitchDeg,
    $core.double? yawDeg,
    $core.double? scale,
  }) {
    final result = ModelPose._();
    if (x != null) result.x = x;
    if (y != null) result.y = y;
    if (z != null) result.z = z;
    if (rollDeg != null) result.rollDeg = rollDeg;
    if (pitchDeg != null) result.pitchDeg = pitchDeg;
    if (yawDeg != null) result.yawDeg = yawDeg;
    if (scale != null) result.scale = scale;
    return result;
  }

  ModelPose._();

  factory ModelPose.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ModelPose()..mergeFromBuffer(data, registry);
  factory ModelPose.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ModelPose()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ModelPose',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'uam.v1'),
      createEmptyInstance: ModelPose.$_createMessage)
    ..aD(1, _omitFieldNames ? '' : 'x')
    ..aD(2, _omitFieldNames ? '' : 'y')
    ..aD(3, _omitFieldNames ? '' : 'z')
    ..aD(4, _omitFieldNames ? '' : 'rollDeg')
    ..aD(5, _omitFieldNames ? '' : 'pitchDeg')
    ..aD(6, _omitFieldNames ? '' : 'yawDeg')
    ..aD(7, _omitFieldNames ? '' : 'scale')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ModelPose clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ModelPose copyWith(void Function(ModelPose) updates) =>
      super.copyWith((message) => updates(message as ModelPose)) as ModelPose;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ModelPose() / ModelPose.new instead')
  static ModelPose create() => ModelPose._();
  static $pb.GeneratedMessage $_createMessage() => ModelPose._();
  @$core.override
  ModelPose createEmptyInstance() => ModelPose._();
  @$core.pragma('dart2js:noInline')
  static ModelPose getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ModelPose>(ModelPose.$_createMessage);
  static ModelPose? _defaultInstance;

  @$pb.TagNumber(1)
  $core.double get x => $_getN(0);
  @$pb.TagNumber(1)
  set x($core.double value) => $_setDouble(0, value);
  @$pb.TagNumber(1)
  $core.bool hasX() => $_has(0);
  @$pb.TagNumber(1)
  void clearX() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.double get y => $_getN(1);
  @$pb.TagNumber(2)
  set y($core.double value) => $_setDouble(1, value);
  @$pb.TagNumber(2)
  $core.bool hasY() => $_has(1);
  @$pb.TagNumber(2)
  void clearY() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.double get z => $_getN(2);
  @$pb.TagNumber(3)
  set z($core.double value) => $_setDouble(2, value);
  @$pb.TagNumber(3)
  $core.bool hasZ() => $_has(2);
  @$pb.TagNumber(3)
  void clearZ() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.double get rollDeg => $_getN(3);
  @$pb.TagNumber(4)
  set rollDeg($core.double value) => $_setDouble(3, value);
  @$pb.TagNumber(4)
  $core.bool hasRollDeg() => $_has(3);
  @$pb.TagNumber(4)
  void clearRollDeg() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.double get pitchDeg => $_getN(4);
  @$pb.TagNumber(5)
  set pitchDeg($core.double value) => $_setDouble(4, value);
  @$pb.TagNumber(5)
  $core.bool hasPitchDeg() => $_has(4);
  @$pb.TagNumber(5)
  void clearPitchDeg() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.double get yawDeg => $_getN(5);
  @$pb.TagNumber(6)
  set yawDeg($core.double value) => $_setDouble(5, value);
  @$pb.TagNumber(6)
  $core.bool hasYawDeg() => $_has(5);
  @$pb.TagNumber(6)
  void clearYawDeg() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.double get scale => $_getN(6);
  @$pb.TagNumber(7)
  set scale($core.double value) => $_setDouble(6, value);
  @$pb.TagNumber(7)
  $core.bool hasScale() => $_has(6);
  @$pb.TagNumber(7)
  void clearScale() => $_clearField(7);
}

class Model extends $pb.GeneratedMessage {
  factory Model({
    $core.String? fileName,
    $core.int? triangles,
    ModelPose? pose,
    $fixnum.Int64? revision,
  }) {
    final result = Model._();
    if (fileName != null) result.fileName = fileName;
    if (triangles != null) result.triangles = triangles;
    if (pose != null) result.pose = pose;
    if (revision != null) result.revision = revision;
    return result;
  }

  Model._();

  factory Model.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Model()..mergeFromBuffer(data, registry);
  factory Model.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Model()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Model',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'uam.v1'),
      createEmptyInstance: Model.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'fileName')
    ..aI(2, _omitFieldNames ? '' : 'triangles', fieldType: $pb.PbFieldType.OU3)
    ..aOM<ModelPose>(3, _omitFieldNames ? '' : 'pose',
        subBuilder: ModelPose.$_createMessage)
    ..a<$fixnum.Int64>(
        4, _omitFieldNames ? '' : 'revision', $pb.PbFieldType.OU6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Model clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Model copyWith(void Function(Model) updates) =>
      super.copyWith((message) => updates(message as Model)) as Model;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Model() / Model.new instead')
  static Model create() => Model._();
  static $pb.GeneratedMessage $_createMessage() => Model._();
  @$core.override
  Model createEmptyInstance() => Model._();
  @$core.pragma('dart2js:noInline')
  static Model getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Model>(Model.$_createMessage);
  static Model? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get fileName => $_getSZ(0);
  @$pb.TagNumber(1)
  set fileName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFileName() => $_has(0);
  @$pb.TagNumber(1)
  void clearFileName() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get triangles => $_getIZ(1);
  @$pb.TagNumber(2)
  set triangles($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTriangles() => $_has(1);
  @$pb.TagNumber(2)
  void clearTriangles() => $_clearField(2);

  @$pb.TagNumber(3)
  ModelPose get pose => $_getN(2);
  @$pb.TagNumber(3)
  set pose(ModelPose value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasPose() => $_has(2);
  @$pb.TagNumber(3)
  void clearPose() => $_clearField(3);
  @$pb.TagNumber(3)
  ModelPose ensurePose() => $_ensure(2);

  @$pb.TagNumber(4)
  $fixnum.Int64 get revision => $_getI64(3);
  @$pb.TagNumber(4)
  set revision($fixnum.Int64 value) => $_setInt64(3, value);
  @$pb.TagNumber(4)
  $core.bool hasRevision() => $_has(3);
  @$pb.TagNumber(4)
  void clearRevision() => $_clearField(4);
}

class UploadModelRequest extends $pb.GeneratedMessage {
  factory UploadModelRequest({
    $core.String? target,
    $core.String? fileName,
    $core.List<$core.int>? content,
  }) {
    final result = UploadModelRequest._();
    if (target != null) result.target = target;
    if (fileName != null) result.fileName = fileName;
    if (content != null) result.content = content;
    return result;
  }

  UploadModelRequest._();

  factory UploadModelRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UploadModelRequest()..mergeFromBuffer(data, registry);
  factory UploadModelRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UploadModelRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UploadModelRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'uam.v1'),
      createEmptyInstance: UploadModelRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'target')
    ..aOS(2, _omitFieldNames ? '' : 'fileName')
    ..a<$core.List<$core.int>>(
        3, _omitFieldNames ? '' : 'content', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UploadModelRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UploadModelRequest copyWith(void Function(UploadModelRequest) updates) =>
      super.copyWith((message) => updates(message as UploadModelRequest))
          as UploadModelRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use UploadModelRequest() / UploadModelRequest.new instead')
  static UploadModelRequest create() => UploadModelRequest._();
  static $pb.GeneratedMessage $_createMessage() => UploadModelRequest._();
  @$core.override
  UploadModelRequest createEmptyInstance() => UploadModelRequest._();
  @$core.pragma('dart2js:noInline')
  static UploadModelRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UploadModelRequest>(
          UploadModelRequest.$_createMessage);
  static UploadModelRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get target => $_getSZ(0);
  @$pb.TagNumber(1)
  set target($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTarget() => $_has(0);
  @$pb.TagNumber(1)
  void clearTarget() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get fileName => $_getSZ(1);
  @$pb.TagNumber(2)
  set fileName($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasFileName() => $_has(1);
  @$pb.TagNumber(2)
  void clearFileName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.List<$core.int> get content => $_getN(2);
  @$pb.TagNumber(3)
  set content($core.List<$core.int> value) => $_setBytes(2, value);
  @$pb.TagNumber(3)
  $core.bool hasContent() => $_has(2);
  @$pb.TagNumber(3)
  void clearContent() => $_clearField(3);
}

class RemoveModelRequest extends $pb.GeneratedMessage {
  factory RemoveModelRequest({
    $core.String? target,
  }) {
    final result = RemoveModelRequest._();
    if (target != null) result.target = target;
    return result;
  }

  RemoveModelRequest._();

  factory RemoveModelRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RemoveModelRequest()..mergeFromBuffer(data, registry);
  factory RemoveModelRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RemoveModelRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RemoveModelRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'uam.v1'),
      createEmptyInstance: RemoveModelRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'target')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveModelRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveModelRequest copyWith(void Function(RemoveModelRequest) updates) =>
      super.copyWith((message) => updates(message as RemoveModelRequest))
          as RemoveModelRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RemoveModelRequest() / RemoveModelRequest.new instead')
  static RemoveModelRequest create() => RemoveModelRequest._();
  static $pb.GeneratedMessage $_createMessage() => RemoveModelRequest._();
  @$core.override
  RemoveModelRequest createEmptyInstance() => RemoveModelRequest._();
  @$core.pragma('dart2js:noInline')
  static RemoveModelRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RemoveModelRequest>(
          RemoveModelRequest.$_createMessage);
  static RemoveModelRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get target => $_getSZ(0);
  @$pb.TagNumber(1)
  set target($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTarget() => $_has(0);
  @$pb.TagNumber(1)
  void clearTarget() => $_clearField(1);
}

class GetMeshRequest extends $pb.GeneratedMessage {
  factory GetMeshRequest({
    $core.String? target,
  }) {
    final result = GetMeshRequest._();
    if (target != null) result.target = target;
    return result;
  }

  GetMeshRequest._();

  factory GetMeshRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetMeshRequest()..mergeFromBuffer(data, registry);
  factory GetMeshRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetMeshRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetMeshRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'uam.v1'),
      createEmptyInstance: GetMeshRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'target')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetMeshRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetMeshRequest copyWith(void Function(GetMeshRequest) updates) =>
      super.copyWith((message) => updates(message as GetMeshRequest))
          as GetMeshRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetMeshRequest() / GetMeshRequest.new instead')
  static GetMeshRequest create() => GetMeshRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetMeshRequest._();
  @$core.override
  GetMeshRequest createEmptyInstance() => GetMeshRequest._();
  @$core.pragma('dart2js:noInline')
  static GetMeshRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetMeshRequest>(
          GetMeshRequest.$_createMessage);
  static GetMeshRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get target => $_getSZ(0);
  @$pb.TagNumber(1)
  set target($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTarget() => $_has(0);
  @$pb.TagNumber(1)
  void clearTarget() => $_clearField(1);
}

/// Triangle soup in the model's own frame, mm.
class Mesh extends $pb.GeneratedMessage {
  factory Mesh({
    $core.List<$core.int>? positions,
    $core.List<$core.int>? colors,
    $core.int? triangles,
  }) {
    final result = Mesh._();
    if (positions != null) result.positions = positions;
    if (colors != null) result.colors = colors;
    if (triangles != null) result.triangles = triangles;
    return result;
  }

  Mesh._();

  factory Mesh.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Mesh()..mergeFromBuffer(data, registry);
  factory Mesh.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Mesh()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Mesh',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'uam.v1'),
      createEmptyInstance: Mesh.$_createMessage)
    ..a<$core.List<$core.int>>(
        1, _omitFieldNames ? '' : 'positions', $pb.PbFieldType.OY)
    ..a<$core.List<$core.int>>(
        2, _omitFieldNames ? '' : 'colors', $pb.PbFieldType.OY)
    ..aI(3, _omitFieldNames ? '' : 'triangles', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Mesh clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Mesh copyWith(void Function(Mesh) updates) =>
      super.copyWith((message) => updates(message as Mesh)) as Mesh;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Mesh() / Mesh.new instead')
  static Mesh create() => Mesh._();
  static $pb.GeneratedMessage $_createMessage() => Mesh._();
  @$core.override
  Mesh createEmptyInstance() => Mesh._();
  @$core.pragma('dart2js:noInline')
  static Mesh getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Mesh>(Mesh.$_createMessage);
  static Mesh? _defaultInstance;

  @$pb.TagNumber(1)
  $core.List<$core.int> get positions => $_getN(0);
  @$pb.TagNumber(1)
  set positions($core.List<$core.int> value) => $_setBytes(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPositions() => $_has(0);
  @$pb.TagNumber(1)
  void clearPositions() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.List<$core.int> get colors => $_getN(1);
  @$pb.TagNumber(2)
  set colors($core.List<$core.int> value) => $_setBytes(1, value);
  @$pb.TagNumber(2)
  $core.bool hasColors() => $_has(1);
  @$pb.TagNumber(2)
  void clearColors() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get triangles => $_getIZ(2);
  @$pb.TagNumber(3)
  set triangles($core.int value) => $_setUnsignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTriangles() => $_has(2);
  @$pb.TagNumber(3)
  void clearTriangles() => $_clearField(3);
}

class GetConfigRequest extends $pb.GeneratedMessage {
  factory GetConfigRequest() => GetConfigRequest._();

  GetConfigRequest._();

  factory GetConfigRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetConfigRequest()..mergeFromBuffer(data, registry);
  factory GetConfigRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetConfigRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetConfigRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'uam.v1'),
      createEmptyInstance: GetConfigRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetConfigRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetConfigRequest copyWith(void Function(GetConfigRequest) updates) =>
      super.copyWith((message) => updates(message as GetConfigRequest))
          as GetConfigRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetConfigRequest() / GetConfigRequest.new instead')
  static GetConfigRequest create() => GetConfigRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetConfigRequest._();
  @$core.override
  GetConfigRequest createEmptyInstance() => GetConfigRequest._();
  @$core.pragma('dart2js:noInline')
  static GetConfigRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetConfigRequest>(
          GetConfigRequest.$_createMessage);
  static GetConfigRequest? _defaultInstance;
}

class StreamScansRequest extends $pb.GeneratedMessage {
  factory StreamScansRequest({
    $core.Iterable<$core.String>? scannerIds,
    $core.int? maxDurationMs,
  }) {
    final result = StreamScansRequest._();
    if (scannerIds != null) result.scannerIds.addAll(scannerIds);
    if (maxDurationMs != null) result.maxDurationMs = maxDurationMs;
    return result;
  }

  StreamScansRequest._();

  factory StreamScansRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StreamScansRequest()..mergeFromBuffer(data, registry);
  factory StreamScansRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StreamScansRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StreamScansRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'uam.v1'),
      createEmptyInstance: StreamScansRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'scannerIds')
    ..aI(2, _omitFieldNames ? '' : 'maxDurationMs',
        fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StreamScansRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StreamScansRequest copyWith(void Function(StreamScansRequest) updates) =>
      super.copyWith((message) => updates(message as StreamScansRequest))
          as StreamScansRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use StreamScansRequest() / StreamScansRequest.new instead')
  static StreamScansRequest create() => StreamScansRequest._();
  static $pb.GeneratedMessage $_createMessage() => StreamScansRequest._();
  @$core.override
  StreamScansRequest createEmptyInstance() => StreamScansRequest._();
  @$core.pragma('dart2js:noInline')
  static StreamScansRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<StreamScansRequest>(
          StreamScansRequest.$_createMessage);
  static StreamScansRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get scannerIds => $_getList(0);

  @$pb.TagNumber(2)
  $core.int get maxDurationMs => $_getIZ(1);
  @$pb.TagNumber(2)
  set maxDurationMs($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMaxDurationMs() => $_has(1);
  @$pb.TagNumber(2)
  void clearMaxDurationMs() => $_clearField(2);
}

class StepRange extends $pb.GeneratedMessage {
  factory StepRange({
    $core.int? start,
    $core.int? end,
  }) {
    final result = StepRange._();
    if (start != null) result.start = start;
    if (end != null) result.end = end;
    return result;
  }

  StepRange._();

  factory StepRange.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StepRange()..mergeFromBuffer(data, registry);
  factory StepRange.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StepRange()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StepRange',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'uam.v1'),
      createEmptyInstance: StepRange.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'start')
    ..aI(2, _omitFieldNames ? '' : 'end')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StepRange clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StepRange copyWith(void Function(StepRange) updates) =>
      super.copyWith((message) => updates(message as StepRange)) as StepRange;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use StepRange() / StepRange.new instead')
  static StepRange create() => StepRange._();
  static $pb.GeneratedMessage $_createMessage() => StepRange._();
  @$core.override
  StepRange createEmptyInstance() => StepRange._();
  @$core.pragma('dart2js:noInline')
  static StepRange getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<StepRange>(StepRange.$_createMessage);
  static StepRange? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get start => $_getIZ(0);
  @$pb.TagNumber(1)
  set start($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStart() => $_has(0);
  @$pb.TagNumber(1)
  void clearStart() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get end => $_getIZ(1);
  @$pb.TagNumber(2)
  set end($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasEnd() => $_has(1);
  @$pb.TagNumber(2)
  void clearEnd() => $_clearField(2);
}

class ScanFrame extends $pb.GeneratedMessage {
  factory ScanFrame({
    $core.String? scannerId,
    $core.bool? connected,
    $core.String? message,
    $core.String? model,
    $core.int? operatingMode,
    $core.int? areaNumber,
    $core.String? areaName,
    $core.bool? error,
    $core.String? errorDisplay,
    $core.bool? lockout,
    $core.Iterable<$core.bool>? protection,
    $core.Iterable<$core.bool>? warning,
    $core.bool? contamination,
    $core.bool? laserOff,
    $core.int? timestamp,
    $core.Iterable<$core.int>? distances,
    $core.Iterable<StepRange>? protectionHits,
    $core.Iterable<StepRange>? warningHits,
    $core.bool? zoneMismatch,
  }) {
    final result = ScanFrame._();
    if (scannerId != null) result.scannerId = scannerId;
    if (connected != null) result.connected = connected;
    if (message != null) result.message = message;
    if (model != null) result.model = model;
    if (operatingMode != null) result.operatingMode = operatingMode;
    if (areaNumber != null) result.areaNumber = areaNumber;
    if (areaName != null) result.areaName = areaName;
    if (error != null) result.error = error;
    if (errorDisplay != null) result.errorDisplay = errorDisplay;
    if (lockout != null) result.lockout = lockout;
    if (protection != null) result.protection.addAll(protection);
    if (warning != null) result.warning.addAll(warning);
    if (contamination != null) result.contamination = contamination;
    if (laserOff != null) result.laserOff = laserOff;
    if (timestamp != null) result.timestamp = timestamp;
    if (distances != null) result.distances.addAll(distances);
    if (protectionHits != null) result.protectionHits.addAll(protectionHits);
    if (warningHits != null) result.warningHits.addAll(warningHits);
    if (zoneMismatch != null) result.zoneMismatch = zoneMismatch;
    return result;
  }

  ScanFrame._();

  factory ScanFrame.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ScanFrame()..mergeFromBuffer(data, registry);
  factory ScanFrame.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ScanFrame()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ScanFrame',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'uam.v1'),
      createEmptyInstance: ScanFrame.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'scannerId')
    ..aOB(2, _omitFieldNames ? '' : 'connected')
    ..aOS(3, _omitFieldNames ? '' : 'message')
    ..aOS(4, _omitFieldNames ? '' : 'model')
    ..aI(5, _omitFieldNames ? '' : 'operatingMode')
    ..aI(6, _omitFieldNames ? '' : 'areaNumber')
    ..aOS(7, _omitFieldNames ? '' : 'areaName')
    ..aOB(8, _omitFieldNames ? '' : 'error')
    ..aOS(9, _omitFieldNames ? '' : 'errorDisplay')
    ..aOB(10, _omitFieldNames ? '' : 'lockout')
    ..p<$core.bool>(11, _omitFieldNames ? '' : 'protection', $pb.PbFieldType.KB)
    ..p<$core.bool>(12, _omitFieldNames ? '' : 'warning', $pb.PbFieldType.KB)
    ..aOB(13, _omitFieldNames ? '' : 'contamination')
    ..aOB(14, _omitFieldNames ? '' : 'laserOff')
    ..aI(15, _omitFieldNames ? '' : 'timestamp', fieldType: $pb.PbFieldType.OU3)
    ..p<$core.int>(16, _omitFieldNames ? '' : 'distances', $pb.PbFieldType.KU3)
    ..pPM<StepRange>(17, _omitFieldNames ? '' : 'protectionHits',
        subBuilder: StepRange.$_createMessage)
    ..pPM<StepRange>(18, _omitFieldNames ? '' : 'warningHits',
        subBuilder: StepRange.$_createMessage)
    ..aOB(19, _omitFieldNames ? '' : 'zoneMismatch')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ScanFrame clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ScanFrame copyWith(void Function(ScanFrame) updates) =>
      super.copyWith((message) => updates(message as ScanFrame)) as ScanFrame;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ScanFrame() / ScanFrame.new instead')
  static ScanFrame create() => ScanFrame._();
  static $pb.GeneratedMessage $_createMessage() => ScanFrame._();
  @$core.override
  ScanFrame createEmptyInstance() => ScanFrame._();
  @$core.pragma('dart2js:noInline')
  static ScanFrame getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ScanFrame>(ScanFrame.$_createMessage);
  static ScanFrame? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get scannerId => $_getSZ(0);
  @$pb.TagNumber(1)
  set scannerId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasScannerId() => $_has(0);
  @$pb.TagNumber(1)
  void clearScannerId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get connected => $_getBF(1);
  @$pb.TagNumber(2)
  set connected($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasConnected() => $_has(1);
  @$pb.TagNumber(2)
  void clearConnected() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get message => $_getSZ(2);
  @$pb.TagNumber(3)
  set message($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasMessage() => $_has(2);
  @$pb.TagNumber(3)
  void clearMessage() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get model => $_getSZ(3);
  @$pb.TagNumber(4)
  set model($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasModel() => $_has(3);
  @$pb.TagNumber(4)
  void clearModel() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get operatingMode => $_getIZ(4);
  @$pb.TagNumber(5)
  set operatingMode($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasOperatingMode() => $_has(4);
  @$pb.TagNumber(5)
  void clearOperatingMode() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get areaNumber => $_getIZ(5);
  @$pb.TagNumber(6)
  set areaNumber($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasAreaNumber() => $_has(5);
  @$pb.TagNumber(6)
  void clearAreaNumber() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get areaName => $_getSZ(6);
  @$pb.TagNumber(7)
  set areaName($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasAreaName() => $_has(6);
  @$pb.TagNumber(7)
  void clearAreaName() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.bool get error => $_getBF(7);
  @$pb.TagNumber(8)
  set error($core.bool value) => $_setBool(7, value);
  @$pb.TagNumber(8)
  $core.bool hasError() => $_has(7);
  @$pb.TagNumber(8)
  void clearError() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get errorDisplay => $_getSZ(8);
  @$pb.TagNumber(9)
  set errorDisplay($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasErrorDisplay() => $_has(8);
  @$pb.TagNumber(9)
  void clearErrorDisplay() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.bool get lockout => $_getBF(9);
  @$pb.TagNumber(10)
  set lockout($core.bool value) => $_setBool(9, value);
  @$pb.TagNumber(10)
  $core.bool hasLockout() => $_has(9);
  @$pb.TagNumber(10)
  void clearLockout() => $_clearField(10);

  @$pb.TagNumber(11)
  $pb.PbList<$core.bool> get protection => $_getList(10);

  @$pb.TagNumber(12)
  $pb.PbList<$core.bool> get warning => $_getList(11);

  @$pb.TagNumber(13)
  $core.bool get contamination => $_getBF(12);
  @$pb.TagNumber(13)
  set contamination($core.bool value) => $_setBool(12, value);
  @$pb.TagNumber(13)
  $core.bool hasContamination() => $_has(12);
  @$pb.TagNumber(13)
  void clearContamination() => $_clearField(13);

  @$pb.TagNumber(14)
  $core.bool get laserOff => $_getBF(13);
  @$pb.TagNumber(14)
  set laserOff($core.bool value) => $_setBool(13, value);
  @$pb.TagNumber(14)
  $core.bool hasLaserOff() => $_has(13);
  @$pb.TagNumber(14)
  void clearLaserOff() => $_clearField(14);

  @$pb.TagNumber(15)
  $core.int get timestamp => $_getIZ(14);
  @$pb.TagNumber(15)
  set timestamp($core.int value) => $_setUnsignedInt32(14, value);
  @$pb.TagNumber(15)
  $core.bool hasTimestamp() => $_has(14);
  @$pb.TagNumber(15)
  void clearTimestamp() => $_clearField(15);

  @$pb.TagNumber(16)
  $pb.PbList<$core.int> get distances => $_getList(15);

  @$pb.TagNumber(17)
  $pb.PbList<StepRange> get protectionHits => $_getList(16);

  @$pb.TagNumber(18)
  $pb.PbList<StepRange> get warningHits => $_getList(17);

  @$pb.TagNumber(19)
  $core.bool get zoneMismatch => $_getBF(18);
  @$pb.TagNumber(19)
  set zoneMismatch($core.bool value) => $_setBool(18, value);
  @$pb.TagNumber(19)
  $core.bool hasZoneMismatch() => $_has(18);
  @$pb.TagNumber(19)
  void clearZoneMismatch() => $_clearField(19);
}

class Zone extends $pb.GeneratedMessage {
  factory Zone({
    $core.String? kind,
    $core.Iterable<Point>? points,
  }) {
    final result = Zone._();
    if (kind != null) result.kind = kind;
    if (points != null) result.points.addAll(points);
    return result;
  }

  Zone._();

  factory Zone.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Zone()..mergeFromBuffer(data, registry);
  factory Zone.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Zone()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Zone',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'uam.v1'),
      createEmptyInstance: Zone.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'kind')
    ..pPM<Point>(2, _omitFieldNames ? '' : 'points',
        subBuilder: Point.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Zone clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Zone copyWith(void Function(Zone) updates) =>
      super.copyWith((message) => updates(message as Zone)) as Zone;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Zone() / Zone.new instead')
  static Zone create() => Zone._();
  static $pb.GeneratedMessage $_createMessage() => Zone._();
  @$core.override
  Zone createEmptyInstance() => Zone._();
  @$core.pragma('dart2js:noInline')
  static Zone getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Zone>(Zone.$_createMessage);
  static Zone? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get kind => $_getSZ(0);
  @$pb.TagNumber(1)
  set kind($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasKind() => $_has(0);
  @$pb.TagNumber(1)
  void clearKind() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<Point> get points => $_getList(1);
}

class Area extends $pb.GeneratedMessage {
  factory Area({
    $core.int? number,
    $core.String? name,
    $core.Iterable<Zone>? zones,
    $core.int? xmlIndex,
  }) {
    final result = Area._();
    if (number != null) result.number = number;
    if (name != null) result.name = name;
    if (zones != null) result.zones.addAll(zones);
    if (xmlIndex != null) result.xmlIndex = xmlIndex;
    return result;
  }

  Area._();

  factory Area.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Area()..mergeFromBuffer(data, registry);
  factory Area.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Area()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Area',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'uam.v1'),
      createEmptyInstance: Area.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'number')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..pPM<Zone>(3, _omitFieldNames ? '' : 'zones',
        subBuilder: Zone.$_createMessage)
    ..aI(4, _omitFieldNames ? '' : 'xmlIndex')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Area clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Area copyWith(void Function(Area) updates) =>
      super.copyWith((message) => updates(message as Area)) as Area;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Area() / Area.new instead')
  static Area create() => Area._();
  static $pb.GeneratedMessage $_createMessage() => Area._();
  @$core.override
  Area createEmptyInstance() => Area._();
  @$core.pragma('dart2js:noInline')
  static Area getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Area>(Area.$_createMessage);
  static Area? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get number => $_getIZ(0);
  @$pb.TagNumber(1)
  set number($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNumber() => $_has(0);
  @$pb.TagNumber(1)
  void clearNumber() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<Zone> get zones => $_getList(2);

  @$pb.TagNumber(4)
  $core.int get xmlIndex => $_getIZ(3);
  @$pb.TagNumber(4)
  set xmlIndex($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasXmlIndex() => $_has(3);
  @$pb.TagNumber(4)
  void clearXmlIndex() => $_clearField(4);
}

class AreaSet extends $pb.GeneratedMessage {
  factory AreaSet({
    $core.String? model,
    Mount? mount,
    $core.Iterable<Area>? areas,
  }) {
    final result = AreaSet._();
    if (model != null) result.model = model;
    if (mount != null) result.mount = mount;
    if (areas != null) result.areas.addAll(areas);
    return result;
  }

  AreaSet._();

  factory AreaSet.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AreaSet()..mergeFromBuffer(data, registry);
  factory AreaSet.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AreaSet()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AreaSet',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'uam.v1'),
      createEmptyInstance: AreaSet.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'model')
    ..aOM<Mount>(2, _omitFieldNames ? '' : 'mount',
        subBuilder: Mount.$_createMessage)
    ..pPM<Area>(3, _omitFieldNames ? '' : 'areas',
        subBuilder: Area.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AreaSet clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AreaSet copyWith(void Function(AreaSet) updates) =>
      super.copyWith((message) => updates(message as AreaSet)) as AreaSet;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use AreaSet() / AreaSet.new instead')
  static AreaSet create() => AreaSet._();
  static $pb.GeneratedMessage $_createMessage() => AreaSet._();
  @$core.override
  AreaSet createEmptyInstance() => AreaSet._();
  @$core.pragma('dart2js:noInline')
  static AreaSet getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AreaSet>(AreaSet.$_createMessage);
  static AreaSet? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get model => $_getSZ(0);
  @$pb.TagNumber(1)
  set model($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasModel() => $_has(0);
  @$pb.TagNumber(1)
  void clearModel() => $_clearField(1);

  @$pb.TagNumber(2)
  Mount get mount => $_getN(1);
  @$pb.TagNumber(2)
  set mount(Mount value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasMount() => $_has(1);
  @$pb.TagNumber(2)
  void clearMount() => $_clearField(2);
  @$pb.TagNumber(2)
  Mount ensureMount() => $_ensure(1);

  @$pb.TagNumber(3)
  $pb.PbList<Area> get areas => $_getList(2);
}

class GetAreasRequest extends $pb.GeneratedMessage {
  factory GetAreasRequest({
    $core.String? scannerId,
  }) {
    final result = GetAreasRequest._();
    if (scannerId != null) result.scannerId = scannerId;
    return result;
  }

  GetAreasRequest._();

  factory GetAreasRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetAreasRequest()..mergeFromBuffer(data, registry);
  factory GetAreasRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetAreasRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetAreasRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'uam.v1'),
      createEmptyInstance: GetAreasRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'scannerId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetAreasRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetAreasRequest copyWith(void Function(GetAreasRequest) updates) =>
      super.copyWith((message) => updates(message as GetAreasRequest))
          as GetAreasRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetAreasRequest() / GetAreasRequest.new instead')
  static GetAreasRequest create() => GetAreasRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetAreasRequest._();
  @$core.override
  GetAreasRequest createEmptyInstance() => GetAreasRequest._();
  @$core.pragma('dart2js:noInline')
  static GetAreasRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetAreasRequest>(
          GetAreasRequest.$_createMessage);
  static GetAreasRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get scannerId => $_getSZ(0);
  @$pb.TagNumber(1)
  set scannerId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasScannerId() => $_has(0);
  @$pb.TagNumber(1)
  void clearScannerId() => $_clearField(1);
}

class SaveAreasRequest extends $pb.GeneratedMessage {
  factory SaveAreasRequest({
    $core.String? scannerId,
    AreaSet? areas,
  }) {
    final result = SaveAreasRequest._();
    if (scannerId != null) result.scannerId = scannerId;
    if (areas != null) result.areas = areas;
    return result;
  }

  SaveAreasRequest._();

  factory SaveAreasRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveAreasRequest()..mergeFromBuffer(data, registry);
  factory SaveAreasRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveAreasRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SaveAreasRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'uam.v1'),
      createEmptyInstance: SaveAreasRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'scannerId')
    ..aOM<AreaSet>(2, _omitFieldNames ? '' : 'areas',
        subBuilder: AreaSet.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveAreasRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveAreasRequest copyWith(void Function(SaveAreasRequest) updates) =>
      super.copyWith((message) => updates(message as SaveAreasRequest))
          as SaveAreasRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SaveAreasRequest() / SaveAreasRequest.new instead')
  static SaveAreasRequest create() => SaveAreasRequest._();
  static $pb.GeneratedMessage $_createMessage() => SaveAreasRequest._();
  @$core.override
  SaveAreasRequest createEmptyInstance() => SaveAreasRequest._();
  @$core.pragma('dart2js:noInline')
  static SaveAreasRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SaveAreasRequest>(
          SaveAreasRequest.$_createMessage);
  static SaveAreasRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get scannerId => $_getSZ(0);
  @$pb.TagNumber(1)
  set scannerId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasScannerId() => $_has(0);
  @$pb.TagNumber(1)
  void clearScannerId() => $_clearField(1);

  @$pb.TagNumber(2)
  AreaSet get areas => $_getN(1);
  @$pb.TagNumber(2)
  set areas(AreaSet value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasAreas() => $_has(1);
  @$pb.TagNumber(2)
  void clearAreas() => $_clearField(2);
  @$pb.TagNumber(2)
  AreaSet ensureAreas() => $_ensure(1);
}

class ReadAreasFromScannerRequest extends $pb.GeneratedMessage {
  factory ReadAreasFromScannerRequest({
    $core.String? scannerId,
    $core.Iterable<$core.int>? numbers,
  }) {
    final result = ReadAreasFromScannerRequest._();
    if (scannerId != null) result.scannerId = scannerId;
    if (numbers != null) result.numbers.addAll(numbers);
    return result;
  }

  ReadAreasFromScannerRequest._();

  factory ReadAreasFromScannerRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReadAreasFromScannerRequest()..mergeFromBuffer(data, registry);
  factory ReadAreasFromScannerRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReadAreasFromScannerRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ReadAreasFromScannerRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'uam.v1'),
      createEmptyInstance: ReadAreasFromScannerRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'scannerId')
    ..p<$core.int>(2, _omitFieldNames ? '' : 'numbers', $pb.PbFieldType.K3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReadAreasFromScannerRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReadAreasFromScannerRequest copyWith(
          void Function(ReadAreasFromScannerRequest) updates) =>
      super.copyWith(
              (message) => updates(message as ReadAreasFromScannerRequest))
          as ReadAreasFromScannerRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ReadAreasFromScannerRequest() / ReadAreasFromScannerRequest.new instead')
  static ReadAreasFromScannerRequest create() =>
      ReadAreasFromScannerRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      ReadAreasFromScannerRequest._();
  @$core.override
  ReadAreasFromScannerRequest createEmptyInstance() =>
      ReadAreasFromScannerRequest._();
  @$core.pragma('dart2js:noInline')
  static ReadAreasFromScannerRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ReadAreasFromScannerRequest>(
          ReadAreasFromScannerRequest.$_createMessage);
  static ReadAreasFromScannerRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get scannerId => $_getSZ(0);
  @$pb.TagNumber(1)
  set scannerId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasScannerId() => $_has(0);
  @$pb.TagNumber(1)
  void clearScannerId() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<$core.int> get numbers => $_getList(1);
}

class ImportAreaFileRequest extends $pb.GeneratedMessage {
  factory ImportAreaFileRequest({
    $core.List<$core.int>? content,
    $core.String? model,
  }) {
    final result = ImportAreaFileRequest._();
    if (content != null) result.content = content;
    if (model != null) result.model = model;
    return result;
  }

  ImportAreaFileRequest._();

  factory ImportAreaFileRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ImportAreaFileRequest()..mergeFromBuffer(data, registry);
  factory ImportAreaFileRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ImportAreaFileRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ImportAreaFileRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'uam.v1'),
      createEmptyInstance: ImportAreaFileRequest.$_createMessage)
    ..a<$core.List<$core.int>>(
        1, _omitFieldNames ? '' : 'content', $pb.PbFieldType.OY)
    ..aOS(2, _omitFieldNames ? '' : 'model')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ImportAreaFileRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ImportAreaFileRequest copyWith(
          void Function(ImportAreaFileRequest) updates) =>
      super.copyWith((message) => updates(message as ImportAreaFileRequest))
          as ImportAreaFileRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ImportAreaFileRequest() / ImportAreaFileRequest.new instead')
  static ImportAreaFileRequest create() => ImportAreaFileRequest._();
  static $pb.GeneratedMessage $_createMessage() => ImportAreaFileRequest._();
  @$core.override
  ImportAreaFileRequest createEmptyInstance() => ImportAreaFileRequest._();
  @$core.pragma('dart2js:noInline')
  static ImportAreaFileRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ImportAreaFileRequest>(
          ImportAreaFileRequest.$_createMessage);
  static ImportAreaFileRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.List<$core.int> get content => $_getN(0);
  @$pb.TagNumber(1)
  set content($core.List<$core.int> value) => $_setBytes(0, value);
  @$pb.TagNumber(1)
  $core.bool hasContent() => $_has(0);
  @$pb.TagNumber(1)
  void clearContent() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get model => $_getSZ(1);
  @$pb.TagNumber(2)
  set model($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasModel() => $_has(1);
  @$pb.TagNumber(2)
  void clearModel() => $_clearField(2);
}

class ImportAreaFileResponse extends $pb.GeneratedMessage {
  factory ImportAreaFileResponse({
    AreaSet? areas,
    $core.String? sourceXml,
  }) {
    final result = ImportAreaFileResponse._();
    if (areas != null) result.areas = areas;
    if (sourceXml != null) result.sourceXml = sourceXml;
    return result;
  }

  ImportAreaFileResponse._();

  factory ImportAreaFileResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ImportAreaFileResponse()..mergeFromBuffer(data, registry);
  factory ImportAreaFileResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ImportAreaFileResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ImportAreaFileResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'uam.v1'),
      createEmptyInstance: ImportAreaFileResponse.$_createMessage)
    ..aOM<AreaSet>(1, _omitFieldNames ? '' : 'areas',
        subBuilder: AreaSet.$_createMessage)
    ..aOS(2, _omitFieldNames ? '' : 'sourceXml')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ImportAreaFileResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ImportAreaFileResponse copyWith(
          void Function(ImportAreaFileResponse) updates) =>
      super.copyWith((message) => updates(message as ImportAreaFileResponse))
          as ImportAreaFileResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ImportAreaFileResponse() / ImportAreaFileResponse.new instead')
  static ImportAreaFileResponse create() => ImportAreaFileResponse._();
  static $pb.GeneratedMessage $_createMessage() => ImportAreaFileResponse._();
  @$core.override
  ImportAreaFileResponse createEmptyInstance() => ImportAreaFileResponse._();
  @$core.pragma('dart2js:noInline')
  static ImportAreaFileResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ImportAreaFileResponse>(
          ImportAreaFileResponse.$_createMessage);
  static ImportAreaFileResponse? _defaultInstance;

  @$pb.TagNumber(1)
  AreaSet get areas => $_getN(0);
  @$pb.TagNumber(1)
  set areas(AreaSet value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasAreas() => $_has(0);
  @$pb.TagNumber(1)
  void clearAreas() => $_clearField(1);
  @$pb.TagNumber(1)
  AreaSet ensureAreas() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.String get sourceXml => $_getSZ(1);
  @$pb.TagNumber(2)
  set sourceXml($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSourceXml() => $_has(1);
  @$pb.TagNumber(2)
  void clearSourceXml() => $_clearField(2);
}

class ResponseOption extends $pb.GeneratedMessage {
  factory ResponseOption({
    $core.int? onDelayMs,
    $core.int? offDelayMs,
    $core.int? minWidthMm,
  }) {
    final result = ResponseOption._();
    if (onDelayMs != null) result.onDelayMs = onDelayMs;
    if (offDelayMs != null) result.offDelayMs = offDelayMs;
    if (minWidthMm != null) result.minWidthMm = minWidthMm;
    return result;
  }

  ResponseOption._();

  factory ResponseOption.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResponseOption()..mergeFromBuffer(data, registry);
  factory ResponseOption.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResponseOption()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ResponseOption',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'uam.v1'),
      createEmptyInstance: ResponseOption.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'onDelayMs')
    ..aI(2, _omitFieldNames ? '' : 'offDelayMs')
    ..aI(3, _omitFieldNames ? '' : 'minWidthMm')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResponseOption clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResponseOption copyWith(void Function(ResponseOption) updates) =>
      super.copyWith((message) => updates(message as ResponseOption))
          as ResponseOption;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ResponseOption() / ResponseOption.new instead')
  static ResponseOption create() => ResponseOption._();
  static $pb.GeneratedMessage $_createMessage() => ResponseOption._();
  @$core.override
  ResponseOption createEmptyInstance() => ResponseOption._();
  @$core.pragma('dart2js:noInline')
  static ResponseOption getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ResponseOption>(
          ResponseOption.$_createMessage);
  static ResponseOption? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get onDelayMs => $_getIZ(0);
  @$pb.TagNumber(1)
  set onDelayMs($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasOnDelayMs() => $_has(0);
  @$pb.TagNumber(1)
  void clearOnDelayMs() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get offDelayMs => $_getIZ(1);
  @$pb.TagNumber(2)
  set offDelayMs($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasOffDelayMs() => $_has(1);
  @$pb.TagNumber(2)
  void clearOffDelayMs() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get minWidthMm => $_getIZ(2);
  @$pb.TagNumber(3)
  set minWidthMm($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasMinWidthMm() => $_has(2);
  @$pb.TagNumber(3)
  void clearMinWidthMm() => $_clearField(3);
}

class ExportXmlRequest extends $pb.GeneratedMessage {
  factory ExportXmlRequest({
    AreaSet? areas,
    $core.String? sourceXml,
    $core.int? onlyArea,
    ResponseOption? option,
  }) {
    final result = ExportXmlRequest._();
    if (areas != null) result.areas = areas;
    if (sourceXml != null) result.sourceXml = sourceXml;
    if (onlyArea != null) result.onlyArea = onlyArea;
    if (option != null) result.option = option;
    return result;
  }

  ExportXmlRequest._();

  factory ExportXmlRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ExportXmlRequest()..mergeFromBuffer(data, registry);
  factory ExportXmlRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ExportXmlRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ExportXmlRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'uam.v1'),
      createEmptyInstance: ExportXmlRequest.$_createMessage)
    ..aOM<AreaSet>(1, _omitFieldNames ? '' : 'areas',
        subBuilder: AreaSet.$_createMessage)
    ..aOS(2, _omitFieldNames ? '' : 'sourceXml')
    ..aI(3, _omitFieldNames ? '' : 'onlyArea')
    ..aOM<ResponseOption>(4, _omitFieldNames ? '' : 'option',
        subBuilder: ResponseOption.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ExportXmlRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ExportXmlRequest copyWith(void Function(ExportXmlRequest) updates) =>
      super.copyWith((message) => updates(message as ExportXmlRequest))
          as ExportXmlRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ExportXmlRequest() / ExportXmlRequest.new instead')
  static ExportXmlRequest create() => ExportXmlRequest._();
  static $pb.GeneratedMessage $_createMessage() => ExportXmlRequest._();
  @$core.override
  ExportXmlRequest createEmptyInstance() => ExportXmlRequest._();
  @$core.pragma('dart2js:noInline')
  static ExportXmlRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ExportXmlRequest>(
          ExportXmlRequest.$_createMessage);
  static ExportXmlRequest? _defaultInstance;

  @$pb.TagNumber(1)
  AreaSet get areas => $_getN(0);
  @$pb.TagNumber(1)
  set areas(AreaSet value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasAreas() => $_has(0);
  @$pb.TagNumber(1)
  void clearAreas() => $_clearField(1);
  @$pb.TagNumber(1)
  AreaSet ensureAreas() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.String get sourceXml => $_getSZ(1);
  @$pb.TagNumber(2)
  set sourceXml($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSourceXml() => $_has(1);
  @$pb.TagNumber(2)
  void clearSourceXml() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get onlyArea => $_getIZ(2);
  @$pb.TagNumber(3)
  set onlyArea($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasOnlyArea() => $_has(2);
  @$pb.TagNumber(3)
  void clearOnlyArea() => $_clearField(3);

  @$pb.TagNumber(4)
  ResponseOption get option => $_getN(3);
  @$pb.TagNumber(4)
  set option(ResponseOption value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasOption() => $_has(3);
  @$pb.TagNumber(4)
  void clearOption() => $_clearField(4);
  @$pb.TagNumber(4)
  ResponseOption ensureOption() => $_ensure(3);
}

class ExportXmlResponse extends $pb.GeneratedMessage {
  factory ExportXmlResponse({
    $core.String? xml,
    $core.Iterable<$core.String>? notes,
    $core.bool? blocked,
  }) {
    final result = ExportXmlResponse._();
    if (xml != null) result.xml = xml;
    if (notes != null) result.notes.addAll(notes);
    if (blocked != null) result.blocked = blocked;
    return result;
  }

  ExportXmlResponse._();

  factory ExportXmlResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ExportXmlResponse()..mergeFromBuffer(data, registry);
  factory ExportXmlResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ExportXmlResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ExportXmlResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'uam.v1'),
      createEmptyInstance: ExportXmlResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'xml')
    ..pPS(2, _omitFieldNames ? '' : 'notes')
    ..aOB(3, _omitFieldNames ? '' : 'blocked')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ExportXmlResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ExportXmlResponse copyWith(void Function(ExportXmlResponse) updates) =>
      super.copyWith((message) => updates(message as ExportXmlResponse))
          as ExportXmlResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ExportXmlResponse() / ExportXmlResponse.new instead')
  static ExportXmlResponse create() => ExportXmlResponse._();
  static $pb.GeneratedMessage $_createMessage() => ExportXmlResponse._();
  @$core.override
  ExportXmlResponse createEmptyInstance() => ExportXmlResponse._();
  @$core.pragma('dart2js:noInline')
  static ExportXmlResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ExportXmlResponse>(
          ExportXmlResponse.$_createMessage);
  static ExportXmlResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get xml => $_getSZ(0);
  @$pb.TagNumber(1)
  set xml($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasXml() => $_has(0);
  @$pb.TagNumber(1)
  void clearXml() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get notes => $_getList(1);

  @$pb.TagNumber(3)
  $core.bool get blocked => $_getBF(2);
  @$pb.TagNumber(3)
  set blocked($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasBlocked() => $_has(2);
  @$pb.TagNumber(3)
  void clearBlocked() => $_clearField(3);
}

class ExportJsonRequest extends $pb.GeneratedMessage {
  factory ExportJsonRequest({
    AreaSet? areas,
  }) {
    final result = ExportJsonRequest._();
    if (areas != null) result.areas = areas;
    return result;
  }

  ExportJsonRequest._();

  factory ExportJsonRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ExportJsonRequest()..mergeFromBuffer(data, registry);
  factory ExportJsonRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ExportJsonRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ExportJsonRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'uam.v1'),
      createEmptyInstance: ExportJsonRequest.$_createMessage)
    ..aOM<AreaSet>(1, _omitFieldNames ? '' : 'areas',
        subBuilder: AreaSet.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ExportJsonRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ExportJsonRequest copyWith(void Function(ExportJsonRequest) updates) =>
      super.copyWith((message) => updates(message as ExportJsonRequest))
          as ExportJsonRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ExportJsonRequest() / ExportJsonRequest.new instead')
  static ExportJsonRequest create() => ExportJsonRequest._();
  static $pb.GeneratedMessage $_createMessage() => ExportJsonRequest._();
  @$core.override
  ExportJsonRequest createEmptyInstance() => ExportJsonRequest._();
  @$core.pragma('dart2js:noInline')
  static ExportJsonRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ExportJsonRequest>(
          ExportJsonRequest.$_createMessage);
  static ExportJsonRequest? _defaultInstance;

  @$pb.TagNumber(1)
  AreaSet get areas => $_getN(0);
  @$pb.TagNumber(1)
  set areas(AreaSet value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasAreas() => $_has(0);
  @$pb.TagNumber(1)
  void clearAreas() => $_clearField(1);
  @$pb.TagNumber(1)
  AreaSet ensureAreas() => $_ensure(0);
}

class ExportJsonResponse extends $pb.GeneratedMessage {
  factory ExportJsonResponse({
    $core.String? json,
  }) {
    final result = ExportJsonResponse._();
    if (json != null) result.json = json;
    return result;
  }

  ExportJsonResponse._();

  factory ExportJsonResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ExportJsonResponse()..mergeFromBuffer(data, registry);
  factory ExportJsonResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ExportJsonResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ExportJsonResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'uam.v1'),
      createEmptyInstance: ExportJsonResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ExportJsonResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ExportJsonResponse copyWith(void Function(ExportJsonResponse) updates) =>
      super.copyWith((message) => updates(message as ExportJsonResponse))
          as ExportJsonResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ExportJsonResponse() / ExportJsonResponse.new instead')
  static ExportJsonResponse create() => ExportJsonResponse._();
  static $pb.GeneratedMessage $_createMessage() => ExportJsonResponse._();
  @$core.override
  ExportJsonResponse createEmptyInstance() => ExportJsonResponse._();
  @$core.pragma('dart2js:noInline')
  static ExportJsonResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ExportJsonResponse>(
          ExportJsonResponse.$_createMessage);
  static ExportJsonResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class ValidateRequest extends $pb.GeneratedMessage {
  factory ValidateRequest({
    AreaSet? areas,
    $core.int? onlyArea,
  }) {
    final result = ValidateRequest._();
    if (areas != null) result.areas = areas;
    if (onlyArea != null) result.onlyArea = onlyArea;
    return result;
  }

  ValidateRequest._();

  factory ValidateRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ValidateRequest()..mergeFromBuffer(data, registry);
  factory ValidateRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ValidateRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ValidateRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'uam.v1'),
      createEmptyInstance: ValidateRequest.$_createMessage)
    ..aOM<AreaSet>(1, _omitFieldNames ? '' : 'areas',
        subBuilder: AreaSet.$_createMessage)
    ..aI(2, _omitFieldNames ? '' : 'onlyArea')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ValidateRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ValidateRequest copyWith(void Function(ValidateRequest) updates) =>
      super.copyWith((message) => updates(message as ValidateRequest))
          as ValidateRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ValidateRequest() / ValidateRequest.new instead')
  static ValidateRequest create() => ValidateRequest._();
  static $pb.GeneratedMessage $_createMessage() => ValidateRequest._();
  @$core.override
  ValidateRequest createEmptyInstance() => ValidateRequest._();
  @$core.pragma('dart2js:noInline')
  static ValidateRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ValidateRequest>(
          ValidateRequest.$_createMessage);
  static ValidateRequest? _defaultInstance;

  @$pb.TagNumber(1)
  AreaSet get areas => $_getN(0);
  @$pb.TagNumber(1)
  set areas(AreaSet value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasAreas() => $_has(0);
  @$pb.TagNumber(1)
  void clearAreas() => $_clearField(1);
  @$pb.TagNumber(1)
  AreaSet ensureAreas() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.int get onlyArea => $_getIZ(1);
  @$pb.TagNumber(2)
  set onlyArea($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasOnlyArea() => $_has(1);
  @$pb.TagNumber(2)
  void clearOnlyArea() => $_clearField(2);
}

class Issue extends $pb.GeneratedMessage {
  factory Issue({
    $core.String? level,
    $core.String? text,
  }) {
    final result = Issue._();
    if (level != null) result.level = level;
    if (text != null) result.text = text;
    return result;
  }

  Issue._();

  factory Issue.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Issue()..mergeFromBuffer(data, registry);
  factory Issue.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Issue()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Issue',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'uam.v1'),
      createEmptyInstance: Issue.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'level')
    ..aOS(2, _omitFieldNames ? '' : 'text')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Issue clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Issue copyWith(void Function(Issue) updates) =>
      super.copyWith((message) => updates(message as Issue)) as Issue;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Issue() / Issue.new instead')
  static Issue create() => Issue._();
  static $pb.GeneratedMessage $_createMessage() => Issue._();
  @$core.override
  Issue createEmptyInstance() => Issue._();
  @$core.pragma('dart2js:noInline')
  static Issue getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Issue>(Issue.$_createMessage);
  static Issue? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get level => $_getSZ(0);
  @$pb.TagNumber(1)
  set level($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasLevel() => $_has(0);
  @$pb.TagNumber(1)
  void clearLevel() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get text => $_getSZ(1);
  @$pb.TagNumber(2)
  set text($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasText() => $_has(1);
  @$pb.TagNumber(2)
  void clearText() => $_clearField(2);
}

class ValidateResponse extends $pb.GeneratedMessage {
  factory ValidateResponse({
    $core.Iterable<Issue>? issues,
    $core.Iterable<$core.String>? projectDesignerSettings,
  }) {
    final result = ValidateResponse._();
    if (issues != null) result.issues.addAll(issues);
    if (projectDesignerSettings != null)
      result.projectDesignerSettings.addAll(projectDesignerSettings);
    return result;
  }

  ValidateResponse._();

  factory ValidateResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ValidateResponse()..mergeFromBuffer(data, registry);
  factory ValidateResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ValidateResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ValidateResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'uam.v1'),
      createEmptyInstance: ValidateResponse.$_createMessage)
    ..pPM<Issue>(1, _omitFieldNames ? '' : 'issues',
        subBuilder: Issue.$_createMessage)
    ..pPS(2, _omitFieldNames ? '' : 'projectDesignerSettings')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ValidateResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ValidateResponse copyWith(void Function(ValidateResponse) updates) =>
      super.copyWith((message) => updates(message as ValidateResponse))
          as ValidateResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ValidateResponse() / ValidateResponse.new instead')
  static ValidateResponse create() => ValidateResponse._();
  static $pb.GeneratedMessage $_createMessage() => ValidateResponse._();
  @$core.override
  ValidateResponse createEmptyInstance() => ValidateResponse._();
  @$core.pragma('dart2js:noInline')
  static ValidateResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ValidateResponse>(
          ValidateResponse.$_createMessage);
  static ValidateResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<Issue> get issues => $_getList(0);

  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get projectDesignerSettings => $_getList(1);
}

class DiagnoseRequest extends $pb.GeneratedMessage {
  factory DiagnoseRequest({
    $core.String? host,
    $core.int? port,
  }) {
    final result = DiagnoseRequest._();
    if (host != null) result.host = host;
    if (port != null) result.port = port;
    return result;
  }

  DiagnoseRequest._();

  factory DiagnoseRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DiagnoseRequest()..mergeFromBuffer(data, registry);
  factory DiagnoseRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DiagnoseRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DiagnoseRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'uam.v1'),
      createEmptyInstance: DiagnoseRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'host')
    ..aI(2, _omitFieldNames ? '' : 'port')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DiagnoseRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DiagnoseRequest copyWith(void Function(DiagnoseRequest) updates) =>
      super.copyWith((message) => updates(message as DiagnoseRequest))
          as DiagnoseRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DiagnoseRequest() / DiagnoseRequest.new instead')
  static DiagnoseRequest create() => DiagnoseRequest._();
  static $pb.GeneratedMessage $_createMessage() => DiagnoseRequest._();
  @$core.override
  DiagnoseRequest createEmptyInstance() => DiagnoseRequest._();
  @$core.pragma('dart2js:noInline')
  static DiagnoseRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<DiagnoseRequest>(
          DiagnoseRequest.$_createMessage);
  static DiagnoseRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get host => $_getSZ(0);
  @$pb.TagNumber(1)
  set host($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasHost() => $_has(0);
  @$pb.TagNumber(1)
  void clearHost() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get port => $_getIZ(1);
  @$pb.TagNumber(2)
  set port($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPort() => $_has(1);
  @$pb.TagNumber(2)
  void clearPort() => $_clearField(2);
}

class DiagnoseStep extends $pb.GeneratedMessage {
  factory DiagnoseStep({
    $core.String? name,
    $core.bool? ok,
    $core.String? detail,
  }) {
    final result = DiagnoseStep._();
    if (name != null) result.name = name;
    if (ok != null) result.ok = ok;
    if (detail != null) result.detail = detail;
    return result;
  }

  DiagnoseStep._();

  factory DiagnoseStep.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DiagnoseStep()..mergeFromBuffer(data, registry);
  factory DiagnoseStep.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DiagnoseStep()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DiagnoseStep',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'uam.v1'),
      createEmptyInstance: DiagnoseStep.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..aOB(2, _omitFieldNames ? '' : 'ok')
    ..aOS(3, _omitFieldNames ? '' : 'detail')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DiagnoseStep clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DiagnoseStep copyWith(void Function(DiagnoseStep) updates) =>
      super.copyWith((message) => updates(message as DiagnoseStep))
          as DiagnoseStep;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DiagnoseStep() / DiagnoseStep.new instead')
  static DiagnoseStep create() => DiagnoseStep._();
  static $pb.GeneratedMessage $_createMessage() => DiagnoseStep._();
  @$core.override
  DiagnoseStep createEmptyInstance() => DiagnoseStep._();
  @$core.pragma('dart2js:noInline')
  static DiagnoseStep getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<DiagnoseStep>(
          DiagnoseStep.$_createMessage);
  static DiagnoseStep? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get ok => $_getBF(1);
  @$pb.TagNumber(2)
  set ok($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasOk() => $_has(1);
  @$pb.TagNumber(2)
  void clearOk() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get detail => $_getSZ(2);
  @$pb.TagNumber(3)
  set detail($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDetail() => $_has(2);
  @$pb.TagNumber(3)
  void clearDetail() => $_clearField(3);
}

class DiagnoseResponse extends $pb.GeneratedMessage {
  factory DiagnoseResponse({
    $core.Iterable<DiagnoseStep>? steps,
    $core.String? advice,
  }) {
    final result = DiagnoseResponse._();
    if (steps != null) result.steps.addAll(steps);
    if (advice != null) result.advice = advice;
    return result;
  }

  DiagnoseResponse._();

  factory DiagnoseResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DiagnoseResponse()..mergeFromBuffer(data, registry);
  factory DiagnoseResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DiagnoseResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DiagnoseResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'uam.v1'),
      createEmptyInstance: DiagnoseResponse.$_createMessage)
    ..pPM<DiagnoseStep>(1, _omitFieldNames ? '' : 'steps',
        subBuilder: DiagnoseStep.$_createMessage)
    ..aOS(2, _omitFieldNames ? '' : 'advice')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DiagnoseResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DiagnoseResponse copyWith(void Function(DiagnoseResponse) updates) =>
      super.copyWith((message) => updates(message as DiagnoseResponse))
          as DiagnoseResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DiagnoseResponse() / DiagnoseResponse.new instead')
  static DiagnoseResponse create() => DiagnoseResponse._();
  static $pb.GeneratedMessage $_createMessage() => DiagnoseResponse._();
  @$core.override
  DiagnoseResponse createEmptyInstance() => DiagnoseResponse._();
  @$core.pragma('dart2js:noInline')
  static DiagnoseResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<DiagnoseResponse>(
          DiagnoseResponse.$_createMessage);
  static DiagnoseResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<DiagnoseStep> get steps => $_getList(0);

  @$pb.TagNumber(2)
  $core.String get advice => $_getSZ(1);
  @$pb.TagNumber(2)
  set advice($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAdvice() => $_has(1);
  @$pb.TagNumber(2)
  void clearAdvice() => $_clearField(2);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
