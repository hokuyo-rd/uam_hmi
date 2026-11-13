// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0

#pragma once

#include <string>

namespace uam {

// Minimal blocking TCP client socket for Windows (Winsock) and POSIX.
class TcpSocket {
 public:
  TcpSocket();
  ~TcpSocket();
  TcpSocket(const TcpSocket&) = delete;
  TcpSocket& operator=(const TcpSocket&) = delete;

  void connect(const std::string& host, int port, int timeoutMs);  // throws uam::Error
  void sendAll(const std::string& data);
  // >0 bytes read, 0 connection closed, -1 timeout. Throws on other errors.
  int recvSome(char* buf, int size, int timeoutMs);

 private:
  long long fd_;
};

}  // namespace uam
