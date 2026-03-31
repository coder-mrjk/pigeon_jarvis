---
name: "pigeon-glass-design-system"
description: "Complete UI/UX design system for PIGEON™ Flutter app — Apple Tahoe-inspired liquid glassmorphism with Blue × Pink theming across Light, Dark, and AMOLED modes."
title: "PIGEON™ Glass Design System"
version: "2.0"
type: "design-system"
project: "PIGEON™"
platform: "Flutter"
theme: "Apple Tahoe Liquid Glassmorphism · Blue × Pink"
author: "Jaikarthick T. S."
copyright: "© 2025–2026 Jaikarthick T. S. All Rights Reserved."
last_updated: "2026-03-06"
status: "active"
themes:
  - light
  - dark
  - amoled
primary_colors:
  light_blue: "#2979FF"
  light_pink: "#E91E8C"
  dark_blue: "#4D94FF"
  dark_pink: "#FF2D9B"
  ai_cyan: "#00D4FF"
  violet: "#9D4EFF"
fonts:
  display: "Outfit"
  body: "DM Sans"
  code: "JetBrains Mono"
tags:
  - glassmorphism
  - flutter
  - design-tokens
  - ui-system
  - pigeon
---

# 🎨 PIGEON™ Glass Design System — SKILL.md
### UI/UX Design Standard for PIGEON Flutter App
### Apple Tahoe Liquid Glassmorphism · Blue × Pink · Modern Premium
### © 2025–2026 Jaikarthick T. S. All Rights Reserved.

---

## 🧭 Design Philosophy

PIGEON's interface is built on one guiding principle:

> **"Glass that thinks."**

Every surface is translucent, luminous, and alive — inspired by Apple's macOS Tahoe
liquid glass aesthetic, engineered for a modern social messaging context.

Two themes. One language. Always glass.

- **Light Theme** — Rich sky blue base + vivid pink accent. Airy, bright, modern.
  Feels like Instagram × Apple × the future.
- **Dark Theme** — Deep navy blue base + vivid pink accent. Rich, immersive, premium.
  Feels like Instagram dark × macOS Tahoe × spaceship.
- **AMOLED Theme** — True black base, same pink accent. Maximum contrast, battery saving.

Every surface in every theme uses full Apple Tahoe glassmorphism —
backdrop blur, frosted translucency, rim highlights, luminous borders. No exceptions.

---

## 🎨 COLOR SYSTEM

---

### ☀️ LIGHT THEME

#### Backgrounds
```
bg-base:           #C8DEFF   ← thick, rich sky blue — strong, saturated, not pale
bg-surface:        #D6E8FF   ← slightly lighter blue for cards and panels
bg-elevated:       #E4F0FF   ← elevated surfaces, popovers
bg-page:           #B8D4F8   ← deepest layer behind everything — bold blue base
```

#### Glass Fills (Light)
```
glass-fill:        rgba(255,255,255,0.45)   ← thick frosted white glass
glass-fill-heavy:  rgba(255,255,255,0.60)   ← more opaque cards, modals
glass-fill-light:  rgba(255,255,255,0.25)   ← subtle tinted panels
glass-border:      rgba(255,255,255,0.80)   ← bright white rim border
glass-border-soft: rgba(255,255,255,0.45)   ← softer edges
glass-inner-rim:   rgba(255,255,255,0.90)   ← top edge inset highlight
glass-glow:        rgba(200,220,255,0.60)   ← blue ambient glow under cards
```

#### Accent Colors (Light)
```
primary-blue:      #2979FF   ← bold, confident electric blue (main brand)
primary-blue-lt:   #2979FF22 ← blue tint for glass fills
primary-glow:      #2979FF35 ← glow halos, focus rings
primary-border:    #2979FF60 ← blue glass borders

accent-pink:       #E91E8C   ← vivid, rich Instagram-style pink
accent-pink-lt:    #E91E8C25 ← pink tint for glass fills
accent-pink-glow:  #E91E8C30 ← pink glow effects
accent-pink-soft:  #FF6BB5   ← lighter pink for secondary elements

secondary-violet:  #7B2FFF   ← communities, premium features
ai-cyan:           #00C4EE   ← JARVIS / AI elements
online-green:      #00C853   ← online status, success
warning-amber:     #FF8F00   ← warnings, scheduled
danger-red:        #F44336   ← delete, block, danger
```

#### Text (Light)
```
text-primary:      #0D1B2A              ← near-black blue — rich, readable
text-secondary:    rgba(13,27,42,0.65)  ← subtitles, previews
text-tertiary:     rgba(13,27,42,0.40)  ← timestamps, placeholders
text-disabled:     rgba(13,27,42,0.25)  ← disabled states
text-on-primary:   #FFFFFF              ← text on blue/pink filled buttons
text-link:         #2979FF              ← links, active labels
```

#### Background Gradients (Light)
```
Home / Chat List:
  Base: #C8DEFF
  + Radial top-left:        #2979FF18  (blue shimmer)
  + Radial bottom-right:    #E91E8C10  (soft pink warmth)

Chat Screen:
  Base: #C8DEFF
  + Very faint diagonal shimmer: rgba(255,255,255,0.30) mesh

JARVIS AI Screen:
  Base: #C0DEFF
  + Radial top-center:      #00C4EE20  (cyan AI glow)
  + Radial bottom:          #7B2FFF12  (violet depth)

Profile Screen:
  Base: #C8DEFF
  + Linear top-transparent: user accent color at 15% opacity

Communities Screen:
  Base: #C8DEFF
  + Radial top-center:      #7B2FFF15
  + Radial bottom:          #E91E8C08
```

---

### 🌙 DARK THEME

#### Backgrounds
```
bg-base:           #0A0E1F   ← deep dark navy blue — rich, not black
bg-surface:        #0F1530   ← slightly lighter navy for cards
bg-elevated:       #141B3A   ← elevated panels and modals
bg-page:           #070C1A   ← deepest background layer
```

#### Glass Fills (Dark)
```
glass-fill:        rgba(255,255,255,0.05)   ← subtle dark glass
glass-fill-heavy:  rgba(255,255,255,0.09)   ← more visible panels
glass-fill-blue:   rgba(41,121,255,0.08)    ← blue-tinted glass
glass-fill-pink:   rgba(233,30,140,0.07)    ← pink-tinted glass
glass-border:      rgba(255,255,255,0.12)   ← standard rim border
glass-border-blue: rgba(41,121,255,0.30)    ← blue-lit borders
glass-border-pink: rgba(233,30,140,0.30)    ← pink-lit borders
glass-inner-rim:   rgba(255,255,255,0.14)   ← top inset highlight
glass-glow-blue:   rgba(41,121,255,0.18)    ← blue ambient beneath cards
glass-glow-pink:   rgba(233,30,140,0.12)    ← pink ambient accent
```

#### Accent Colors (Dark)
```
primary-blue:      #4D94FF   ← brighter blue for dark bg readability
primary-glow:      #4D94FF40 ← strong blue glow halos
primary-border:    #4D94FF50 ← blue glass borders

accent-pink:       #FF2D9B   ← vivid neon pink — Instagram dark energy
accent-pink-dk:    #FF2D9B22 ← pink tint for dark glass
accent-pink-glow:  #FF2D9B35 ← pink glow halos
accent-pink-soft:  #FF6EC7   ← lighter pink for secondary elements

secondary-violet:  #9D4EFF   ← communities (brighter on dark)
ai-cyan:           #00D4FF   ← JARVIS / AI elements
online-green:      #00E676   ← online status, success
warning-amber:     #FFB300   ← warnings, scheduled
danger-red:        #FF4444   ← delete, block, danger
```

#### Text (Dark)
```
text-primary:      #FFFFFF
text-secondary:    rgba(255,255,255,0.70)
text-tertiary:     rgba(255,255,255,0.40)
text-disabled:     rgba(255,255,255,0.25)
text-on-primary:   #FFFFFF
text-link:         #4D94FF
text-link-pink:    #FF2D9B
```

#### Background Gradients (Dark)
```
Home / Chat List:
  Base: #0A0E1F
  + Radial top-left:        #4D94FF0C
  + Radial bottom-right:    #FF2D9B08

Chat Screen:
  Base: #0A0E1F
  + Faint blue diagonal mesh: rgba(77,148,255,0.04)

JARVIS AI Screen:
  Base: #070C1A
  + Radial top-center:      #00D4FF08
  + Radial bottom:          #9D4EFF08

Profile Screen:
  Base: #0A0E1F
  + Linear top-transparent: user accent color at 12% opacity

Communities Screen:
  Base: #0A0E1F
  + Radial top:             #9D4EFF0C
  + Radial bottom:          #FF2D9B06
```

---

### ⚫ AMOLED THEME

#### Backgrounds
```
bg-base:           #000000   ← true AMOLED black
bg-surface:        #07090F   ← barely-off-black with navy hint
bg-elevated:       #0C0F1C   ← elevated panels
```

#### Glass Fills (AMOLED)
```
glass-fill:        rgba(255,255,255,0.04)
glass-fill-heavy:  rgba(255,255,255,0.07)
glass-border:      rgba(255,255,255,0.10)
glass-inner-rim:   rgba(255,255,255,0.12)
glass-glow-blue:   rgba(77,148,255,0.15)
glass-glow-pink:   rgba(255,45,155,0.10)
```

Accent and text colors: identical to Dark Theme.

---

## 🌈 THE BLUE × PINK GRADIENT SYSTEM

The defining visual identity of PIGEON. Blue → Pink is the brand signature.

```
Gradient A — Primary (135°):
  Light:  linear-gradient(135deg, #2979FF, #E91E8C)
  Dark:   linear-gradient(135deg, #4D94FF, #FF2D9B)

Gradient B — Soft Glass Tint (160°):
  Light:  linear-gradient(160deg, #2979FF40, #E91E8C25)
  Dark:   linear-gradient(160deg, #4D94FF30, #FF2D9B20)

Gradient C — Vertical (180°):
  Light:  linear-gradient(180deg, #2979FF, #E91E8C)
  Dark:   linear-gradient(180deg, #4D94FF, #FF2D9B)

Gradient D — Instagram-style (45°):
  Light:  linear-gradient(45deg, #2979FF, #7B2FFF, #E91E8C)
  Dark:   linear-gradient(45deg, #4D94FF, #9D4EFF, #FF2D9B)
  ← Blue → Violet → Pink — used on hero elements, profile banners, onboarding
```

**Where Gradient A is used:**
- Primary CTA buttons (filled solid)
- Outgoing message bubble (Gradient B — subtle tint)
- Active navigation tab indicator pill
- Profile banner default background
- Onboarding step backgrounds
- Story / status activity ring on avatar
- Progress bars and loaders
- Unread count badges
- Power User badge

---

## 🔲 GLASS COMPONENT SYSTEM

---

### GlassCard (Base Glass Surface)

#### Light Theme
```
background:        rgba(255,255,255,0.45)
border:            1px solid rgba(255,255,255,0.80)
border-radius:     20px
backdrop-filter:   blur(28px) saturate(200%) brightness(1.08)
-webkit-backdrop-filter: blur(28px) saturate(200%) brightness(1.08)
box-shadow:
  0 8px 32px rgba(41,121,255,0.12),
  0 2px 8px  rgba(233,30,140,0.06),
  0 0 0 0.5px rgba(255,255,255,0.70) inset,
  0 1px 0    rgba(255,255,255,0.90) inset   ← top rim highlight
```

#### Dark Theme
```
background:        rgba(255,255,255,0.05)
border:            1px solid rgba(255,255,255,0.12)
border-radius:     20px
backdrop-filter:   blur(28px) saturate(180%)
box-shadow:
  0 8px 32px rgba(0,0,0,0.50),
  0 0 0 0.5px rgba(255,255,255,0.06) inset,
  0 1px 0    rgba(255,255,255,0.14) inset   ← top rim highlight
```

#### AMOLED Theme
```
background:        rgba(255,255,255,0.04)
border:            1px solid rgba(255,255,255,0.10)
border-radius:     20px
backdrop-filter:   blur(28px) saturate(160%)
box-shadow:
  0 8px 32px rgba(0,0,0,0.60),
  0 1px 0    rgba(255,255,255,0.12) inset
```

#### Flutter Equivalent (theme-aware)
```dart
ClipRRect(
  borderRadius: BorderRadius.circular(20),
  child: BackdropFilter(
    filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
    child: Container(
      decoration: BoxDecoration(
        color: theme.isLight
            ? Colors.white.withOpacity(0.45)
            : Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: theme.isLight
              ? Colors.white.withOpacity(0.80)
              : Colors.white.withOpacity(0.12),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: theme.isLight
                ? Color(0xFF2979FF).withOpacity(0.12)
                : Colors.black.withOpacity(0.50),
            blurRadius: 32,
            offset: Offset(0, 8),
          ),
        ],
      ),
    ),
  ),
)
```

---

### GlassButton — Primary (Blue × Pink Gradient)

#### Light Theme
```
background:        linear-gradient(135deg, #2979FF, #E91E8C)
border:            none
border-radius:     14px
backdrop-filter:   blur(12px)
box-shadow:
  0 4px 20px #2979FF35,
  0 2px 12px #E91E8C20,
  0 1px 0    rgba(255,255,255,0.30) inset
text-color:        #FFFFFF   font-weight: 600
```

#### Dark Theme
```
background:        linear-gradient(135deg, #4D94FF, #FF2D9B)
border:            none
border-radius:     14px
backdrop-filter:   blur(12px)
box-shadow:
  0 4px 24px #4D94FF40,
  0 2px 16px #FF2D9B30,
  0 1px 0    rgba(255,255,255,0.20) inset
text-color:        #FFFFFF   font-weight: 600
```

#### GlassButton — Secondary (Outlined Glass)
```
Light:
  background:      rgba(255,255,255,0.40)
  border:          1px solid rgba(41,121,255,0.50)
  text-color:      #2979FF
  backdrop-blur:   blur(16px)

Dark:
  background:      rgba(255,255,255,0.06)
  border:          1px solid rgba(77,148,255,0.40)
  text-color:      #4D94FF
  backdrop-blur:   blur(16px)
```

#### GlassButton — Pink Accent
```
Light:
  background:      rgba(233,30,140,0.10)
  border:          1px solid rgba(233,30,140,0.45)
  text-color:      #E91E8C
  backdrop-blur:   blur(14px)

Dark:
  background:      rgba(255,45,155,0.10)
  border:          1px solid rgba(255,45,155,0.40)
  text-color:      #FF2D9B
  backdrop-blur:   blur(14px)
```

#### Button States (All Themes)
```
Default:   as defined above
Pressed:   scale(0.96) + brightness +10% + haptic light
Hover:     border brightens + glow slightly intensifies
Disabled:  opacity 0.30, no glow, gradient desaturated
Loading:   spinner centered, text fades to 0%
```

---

### GlassMessageBubble — Outgoing (User Sent)

#### Light Theme
```
background:        linear-gradient(135deg,
                   rgba(41,121,255,0.25),
                   rgba(233,30,140,0.15))
border:            1px solid rgba(41,121,255,0.40)
border-radius:     20px 20px 4px 20px   ← tail: bottom-right
backdrop-filter:   blur(20px) saturate(180%)
box-shadow:
  0 4px 20px rgba(41,121,255,0.20),
  0 1px 8px  rgba(233,30,140,0.10)
```

#### Dark Theme
```
background:        linear-gradient(135deg,
                   rgba(77,148,255,0.22),
                   rgba(255,45,155,0.14))
border:            1px solid rgba(77,148,255,0.35)
border-radius:     20px 20px 4px 20px
backdrop-filter:   blur(20px) saturate(180%)
box-shadow:
  0 4px 20px rgba(77,148,255,0.18),
  0 1px 8px  rgba(255,45,155,0.10)
```

---

### GlassMessageBubble — Incoming (Received)

#### Light Theme
```
background:        rgba(255,255,255,0.55)
border:            1px solid rgba(255,255,255,0.80)
border-radius:     20px 20px 20px 4px   ← tail: bottom-left
backdrop-filter:   blur(20px) saturate(180%) brightness(1.05)
box-shadow:        0 4px 20px rgba(41,121,255,0.08)
```

#### Dark Theme
```
background:        rgba(255,255,255,0.06)
border:            1px solid rgba(255,255,255,0.12)
border-radius:     20px 20px 20px 4px
backdrop-filter:   blur(20px) saturate(160%)
box-shadow:        0 4px 20px rgba(0,0,0,0.25)
```

---

### JARVIS AI Bubble (Special)

#### Light Theme
```
background:        linear-gradient(135deg,
                   rgba(0,196,238,0.20),
                   rgba(123,47,255,0.15))
border:            1px solid rgba(0,196,238,0.50)
border-radius:     20px 20px 20px 4px
backdrop-filter:   blur(24px) saturate(200%) brightness(1.06)
box-shadow:
  0 0 30px rgba(0,196,238,0.20),
  0 4px 20px rgba(41,121,255,0.12)
left-accent:       3px solid linear-gradient(#00C4EE, #7B2FFF)
```

#### Dark / AMOLED Theme
```
background:        linear-gradient(135deg,
                   rgba(0,212,255,0.12),
                   rgba(157,78,255,0.12))
border:            1px solid rgba(0,212,255,0.30)
border-radius:     20px 20px 20px 4px
backdrop-filter:   blur(24px) saturate(180%)
box-shadow:
  0 0 30px rgba(0,212,255,0.10),
  0 4px 20px rgba(0,0,0,0.30)
left-accent:       3px solid linear-gradient(#00D4FF, #9D4EFF)
```

---

### GlassNavigationBar (Bottom Nav)

#### Light Theme
```
background:        rgba(200,222,255,0.75)
border-top:        1px solid rgba(255,255,255,0.90)
backdrop-filter:   blur(36px) saturate(220%) brightness(1.10)
height:            72px + safe area

active-indicator (pill):
  background:      linear-gradient(135deg, #2979FF20, #E91E8C12)
  border:          1px solid rgba(41,121,255,0.35)
  border-radius:   full
  box-shadow:      0 0 14px rgba(41,121,255,0.25)

icon-active:       #2979FF + drop-shadow 0 0 10px #2979FF60
icon-inactive:     rgba(13,27,42,0.35)
label-active:      #2979FF weight 600
label-inactive:    rgba(13,27,42,0.40)
```

#### Dark Theme
```
background:        rgba(10,14,31,0.82)
border-top:        1px solid rgba(255,255,255,0.09)
backdrop-filter:   blur(36px) saturate(200%)

active-indicator (pill):
  background:      linear-gradient(135deg, #4D94FF18, #FF2D9B10)
  border:          1px solid rgba(77,148,255,0.30)
  box-shadow:      0 0 14px rgba(77,148,255,0.20)

icon-active:       #4D94FF + drop-shadow 0 0 10px #4D94FF70
icon-inactive:     rgba(255,255,255,0.35)
label-active:      #4D94FF weight 600
```

#### JARVIS Tab (Center) — Special
```
Both themes:
  When active: accent-pink is used INSTEAD of blue
  Icon glow:  pink glow (#E91E8C / #FF2D9B)
  Active pill: pink-tinted gradient
  Reason: JARVIS is visually distinct from regular navigation
```

---

### GlassAppBar (Top Bar)

#### Light Theme
```
background:        rgba(200,222,255,0.70)
border-bottom:     1px solid rgba(255,255,255,0.85)
backdrop-filter:   blur(24px) saturate(200%) brightness(1.08)
elevation:         0
```

#### Dark Theme
```
background:        rgba(7,9,15,0.75)
border-bottom:     1px solid rgba(255,255,255,0.07)
backdrop-filter:   blur(24px) saturate(180%)
elevation:         0
```

---

### GlassInputField (Message Compose + All Inputs)

#### Light Theme
```
background:        rgba(255,255,255,0.55)
border:            1px solid rgba(255,255,255,0.80)
border-radius:     24px
backdrop-filter:   blur(20px) saturate(180%) brightness(1.05)
focused-border:    1px solid rgba(41,121,255,0.70)
focused-glow:
  0 0 0 3px rgba(41,121,255,0.15),
  0 0 0 6px rgba(233,30,140,0.05)
send-button:       Gradient A (Blue→Pink)
```

#### Dark Theme
```
background:        rgba(255,255,255,0.06)
border:            1px solid rgba(255,255,255,0.12)
border-radius:     24px
backdrop-filter:   blur(20px) saturate(160%)
focused-border:    1px solid rgba(77,148,255,0.60)
focused-glow:
  0 0 0 3px rgba(77,148,255,0.15),
  0 0 0 6px rgba(255,45,155,0.05)
send-button:       Gradient A (Blue→Pink)
```

---

### GlassSheet (Bottom Modal)

#### Light Theme
```
background:        rgba(210,228,255,0.88)
border-top:        1px solid rgba(255,255,255,0.90)
border-radius:     28px 28px 0 0
backdrop-filter:   blur(44px) saturate(220%) brightness(1.08)
handle:            40×4px pill, rgba(41,121,255,0.25), centered top
```

#### Dark Theme
```
background:        rgba(10,14,31,0.90)
border-top:        1px solid rgba(255,255,255,0.10)
border-radius:     28px 28px 0 0
backdrop-filter:   blur(44px) saturate(200%)
handle:            40×4px pill, rgba(255,255,255,0.20), centered top
```

---

## 🔤 TYPOGRAPHY

### Font Stack
```
Display / Headlines:  SF Pro Display (iOS) / Roboto (Android)
                      → Fallback: 'Outfit' — Google Fonts
Body / UI Text:       SF Pro Text (iOS) / Roboto (Android)
                      → Fallback: 'DM Sans' — Google Fonts
Code / Monospace:     JetBrains Mono (all platforms)
```

### Type Scale
```
Display Large:   32sp  Weight: 700  Tracking: -0.5  Line: 1.20
Display Medium:  28sp  Weight: 700  Tracking: -0.3  Line: 1.22
Headline:        22sp  Weight: 600  Tracking: -0.2  Line: 1.28
Title Large:     18sp  Weight: 600  Tracking:  0    Line: 1.30
Title Medium:    16sp  Weight: 600  Tracking:  0    Line: 1.35
Body Large:      16sp  Weight: 400  Tracking:  0    Line: 1.55
Body Medium:     14sp  Weight: 400  Tracking:  0    Line: 1.55
Body Small:      12sp  Weight: 400  Tracking:  0    Line: 1.45
Label:           11sp  Weight: 500  Tracking: +0.3  Line: 1.30
Timestamp:       11sp  Weight: 400  Tracking:  0    Color: tertiary
Code:            13sp  Weight: 400  Font: JetBrains Mono
```

### Gradient Text (Special)
```
Used on: Hero titles, profile name highlight, JARVIS label, onboarding titles

Light:  linear-gradient(135deg, #2979FF, #E91E8C)
Dark:   linear-gradient(135deg, #4D94FF, #FF2D9B)

Flutter:
  ShaderMask(
    shaderCallback: (bounds) => LinearGradient(
      colors: [Color(0xFF4D94FF), Color(0xFFFF2D9B)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ).createShader(bounds),
    child: Text('PIGEON', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
  )
```

---

## ✨ MOTION & ANIMATION SYSTEM

### Principles
- All motion is **purposeful** — communicates meaning, never decorative
- **Spring physics** for all transitions — no linear, no ease-in-out
- **60fps minimum** on all target devices
- **Haptic feedback** on all primary mobile interactions
- Transitions must feel **liquid** — as if the glass is physically moving

### Animation Tokens
```
Duration Fast:     150ms   ← button press, micro-interactions
Duration Normal:   250ms   ← element state transitions
Duration Slow:     400ms   ← screen transitions, panel reveals
Duration XSlow:    600ms   ← splash, onboarding entrances
Duration Breathe: 2000ms   ← background pulse, JARVIS idle (loop)

Curve Default:     Curves.easeOutCubic
Curve Spring:      SpringSimulation (damping: 0.78, stiffness: 320)
Curve Bounce:      Curves.elasticOut         ← reactions, FAB, send bubble
Curve Sharp:       Curves.easeInOutQuart     ← modals snapping into place
Curve Smooth:      Curves.easeInOutSine      ← background transitions
```

### Key Animations

**Message Send:**
```
1. Bubble: scale 0.82 → 1.0 (spring 200ms) + float +5px → 0
2. Blue-pink gradient briefly brightens then settles (150ms)
3. Send arrow → double tick morph (200ms, easeOutCubic)
4. Haptic: light impact (iOS) / weak vibration (Android)
```

**Message Receive:**
```
1. Slide in from left: translateX(-12px)→0 + fade 0→1
2. Duration: 220ms, easeOutCubic
3. JARVIS bubble: cyan shimmer sweeps on arrival (300ms)
```

**Screen Transitions:**
```
Push:    slide right→left (300ms, easeOutCubic) + fade in
         Previous screen blurs slightly (glass depth cue)
Pop:     slide left→right (250ms) + fade out
Modal:   slide bottom→up (380ms, spring) + scrim fades in
Tab:     cross-fade (200ms, easeOutCubic)
```

**Emoji Reactions:**
```
Pop:     scale 0 → 1.5 → 1.0 (bounce 320ms)
Counter: number flip (200ms)
Pill:    spring slide in (180ms)
Own:     border glows blue→pink gradient briefly (400ms)
```

**Navigation Active State:**
```
Pill:    morphs to new tab position (spring 300ms)
Icon:    scale 0.80 → 1.12 → 1.0 (bounce)
Glow:    fades in (200ms)
Label:   fades in (150ms)
JARVIS:  pink glow specifically
```

**JARVIS Typing Indicator:**
```
3 dots, each gradient blue→pink colored
Scale: 0.50 → 1.0 → 0.50 (loop, 800ms/cycle)
Stagger: 200ms between each dot
Bubble: gentle opacity pulse 0.85→1.0→0.85 (2s loop)
```

**JARVIS Streaming Response:**
```
Words: fade in one by one (120ms per word)
Cursor: 2px blinking bar, gradient blue→pink
On complete: cursor fades out (300ms), provider badge fades in
```

**App Launch / Splash:**
```
1. Background: gradient blue-pink breathes (600ms)
2. Logo: fade in (400ms) + scale 0.75→1.0 (spring)
3. Wordmark: fade in 150ms after logo
4. Tagline: fade in 300ms after logo
5. Hold 700ms → cross-fade to home/login
```

**Theme Switch:**
```
Circular ripple reveal from toggle point
Duration: 500ms, easeInOutQuart
Glass surfaces cross-fade with new theme values
```

---

## 📐 SPACING & LAYOUT

### Spacing Scale
```
xs:   4px    sm:   8px    md:   12px   lg:   16px
xl:   20px   2xl:  24px   3xl:  32px   4xl:  48px   5xl:  64px
```

### Border Radius Scale
```
xs:   6px    ← chips, tags, tiny badges
sm:   10px   ← small cards
md:   14px   ← buttons
lg:   20px   ← cards, message bubbles
xl:   24px   ← modals, large inputs
2xl:  32px   ← bottom sheets
full: 9999px ← pills, avatars
```

### Layout Guidelines
```
Bottom Nav height:          72px + safe area
AppBar height:              56px + status bar
Message bubble max-width:   75% of screen
Chat list item height:      72px
Contact list item height:   64px
FAB diameter:               56px
FAB position:               20px right, 88px bottom
Avatar small (inline):      32px
Avatar list:                40px
Avatar group:               56px
Avatar profile mini:        80px
Avatar profile hero:        120px
```

---

## 🌈 LAYERING & DEPTH SYSTEM

```
Layer 0:  Base background (#C8DEFF / #0A0E1F / #000000)
Layer 1:  Animated bg (gradient pulse / particle drift — barely visible)
Layer 2:  Base content (chat list, messages, text)
Layer 3:  Glass cards, panels, nav bar      (blur: 28px)
Layer 4:  Overlays, bottom sheets           (blur: 36px + scrim)
Layer 5:  Modals, dialogs                   (blur: 44px + darker scrim)
Layer 6:  Toast notifications               (topmost)
```

### Scrim Colors
```
Light theme:   rgba(13,27,42,0.20)
Dark theme:    rgba(0,0,0,0.50)
AMOLED theme:  rgba(0,0,0,0.65)
```

---

## 🧩 COMPONENT REFERENCE

### AvatarWidget
```
Shape:          Circle
Border light:   1.5px solid rgba(255,255,255,0.85)
Border dark:    1.5px solid rgba(255,255,255,0.18)
Online dot:     10px #00C853 (light) / #00E676 (dark), bottom-right
                + 2px bg-colored ring separator
Activity ring:  Gradient A (Blue→Pink) 2.5px — when story active
Fallback pool:  [#2979FF, #E91E8C, #7B2FFF, #00C4EE, #FF8F00, #00C853]
                → deterministic by userId hash
```

### BadgeWidget
```
Shape:            Pill (r-full), glass with accent tint

Verified ✓:       primary-blue
Early Adopter 🚀: warning-amber
Power User ⚡:    Gradient A (Blue→Pink) — special gradient badge
AI Expert 🤖:     ai-cyan
Moderator 🛡️:     online-green

Light: bg = accent at 15%, border = accent at 50%
Dark:  bg = accent at 12%, border = accent at 35%
```

### ReactionPill
```
Light:
  background:    rgba(255,255,255,0.55)
  border:        1px rgba(41,121,255,0.25)
  backdrop:      blur(12px)

Dark:
  background:    rgba(255,255,255,0.08)
  border:        1px rgba(255,255,255,0.14)
  backdrop:      blur(12px)

Own reaction:
  border:        gradient Blue→Pink 1px
  background:    gradient Blue→Pink at 12%
  glow:          0 0 8px rgba(41,121,255,0.20)
```

### TypingIndicator
```
3 dots, each tinted along the Blue→Pink gradient
Dot size: 7px
Scale: 0.55 → 1.0 → 0.55 (loop 900ms)
Stagger: 200ms between dots
```

### GlassToggle (Switch)
```
Off:  track at 15% opacity, thumb white/near-white
On:   track gradient A (Blue→Pink), thumb white + subtle blue glow
Animation: spring 200ms
```

### Unread Count Badge
```
Background: Gradient A (Blue→Pink)
Text:       white, Label, weight 700
Glow:       0 2px 8px rgba(41,121,255,0.35)
```

### Skeleton Loading
```
Light:
  base:    rgba(41,121,255,0.08)
  shimmer: rgba(255,255,255,0.60) sweep
Dark:
  base:    rgba(255,255,255,0.05)
  shimmer: rgba(255,255,255,0.12) sweep
Animation: left-to-right, 1.4s loop, easeInOutSine
```

---

## 🔮 SPECIAL UI TREATMENTS

### JARVIS AI Screen
```
Background:
  Light: #C0DEFF + cyan radial top (#00C4EE20) + violet bottom (#7B2FFF12)
  Dark:  #070C1A + cyan radial top (#00D4FF08) + violet bottom (#9D4EFF08)

JARVIS avatar ring: rotating gradient cyan→violet (3rpm continuous)
On thinking: ring brightens, scale pulses 1.0→1.15→1.0 (2s loop)
Streaming cursor: blinking bar, gradient Blue→Pink
Thread cards: glass with cyan left-accent bar (3px)
```

### Onboarding Steps
```
Step 1: Bold blue radial top → bg
Step 2: Gradient A diagonal (Blue→Pink)
Step 3: Pink→Violet gradient
Step 4: Violet→Blue gradient
Step 5: Full aurora mesh (Blue→Pink→Violet)

Progress pills: outline → filled Gradient A when active
Icon glow: matches step accent
CTA: full-width Gradient A button
```

### Profile Screen
```
Default banner: Gradient D (Instagram-style, 45°, Blue→Violet→Pink)
Custom banner: 8 gradient presets user can pick
Avatar ring: Gradient A when online / has status
Stat numbers: gradient text (Blue→Pink)
```

### Notifications / Toasts
```
Light:
  background:  rgba(255,255,255,0.75) glass
  border:      1px rgba(255,255,255,0.90)
  backdrop:    blur(28px) saturate(200%)

Dark:
  background:  rgba(10,14,31,0.88) glass
  border:      1px rgba(255,255,255,0.10)
  backdrop:    blur(28px)

Info left-bar:    primary-blue
Success left-bar: online-green
Warning left-bar: warning-amber
Error left-bar:   danger-red

Animation: slide down spring (280ms) → auto-dismiss 3s → fade out
```

### Empty States
```
Icon: 48px, glow matching screen accent
Title: Title Medium + gradient text on key word
Description: Body Medium, text-secondary
CTA: GlassButton primary (Gradient A)
Background: slow breathe pulse (2s loop)
```

---

## 📱 PLATFORM-SPECIFIC GUIDELINES

### Android
```
- Override Material You with PIGEON Blue×Pink tokens
- Dynamic color primary → #2979FF / #4D94FF
- Predictive back: slide with glass blur transition
- Edge-to-edge: bg extends into status bar
- Adaptive icon: Gradient A background + white dove
- Ripple: rgba(41,121,255,0.20) light / rgba(77,148,255,0.25) dark
```

### iOS
```
- SF Pro: native font, no Outfit needed
- CupertinoPageRoute for push transitions
- Dynamic Island / notch: AppBar content avoids
- Haptics:
    Light:     button press, reaction
    Medium:    send message, toggle
    Heavy:     delete, destructive
    Selection: nav tab, picker
- UIBlurEffect base: .systemThinMaterial (light) / .systemMaterial (dark)
```

### Web
```
- backdrop-filter: check support, solid fallback (opacity +0.40)
- Hover: cursor pointer + slight border brighten on all glass
- Focus rings: 2px gradient Blue→Pink outline, offset 2px
- Scrollbar: thin, blue tinted (light) / white 20% (dark)
- Breakpoints: <600px mobile | 600–1024px tablet | >1024px desktop
```

### Desktop
```
- Three-pane: icon rail (72px) + chat list (280px) + content
- All panes: individual glass layers
- Shortcuts: Cmd/Ctrl+K search, +N new chat, +Enter send, Esc close
```

---

## ✅ DESIGN CHECKLIST (Per Screen)

### Glass & Color
- [ ] All surfaces use correct glass recipe — NO flat fills anywhere
- [ ] Blue×Pink gradient on all primary CTAs
- [ ] Light bg confirmed: #C8DEFF range
- [ ] Dark bg confirmed: #0A0E1F range
- [ ] AMOLED bg confirmed: #000000
- [ ] Glass blur matches layer depth (28 / 36 / 44px)
- [ ] Top-edge rim highlight on all glass cards

### Typography
- [ ] All text uses defined type scale
- [ ] Gradient text on hero/highlight words
- [ ] No custom sizes outside the scale

### Spacing & Layout
- [ ] Spacing tokens used (4/8/12/16/20/24/32/48/64px)
- [ ] Tap targets ≥ 48×48px
- [ ] Safe areas respected

### States
- [ ] Empty state: designed with Gradient A CTA
- [ ] Error state: red accent + retry
- [ ] Loading: shimmer skeletons correct colors
- [ ] All button states: default / hover / pressed / disabled / loading

### Motion
- [ ] Spring physics or easeOutCubic on ALL animations
- [ ] No linear animations anywhere
- [ ] Haptic on all primary mobile actions
- [ ] Theme switch: circular reveal implemented

### Accessibility
- [ ] Body text contrast ≥ 4.5:1
- [ ] Large text contrast ≥ 3.0:1
- [ ] Gradient text: both end colors checked for contrast
- [ ] prefers-reduced-motion: fade-only fallback provided

---

## 🎨 QUICK REFERENCE CARD

### Light Glass Recipe
```
Fill:    rgba(255,255,255,0.45)
Border:  1px rgba(255,255,255,0.80)
Blur:    blur(28px) saturate(200%) brightness(1.08)
Shadow:  0 8px 32px rgba(41,121,255,0.12)
Rim:     0 1px 0 rgba(255,255,255,0.90) inset
```

### Dark Glass Recipe
```
Fill:    rgba(255,255,255,0.05)
Border:  1px rgba(255,255,255,0.12)
Blur:    blur(28px) saturate(180%)
Shadow:  0 8px 32px rgba(0,0,0,0.50)
Rim:     0 1px 0 rgba(255,255,255,0.14) inset
```

### Primary Gradient — Always Blue → Pink
```
Light:   linear-gradient(135deg, #2979FF, #E91E8C)
Dark:    linear-gradient(135deg, #4D94FF, #FF2D9B)
```

### JARVIS Colors — Always Cyan × Violet
```
AI Cyan:  #00C4EE (light) / #00D4FF (dark)
Violet:   #7B2FFF (light) / #9D4EFF (dark)
```

---

# END OF SKILL.md
### PIGEON™ Glass Design System v2.0 — Blue × Pink × Full Tahoe Glass
### © 2025–2026 Jaikarthick T. S. All Rights Reserved.
