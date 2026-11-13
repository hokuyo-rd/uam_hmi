// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0
// gRPC-Web (application/grpc-web+proto) over HTTP/1.1, so the browser talks to the server
// directly without a proxy. A request body is one length-prefixed message; a response is
// message frames followed by a trailer frame carrying grpc-status.
#pragma once

#include <string>

namespace httplib {
class Server;
}

namespace uam {

class Service;

std::string grpcWebFrame(const std::string& message, bool trailer = false);
std::string grpcWebTrailer(int status, const std::string& message);
// Payload of the first data frame; false when the body is not a valid gRPC-Web request.
bool grpcWebPayload(const std::string& body, std::string* out);
std::string percentEncode(const std::string& s);  // grpc-message is percent-encoded UTF-8

void registerGrpcWeb(httplib::Server& server, Service& service);

}  // namespace uam
