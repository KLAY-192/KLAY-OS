# NOIR OS Interface System — Native AOSP Specification

This document is the implementation contract for the first NOIR OS interface pass. It describes the intended native Android experience; it is not a claim that every screen or interaction has already been implemented.

## 1. Visual language

- **Canvas:** near-black (#050505) in dark mode; soft white (#F7F7F7) in light mode.
- **Surfaces:** layered neutral greys with clear separation rather than gradients or decorative gold.
- **Text:** white/near-black primary text, muted secondary text, and restrained tertiary text.
- **Accent:** monochrome only in the initial release. Semantic Android colors (warning, error, success) remain distinguishable and must not be flattened into decorative monochrome.
- **Shape:** rounded surfaces with a consistent 10 / 16 / 24 / 32 dp scale. Avoid excessive pill-shaped containers.
- **Motion:** short, purposeful transitions; respect Android animator duration scale and reduced-motion preferences.

## 2. Lock screen and always-on display

### Information hierarchy
1. Large clock with a clear, high-contrast time display.
2. Date and next-alarm information below the clock.
3. Weather or other contextual content only when a supported provider is available and the user enables it.
4. Notifications grouped by application, with privacy-sensitive content hidden according to Android lock-screen settings.
5. Two lower-corner shortcuts using Android's supported Keyguard affordance mechanism.

### Behavior and accessibility
- Preserve Android Keyguard authentication, biometric flows, emergency calling, and trusted-device rules.
- Never bypass secure-lock configuration or expose notification contents against the user's privacy settings.
- Maintain accessible labels and at least 48 dp touch targets for interactive affordances.
- Respect font scaling, display size, and accessibility services.

## 3. Quick Settings and notification shade

- Use a calm, near-black shade with distinct elevated tile surfaces.
- Keep active and inactive tile states distinguishable by both contrast and labels, not color alone.
- Initial AOSP defaults: Internet, Bluetooth, Flashlight, Do Not Disturb, Airplane mode, Battery, Rotation, Screen recording, Location, and Hotspot. Mobile data remains accessible through the Internet tile and carrier support.
- Phone-first grid: four collapsed tiles across two rows; expanded grid uses two columns and up to four rows, subject to display constraints.
- Preserve long-press behavior to open the relevant Settings page.
- Keep brightness and media controls reachable without hiding notifications.
- Preserve Android notification ranking, grouping, inline replies, clear/dismiss behavior, and privacy controls.
- Do not remove carrier, emergency, privacy-indicator, or foreground-service notices.

## 4. Home screen and app discovery

- Keep the home screen visually quiet: readable icons, consistent spacing, restrained labels, and a clear dock.
- Provide app search and an alphabetically navigable app list.
- Support Android widgets, work profiles, managed devices, and accessibility shortcuts.
- Avoid hard-coded icon packs or assumptions about screen density and aspect ratio.
- Provide an obvious route to wallpaper, widgets, and home-screen settings.

## 5. Settings

- Retain complete AOSP Settings coverage and Android's existing intents/deep links.
- Group settings by user task: Network, Connected devices, Display, Sound, Notifications, Battery, Storage, Privacy, Security, Accessibility, Accounts, and System.
- Use monochrome category surfaces while preserving semantic status indicators and warning colors.
- Keep search prominent and ensure every setting remains reachable without relying on color.

## 6. System-wide quality gates

- No overlay may replace security, privacy, emergency, accessibility, or device-specific behavior.
- Every resource overlay must compile against the pinned AOSP revision; XML well-formedness alone is not proof of resource validity.
- Test both light and dark mode, large font scale, RTL layouts, landscape, multiple densities, and small/large display sizes.
- Verify touch target sizes and contrast for text, icons, and controls.
- A UI feature is complete only after a full AOSP build and emulator/device verification. Resource palette work is tracked as a first pass, not a completed redesign.

## 7. Implementation sequence

1. Stabilize the resource palette and overlay validation.
2. Build and boot the x86_64 emulator product.
3. Implement the Keyguard and notification/Quick Settings structure in native SystemUI.
4. Implement Launcher3 layout and app discovery.
5. Refine Settings while preserving upstream functionality.
6. Run accessibility, RTL, privacy, and regression checks.

## 8. NOIR Live Island and call experience

The NOIR Live Island is a native SystemUI feature inspired by the interaction model of modern live-activity islands. It must use original NOIR artwork, shapes, and motion rather than Apple's proprietary assets or a pixel-for-pixel reproduction.

### Placement and states
- Anchor the island to the display's actual cutout/inset geometry. On devices without a cutout, use a centered top status-area anchor with safe spacing; never reserve a fake hardware cutout.
- Idle: compact black capsule integrated with the status area, without permanently obscuring status icons or accessibility content.
- Incoming call: expand into a high-priority call surface showing caller identity (subject to lock-screen privacy), call type, and clearly separated Answer and Decline actions.
- Active call, compact: show a call indicator and elapsed duration while the user is in another app.
- Active call, expanded: show caller identity and duration, plus Mute, Speaker, Keypad, and End call controls. Keep controls at accessible touch sizes.
- Call ended: show a brief ended state, then return to the compact idle state.
- Other live activities (media playback, timer, navigation) may use the same container, but incoming and active calls take priority.

### Interaction and platform integration
- Implement this as a privileged/native SystemUI experience integrated with Android Telecom and the platform's call state; do not build a fake call screen or rely on notification text scraping.
- Answer, decline, mute, audio-route, keypad, and hang-up actions must invoke the platform-supported Telecom/InCall APIs with the required system privileges.
- Tapping the compact island opens the expanded activity. Tapping caller details returns to the in-call UI where supported.
- Preserve emergency-call behavior, Bluetooth and wired audio routing, multi-SIM identity, call waiting, conference calls, carrier video-call states, and accessibility services.
- Respect keyguard privacy: hide caller details and action availability according to lock-screen policy. Never expose private notification or call data over the secure lock screen.
- Announce state changes through accessibility semantics; support TalkBack, RTL, font scaling, landscape, display cutouts, and large display sizes.

### Motion and low-end performance
- Use short scale/size/alpha transitions with no mandatory real-time blur, particles, or continuous animation.
- Respect system animator scale and reduced-motion settings. Keep a static, fully usable state when animations are disabled.
- Avoid waking the display or keeping a high-frequency timer active solely to animate the island. Update call duration at a low cadence and use platform lifecycle events.
- The island must not create a permanent foreground service of its own; it should be hosted by SystemUI and follow SystemUI lifecycle.
- Test memory, frame pacing, and power impact on low-memory devices before enabling optional live-activity types by default.

### Verification gates
- Unit/integration tests must cover incoming, answered, declined, active, muted, speaker, keypad, ended, call-waiting, multi-SIM, and lock-screen privacy states.
- Validate with real Telecom callbacks and emulator/device telephony test infrastructure; a mock-only demonstration is not proof of working calls.
- Do not mark call controls complete until end-to-end tests prove that each control changes the actual platform call state.
- Test cutout and non-cutout layouts, RTL, TalkBack, large text, reduced motion, and at least one constrained-memory profile.

## 9. Delivery sequence for Live Island

1. Define the SystemUI state model and Telecom event contract.
2. Build the compact and expanded NOIR island surfaces with original resources.
3. Connect incoming and ongoing call states to Android Telecom.
4. Add safe call controls and keyguard privacy handling.
5. Add media/timer/navigation live activities only after call reliability is proven.
6. Run telephony, accessibility, privacy, power, and low-memory regression tests.
