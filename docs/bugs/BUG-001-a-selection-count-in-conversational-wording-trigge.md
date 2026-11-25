---
type: bug
id: BUG-001
title: A selection count in conversational wording triggers a dimension restatement
status: fixing
severity: low
reporter: Boris Tsekinovsky
created: 2026-11-25
provenance: Created by an AI agent through MarkView
related: 3d-model-studio
updated: 2026-11-25
schema: 1
---

# A selection count in conversational wording triggers a dimension restatement

## Summary

The local dimension parser can mistake selected-face counts and face IDs for lengths. The first fix covered “Remove one of these faces”. Re-verification at 90ec15e reproduced a false restatement for lists of IDs and counts within a counted collection.

## Steps to reproduce

1. Create a block and select the faces referenced by the instruction.
2. Submit “Remove faces 4 and 5”, “Delete faces 1, 2 and 3”, or “Delete 2 of the 3 selected faces” without a dimension.

## Expected

The app sends the scoped edit instruction to the selected route so it can propose an edit or ask which face to remove.

## Actual

The local parser asks for a final whole-model span with a unit and blocks dispatch to the configured provider.

## Environment

Initially reproduced with interpreted Swift using ModelingOperation and ConversationDimensions. Reproduced interactively with ModelStudio 0.1.0 (1), macOS arm64 Debug, built from 8e0925f with Xcode 27.2.

## I-4 native reproduction

In the arm64 Debug app, create a block and choose Reshape Surface. Click the two triangles on the same side. The selection count reaches two and both triangles turn orange. Open Ask Agent → Edit Selected Faces, enter “Remove one of these faces” and click Send Request. The sheet retains the two-face scope and asks for a final whole-model span with a unit. No candidate is offered. Closing the sheet preserves the two picked faces and the original 8 vertices and 12 faces. The generated fix should also retain local restatement for a genuine ambiguous displacement such as “Move these selected faces by 2 mm”.

## Branch fix evidence

Commit e96dedb recognizes comma- and conjunction-separated mesh IDs and counts within counted collections. The regression covers all eight variants reproduced at 90ec15e. Codex, Claude, and Antigravity each received the unchanged original instruction and two target face IDs for a single count, a list of IDs, and a nested count. The scripted replies reached removal proposal review. A genuine displacement and a dimension scoped to a face still request local restatement. A separate explicit whole-model span still parses.

Tests/run-provider-checks.sh and the other five local suites passed. The ModelStudio 0.2.0 (2) arm64 Debug build succeeded in Xcode 27.2. The branch fix is verified locally. MarkView delivery remains pending.
