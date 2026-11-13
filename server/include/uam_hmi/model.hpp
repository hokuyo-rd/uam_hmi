// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0
// STEP -> triangle mesh for the 3D view, with OpenCASCADE. Builds without OpenCASCADE report
// stepSupported() == false and the server answers model uploads with "not available".
#pragma once

#include <cstddef>
#include <cstdint>
#include <string>
#include <vector>

namespace uam {

struct MeshData {
  std::vector<float> positions;  // x y z of the 3 corners of every triangle, mm
  std::vector<uint8_t> colors;   // r g b per triangle
  size_t triangles() const { return colors.size() / 3; }
};

bool stepSupported();

// Merges nearby corners (vertex clustering on a growing grid) until the mesh has at most
// maxTriangles; triangles that collapse are dropped. For models whose faces are so many that a
// coarser tessellation alone cannot reach the budget. Keeps colours and winding.
void simplifyMesh(MeshData& mesh, size_t maxTriangles);

// Reads a STEP file (AP203/AP214/AP242) with its colours and tessellates it, coarsening until
// the mesh has at most maxTriangles. Throws std::runtime_error with a Japanese message.
MeshData tessellateStep(const std::string& path, size_t maxTriangles);

}  // namespace uam
