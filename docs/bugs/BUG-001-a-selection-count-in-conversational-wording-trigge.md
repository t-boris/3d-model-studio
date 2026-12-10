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
updated: 2026-12-10
schema: 1
---

# A selection count in conversational wording triggers a dimension restatement

## Summary

The local dimension parser can mistake mesh counts and face IDs for lengths. The latest review at c9d1863 reproduced false restatements for 15 further selected-face instructions, including counts with modifiers, ID ranges and aliases, and face-splitting counts.

## Steps to reproduce

1. Create a block and select the faces referenced by the instruction.
2. Submit a topology instruction such as “Merge these two adjacent faces”, “Flip face 4 in place”, “Split each selected face in two”, or “Delete faces 4 to 6”.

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

## Follow-up review evidence

Commit 06a7463 distinguishes mesh references and counts from requested dimensions. The follow-up review reproduced 15 false restatements at c9d1863. The same production parser harness passes all 51 review cases and seven additional combinations at the fix. Coverage includes counts with modifiers, “out of” counts, labeled IDs and ID ranges, “in place” and step counts, and face partitions. Mixed instructions retain explicitly requested spans. Lengths such as “2.5 mm” and genuine inch displacements still receive local validation.

The offline Codex, Claude, and Antigravity regressions each assert the original instruction, the exact selected and disclosed face IDs, and the resulting removal proposal. The provider suite also verified local restatements and continuation after additional read access was denied. Live provider acceptance remains pending. The branch fix has passed local verification. BUG-001 remains in fixing pending delivery evidence.

## I-3 acceptance handoff

This bug maps to [REQ-005 acceptance criterion 2](../features/3d-model-studio/requirements/REQ-005.md#acceptance-criteria), “The user can issue a conversational instruction referring to the selected faces.” The original native reproduction selected two adjacent triangles of a block and sent “Remove one of these faces” through Edit Selected Faces. The local dimension question prevented dispatch. The expected result is a request containing the original instruction and selected IDs, followed by a proposal or a question about which face to remove.

At 016aa20, Tests/run-provider-checks.sh --modeling-only passed this removal path on all three scripted routes and kept the restatement requirement for a genuine 2 mm displacement. Carry the existing bug forward for MarkView’s generated fix and re-verification. Its delivery status remains fixing.
