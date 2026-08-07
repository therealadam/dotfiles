---
name: swift-xcode-conventions
description: Build verification and project scaffolding conventions for Swift/Xcode work. Use when writing, editing, or setting up Swift packages or Xcode projects.
---

- When integrating Swift packages or modifying Package.swift, always do a full build (`swift build` or `xcodebuild`) after changes to catch symbol resolution and dependency conflicts early. Never assume a dependency will 'just work' — verify imports, module boundaries, and transitive dependency compatibility.
- Always verify builds pass and tests are green before committing.
- Scaffold new Xcode projects via XcodeGen rather than hand-writing `project.yml`. Use the correct `swift-tools-version` and `GENERATE_INFOPLIST_FILE` settings.
