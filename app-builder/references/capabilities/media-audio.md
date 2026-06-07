# media-audio

Audio record/playback, video, streaming, visualizers.

## Stack

- **Expo:** `expo-audio` (record + play, new API) / `expo-av` (legacy A/V), `expo-video` (player), `expo-music`/MediaLibrary for the device library. Waveform/visualizer via amplitude metering.
- **Native (Compose):** `MediaRecorder`/`AudioRecord` (capture), `MediaPlayer`/ExoPlayer (`androidx.media3`) for playback + streaming (HLS/DASH), `MediaSession` for lock-screen/notification controls, `Visualizer` for FFT.

## Permissions

`RECORD_AUDIO` (runtime), `FOREGROUND_SERVICE_MEDIA_PLAYBACK` (Android 14 background audio), `MODIFY_AUDIO_SETTINGS`. Media picking via the Android photo/media picker (no broad storage perm).

## Pattern

- `AudioService` (contract): `record()/stop()`, `play(uri)`, `seek`, `meter$` (amplitude). `useAudio()` hook drives the UI. Mock plays a bundled sample + emits synthetic levels so the player/waveform builds without a mic.
- Background playback → `media3` `MediaSessionService` + foreground notification with transport controls; honor audio focus (pause on call/other app).
- Record to a sane codec (AAC/m4a); show live level meter + duration.

## Gotchas

- Request audio focus and abandon it on stop; duck on transient focus loss.
- Release players/recorders on background or you leak audio HAL. Configure the audio session/interruptions on iOS.
- Streaming: handle buffering/error states explicitly (the Empty/ErrorState primitives).
