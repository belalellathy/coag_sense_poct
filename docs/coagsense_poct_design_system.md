---
name: "CoagSense POCT"
description: "Clinical-grade light-mode design system for a handheld Point-of-Care PT/INR blood coagulation and impedance monitor."
---

## Overview

CoagSense POCT is a clinical-grade mobile companion for a handheld Point-of-Care (POCT) blood coagulation and impedance reader. The interface projects calm medical authority, high legibility under clinical or home lighting, and zero visual ambiguity around coagulation risk states.

The design style is **Clinical Minimalism**: a pure white canvas (`#FFFFFF`) paired with soft slate gray cards (`#F8FAFC` / `#F1F5F9`), restrained medical teal and clinical blue accents, and strictly semantic status colors (green for normal, amber for warning, red for critical). Every screen prioritizes fast scanning of PT/INR values, clear hardware sync status, and unambiguous AI risk assessment.

## Colors

The palette pairs a pure white primary canvas with soft slate gray surfaces to separate data modules without heavy borders. Medical teal anchors primary actions and brand identity, while clinical blue supports secondary informational highlights and trend baselines.

- **Primary (Medical Teal):** Used for primary CTAs, active navigation states, and live sync indicators.
- **Secondary (Clinical Blue):** Used for baseline reference lines, secondary actions, and device instructions.
- **Semantic Status:** Green (`status-normal`), amber (`status-warning`), and red (`status-critical`) are reserved exclusively for coagulation status, AI risk alerts, and therapeutic range indicators.

```yaml
colors:
  status-normal: "#15803D"
  status-normal-container: "#DCFCE7"
  on-status-normal-container: "#14532D"
  status-warning: "#B45309"
  status-warning-container: "#FEF3C7"
  on-status-warning-container: "#78350F"
  status-critical: "#B91C1C"
  status-critical-container: "#FEE2E2"
  on-status-critical-container: "#7F1D1D"
  light:
    primary: "#005C55"
    on-primary: "#FFFFFF"
    primary-container: "#CCFBF1"
    on-primary-container: "#134E4A"
    secondary: "#0369A1"
    on-secondary: "#FFFFFF"
    secondary-container: "#E0F2FE"
    on-secondary-container: "#0C4A6E"
    tertiary: "#475569"
    on-tertiary: "#FFFFFF"
    tertiary-container: "#E2E8F0"
    on-tertiary-container: "#1E293B"
    error: "#B91C1C"
    on-error: "#FFFFFF"
    error-container: "#FEE2E2"
    on-error-container: "#7F1D1D"
    background: "#FFFFFF"
    on-background: "#0F172A"
    surface: "#FFFFFF"
    surface-dim: "#E2E8F0"
    surface-bright: "#FFFFFF"
    surface-container-lowest: "#FFFFFF"
    surface-container-low: "#F8FAFC"
    surface-container: "#F1F5F9"
    surface-container-high: "#E2E8F0"
    surface-container-highest: "#CBD5E1"
    on-surface: "#0F172A"
    surface-variant: "#E2E8F0"
    on-surface-variant: "#475569"
    outline: "#64748B"
    outline-variant: "#CBD5E1"
    inverse-surface: "#0F172A"
    inverse-on-surface: "#F8FAFC"
    inverse-primary: "#5EEAD4"
    shadow: "#0F172A"
    scrim: "#0F172A"
  dark:
    primary: "#5EEAD4"
    on-primary: "#042F2E"
    primary-container: "#115E59"
    on-primary-container: "#CCFBF1"
    secondary: "#7DD3FC"
    on-secondary: "#082F49"
    secondary-container: "#075985"
    on-secondary-container: "#E0F2FE"
    tertiary: "#94A3B8"
    on-tertiary: "#0F172A"
    tertiary-container: "#334155"
    on-tertiary-container: "#F1F5F9"
    error: "#FCA5A5"
    on-error: "#450A0A"
    error-container: "#7F1D1D"
    on-error-container: "#FEE2E2"
    background: "#0F172A"
    on-background: "#F8FAFC"
    surface: "#0F172A"
    surface-dim: "#020617"
    surface-bright: "#1E293B"
    surface-container-lowest: "#020617"
    surface-container-low: "#1E293B"
    surface-container: "#1E293B"
    surface-container-high: "#334155"
    surface-container-highest: "#475569"
    on-surface: "#F8FAFC"
    surface-variant: "#334155"
    on-surface-variant: "#CBD5E1"
    outline: "#94A3B8"
    outline-variant: "#334155"
    inverse-surface: "#F8FAFC"
    inverse-on-surface: "#0F172A"
    inverse-primary: "#0F766E"
    shadow: "#000000"
    scrim: "#000000"
```

## Typography

A three-role typographic hierarchy built for medical legibility: **Alata** provides geometric clarity for screen titles and metric readouts, **Instrument Sans** handles all body copy, form labels, and clinical guidance with open counters, and **Source Code Pro** renders timestamps, Firebase log IDs, and tabular numeric deltas.

```yaml
typography:
  display-lg:
    fontFamily: "Alata"
    fontSize: 36px
    fontWeight: 700
    lineHeight: 42px
    letterSpacing: -0.5px
  display-lg-mobile:
    fontFamily: "Alata"
    fontSize: 28px
    fontWeight: 700
    lineHeight: 34px
    letterSpacing: -0.25px
  headline-lg:
    fontFamily: "Alata"
    fontSize: 24px
    fontWeight: 600
    lineHeight: 30px
    letterSpacing: -0.2px
  headline-md:
    fontFamily: "Alata"
    fontSize: 20px
    fontWeight: 600
    lineHeight: 26px
    letterSpacing: 0px
  title-md:
    fontFamily: "Instrument Sans"
    fontSize: 16px
    fontWeight: 600
    lineHeight: 22px
    letterSpacing: 0px
  body-md:
    fontFamily: "Instrument Sans"
    fontSize: 14px
    fontWeight: 400
    lineHeight: 20px
    letterSpacing: 0px
  body-sm:
    fontFamily: "Instrument Sans"
    fontSize: 12px
    fontWeight: 400
    lineHeight: 18px
    letterSpacing: 0px
  label-lg:
    fontFamily: "Instrument Sans"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 20px
    letterSpacing: 0.1px
  label-sm:
    fontFamily: "Instrument Sans"
    fontSize: 11px
    fontWeight: 600
    lineHeight: 16px
    letterSpacing: 0.3px
  mono-sm:
    fontFamily: "Source Code Pro"
    fontSize: 12px
    fontWeight: 500
    lineHeight: 16px
    letterSpacing: 0px
```

## Layout & Spacing

Mobile-first single-column **Fluid Grid** (390px target viewport) with `16px` horizontal page margins and a strict `4px` / `8px` spacing scale. Side-by-side metric cards (such as PT and INR readouts) use a balanced 2-column CSS Grid with `12px` or `16px` gutters and equal-height stretching.

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 12px
  gutter-lg: 16px
  gutter-xl: 24px
  section: 24px
  page-margin: 16px
```

## Elevation & Depth

Hierarchy relies on **Tonal Layers** and **Low-Contrast Outlines** rather than heavy drop shadows. Primary cards sit on `surface-container-low` (`#F8FAFC`) or `surface-container` (`#F1F5F9`) over a pure white `#FFFFFF` background, bounded by crisp `1px` `outline-variant` (`#CBD5E1`) hairlines where tactile separation is needed (inputs, metric cards, and log rows).

## Shapes

Approachable, clinical geometry with consistent corner radii: `12px` (`md`) for input fields and buttons, `16px` (`lg`) for metric and AI risk cards, and `full` (`9999px`) for status badges, hardware sync pills, and toggles.

```yaml
rounded:
  sm: 6px
  DEFAULT: 10px
  md: 12px
  lg: 16px
  xl: 20px
  full: 9999px
```

## Motion & Micro-interaction

Motion is crisp, purposeful, and restrained. Interactive controls respond in `120ms` on state change, while live hardware sync indicators use a gentle opacity pulse only when actively synced or measuring. All animations respect `prefers-reduced-motion` and animate only `transform`, `opacity`, and color.

```yaml
motion:
  state-change:
    duration: 120ms
    delay: 0ms
    timingFunction: ease-out
  surface-enter:
    duration: 220ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
  surface-exit:
    duration: 150ms
    delay: 0ms
    timingFunction: cubic-bezier(0.3, 0, 1, 1)
```

## Voice & Content Strategy

- **Tone of voice:** Calm, clinical, and reassuring. Never alarmist, never casual or salesy. Use exact medical terminology (`PT`, `INR`, `Prothrombin Time`, `Anticoagulants`, `Thrombosis Alert`, `Over-anticoagulation`).
- **Capitalisation:** Title Case for screen headers and primary button labels (`Create Account & Calibrate`); Sentence case for helper text, hardware instructions, and AI insight summaries.
- **Numbers & units:** Always use `tabular-nums` for PT (`13.2 sec`), INR (`1.15`), deltas (`+0.3 sec`, `+0.05`), and timestamps (`Dec 7, 2026 • 04:15 PM`).

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Badge** → `@components/badge.html` — `badge-numeric`, `badge-dot`
- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Input Field** → `@components/input-field.html` — `input-field-text`, `input-field-icon`
- **Tabs** → `@components/tabs.html` — `tabs-horizontal`, `tabs-with-icon`
