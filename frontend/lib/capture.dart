// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Wraps the whole app (see main.dart), so captures include the sidebar, cards and dialogs.
final screenKey = GlobalKey();

/// The current screen, scaled down to at most maxWidth pixels wide.
Future<ui.Image?> captureScreen({double maxWidth = double.infinity}) async {
  final b = screenKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
  if (b == null) return null;
  return b.toImage(pixelRatio: math.min(1.0, maxWidth / b.size.width));
}
