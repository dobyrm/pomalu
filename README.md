# pomalu

An offline mobile app for planning goals using **OKRs** and moving forward through small, manageable **microsteps**.

Meaning little by little or at a steady, unhurried pace, it is designed to help you make consistent progress without overwhelm, endless task backlogs, or burnout.

## Core Philosophy

* **Focus on one action at a time:** The main screen shows only one current microstep instead of long to-do lists or priority rankings.
* **One pinned project:** Keep a single main goal pinned in focus while still having the flexibility to temporarily switch to another active goal when needed.
* **Zero pressure or guilt:** No productivity reports, performance charts, mandatory weekly reviews, or crowded idea backlogs.
* **On-demand Reset (Check-in):** A quick reset used only when you feel stuck and want a gentle way to get moving again.
* **100% offline:** Everything stays private and accessible anytime on your device.

## Key Features

* **Goals & Key Results (Objectives → Key Results):**
  * Set clear goals with optional target dates and 1–3 measurable Key Results.
  * Track goal states naturally (`Active`, `Paused`, `Completed`, `Dropped`) with a brief note explaining why a goal was paused or closed.
* **Microsteps:**
  * Break work down into simple short actions.
  * Split a step into smaller pieces directly from the Focus screen if it feels too big to start.
  * Update Key Result progress when completing a step, during a reset, or manually whenever needed.
* **Reset (Check-in):**
  * Identify which Key Result feels stuck, optionally update its progress, jot down a quick note on what is getting in the way, and pick one fresh microstep to put into focus.

## App Screens

1. **Focus** — Your main workspace showing the single active microstep, a quick switcher for active goals, a step-splitting option, and access to the Reset flow.
2. **My OKRs** — An overview of active, paused, completed, and dropped goals where you can pin your main focus goal and update Key Result progress.
3. **Create / Edit Goal** — A fast, distraction-free flow to define a goal, its Key Results, and an initial microstep.
4. **Reset (Check-in)** — A quick way to get unstuck with a new microstep—or cleanly pause or close a goal.

## Development

Before completing changes to Dart or Flutter code, run:

```sh
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

## Running App

1. List available emulators:

```sh
flutter emulators
```

2. Launch an emulator (replace `<emulator_id>` with an ID from the previous step):

```sh
flutter emulators --launch <emulator_id>
```

3. Run the app:

```sh
flutter run
```
