// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0

#include "uam_hmi/socket.hpp"

#ifdef _WIN32
#include <winsock2.h>
#include <ws2tcpip.h>
using socket_t = SOCKET;
constexpr socket_t kInvalid = INVALID_SOCKET;
static int lastError() { return WSAGetLastError(); }
static void closeSocket(socket_t s) { closesocket(s); }
#else
#include <arpa/inet.h>
#include <fcntl.h>
#include <netdb.h>
#include <netinet/in.h>
#include <netinet/tcp.h>
#include <sys/select.h>
#include <sys/socket.h>
#include <unistd.h>

#include <cerrno>
using socket_t = int;
constexpr socket_t kInvalid = -1;
static int lastError() { return errno; }
static void closeSocket(socket_t s) { ::close(s); }
#endif

#include <cstring>
#include <mutex>

#include "uam_hmi/protocol.hpp"

namespace uam {

namespace {

void initNetwork() {
#ifdef _WIN32
  static std::once_flag once;
  std::call_once(once, [] {
    WSADATA d;
    WSAStartup(MAKEWORD(2, 2), &d);
  });
#endif
}

void setBlocking(socket_t s, bool blocking) {
#ifdef _WIN32
  u_long mode = blocking ? 0 : 1;
  ioctlsocket(s, FIONBIO, &mode);
#else
  int fl = fcntl(s, F_GETFL, 0);
  fcntl(s, F_SETFL, blocking ? (fl & ~O_NONBLOCK) : (fl | O_NONBLOCK));
#endif
}

// 1 ready, 0 timeout, -1 error
int waitFor(socket_t s, bool write, int timeoutMs) {
  fd_set set;
  FD_ZERO(&set);
  FD_SET(s, &set);
  timeval tv{timeoutMs / 1000, (timeoutMs % 1000) * 1000};
  int r = select(static_cast<int>(s) + 1, write ? nullptr : &set, write ? &set : nullptr, nullptr, &tv);
  return r > 0 ? 1 : r;
}

}  // namespace

TcpSocket::TcpSocket() : fd_(static_cast<long long>(kInvalid)) { initNetwork(); }

TcpSocket::~TcpSocket() {
  if (static_cast<socket_t>(fd_) != kInvalid) closeSocket(static_cast<socket_t>(fd_));
}

void TcpSocket::connect(const std::string& host, int port, int timeoutMs) {
  addrinfo hints{}, *res = nullptr;
  hints.ai_family = AF_UNSPEC;
  hints.ai_socktype = SOCK_STREAM;
  if (getaddrinfo(host.c_str(), std::to_string(port).c_str(), &hints, &res) != 0 || !res)
    throw Error("アドレス " + host + " を解決できません");
  std::string err = "接続できません";
  for (addrinfo* a = res; a; a = a->ai_next) {
    socket_t s = socket(a->ai_family, a->ai_socktype, a->ai_protocol);
    if (s == kInvalid) continue;
    setBlocking(s, false);
    int r = ::connect(s, a->ai_addr, static_cast<int>(a->ai_addrlen));
    bool ok = r == 0;
    if (!ok && waitFor(s, true, timeoutMs) == 1) {
      int so = 0;
      socklen_t len = sizeof so;
      getsockopt(s, SOL_SOCKET, SO_ERROR, reinterpret_cast<char*>(&so), &len);
      ok = so == 0;
      if (!ok) err = "接続を拒否されました";
    } else if (!ok) {
      err = "接続がタイムアウトしました";
    }
    if (ok) {
      setBlocking(s, true);
      int one = 1;
      setsockopt(s, IPPROTO_TCP, TCP_NODELAY, reinterpret_cast<const char*>(&one), sizeof one);
      fd_ = static_cast<long long>(s);
      freeaddrinfo(res);
      return;
    }
    closeSocket(s);
  }
  freeaddrinfo(res);
  throw Error(err);
}

void TcpSocket::sendAll(const std::string& data) {
  socket_t s = static_cast<socket_t>(fd_);
  size_t done = 0;
  while (done < data.size()) {
    int n = ::send(s, data.data() + done, static_cast<int>(data.size() - done), 0);
    if (n <= 0) throw Error("送信に失敗しました（" + std::to_string(lastError()) + "）");
    done += static_cast<size_t>(n);
  }
}

int TcpSocket::recvSome(char* buf, int size, int timeoutMs) {
  socket_t s = static_cast<socket_t>(fd_);
  int w = waitFor(s, false, timeoutMs);
  if (w == 0) return -1;
  if (w < 0) throw Error("受信に失敗しました（" + std::to_string(lastError()) + "）");
  int n = ::recv(s, buf, size, 0);
  if (n < 0) throw Error("受信に失敗しました（" + std::to_string(lastError()) + "）");
  return n;
}

}  // namespace uam
