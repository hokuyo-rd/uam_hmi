// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0
// Every open StreamScans call holds one server thread for its lifetime, so allow enough for
// several browsers plus the unary calls they make.
#pragma once
#define CPPHTTPLIB_THREAD_POOL_COUNT 32
#include "httplib.h"
