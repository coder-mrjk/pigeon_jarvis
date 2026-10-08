---
name: test-and-verify
description: Playbook for executing static analysis and automated unit test suites for Pigeon
---

# Test and Verify Playbook

## Purpose
Ensures all code within `pigeon_ai` complies with Flutter static analysis rules and passes test coverage without regression.

## Workflow

1. **Static Analysis**:
   ```bash
   flutter analyze
   ```
   Must exit with code 0 ("No issues found!").

2. **Run Test Suite**:
   ```bash
   flutter test
   ```
   Must pass all test suites.

3. **Dependency Tree Verification**:
   ```bash
   flutter pub deps
   ```
