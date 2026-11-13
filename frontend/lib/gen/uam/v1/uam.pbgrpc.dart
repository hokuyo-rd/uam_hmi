// This is a generated file - do not edit.
//
// Generated from uam/v1/uam.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:grpc/service_api.dart' as $grpc;
import 'package:protobuf/protobuf.dart' as $pb;

import 'uam.pb.dart' as $0;

export 'uam.pb.dart';

/// Display, planning and monitoring only. Nothing in this API writes to a scanner:
/// certified settings are written with UAM Project Designer.
@$pb.GrpcServiceName('uam.v1.UamService')
class UamServiceClient extends $grpc.Client {
  /// The hostname for this service.
  static const $core.String defaultHost = '';

  /// OAuth scopes needed for the client.
  static const $core.List<$core.String> oauthScopes = [
    '',
  ];

  UamServiceClient(super.channel, {super.options, super.interceptors});

  $grpc.ResponseFuture<$0.Config> getConfig(
    $0.GetConfigRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getConfig, request, options: options);
  }

  $grpc.ResponseFuture<$0.Config> updateConfig(
    $0.Config request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$updateConfig, request, options: options);
  }

  /// Server streaming. The server ends each call after a while with status OK and the client
  /// calls again: a browser keeps every byte of one gRPC-Web response in memory. Some security
  /// software holds a browser's HTTP response until it is complete; the web client detects that
  /// and asks for short calls (max_duration_ms) instead.
  $grpc.ResponseStream<$0.ScanFrame> streamScans(
    $0.StreamScansRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createStreamingCall(
        _$streamScans, $async.Stream.fromIterable([request]),
        options: options);
  }

  $grpc.ResponseFuture<$0.AreaSet> getAreas(
    $0.GetAreasRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getAreas, request, options: options);
  }

  $grpc.ResponseFuture<$0.AreaSet> saveAreas(
    $0.SaveAreasRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$saveAreas, request, options: options);
  }

  $grpc.ResponseFuture<$0.AreaSet> readAreasFromScanner(
    $0.ReadAreasFromScannerRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$readAreasFromScanner, request, options: options);
  }

  $grpc.ResponseFuture<$0.ImportAreaFileResponse> importAreaFile(
    $0.ImportAreaFileRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$importAreaFile, request, options: options);
  }

  $grpc.ResponseFuture<$0.ExportXmlResponse> exportXml(
    $0.ExportXmlRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$exportXml, request, options: options);
  }

  $grpc.ResponseFuture<$0.ExportJsonResponse> exportJson(
    $0.ExportJsonRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$exportJson, request, options: options);
  }

  $grpc.ResponseFuture<$0.ValidateResponse> validate(
    $0.ValidateRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$validate, request, options: options);
  }

  $grpc.ResponseFuture<$0.DiagnoseResponse> diagnose(
    $0.DiagnoseRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$diagnose, request, options: options);
  }

  /// 3D models from STEP files, tessellated by the server (needs a build with OpenCASCADE).
  $grpc.ResponseFuture<$0.Config> uploadModel(
    $0.UploadModelRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$uploadModel, request, options: options);
  }

  $grpc.ResponseFuture<$0.Config> removeModel(
    $0.RemoveModelRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$removeModel, request, options: options);
  }

  $grpc.ResponseFuture<$0.Mesh> getMesh(
    $0.GetMeshRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getMesh, request, options: options);
  }

  // method descriptors

  static final _$getConfig = $grpc.ClientMethod<$0.GetConfigRequest, $0.Config>(
      '/uam.v1.UamService/GetConfig',
      ($0.GetConfigRequest value) => value.writeToBuffer(),
      $0.Config.fromBuffer);
  static final _$updateConfig = $grpc.ClientMethod<$0.Config, $0.Config>(
      '/uam.v1.UamService/UpdateConfig',
      ($0.Config value) => value.writeToBuffer(),
      $0.Config.fromBuffer);
  static final _$streamScans =
      $grpc.ClientMethod<$0.StreamScansRequest, $0.ScanFrame>(
          '/uam.v1.UamService/StreamScans',
          ($0.StreamScansRequest value) => value.writeToBuffer(),
          $0.ScanFrame.fromBuffer);
  static final _$getAreas = $grpc.ClientMethod<$0.GetAreasRequest, $0.AreaSet>(
      '/uam.v1.UamService/GetAreas',
      ($0.GetAreasRequest value) => value.writeToBuffer(),
      $0.AreaSet.fromBuffer);
  static final _$saveAreas =
      $grpc.ClientMethod<$0.SaveAreasRequest, $0.AreaSet>(
          '/uam.v1.UamService/SaveAreas',
          ($0.SaveAreasRequest value) => value.writeToBuffer(),
          $0.AreaSet.fromBuffer);
  static final _$readAreasFromScanner =
      $grpc.ClientMethod<$0.ReadAreasFromScannerRequest, $0.AreaSet>(
          '/uam.v1.UamService/ReadAreasFromScanner',
          ($0.ReadAreasFromScannerRequest value) => value.writeToBuffer(),
          $0.AreaSet.fromBuffer);
  static final _$importAreaFile =
      $grpc.ClientMethod<$0.ImportAreaFileRequest, $0.ImportAreaFileResponse>(
          '/uam.v1.UamService/ImportAreaFile',
          ($0.ImportAreaFileRequest value) => value.writeToBuffer(),
          $0.ImportAreaFileResponse.fromBuffer);
  static final _$exportXml =
      $grpc.ClientMethod<$0.ExportXmlRequest, $0.ExportXmlResponse>(
          '/uam.v1.UamService/ExportXml',
          ($0.ExportXmlRequest value) => value.writeToBuffer(),
          $0.ExportXmlResponse.fromBuffer);
  static final _$exportJson =
      $grpc.ClientMethod<$0.ExportJsonRequest, $0.ExportJsonResponse>(
          '/uam.v1.UamService/ExportJson',
          ($0.ExportJsonRequest value) => value.writeToBuffer(),
          $0.ExportJsonResponse.fromBuffer);
  static final _$validate =
      $grpc.ClientMethod<$0.ValidateRequest, $0.ValidateResponse>(
          '/uam.v1.UamService/Validate',
          ($0.ValidateRequest value) => value.writeToBuffer(),
          $0.ValidateResponse.fromBuffer);
  static final _$diagnose =
      $grpc.ClientMethod<$0.DiagnoseRequest, $0.DiagnoseResponse>(
          '/uam.v1.UamService/Diagnose',
          ($0.DiagnoseRequest value) => value.writeToBuffer(),
          $0.DiagnoseResponse.fromBuffer);
  static final _$uploadModel =
      $grpc.ClientMethod<$0.UploadModelRequest, $0.Config>(
          '/uam.v1.UamService/UploadModel',
          ($0.UploadModelRequest value) => value.writeToBuffer(),
          $0.Config.fromBuffer);
  static final _$removeModel =
      $grpc.ClientMethod<$0.RemoveModelRequest, $0.Config>(
          '/uam.v1.UamService/RemoveModel',
          ($0.RemoveModelRequest value) => value.writeToBuffer(),
          $0.Config.fromBuffer);
  static final _$getMesh = $grpc.ClientMethod<$0.GetMeshRequest, $0.Mesh>(
      '/uam.v1.UamService/GetMesh',
      ($0.GetMeshRequest value) => value.writeToBuffer(),
      $0.Mesh.fromBuffer);
}

@$pb.GrpcServiceName('uam.v1.UamService')
abstract class UamServiceBase extends $grpc.Service {
  $core.String get $name => 'uam.v1.UamService';

  UamServiceBase() {
    $addMethod($grpc.ServiceMethod<$0.GetConfigRequest, $0.Config>(
        'GetConfig',
        getConfig_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.GetConfigRequest.fromBuffer(value),
        ($0.Config value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.Config, $0.Config>(
        'UpdateConfig',
        updateConfig_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.Config.fromBuffer(value),
        ($0.Config value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.StreamScansRequest, $0.ScanFrame>(
        'StreamScans',
        streamScans_Pre,
        false,
        true,
        ($core.List<$core.int> value) =>
            $0.StreamScansRequest.fromBuffer(value),
        ($0.ScanFrame value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.GetAreasRequest, $0.AreaSet>(
        'GetAreas',
        getAreas_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.GetAreasRequest.fromBuffer(value),
        ($0.AreaSet value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.SaveAreasRequest, $0.AreaSet>(
        'SaveAreas',
        saveAreas_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.SaveAreasRequest.fromBuffer(value),
        ($0.AreaSet value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.ReadAreasFromScannerRequest, $0.AreaSet>(
        'ReadAreasFromScanner',
        readAreasFromScanner_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.ReadAreasFromScannerRequest.fromBuffer(value),
        ($0.AreaSet value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.ImportAreaFileRequest,
            $0.ImportAreaFileResponse>(
        'ImportAreaFile',
        importAreaFile_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.ImportAreaFileRequest.fromBuffer(value),
        ($0.ImportAreaFileResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.ExportXmlRequest, $0.ExportXmlResponse>(
        'ExportXml',
        exportXml_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.ExportXmlRequest.fromBuffer(value),
        ($0.ExportXmlResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.ExportJsonRequest, $0.ExportJsonResponse>(
        'ExportJson',
        exportJson_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.ExportJsonRequest.fromBuffer(value),
        ($0.ExportJsonResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.ValidateRequest, $0.ValidateResponse>(
        'Validate',
        validate_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.ValidateRequest.fromBuffer(value),
        ($0.ValidateResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.DiagnoseRequest, $0.DiagnoseResponse>(
        'Diagnose',
        diagnose_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.DiagnoseRequest.fromBuffer(value),
        ($0.DiagnoseResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.UploadModelRequest, $0.Config>(
        'UploadModel',
        uploadModel_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.UploadModelRequest.fromBuffer(value),
        ($0.Config value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.RemoveModelRequest, $0.Config>(
        'RemoveModel',
        removeModel_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.RemoveModelRequest.fromBuffer(value),
        ($0.Config value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.GetMeshRequest, $0.Mesh>(
        'GetMesh',
        getMesh_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.GetMeshRequest.fromBuffer(value),
        ($0.Mesh value) => value.writeToBuffer()));
  }

  $async.Future<$0.Config> getConfig_Pre($grpc.ServiceCall $call,
      $async.Future<$0.GetConfigRequest> $request) async {
    return getConfig($call, await $request);
  }

  $async.Future<$0.Config> getConfig(
      $grpc.ServiceCall call, $0.GetConfigRequest request);

  $async.Future<$0.Config> updateConfig_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.Config> $request) async {
    return updateConfig($call, await $request);
  }

  $async.Future<$0.Config> updateConfig(
      $grpc.ServiceCall call, $0.Config request);

  $async.Stream<$0.ScanFrame> streamScans_Pre($grpc.ServiceCall $call,
      $async.Future<$0.StreamScansRequest> $request) async* {
    yield* streamScans($call, await $request);
  }

  $async.Stream<$0.ScanFrame> streamScans(
      $grpc.ServiceCall call, $0.StreamScansRequest request);

  $async.Future<$0.AreaSet> getAreas_Pre($grpc.ServiceCall $call,
      $async.Future<$0.GetAreasRequest> $request) async {
    return getAreas($call, await $request);
  }

  $async.Future<$0.AreaSet> getAreas(
      $grpc.ServiceCall call, $0.GetAreasRequest request);

  $async.Future<$0.AreaSet> saveAreas_Pre($grpc.ServiceCall $call,
      $async.Future<$0.SaveAreasRequest> $request) async {
    return saveAreas($call, await $request);
  }

  $async.Future<$0.AreaSet> saveAreas(
      $grpc.ServiceCall call, $0.SaveAreasRequest request);

  $async.Future<$0.AreaSet> readAreasFromScanner_Pre($grpc.ServiceCall $call,
      $async.Future<$0.ReadAreasFromScannerRequest> $request) async {
    return readAreasFromScanner($call, await $request);
  }

  $async.Future<$0.AreaSet> readAreasFromScanner(
      $grpc.ServiceCall call, $0.ReadAreasFromScannerRequest request);

  $async.Future<$0.ImportAreaFileResponse> importAreaFile_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.ImportAreaFileRequest> $request) async {
    return importAreaFile($call, await $request);
  }

  $async.Future<$0.ImportAreaFileResponse> importAreaFile(
      $grpc.ServiceCall call, $0.ImportAreaFileRequest request);

  $async.Future<$0.ExportXmlResponse> exportXml_Pre($grpc.ServiceCall $call,
      $async.Future<$0.ExportXmlRequest> $request) async {
    return exportXml($call, await $request);
  }

  $async.Future<$0.ExportXmlResponse> exportXml(
      $grpc.ServiceCall call, $0.ExportXmlRequest request);

  $async.Future<$0.ExportJsonResponse> exportJson_Pre($grpc.ServiceCall $call,
      $async.Future<$0.ExportJsonRequest> $request) async {
    return exportJson($call, await $request);
  }

  $async.Future<$0.ExportJsonResponse> exportJson(
      $grpc.ServiceCall call, $0.ExportJsonRequest request);

  $async.Future<$0.ValidateResponse> validate_Pre($grpc.ServiceCall $call,
      $async.Future<$0.ValidateRequest> $request) async {
    return validate($call, await $request);
  }

  $async.Future<$0.ValidateResponse> validate(
      $grpc.ServiceCall call, $0.ValidateRequest request);

  $async.Future<$0.DiagnoseResponse> diagnose_Pre($grpc.ServiceCall $call,
      $async.Future<$0.DiagnoseRequest> $request) async {
    return diagnose($call, await $request);
  }

  $async.Future<$0.DiagnoseResponse> diagnose(
      $grpc.ServiceCall call, $0.DiagnoseRequest request);

  $async.Future<$0.Config> uploadModel_Pre($grpc.ServiceCall $call,
      $async.Future<$0.UploadModelRequest> $request) async {
    return uploadModel($call, await $request);
  }

  $async.Future<$0.Config> uploadModel(
      $grpc.ServiceCall call, $0.UploadModelRequest request);

  $async.Future<$0.Config> removeModel_Pre($grpc.ServiceCall $call,
      $async.Future<$0.RemoveModelRequest> $request) async {
    return removeModel($call, await $request);
  }

  $async.Future<$0.Config> removeModel(
      $grpc.ServiceCall call, $0.RemoveModelRequest request);

  $async.Future<$0.Mesh> getMesh_Pre($grpc.ServiceCall $call,
      $async.Future<$0.GetMeshRequest> $request) async {
    return getMesh($call, await $request);
  }

  $async.Future<$0.Mesh> getMesh(
      $grpc.ServiceCall call, $0.GetMeshRequest request);
}
