---
type: feature
id: 3d-model-studio
title: 3D Model Studio
status: implementing
owner: Boris Tsekinovsky
created: 2026-11-25
provenance: Created from the new-project intake
understanding:
  Problem: known
  Target Users: known
  Primary Workflow: known
  Permissions: known
  Failure Scenarios: known
  Data Model: known
  Notifications: n/a
  Security: known
  Analytics: n/a
  Dependencies: known
  Acceptance Criteria: known
schema: 1
understanding_notes:
  Problem: Users need one workspace to view, create and edit models and prepare geometry for printing.
  Target Users: People modeling for personal projects, physical parts or artwork within the v1 toolset.
  Primary Workflow: Open or create a model, refine it manually or conversationally, save it for further editing and export validated Core 3MF in millimeters from the File menu or toolbar. Implementation plan I-8 verifies export against REQ-009.
  Permissions: Selection edits require separate approvals to read additional geometry and to apply a candidate that affects unselected faces or adds faces.
  Failure Scenarios: An unsuccessful open preserves active work. Failed print checks block export and preserve the destination file.
  Data Model: Editable saves retain indexed geometry, stable face IDs, model units and explicit pins. For 3MF assemblies they retain hierarchy, transforms and face ownership, so editing and export work after the original package is removed.
  Notifications: These workflows need no separate notifications.
  Security: Access to additional geometry is limited to approved parts for the active operation. Production references stay inside the imported package. Settings saves verified provider credentials in macOS Keychain.
  Analytics: These workflows need no analytics.
  Dependencies: Native Settings provisions Codex, Claude and Antigravity without Docker. PrusaSlicer 2.9.7 is the reference version used for slicer acceptance evidence.
  Acceptance Criteria: PrusaSlicer 2.9.7 CLI bounds passed within ±0.01 mm on both acceptance exports. Assembly placement was verified separately from object-local bounds. First GUI open of both exports and live provider acceptance on one clean Mac remain pending.
questions_left: 0
confirmed: 2026-11-25
updated: 2026-12-10
---

# 3D Model Studio

## Idea

3D Model Studio is a native Swift macOS workspace for viewing, creating and refining 3D models. Users can create models by describing them to Codex, Claude or Antigravity, or start with an STL, OBJ, Core 3MF or Production 3MF file. They can combine manual edits with conversational revisions, save work for later editing and export validated Core 3MF for slicing.

## Problem

Users need a single workspace to inspect 3D files, create geometry from descriptions, and refine it through a combination of manual edits and conversational instructions.

## Scope

The approved v1 scope includes opening, orbiting, zooming and editing STL, OBJ, Core 3MF and Production 3MF models. Users can reset the camera with Home View, move points, reshape surfaces and extrude selected geometry. Conversational modeling supports creation, whole-model revision and edits to selected faces. The app verifies explicit dimensions and pins locally and identifies geometry defects that affect printability. Advanced rendering and material authoring are outside v1. [Model viewing](requirements/REQ-002.md) · [Manual editing](requirements/REQ-004.md) · [Selection edits](requirements/REQ-005.md) · [Print checks](requirements/REQ-007.md)

Editable saves preserve the indexed mesh, face IDs, units, pins and 3MF assembly data. Users can reopen, edit and export an assembly after the original package is removed. Core 3MF is the slicer export format. It explicitly declares millimeters, preserves physical placement and checks the mesh read back from the package before writing to the destination. [Editable saves](requirements/REQ-008.md) · [Slicer export](requirements/REQ-009.md) · [Implementation plan](implementation/plan.md)

Settings provisions the selected native runtime for Codex, Claude or Antigravity without Docker, checks access to the selected model and saves the credential in Keychain. Release acceptance still requires a signed and notarized package, installation and Finder launch on one clean Mac without Docker Desktop, live authentication in Settings and one applied modeling operation with each provider on that Mac. [Provider setup decision](decisions/DEC-013.md) · [Provider guide](../../../Providers/README.md) · [macOS package instructions](../../../README.md#package-and-install-on-macos)

PrusaSlicer 2.9.7 reported 24 × 12 × 8 mm for the edited new block and 20 × 10 × 7 mm for the edited centimeter import. Assembly checks verified world placement separately from the slicer’s object-local bounds. A first GUI open without a rescaling prompt or manual rescaling remains pending for each export. [New block](../../../Fixtures/Export/created.3mf) · [Centimeter import](../../../Fixtures/Export/centimeter.3mf) · [CLI and placement evidence](../../../Fixtures/Export/README.md)
