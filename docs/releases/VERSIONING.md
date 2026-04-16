# 🔖 PIGEON™ — Versioning Strategy
### Version PV-2.5 Fantail · © 2025–2026 Jaikarthick T. S. | KarthiX Labs

---

## 1. Version Naming Convention

PIGEON uses a custom versioning system called **Pigeon Versioning (PV)**:

```
PV-X.Y [Breed Name]
```

| Component | Description | Example |
|---|---|---|
| `PV` | Pigeon Version prefix | PV-2.5 |
| `X` | Major version (significant feature milestones) | 2 |
| `Y` | Minor version (incremental updates within a major) | 5 |
| `Breed Name` | A real pigeon breed — honoring the carrier pigeons that inspired PIGEON™ | Fantail |

### Version Types

| Type | Format | Description |
|---|---|---|
| **Alpha** | PV-X.Y-alpha | Internal testing only |
| **Beta** | PV-X.Y-beta | Limited external testing |
| **Release Candidate** | PV-X.Y-rc.N | Pre-release validation |
| **Stable** | PV-X.Y | Production release |

---

## 2. Version History & Pigeon Breed Names

> Each PIGEON™ version is named after a real pigeon breed — because, just like carrier pigeons that delivered messages across the world, our app delivers your messages everywhere.

| Version | Breed Name | Breed Meaning | Release Date |
|---|---|---|---|
| PV-BETA | — | Initial beta test | January 1, 2026 |
| PV-1.0 | **Homing** | The original carrier pigeons — "the foundation" | January 26, 2026 |
| PV-1.5 | **Jacobin** | Known for dramatic feather mane — "intelligence ignites" | February 15, 2026 |
| PV-2.0 | **Tumbler** | Known for aerial acrobatics — "expanding possibilities" | March 15, 2026 |
| PV-2.5 | **Fantail** | Beautiful fan-shaped tail — "soaring to new heights" | April 15, 2026 |
| PV-3.0 | **Carrier** | The actual carrier pigeon breed — "carrying the world" | Q2 2026 |
| PV-4.0 | **Pouter** | Known for puffed-out chest — "bold expansion" | Q3 2026 |
| PV-5.0 | **Roller** | Known for mid-flight rolls — "global reach" | Q4 2026 |
| PV-6.0 | **Trumpeter** | Named for distinctive call — "the peak" | 2027 |

---

## 3. Release Cadence

| Phase | Cadence | Description |
|---|---|---|
| **Foundation** (PV-1.x) | Monthly | Rapid development, core features |
| **Growth** (PV-2.x−3.x) | 4–6 weeks | Feature expansion, polish |
| **Maturity** (PV-4.x+) | 6–8 weeks | Stability, social features, business layer |

---

## 4. Release Process

### Pre-Release Checklist
1. ✅ All planned features implemented and tested
2. ✅ Flutter analyze — zero warnings
3. ✅ Regression testing on all 6 platforms
4. ✅ Performance profiling (startup < 2s, scroll 60fps)
5. ✅ Firestore Security Rules audit
6. ✅ Documentation updated to new version
7. ✅ Changelog entry written
8. ✅ Release notes prepared

### Release Flow
```
Development → Alpha (Internal) → Beta (Limited) → RC → Stable Release
     ↓             ↓                  ↓            ↓         ↓
  Feature      QA Testing       Bug Reports     Final    Production
  Development                    & Fixes        Polish    Deployment
```

### Post-Release
1. Monitor crash rates and user feedback
2. Hotfix branch for critical issues (PV-X.Y.Z)
3. Begin next version development cycle

---

## 5. Hotfix Policy

Critical bugs discovered post-release receive hotfix patches:

```
PV-2.5.1  → Critical bug fix
PV-2.5.2  → Security patch
```

Hotfixes are released immediately without following the standard cadence.

---

## 6. Feature Freeze & Code Freeze

| Milestone | Timing | Activity |
|---|---|---|
| **Feature Freeze** | 1 week before release | No new features; bug fixes only |
| **Code Freeze** | 3 days before release | No code changes; final testing |
| **Release Day** | Scheduled date | Tag, build, deploy |

---

## 7. Flutter & Dart Version Policy

- PIGEON tracks the **latest stable** Flutter release
- Dart SDK version is pinned in `pubspec.yaml`
- Major Flutter upgrades are planned as separate sprints
- Dependencies are updated quarterly with compatibility testing

---

<p align="center">
  <strong>© 2025–2026 Jaikarthick T. S. | KarthiX Labs</strong><br/>
  <em>PIGEON™ PV-2.5 Fantail · Versioning Strategy</em>
</p>
