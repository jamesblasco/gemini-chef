# Step 1 — 1-on-1 Live Voice & Barge-In (10–25 min)

**Target checkpoint branch:** `step-1-live-voice`  
**Primary file:** `lib/services/live_ai_service.dart`

## Goal

Have a real-time **1-on-1 voice conversation** with Chef Gemini using the **Gemini Live API** (`gemini-3.8-live`) over WebSockets — streaming 16kHz mic audio up, playing 24kHz PCM audio down via SoLoud, and supporting natural **barge-in** when you interrupt mid-sentence. **No tool calls yet!**

---

## Key Concepts

1. **Limited-Use App Check Tokens**:
   ```dart
   FirebaseAI.googleAI(useLimitedUseAppCheckTokens: true)
   ```
2. **Bidirectional Audio + Tuned VAD & Barge-In Config**:
   - `responseModalities: [ResponseModalities.audio]`
   - `speechConfig: SpeechConfig(voiceName: 'Aoede', languageCode: 'en-US')`
   - `RealtimeInputConfig` with `ActivityDetectionConfig(startSensitivity: Sensitivity.low, endSensitivity: Sensitivity.low, prefixPaddingMS: 300, silenceDurationMS: 2000)` (ideal for noisy workshop rooms), `ActivityHandling.interrupt`, and `TurnCoverage.onlyActivity`.
3. **Instant Local Interruption**:
   - When `LiveServerContent` arrives with `message.interrupted == true`, immediately call `await speaker.interrupt()`.
4. **Deadlock-Free `stopSession()`**:
   - Start `receiveSub?.cancel()` synchronously, then `await session?.close()` **before** awaiting the cancel future.

---

## Option A — Short Manual Edit

Open `lib/services/live_ai_service.dart` and fill in the `TODO(workshop-step-1)` markers:

1. In `startSession()`, create the live model (no `tools` yet!) and connect:
   ```dart
   final model = FirebaseAI.googleAI(useLimitedUseAppCheckTokens: true).liveGenerativeModel(
     model: 'gemini-3.8-live',
     liveGenerationConfig: LiveGenerationConfig(
       responseModalities: [ResponseModalities.audio],
       speechConfig: SpeechConfig(voiceName: 'Aoede', languageCode: 'en-US'),
       realtimeInputConfig: RealtimeInputConfig(
         automaticActivityDetection: ActivityDetectionConfig(
           startSensitivity: Sensitivity.low,
           endSensitivity: Sensitivity.low,
           prefixPaddingMS: 300,
           silenceDurationMS: 2000,
         ),
         activityHandling: ActivityHandling.interrupt,
         turnCoverage: TurnCoverage.onlyActivity,
       ),
     ),
     systemInstruction: Content.system(kChefSystemPrompt),
   );
   final session = await model.connect();
   _session = session;
   _receiveSub = session.receive().listen(_handleServerResponse, onDone: _handleServerClosed);
   await speaker.init();
   await microphone.start((pcmBytes) {
     final activeSession = _session;
     if (activeSession == null) return;
     unawaited(activeSession.sendAudioRealtime(InlineDataPart('audio/pcm', pcmBytes)));
   });
   onConnected?.call();
   await session.sendTextRealtime(_initialGreetingPrompt);
   ```
2. In `_handleServerResponse()`, handle barge-in and audio chunks:
   ```dart
   final message = response.message;
   if (message is LiveServerContent) {
     if (message.interrupted == true) await speaker.interrupt();
     for (final part in message.modelTurn?.parts ?? const <Part>[]) {
       if (part is InlineDataPart && part.mimeType.startsWith('audio/')) {
         speaker.enqueue(part.bytes);
       }
     }
   }
   ```
3. In `stopSession()`, cancel `receiveSub` synchronously, close `session` before awaiting `cancelFuture`, and stop hardware:
   ```dart
   final cancelFuture = receiveSub?.cancel();
   try {
     await session?.close();
     await cancelFuture?.timeout(const Duration(seconds: 1));
   } catch (_) {}

   await _stopHardware();
   ```

---

## Option B — AI Agent Prompt

> Read `AGENTS.md` and `lib/services/live_ai_service.dart`.
> Implement Step 1 (1-on-1 Gemini Live voice + barge-in, NO tools yet) wherever there is a `TODO(workshop-step-1)` marker in `lib/services/live_ai_service.dart`:
> 1. In `startSession()`, create a `liveGenerativeModel` via `FirebaseAI.googleAI(useLimitedUseAppCheckTokens: true)` using `'gemini-3.8-live'`, `ResponseModalities.audio`, `SpeechConfig(voiceName: 'Aoede', languageCode: 'en-US')`, `ActivityDetectionConfig(startSensitivity: Sensitivity.low, endSensitivity: Sensitivity.low, prefixPaddingMS: 300, silenceDurationMS: 2000)`, `ActivityHandling.interrupt`, `TurnCoverage.onlyActivity`, and `systemInstruction: Content.system(kChefSystemPrompt)`.
> 2. Connect the session, listen to `session.receive()`, initialize `speaker.init()`, stream 16kHz mic PCM chunks via `session.sendAudioRealtime(...)`, call `onConnected?.call()`, and send `_initialGreetingPrompt` via `session.sendTextRealtime(...)`.
> 3. In `_handleServerResponse()`, handle `LiveServerContent`: call `await speaker.interrupt()` on `message.interrupted == true`, and pass `audio/*` `InlineDataPart` bytes to `speaker.enqueue(part.bytes)`.
> 4. In `stopSession()`, cancel `receiveSub` synchronously, close `session` before awaiting `cancelFuture`, and stop hardware.
> Run `flutter analyze` when done.

---

## Verify Checklist

- [ ] Tap **Play** in Chrome — the **Chef Gemini is live** stage appears and Chef Gemini greets you aloud (`"Olá!"`).
- [ ] **Voice test**: Have a quick 1-on-1 chat (e.g., *"What Portuguese dishes do you recommend?"*) and interrupt mid-sentence to test **barge-in**.
- [ ] **Noisy-room test**: Tap **Mute** in `VoiceHud` and type a message in the text bar — Chef Gemini responds seamlessly.
- [ ] Tap **Stop**, then **Play** again — the session closes and reconnects without hanging.

Stuck? Run `git stash && git checkout step-1-live-voice`.  
Ready? Continue to [Step 2 — First Tool Call: Render a Step](02-tool-calling.md).
