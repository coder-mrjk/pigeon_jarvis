---
name: release-apk-build
description: Playbook for compiling production Android APK and Web bundles
---

# Release Build Playbook

## Purpose
Provides standardized commands for generating optimized, release-ready application bundles.

## Android Production Build
```bash
flutter build apk --release --split-per-abi
```
Output artifacts are located in:
`build/app/outputs/flutter-apk/`

## Web Production Build
```bash
flutter build web --release --pwa-strategy=offline-first
```
Output artifacts are located in:
`build/web/`
