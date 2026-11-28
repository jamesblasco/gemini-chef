# Chef Gemini — 90-Minute Hands-On Workshop

Build **Chef Gemini**, a real-time multimodal Flutter Web cooking assistant powered by **Firebase AI Logic (Gemini Live API)**, **Function Calling**, **A2UI dynamic surfaces**, **Live Vision**, **Google Search Grounding**, and **AI Image Generation** — using short manual edits or your favorite AI coding agent.

```mermaid
flowchart LR
    User["User Voice, Text, Camera & Touch\n(Flutter Web / Chrome)"]
    Mic["MicrophoneController\n16kHz PCM Mic + Mute"]
    Spk["SpeakerController\n24kHz SoLoud + Barge-In"]
    Cam["CameraController\nJPEG Frames"]
    Live["LiveAiService\nGemini Live API + Tool.googleSearch()"]
    Cubit["CookingSessionCubit\nTools, Mute & Touch Sync"]
    A2UI["ChefMessageProcessor\nDual Surfaces (Main + Spotlight)"]
    Img["ImageGenerationService\ngemini-3.1-flash-lite-image (Step 5)"]

    User --> Mic --> Live
    Live --> Spk --> User
    User --> Cam --> Live
    Live <--> Cubit
    Cubit <--> A2UI <--> User
    Cubit --> Img --> A2UI
```

---

## Prerequisites

Make sure you have the following installed **before** the workshop starts:

- **Flutter & Dart SDK**: Dart `^3.12.0` (check with `flutter --version`).
- **Google Chrome** (we target Flutter Web so there is zero Xcode / Android Studio / CocoaPods setup).
- **VS Code** with the **Flutter** & **Dart** extensions installed.
- **Optional AI coding agent** (GitHub Copilot, Antigravity, Cursor, Gemini CLI, etc.). Every step includes both a **short manual edit** and an **AI agent prompt** backed by [`AGENTS.md`](AGENTS.md).
- **Headphones + microphone** (recommended; `VoiceHud` also includes a **Mute** toggle and **text/quick-prompt bar** for noisy rooms).
- **Workshop App Check Debug Token** (shared by the facilitator at the start of the session).

---

## Quickstart

```bash
# 1. Clone the repository
git clone https://github.com/jamesblasco/gemini-chef.git
cd gemini-chef

# 2. Switch to the starter checkpoint
git checkout step-0-starter

# 3. Install dependencies
flutter pub get

# 4. Create your local (gitignored) token file ONCE
cp workshop.env.example.json workshop.env.json
# Paste the facilitator's App Check debug token into workshop.env.json

# 5. Run in Chrome
flutter run -d chrome --web-port=8080 --dart-define-from-file=workshop.env.json
```

> **VS Code shortcut:** Once `workshop.env.json` is saved, open **Run and Debug (`Cmd/Ctrl + Shift + D`)**, select **`Chef Gemini (Chrome - Workshop)`**, and press **F5** — no re-pasting on restarts!

---

## 90-Minute Workshop Agenda

| Time | Step | Branch Checkpoint | Guide |
|---|---|---|---|
| 00–15 min | **Setup & Live Demo** — one-time `workshop.env.json` token, Chrome audio/mic check, starter tour | `step-0-starter` | [00 — Setup](workshop/00-setup.md) |
| 15–30 min | **Step 1: 1-on-1 Live Voice & Barge-In** — pure voice conversation over Gemini Live API (no tools yet) | `step-1-live-voice` | [01 — Live Voice](workshop/01-live-voice.md) |
| 30–45 min | **Step 2: First Tool Call (Render a Step)** — declare `show_recipe_step` and render `CookingStepCard` directly on screen | `step-2-first-tool` | [02 — First Tool Call](workshop/02-tool-calling.md) |
| 45–65 min | **Step 3: Move into A2UI & Full Catalog** — derive catalog, wire dual surfaces (`main_recipe_surface` + `spotlight_surface`), and enable all 6 tools | `step-3-a2ui` | [03 — A2UI Surfaces](workshop/03-a2ui-surfaces.md) |
| 65–78 min | **Step 4: Live Vision & Search Grounding** — webcam JPEG frames & `Tool.googleSearch()` in Live AI | `step-4-vision-grounding` | [04 — Vision & Grounding](workshop/04-vision-and-grounding.md) |
| Bonus | **Step 5 (Bonus): AI Image Generation** — dish & ingredient photography with `gemini-3.1-flash-lite-image` | `step-5-complete` (`main`) | [05 — AI Images](workshop/05-ai-images.md) |
| 78–90 min | **Wrap-Up, Step 5 Demo & Production Tips** — App Check enforcement, anti-double-speak, latency, Q&A | `main` | — |

---

## Falling Behind? Jump to Any Checkpoint

Every step has a clean, working Git branch. If you get stuck or want to compare with the reference solution:

```bash
# Save your local work and jump to a checkpoint
git stash
git checkout step-1-live-voice   # or step-2-first-tool, step-3-a2ui, step-4-vision-grounding, step-5-complete
```

---

## Facilitator & Codelab Resources

- [Facilitator Runbook & Branch-Carving Blueprint](workshop/FACILITATOR.md)
- [Interactive Codelab (GitHub Pages)](https://jamesblasco.github.io/gemini-chef/) — built from [`codelab/chef-gemini-workshop.md`](codelab/chef-gemini-workshop.md) ([build guide](codelab/README.md))
