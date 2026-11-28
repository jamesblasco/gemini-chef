# Step 0 — Environment Setup & Starter Tour (00–10 min)

**Checkpoint branch:** `step-0-starter`

## Goal

Verify your Flutter Web (Chrome) environment, save the facilitator's temporary App Check debug token **once** in `workshop.env.json`, and tour the starter architecture.

---

## 1. Clone & Check Out the Starter Branch

```bash
git clone https://github.com/jamesblasco/gemini-chef.git
cd gemini-chef
git checkout step-0-starter
flutter pub get
```

Verify your Flutter/Dart SDK version satisfies `^3.12.0`:

```bash
flutter --version
```

---

## 2. Save Your App Check Debug Token (Once!)

We use a shared Firebase project (`chef-gemini-ai-2026`) protected by **Firebase App Check**. Copy the template file and paste the facilitator's UUID once (`workshop.env.json` is gitignored so you'll never commit it):

```bash
cp workshop.env.example.json workshop.env.json
```

Open `workshop.env.json` and replace the placeholder with the workshop token:

```json
{
  "APP_CHECK_DEBUG_TOKEN": "<YOUR_WORKSHOP_TOKEN>"
}
```

---

## 3. Launch in Chrome

### Option A — VS Code (Recommended)
1. Open **Run and Debug** (`Cmd/Ctrl + Shift + D`).
2. Select **`Chef Gemini (Chrome - Workshop)`** (reads `workshop.env.json` automatically).
3. Press **F5**.

### Option B — Terminal
```bash
flutter run -d chrome --web-port=8080 --dart-define-from-file=workshop.env.json
```

> Using `--web-port=8080` keeps the browser origin (`http://localhost:8080`) constant across restarts so Chrome remembers your microphone and camera permissions.

---

## 4. Tour of What's Already Built

In `step-0-starter`, all the Flutter plumbing is ready so we can focus 100% on Gemini Live, Tool Calling, A2UI, Vision, Grounding, and AI Images:

- **App Check & Firebase init** (`lib/main.dart`) — initializes `Firebase` and `FirebaseAppCheck` (`WebDebugProvider`) from `APP_CHECK_DEBUG_TOKEN`.
- **Hardware Controllers** (`lib/services/microphone_controller.dart`, `speaker_controller.dart`, `camera_controller.dart` + `web/index.html`) — 16kHz PCM mic capture with instant mute, 24kHz PCM playback (`flutter_soloud`) with instant `interrupt()`, and periodic JPEG camera capture.
- **Single Cubit & Plain Models** (`lib/features/cooking_session/bloc/cooking_session_cubit.dart`, `lib/models/`) — clean, zero-codegen immutable Dart models and one Cubit managing session state.
- **UI Shell & Widgets** (`lib/features/cooking_session/view/chef_home_screen.dart` & `widgets/`) — `IntroView`, `CookingSessionView`, noisy-room-friendly `VoiceHud` (mic mute + text/quick-prompt bar), and all 5 culinary card widgets.

---

## 5. Verify Checklist

- [ ] App opens in Chrome at `http://localhost:8080` showing the **Chef Gemini** idle Play screen (with **no** missing-token banner).
- [ ] Optional: your AI coding agent can read [`AGENTS.md`](../AGENTS.md).

Ready? Move on to [Step 1 — 1-on-1 Live Voice & Barge-In](01-live-voice.md).
