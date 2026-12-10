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
  Problem: Пользователю нужна одна рабочая область для просмотра, создания, правки моделей и подготовки геометрии к печати.
  Target Users: Подтверждены личное моделирование, изготовление деталей и художественная работа в пределах инструментов v1.
  Primary Workflow: Открыть или создать модель, доработать вручную или через AI, сохранить работу и экспортировать проверенную геометрию. В коде экспорт ещё отсутствует, а план I-9 по-прежнему описывает выбор формата как открытый.
  Permissions: Для правок по выделению отдельно подтверждаются доступ к дополнительной геометрии и применение изменений за пределами выделения.
  Failure Scenarios: Ошибка открытия сохраняет активную работу. Ошибка проверки геометрии блокирует экспорт и оставляет файл назначения в прежнем состоянии.
  Data Model: Сейчас импорт разворачивает сборку в сетку, а редактируемое сохранение хранит сетку, единицу и закреплённые размеры. По ответам Q-006 и Q-008 для 3MF требуется также сохранять связи со сборкой.
  Notifications: Отдельные уведомления для этих сценариев не требуются.
  Security: Правила доступа AI к геометрии заданы. Для Production ссылки ограничены частями открываемого пакета. Настройка провайдеров на чистом Mac ещё не проверена.
  Analytics: Аналитика для этих сценариев не требуется.
  Dependencies: PrusaSlicer выбран для приёмки. Текущая инструкция для провайдеров требует Docker Desktop, тогда как REQ-006 требует настройки без отдельной установки Docker. Это остаётся задачей реализации и проверки.
  Acceptance Criteria: Q-007 закреплён в REQ-009 как способ приёмки. Проверку размещения сборки нужно выполнить отдельно, если CLI показывает локальные размеры объектов. Фактическая приёмка ещё впереди. [Код PrusaSlicer 2.9.6](https://github.com/prusa3d/PrusaSlicer/blob/version_2.9.6/src/libslic3r/Model.cpp#L1160-L1177)
questions_left: 0
confirmed: 2026-11-25
updated: 2026-12-10
---

# 3D Model Studio

## Idea

Build a native Swift macOS workspace for viewing, creating and editing 3D models manually and through Codex, Claude, or Antigravity. The approved scope covers STL, OBJ, Core 3MF and Production 3MF, including scoped conversational edits, drag editing, measured and pinned spans, print checks, source-independent editable saves and validated Core 3MF export in millimeters. Users can use the left edit tools, orbit with the view cube, and restore the starting camera with Home View. Advanced rendering and material authoring are outside v1. This is the current scope; the earlier Scope and understanding notes predate the approved requirements and working implementation.

The historical Dependencies note describes a retired Docker Desktop workflow. The installed macOS app now provisions Codex, Claude and Antigravity through native Settings without Docker. Settings downloads the selected runtime, checks the selected model with a geometry-free challenge, then saves the credential in Keychain. [DEC-013](decisions/DEC-013.md) · [Current provider guide](../../../Providers/README.md)

Release acceptance still requires an authorized signed and notarized package, installation and Finder launch on one clean Mac without Docker Desktop, live authentication in Settings, and one applied modeling operation with each provider. [macOS ZIP and Finder installation instructions](../../../README.md#package-and-install-on-macos)

The historical Primary Workflow note is superseded. Core 3MF export exists in the File menu and toolbar. DEC-010 settled the format choice recorded under the former I-9. In the current eight-step plan, I-8 verifies REQ-009. The command checks the assembled mesh from the serialized Core package before writing it to the destination. [Export requirement](requirements/REQ-009.md) · [Format decision](decisions/DEC-010.md) · [Implementation plan](implementation/plan.md)

PrusaSlicer 2.9.7 reported 24 × 12 × 8 mm for the edited new block and 20 × 10 × 7 mm for the edited centimeter import. Assembly checks verify world placement separately from the slicer’s object-local bounds. A first GUI open without a rescaling prompt or manual rescaling is pending for each file. [New block](../../../Fixtures/Export/created.3mf) · [Centimeter import](../../../Fixtures/Export/centimeter.3mf) · [CLI and placement evidence](../../../Fixtures/Export/README.md)

## Problem

Users need a single workspace to inspect 3D files, create geometry from descriptions, and refine it through a combination of manual edits and conversational instructions.

## Scope

Proposed v1, pending confirmation: a native macOS application with a Swift UI, basic 3D viewing, conversational model creation and revision, manual geometry editing, selection-based AI edits, exact dimensions and geometry checks for 3D printing, and agent/model settings. In v1, users can save and reopen both newly created and imported models for continued editing, with the edited geometry, its units, and any explicitly pinned dimensions restored on reopening. Users can also export the current geometry of either kind of model as Core 3MF while preserving its physical dimensions. Exported mesh coordinates are expressed in millimeters, and the file explicitly declares millimeters as its unit. PrusaSlicer is the reference slicer for acceptance testing. Use a basic visual appearance. Out of v1: advanced rendering and material authoring. Users must be able to open and view STL, OBJ, and 3MF models in v1. Both imported-model editing in all three formats and conversational model creation are required in v1, followed by manual and conversational refinement, with limited modeling capabilities in each. The intended modeling domain, the balance between creation and imported-model editing, and supported integration methods and modeling capabilities remain open. Codex, Claude, and Antigravity are required integrations in v1, with agent switching in settings. Users install 3D Model Studio, launch it from Finder, and connect all three agents through the app’s interface. The app prepares the required provider components, and setup requires no separate Docker installation. The underlying integration methods and supported modeling capabilities still require technical verification. Release acceptance on a clean Mac without Docker Desktop installed must demonstrate that a user can install the app, launch it from Finder, connect all three agents through the app, and complete a conversational modeling operation with each.
