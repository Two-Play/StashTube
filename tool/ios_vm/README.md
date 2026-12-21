# Running on an iPhone from Linux (macOS VM)

Flutter needs Xcode, and Xcode only runs on macOS. On a Linux machine with
an Intel CPU and KVM, a macOS VM made with [quickemu](https://github.com/quickemu-project/quickemu)
runs `flutter run` on a USB-connected iPhone, with hot reload, while you
edit on Linux. Apple's license allows macOS only on Apple hardware; this
is for your own testing.

## The VM

```bash
quickget macos sequoia            # recovery image, OpenCore, macos-sequoia.conf
```

Settings in `macos-sequoia.conf` (besides what quickget writes):

```bash
disk_size="160G"
ram="16G"
cpu_cores="8"
public_dir="/path/to/StashTube"   # this repo, shared over 9p
ssh_port="22220"
usb_devices=("05ac:12a8")         # the iPhone, from lsusb (Apple is 05ac)
```

Start it with `quickemu --vm macos-sequoia.conf`. The first time, install
macOS from the recovery: Disk Utility → erase the 160 GB disk as APFS, then
"Reinstall macOS" (about an hour). Afterwards the recovery stays attached
but isn't needed; OpenCore boots the installed system.

## In macOS, once

1. Xcode: download the `.xip` from developer.apple.com (signing in to the
   App Store tends to fail in a VM), move it to Applications, then
   `sudo xcodebuild -runFirstLaunch` and install the iOS platform when asked.
2. [Homebrew](https://brew.sh), then `brew install cocoapods fswatch rsync`.
3. Flutter in the version CI uses (`FLUTTER_VERSION` in `.github/workflows/ci.yml`):
   `git clone -b 3.47.6 https://github.com/flutter/flutter.git ~/flutter`
   and `export PATH="$HOME/flutter/bin:$PATH"` in `~/.zprofile`.
4. System Settings → General → Sharing → Remote Login on, so the host can
   `ssh -p 22220 <user>@localhost`.
5. The repo: `sudo mount_9p Public-<your Linux user>` mounts it at
   `/Volumes/Public-<user>`.
6. The iPhone: plug it in (passed through by `usb_devices`), trust the
   computer, turn on Settings → Privacy & Security → Developer Mode. Open
   `~/StashTube/ios/Runner.xcworkspace` once (after the first sync) and pick
   your team under Signing & Capabilities. The bundle id
   `io.github.twoplay.stashtube` belongs to team `TPULEB64W2`; outside it,
   change the id locally only, never in a commit. In Xcode → Window →
   Devices and Simulators, "Connect via network" lets it run over Wi-Fi
   later, which helps when the USB passthrough drops after replugging.

## Daily use

From a Linux terminal:

```bash
ssh -p 22220 <user>@localhost
/Volumes/Public-<user>/tool/ios_vm/run.sh        # or: run.sh -d <device id> / --release
```

`run.sh` mirrors the shared repo into `~/StashTube` (`sync.sh`), keeps
mirroring every change in the background and starts `flutter run`. Edit on
Linux as usual, then press `r` (hot reload) or `R` (hot restart) in the
SSH session. Flutter builds in the VM's own copy: on the share it would be
slow, and `flutter pub get` there would overwrite the host's `.dart_tool`
with macOS paths.
