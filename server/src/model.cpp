// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0

#include "uam_hmi/model.hpp"

#include <algorithm>
#include <array>
#include <cmath>
#include <stdexcept>
#include <unordered_map>
#include <unordered_set>

namespace uam {

void simplifyMesh(MeshData& mesh, size_t maxTriangles) {
  const size_t n = mesh.triangles();
  if (n <= maxTriangles || maxTriangles == 0) return;
  float lo[3] = {INFINITY, INFINITY, INFINITY}, hi[3] = {-INFINITY, -INFINITY, -INFINITY};
  for (size_t i = 0; i < mesh.positions.size(); i++) {
    lo[i % 3] = std::min(lo[i % 3], mesh.positions[i]);
    hi[i % 3] = std::max(hi[i % 3], mesh.positions[i]);
  }
  const double diag = std::sqrt(std::pow(hi[0] - lo[0], 2) + std::pow(hi[1] - lo[1], 2) + std::pow(hi[2] - lo[2], 2));
  if (!(diag > 0)) return;

  struct Sum {
    double x = 0, y = 0, z = 0;
    int count = 0;
  };
  // Start fine and grow the cell until the budget is met (each pass is linear in the corners).
  for (double cell = diag / 2000; cell < diag; cell *= 1.25) {
    auto key = [&](size_t corner) {
      uint64_t k = 0;
      for (int a = 0; a < 3; a++) k = k << 21 | (static_cast<uint64_t>(std::floor((mesh.positions[corner * 3 + a] - lo[a]) / cell)) & 0x1FFFFF);
      return k;
    };
    std::vector<uint64_t> keys(n * 3);
    std::unordered_map<uint64_t, Sum> cells;
    for (size_t c = 0; c < n * 3; c++) {
      keys[c] = key(c);
      Sum& s = cells[keys[c]];
      s.x += mesh.positions[c * 3];
      s.y += mesh.positions[c * 3 + 1];
      s.z += mesh.positions[c * 3 + 2];
      s.count++;
    }
    std::vector<size_t> kept;
    std::unordered_set<std::string> seen;  // the same merged triangle from several originals
    for (size_t t = 0; t < n; t++) {
      uint64_t a = keys[t * 3], b = keys[t * 3 + 1], c = keys[t * 3 + 2];
      if (a == b || b == c || a == c) continue;
      std::array<uint64_t, 3> sorted{a, b, c};
      std::sort(sorted.begin(), sorted.end());
      if (!seen.insert(std::string(reinterpret_cast<const char*>(sorted.data()), sizeof sorted)).second) continue;
      kept.push_back(t);
    }
    if (kept.size() > maxTriangles) continue;

    MeshData out;
    out.positions.reserve(kept.size() * 9);
    out.colors.reserve(kept.size() * 3);
    for (size_t t : kept) {
      for (int k = 0; k < 3; k++) {
        const Sum& s = cells[keys[t * 3 + k]];
        out.positions.push_back(static_cast<float>(s.x / s.count));
        out.positions.push_back(static_cast<float>(s.y / s.count));
        out.positions.push_back(static_cast<float>(s.z / s.count));
      }
      out.colors.insert(out.colors.end(), mesh.colors.begin() + t * 3, mesh.colors.begin() + t * 3 + 3);
    }
    mesh = std::move(out);
    return;
  }
}

}  // namespace uam

#ifndef UAM_WITH_STEP

namespace uam {
bool stepSupported() { return false; }
MeshData tessellateStep(const std::string&, size_t) {
  throw std::runtime_error("このサーバーは STEP 読込なし（OpenCASCADE なし）でビルドされています");
}
}  // namespace uam

#else

#include <BRepBndLib.hxx>
#include <BRepMesh_IncrementalMesh.hxx>
#include <BRepTools.hxx>
#include <BRep_Tool.hxx>
#include <Bnd_Box.hxx>
#include <Poly_Triangulation.hxx>
#include <Quantity_Color.hxx>
#include <RWMesh_FaceIterator.hxx>
#include <STEPCAFControl_Reader.hxx>
#include <Standard_Failure.hxx>
#include <Standard_Version.hxx>
#include <TDocStd_Document.hxx>
#include <TopExp_Explorer.hxx>
#include <TopoDS.hxx>
#include <XCAFApp_Application.hxx>
#include <XCAFDoc_ShapeTool.hxx>
#include <XCAFPrs_DocumentExplorer.hxx>

#include <algorithm>
#include <cmath>

namespace uam {

namespace {

struct Part {
  TDF_Label label;
  TopLoc_Location location;  // accumulated through the assembly
  XCAFPrs_Style style;       // inherited from the assembly
  TopoDS_Shape shape;        // located
};

struct Document {
  Handle(TDocStd_Document) doc;  // keeps the labels alive
  std::vector<Part> parts;
};

Document readParts(const std::string& path) {
  STEPCAFControl_Reader reader;
  reader.SetColorMode(true);
  reader.SetNameMode(false);
  if (reader.ReadFile(path.c_str()) != IFSelect_RetDone) throw std::runtime_error("STEP ファイルを読み込めません（形式を確認してください）");
  Handle(TDocStd_Document) doc;
  XCAFApp_Application::GetApplication()->NewDocument("MDTV-XCAF", doc);
  if (!reader.Transfer(doc)) throw std::runtime_error("STEP ファイルの形状を変換できません");
  Document out{doc, {}};
  // Leaf nodes carry the accumulated assembly location and the inherited style (colour).
  for (XCAFPrs_DocumentExplorer ex(doc, XCAFPrs_DocumentExplorerFlags_OnlyLeafNodes); ex.More(); ex.Next()) {
    const XCAFPrs_DocumentNode& node = ex.Current();
    TopoDS_Shape s = XCAFDoc_ShapeTool::GetShape(node.RefLabel);
    if (s.IsNull()) continue;
    out.parts.push_back(Part{node.RefLabel, node.Location, node.Style, s.Located(node.Location)});
  }
  if (out.parts.empty()) throw std::runtime_error("STEP ファイルに形状がありません");
  return out;
}

size_t mesh(const std::vector<Part>& parts, double linear, double angular) {
  size_t n = 0;
  for (const auto& p : parts) {
    BRepTools::Clean(p.shape);
    BRepMesh_IncrementalMesh(p.shape, linear, false, angular, true);
    for (TopExp_Explorer f(p.shape, TopAbs_FACE); f.More(); f.Next()) {
      TopLoc_Location loc;
      Handle(Poly_Triangulation) tri = BRep_Tool::Triangulation(TopoDS::Face(f.Current()), loc);
      if (!tri.IsNull()) n += static_cast<size_t>(tri->NbTriangles());
    }
  }
  return n;
}

uint8_t channel(double v) { return static_cast<uint8_t>(std::lround(std::clamp(v, 0.0, 1.0) * 255)); }

}  // namespace

bool stepSupported() { return true; }

MeshData tessellateStep(const std::string& path, size_t maxTriangles) {
  try {
    Document document = readParts(path);
    const auto& parts = document.parts;
    Bnd_Box box;
    for (const auto& p : parts) BRepBndLib::Add(p.shape, box);
    if (box.IsVoid()) throw std::runtime_error("STEP ファイルの大きさを求められません");
    const double diag = std::sqrt(box.SquareExtent());
    // Coarser until under the budget: a panel browser draws every triangle each frame. The angle
    // limit is relaxed too, or small round features keep the count up whatever the distance limit.
    double linear = diag * 0.0005, angular = 0.35;
    for (int attempt = 0; attempt < 8 && mesh(parts, linear, angular) > maxTriangles; attempt++) {
      linear *= 2;
      angular = std::min(angular * 1.4, 1.2);
    }

    MeshData out;
    for (const auto& p : parts) {
      // Colours can sit on the part, on a body inside it or on single faces (SolidWorks writes
      // them per body); the iterator resolves each face's own colour, falling back to the part's.
      for (RWMesh_FaceIterator f(p.label, p.location, true, p.style); f.More(); f.Next()) {
        if (f.IsEmptyMesh()) continue;
        uint8_t rgb[3] = {170, 176, 184};  // faces without a colour
        if (f.HasFaceColor()) {
          double r, g, b;
          f.FaceColor().GetRGB().Values(r, g, b, Quantity_TOC_sRGB);
          rgb[0] = channel(r);
          rgb[1] = channel(g);
          rgb[2] = channel(b);
        }
        for (int i = f.ElemLower(); i <= f.ElemUpper(); i++) {
          int a, b, c;
          f.TriangleOriented(i).Get(a, b, c);  // outward winding, face orientation applied
          for (int k : {a, b, c}) {
            gp_Pnt q = f.NodeTransformed(k);
            out.positions.push_back(static_cast<float>(q.X()));
            out.positions.push_back(static_cast<float>(q.Y()));
            out.positions.push_back(static_cast<float>(q.Z()));
          }
          out.colors.insert(out.colors.end(), rgb, rgb + 3);
        }
      }
    }
    if (out.colors.empty()) throw std::runtime_error("STEP ファイルから表示用の面を作れませんでした");
    // Models with very many small faces stay over the budget at any tessellation (every face
    // needs a few triangles): merge nearby corners as a last step.
    simplifyMesh(out, maxTriangles);
    return out;
  } catch (const Standard_Failure& e) {
#if OCC_VERSION_HEX >= 0x080000
    const char* what = e.what();  // Standard_Failure is a std::exception since 8.0
#else
    const char* what = e.GetMessageString();
#endif
    throw std::runtime_error(std::string("STEP ファイルの処理に失敗しました: ") + (what ? what : ""));
  }
}

}  // namespace uam

#endif
