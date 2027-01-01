# NOIR OS

**NOIR OS** is an AOSP-based mobile operating system project designed for broad support across Android phones—not a single-device ROM.

> Project status: **Native AOSP product foundation and device integration tooling are in the repository. No complete system image has yet been built, booted, or released.**

**Brand promise:** Beyond Limits.  
**Visual identity:** deep charcoal, black, silver, and restrained neutral greys.

## Product direction

- One shared NOIR OS platform and experience across supported Android devices.
- Device-specific compatibility layers and build configurations for different chipsets and hardware.
- Deep black, clean white, and carefully controlled neutral greys, with silver used sparingly in brand assets.
- Original NOIR visual language; not an iOS or stock Android clone.
- Native Android application compatibility.
- APK sideloading through Android's package installer and platform security controls.
- Lightweight defaults: restrained background services, efficient animations, and careful memory use.

## Multi-device strategy

NOIR OS targets broad Android-device coverage from the start. It uses a shared platform foundation with separate device configurations, kernels, and vendor components where required. One identical flashable image for every phone is not technically realistic: hardware, bootloader policies, partition layouts, and vendor drivers differ. Support will be declared per exact model and variant after validation.

The version 2 device registry at `device/registry.json` records exact targets, firmware, bootloader/recovery, kernel and device-tree sources, vendor licensing, partition layout, and validation evidence. CI rejects entries marked `supported` unless boot, core-hardware, and all required hardware tests pass. The same validator checks the onboarding manifest template.

## Native operating-system development

NOIR OS is built as an AOSP product. The system image—not a separately installed launcher APK—is the deliverable. Product configuration, framework/SystemUI integration, platform services, and per-device hardware support are developed and built inside the AOSP source tree.

## AOSP build bootstrap

The repository includes scripts to initialize upstream AOSP, integrate the NOIR products into that source tree, and build either the generic ARM64 GSI system-image baseline or the x86_64 development emulator:

```bash
bash scripts/bootstrap-aosp.sh
bash scripts/build-aosp.sh
```

The bootstrap pins the initial source baseline to `android-15.0.0_r1` by default. Override it with `KLAY_AOSP_TAG` if the project baseline is intentionally changed. Set `KLAY_AOSP_DIR` to place the large AOSP checkout outside this repository.

The default `klay_arm64-userdebug` product inherits AOSP's ARM64 generic system-image configuration and GSI release policy, then applies NOIR identity and the current resource overlays. It is a **generic ARM64 GSI system image**, not complete phone firmware and not a universal flashable ROM. It can only be considered for devices that meet the matching GSI requirements; each phone still needs compatible boot/vendor firmware, kernel, partition layout, and device validation.

The `klay_x86_64-userdebug` product remains available as a separate development emulator target. Select it with:

```bash
KLAY_BUILD_TARGET=klay_x86_64-userdebug bash scripts/build-aosp.sh
```

To build the ARM64 GSI baseline explicitly:

```bash
KLAY_BUILD_TARGET=klay_arm64-userdebug bash scripts/build-aosp.sh
```

## Repository map

- `docs/BRAND_IDENTITY.md` — official NOIR OS brand direction.
- `docs/PRODUCT_VISION.md` — product and interface principles.
- `docs/ROADMAP.md` — staged multi-device engineering plan.
- `docs/DEVICE_REQUIREMENTS.md` — device support requirements.
- `design/tokens.json` — monochrome design tokens.
- `design/INTERFACE_SPEC.md` — native lock-screen, Quick Settings, Launcher3, Settings, privacy, and accessibility requirements.
- `device/registry.json` — exact device targets and validation states.
- `scripts/` — AOSP bootstrap, host-capacity preflight, product integration, build, emulator launch, native boot-animation and default-wallpaper generation, and automated project/overlay validation scripts.
- `build/` — build environment and release notes.

## Important limitations

The repository does not yet contain a completed NOIR OS ROM or a validated physical-phone build. The ARM64 GSI product definition is an initial system-image target only; it has not yet been built or boot-tested. Real device releases require matching device trees, kernel sources, vendor blobs, product configurations, and target-device testing. Do not flash experimental images onto a daily-use phone.

Google Play is not included automatically with AOSP. Google Mobile Services distribution requires Google's separate compatibility and licensing process.

## Internal build identifiers

The existing `device/klay` source paths and `klay_*` lunch targets are retained temporarily to avoid breaking the current bootstrap and build scripts during the brand transition. The installed system's user-facing brand is NOIR OS. These internal identifiers can be migrated in a dedicated build-system change after validation.
