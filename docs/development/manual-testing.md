# Client manual acceptance

These checks are intentionally unmarked; automated verification does not replace
manual or physical-device acceptance. Use a configured emulator/device and the
[pinned SDKs](toolchains.md).

## Android UI preview — no integration

With an emulator or device selected:

```bash
cd mobile-app
flutter run
```

- [ ] Welcome explains the design preview. Get started opens local profile setup;
  Back returns without creating a profile.
- [ ] Empty/invalid usernames show an error. A valid name opens Recents, and Settings
  shows its lowercase form. No account is registered or Call ID generated.
- [ ] The green call button opens New call, which rejects invalid Call IDs. A 32-character hexadecimal ID opens the
  disconnected call preview. Mute/speaker change visual state only; Back to calls
  returns home without creating call history or requesting audio permissions.
- [ ] The dial pad shows 0–9 and A–F without opening a keyboard. Taps update the
  large ID display, stop at 32 characters, and backspace removes one character;
  holding backspace clears it. Paste accepts a complete valid ID and rejects
  invalid/overlong content without replacing the current entry.
- [ ] Edit the preview profile; canceling preserves the previous name.
- [ ] Appearance switches between system, light and dark. Canceling reset keeps
  the profile; confirming reset returns to welcome and restores system appearance.
- [ ] Test narrow screens, an open keyboard and enlarged system text; all actions
  remain reachable by scrolling, without overflow or crashes.
- [ ] Background and reopen the app; the preview remains usable. A process restart
  clears the local profile and theme selection.
- [ ] The preview works with the backend stopped. This does not prove offline
  account or calling behavior; no integration is present.


## Future API/native integration

Follow the server contract and stage review before implementing real auth,
session storage, incoming calls or media. Verify TLS trust and secure session
persistence on a physical Android phone; do not disable certificate verification.
Android platform restrictions prevent guaranteed delivery under force-stop.
