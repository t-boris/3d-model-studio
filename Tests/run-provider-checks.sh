#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
checks=(Tests/ProviderChecks.swift)
if [[ $# == 0 ]]; then
    checks+=(Tests/ProviderSetupChecks.swift)
elif [[ $# != 1 || $1 != --modeling-only ]]; then
    echo "Usage: $0 [--modeling-only]" >&2
    exit 2
fi
checks+=(Tests/{ConversationChecks,SelectionChecks}.swift)
cat ModelStudio/{EditableMesh,PrintGeometry,ModelDimensions,STLReader,OBJReader,ThreeMFReader,CoreThreeMFExport,ManualMeshEdit,EditableModelFile,WorkspaceFileDialogs,Workspace,ModelingContext,ConversationDimensions,ModelingProposal,ModelingProvider,ProviderRuntime,ProviderConnections,ModelingSession,ModelViewport}.swift "${checks[@]}" | xcrun swift -
if [[ $# == 0 ]]; then
    python3 Tests/AntigravityAdapterChecks.py
    python3 Tests/RuntimePackageChecks.py
fi
