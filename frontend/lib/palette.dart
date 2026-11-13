// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0

import 'package:flutter/painting.dart';

import 'app_model.dart' show ScannerState;

// Text and surfaces
const inkColor = Color(0xFF1B2129);
const mutedColor = Color(0xFF5D6774);
const pageColor = Color(0xFFF4F6F9);
const borderColor = Color(0xFFD3D8DF);
const primaryColor = Color(0xFF4F5BD5);
const accentColor = Color(0xFF1F5FBF); // selected vertex / area
const selectedFill = Color(0xFFDCE7F8);
const navSelectedFill = Color(0xFFDDE3F7);
const listSelectedFill = Color(0xFFF0F3FB);

// Status
const okColor = Color(0xFF23824A);
const cautionColor = Color(0xFF8C6A1A);
const dangerColor = Color(0xFFC22D26);
const dangerFill = Color(0xFFFBE9E8);
const faultColor = Color(0xFF8F2A5C);
const offlineColor = Color(0xFF9AA3AE);

// Plots
const plotBg = Color(0xFFFBFCFD);
const gridColor = Color(0xFFE3E7EC);
const gridStrong = Color(0xFFC4CBD4);
const blindSectorColor = Color(0xFFE7E9EC);
const footprintFill = Color(0xFFDDE1E7);
const protectionColor = Color(0xFFD6312B);
const warningColor = Color(0xFFE39A10);

const kindColors = {
  'protection1': protectionColor,
  'protection2': Color(0xFFB23A8F),
  'protection3': Color(0xFFE0532A),
  'protection4': Color(0xFF8F2A5C),
  'protection5': Color(0xFFB0401C),
  'warning1': warningColor,
  'warning2': Color(0xFF8C6A1A),
  'warning3': Color(0xFFC9A227),
  'warning4': Color(0xFF6F7A1F),
};

/// Every zone kind, in display order.
const allKinds = ['protection1', 'protection2', 'warning1', 'warning2', 'protection3', 'protection4', 'protection5', 'warning3', 'warning4'];

String kindLabel(String k) => (k.startsWith('p') ? '防護' : '警告') + k.substring(k.length - 1);

Color stateColor(ScannerState s) => switch (s) {
      ScannerState.ok => okColor,
      ScannerState.warning => warningColor,
      ScannerState.stopped => protectionColor,
      ScannerState.fault => faultColor,
      ScannerState.offline => offlineColor,
    };
