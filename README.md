# Fieldlink

Independent Arma 3 radio and voice mod project.

## Native audio source and automatic helper

Fieldlink includes a native Windows extension and an automatically launched audio helper. Their source is provided here for inspection:

- [Native extension](addons/voice/native/fieldlink.cc), including voice playback and networking.
- [Audio helper](addons/voice/native/audio_host.cc) and [launch/shared-memory transport](addons/voice/native/audio_host_transport.hpp).
- [Game audio capture](addons/voice/native/game_audio_capture.hpp).
- [Music source and playback code](addons/speaker/native/).
- [Native tests](addons/voice/native/tests.cc) and [build script](tools/Build-Native.ps1).

`FieldlinkAudioHost.exe` starts automatically and hidden when native audio playback initializes, including when game-background capture is disabled. It plays Fieldlink audio in a separate process so that capturing Arma's game audio can exclude Fieldlink's received voice and music. Communication with the helper uses local shared memory. The helper does not require an additional network port, administrator privileges, service installation, or a virtual audio device. It exits after approximately 15 seconds without active clients.

Actual game-background capture is enabled by default and can be disabled in Configure Addons > Fieldlink Client and Server > Client. It captures the Arma process and its child processes, not the entire desktop, and mixes the captured sound into radio transmissions. Other mods' audio inside Arma can also be captured. This capture path does not save recordings to disk. If helper separation fails, Fieldlink falls back to local playback and disables environmental capture. Ordinary Fieldlink network traffic remains implemented in the native extension and music code linked above.

### Building the native components

On Windows, install Visual Studio C++ x64 build tools and a Windows SDK with process-loopback audio API support. From the repository root, run:

```powershell
powershell -NoProfile -File tools/Build-Native.ps1 -Test
```

This compiles and runs native tests, then builds `fieldlink_x64.dll` and `FieldlinkAudioHost.exe` into `work/native` and copies them into `include` for packaging. Use `-NoStage` to leave the packaged copies unchanged. Run `hemtt build` separately to package the mod. Windows build 20348 or newer is required for the process-loopback capture feature.

Source availability allows inspection and local builds; it is not an independent security audit or a guarantee of byte-identical builds across toolchain versions. In-game and multiplayer validation are separate from compilation and automated tests.
