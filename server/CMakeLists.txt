# SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
# SPDX-License-Identifier: Apache-2.0
# uam_hmi: UAM safety-area HMI server (gRPC-Web + web UI) in C++17.
#
# Two ways to build, from the same file:
#   * inside a ROS 2 workspace (colcon build, e.g. Humble on Ubuntu 22.04): ament_cmake is found
#     and the server is installed as a package, so `ros2 run uam_hmi uam_hmi` works.
#   * outside one (Visual Studio on Windows, plain GCC on Linux): ament_cmake is absent and a
#     normal CMake build is made. The program itself does not use ROS.
#
# Dependencies: Protocol Buffers (vcpkg on Windows, libprotobuf-dev + protobuf-compiler on
# Ubuntu) and Threads. cpp-httplib, pugixml and nlohmann/json are bundled in third_party/.
cmake_minimum_required(VERSION 3.16)
project(uam_hmi VERSION 0.1.0 LANGUAGES CXX)

if(NOT CMAKE_CXX_STANDARD)
  set(CMAKE_CXX_STANDARD 17)
endif()
set(CMAKE_CXX_STANDARD_REQUIRED ON)
if(NOT CMAKE_BUILD_TYPE AND NOT CMAKE_CONFIGURATION_TYPES)
  set(CMAKE_BUILD_TYPE Release)
endif()

if(MSVC)
  add_compile_options(/utf-8 /W3 /permissive- /bigobj)
  add_compile_definitions(NOMINMAX WIN32_LEAN_AND_MEAN _WIN32_WINNT=0x0A00 _CRT_SECURE_NO_WARNINGS)
else()
  add_compile_options(-Wall -Wextra)
endif()

set(UAM_PROTO_DIR "${CMAKE_CURRENT_SOURCE_DIR}/../proto" CACHE PATH "Directory holding uam/v1/uam.proto")
set(UAM_WEB_DIR "${CMAKE_CURRENT_SOURCE_DIR}/../frontend/build/web" CACHE PATH "Flutter web build to install next to the server")

find_package(Threads REQUIRED)
# vcpkg and newer protobuf ship a CMake config; Ubuntu 22.04 relies on CMake's FindProtobuf.
find_package(Protobuf CONFIG QUIET)
if(NOT Protobuf_FOUND)
  find_package(Protobuf REQUIRED)
endif()

# ---- generated messages
add_library(uam_hmi_proto STATIC "${UAM_PROTO_DIR}/uam/v1/uam.proto")
set(UAM_GEN_DIR "${CMAKE_CURRENT_BINARY_DIR}/gen")
file(MAKE_DIRECTORY "${UAM_GEN_DIR}")
protobuf_generate(TARGET uam_hmi_proto LANGUAGE cpp IMPORT_DIRS "${UAM_PROTO_DIR}" PROTOC_OUT_DIR "${UAM_GEN_DIR}")
target_include_directories(uam_hmi_proto PUBLIC "${UAM_GEN_DIR}")
target_link_libraries(uam_hmi_proto PUBLIC protobuf::libprotobuf)
set_target_properties(uam_hmi_proto PROPERTIES POSITION_INDEPENDENT_CODE ON)

# ---- core (no ROS, no HTTP)
add_library(uam_hmi_core STATIC
  src/protocol.cpp src/socket.cpp src/client.cpp src/area.cpp src/pdxml.cpp
  src/sim.cpp src/worker.cpp src/service.cpp src/model.cpp
  src/config.cpp src/convert.cpp src/diagnose.cpp src/file_io.cpp
  third_party/pugixml/pugixml.cpp)
target_include_directories(uam_hmi_core PUBLIC
  include third_party/pugixml third_party)
target_link_libraries(uam_hmi_core PUBLIC uam_hmi_proto Threads::Threads)
if(WIN32)
  target_link_libraries(uam_hmi_core PUBLIC ws2_32)
endif()

# STEP models for the 3D view need OpenCASCADE (vcpkg "opencascade"; Ubuntu 22.04:
# libocct-data-exchange-dev libocct-ocaf-dev libocct-visualization-dev). Without it the server
# still builds and answers model uploads with "not available".
option(UAM_WITH_STEP "Read STEP models with OpenCASCADE when it is found" ON)
if(UAM_WITH_STEP)
  find_package(OpenCASCADE CONFIG QUIET)
endif()
if(OpenCASCADE_FOUND)
  # Toolkit names differ between OCCT 7.x (TKXDESTEP, TKSTEP...) and 8.x (TKDESTEP); link what exists.
  # The imported targets bring their own dependencies.
  set(UAM_OCCT_LIBS)
  foreach(tk TKDESTEP TKXDESTEP TKSTEP TKRWMesh TKXCAF TKLCAF TKCAF TKXSBase TKMesh TKBRep TKTopAlgo TKGeomBase TKMath TKernel)
    if(TARGET ${tk})
      list(APPEND UAM_OCCT_LIBS ${tk})
    endif()
  endforeach()
  target_include_directories(uam_hmi_core PRIVATE ${OpenCASCADE_INCLUDE_DIR})
  target_link_libraries(uam_hmi_core PUBLIC ${UAM_OCCT_LIBS})
  target_compile_definitions(uam_hmi_core PRIVATE UAM_WITH_STEP)
  message(STATUS "STEP models: OpenCASCADE ${OpenCASCADE_VERSION} (${UAM_OCCT_LIBS})")
else()
  message(WARNING "OpenCASCADE was not found: the server is built without STEP models (model upload "
                  "is disabled). Install it (Windows: micromamba, see README.md; Ubuntu: the libocct-*-dev "
                  "packages) and configure again.")
endif()

# ---- server
add_executable(uam_hmi src/main.cpp src/grpc_web.cpp)
target_include_directories(uam_hmi PRIVATE src third_party/httplib)
target_link_libraries(uam_hmi PRIVATE uam_hmi_core)
if(WIN32)
  target_link_libraries(uam_hmi PRIVATE ws2_32 crypt32)
endif()

# A DLL build of OpenCASCADE (e.g. conda-forge "occt" on Windows) and the libraries it uses
# (FreeImage, freetype, ...) must sit next to the executables: copy that whole DLL folder.
if(WIN32 AND OpenCASCADE_FOUND AND TARGET TKernel)
  get_target_property(_occt_dll TKernel IMPORTED_LOCATION_RELEASE)
  if(_occt_dll MATCHES "\\.dll$")
    get_filename_component(_occt_bin "${_occt_dll}" DIRECTORY)
    file(GLOB UAM_OCCT_DLLS "${_occt_bin}/*.dll")
    foreach(exe uam_hmi uam_hmi_tests)
      if(TARGET ${exe})
        add_custom_command(TARGET ${exe} POST_BUILD
          COMMAND ${CMAKE_COMMAND} -E copy_if_different ${UAM_OCCT_DLLS} $<TARGET_FILE_DIR:${exe}>)
      endif()
    endforeach()
    install(FILES ${UAM_OCCT_DLLS} DESTINATION bin)
    message(STATUS "STEP models: copying ${_occt_bin}/*.dll next to the executables")
  endif()
endif()

# Copy the web build next to the executable so the build tree runs as is. A separate target, so a
# new web build is copied even when the server itself did not need rebuilding.
if(EXISTS "${UAM_WEB_DIR}/index.html")
  add_custom_target(uam_hmi_web ALL
    COMMAND ${CMAKE_COMMAND} -E copy_directory "${UAM_WEB_DIR}" "$<TARGET_FILE_DIR:uam_hmi>/web"
    COMMENT "Copying the web app next to uam_hmi")
  add_dependencies(uam_hmi_web uam_hmi)
endif()

# ---- tests
include(CTest)
if(BUILD_TESTING)
  add_executable(uam_hmi_tests test/tests.cpp src/grpc_web.cpp)
  target_include_directories(uam_hmi_tests PRIVATE src third_party/httplib)
  target_link_libraries(uam_hmi_tests PRIVATE uam_hmi_core)
  target_compile_definitions(uam_hmi_tests PRIVATE
    UAM_SAMPLE_XML="${CMAKE_CURRENT_SOURCE_DIR}/test/data/pd_5areas.xml")
  add_test(NAME uam_hmi_tests COMMAND uam_hmi_tests)
endif()

# ---- install / ROS 2 package
find_package(ament_cmake QUIET)
if(ament_cmake_FOUND)
  install(TARGETS uam_hmi RUNTIME DESTINATION lib/${PROJECT_NAME})
  if(EXISTS "${UAM_WEB_DIR}/index.html")
    install(DIRECTORY "${UAM_WEB_DIR}/" DESTINATION lib/${PROJECT_NAME}/web)
  endif()
  install(FILES "${UAM_PROTO_DIR}/uam/v1/uam.proto" DESTINATION share/${PROJECT_NAME}/proto/uam/v1)
  ament_package()
else()
  message(STATUS "ament_cmake was not found: plain CMake build (no ROS package).")
  install(TARGETS uam_hmi RUNTIME DESTINATION bin)
  if(EXISTS "${UAM_WEB_DIR}/index.html")
    install(DIRECTORY "${UAM_WEB_DIR}/" DESTINATION bin/web)
  endif()
endif()
