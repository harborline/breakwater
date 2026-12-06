# Breakwater VPN for iOS

Breakwater VPN is The Harborline Company's iOS build of the open-source NetBird
client. It uses the NetBird protocol and supports compatible self-hosted
management servers. This fork removes Firebase and keeps diagnostic bundles
local unless the user shares them.

The iOS app uses bundle ID `dev.harborline.vpn` and app group
`group.dev.harborline.vpn`. Breakwater VPN installs separately from NetBird
Private and uses its own VPN profile. The pinned Go core is included in this repository.
See [Corresponding source](CORRESPONDING-SOURCE.md) for the release revisions.

To build the iOS client on a Mac with Xcode and Go installed, clone this repository
and run these commands from its root.

```sh
./build-go-lib.sh dev-3727fb7
open NetBird.xcodeproj
```

Build the `NetBird` scheme. Installing on a physical device requires provisioning
for the app, packet tunnel, and widget, including their shared app group.

The [NetBird iOS client](https://github.com/netbirdio/ios-client) is the upstream
project. Its original authors retain their copyright. This modified client is
covered by [GNU GPL version 3](LICENSE). The pinned core carries its own license
and notices in the submodule. The upstream project and its contribution
instructions follow below.

## Reporting bugs and requesting features

NetBird uses a discussion-first workflow across all its repositories. Bug reports and
feature requests for the iOS and tvOS client start in
[netbird Discussions](https://github.com/netbirdio/netbird/discussions), not as issues here.

| What you want to do | Where to go |
| --- | --- |
| Report a bug, regression, or unexpected behavior | [Issue Triage](https://github.com/netbirdio/netbird/discussions/new?category=issue-triage) |
| Request a feature or share an idea | [Ideas & Feature Requests](https://github.com/netbirdio/netbird/discussions/new?category=ideas-feature-requests) |
| Ask about setup, configuration, or self-hosting | [Q&A / Support](https://github.com/netbirdio/netbird/discussions/new?category=q-a-support) |
| Report a security vulnerability | [Security policy](https://github.com/netbirdio/netbird/security/policy), never a public thread |

Our team triages each discussion. Validated reports become issues in this repository,
linked back to the discussion. See
[How to use Discussions, Issues, and Pull Requests](https://github.com/netbirdio/netbird/discussions/6075)
for the full workflow.

## Code structure
The code is divided into 4 parts:
- The main netbird Go code, included as a git submodule at `/netbird-core` from the [NetBird](https://github.com/netbirdio/netbird) repo, compiled into an xcframework. This contains most of the client logic.
- The network extension `/NetbirdNetworkExtension` that is running in the background where the compiled Go code is executed.
- The UI and app code under `/NetBird`
- The `/NetbirdKit/NetworkExtensionAdapter` that controls the extension and builds the link between UI and extension

## Requirements

- iOS 14.0+ / tvOS 17.0+
- Xcode 16.1+
- Go (version determined by the netbird submodule's `go.mod`)
- gomobile (for iOS builds)
- gomobile-netbird (for tvOS builds — NetBird's fork with tvOS support)

### gomobile

For iOS-only builds, install the standard gomobile:

```bash
go install golang.org/x/mobile/cmd/gomobile@latest
```

### gomobile-netbird

For tvOS builds, install `gomobile-netbird`, NetBird's fork of gomobile that adds tvOS support. See: https://github.com/netbirdio/gomobile-tvos-fork

```bash
go install github.com/netbirdio/gomobile-tvos-fork/cmd/gomobile-netbird@latest
```

## Run locally

The main netbird Go code is included as a git submodule at `netbird-core/`.

```bash
git clone --recursive https://github.com/netbirdio/ios-client.git
cd ios-client
```

If you already cloned without `--recursive`:
```bash
git submodule update --init --recursive
```

Build the XCFramework for iOS:
```bash
./build-go-lib.sh
```

Or for tvOS (includes iOS, iOS Simulator, tvOS, and tvOS Simulator targets):
```bash
./build-go-lib.sh --tvos
```

You can also pass an explicit version:
```bash
./build-go-lib.sh 0.2.0
./build-go-lib.sh --tvos 0.2.0
```

Open the Xcode project, and we are ready to go.

### Updating the netbird submodule

To update to a newer netbird version:
```bash
cd netbird-core
git fetch --tags
git checkout v0.x.y   # or any branch/commit
cd ..
git add netbird-core
git commit -m "update netbird submodule to v0.x.y"
```

### Running on iOS Device

> **Note:** The app cannot run in the iOS simulator. To test the app, a physical device needs to be connected to Xcode via cable and set as the run destination.

### Verifying iOS network reconnection

Network changes are sent to the Go SDK's network event manager, which suspends
retries while offline and refreshes stale connections after a handover. The iOS
extension observes physical interfaces, IPv4 addresses, IPv6 network prefixes,
gateways, IP-family availability
and the active data SIM;
a SIM switch can retain the same cellular interface. Paths marked
`requiresConnection` allow dialing so the connection can activate the network.
After initial connection, the SDK’s Connecting and NoNetwork states set iOS’s
`reasserting` status; SDK connection success clears it. Stopping the tunnel or
failing authentication also clears it. The app displays “No network” for the SDK’s
NoNetwork state and “Reconnecting…” while reconnecting, and keeps the disconnect
control available. Wake reconciles the current physical path without forcing a
refresh when it is unchanged. Healthy sockets stay open;
the core's normal liveness checks recover connections that actually expired.

The existing core sweep refreshes management, signal and relay connections.
ICE/P2P cleanup and the sweep timing are unchanged; P2P is disabled by default
on mobile to limit battery usage.
Policy restarts interrupted by an outage resume when the physical network returns.

“Connected” reflects management/signal connectivity, not proof that every peer
or routed resource is reachable. Verify actual traffic in the checks below.

Run `NetworkReconnectionStateTests` for event deduplication, rapid SIM changes,
offline recovery, wake handling, path capabilities, app reassertion and shutdown behavior. End-to-end handovers require a physical
dual-SIM iPhone:

1. Connect the VPN and continuously access a private peer or routed resource.
2. With Wi-Fi disabled, switch Cellular Data from SIM A to SIM B and back. Repeat
   with Allow Cellular Data Switching enabled and the app in the background.
   Receive a regular voice call on the non-data SIM, keep traffic running, then
   end the call and verify recovery as data returns to the original SIM. Repeat
   with switching disabled: an outage during the call is expected, but recovery
   after the call must not require toggling the VPN.
3. Test Wi-Fi → cellular → Wi-Fi and airplane mode → recovery on the same SIM.
4. Repeat with an exit node selected; verify both private and Internet traffic recover.
5. Switch between two Wi-Fi networks, including networks with the same local
   subnet; test IPv6-only/NAT64 and dual-stack networks.
6. Lock the phone, let it sleep, then wake on the same and on a different network.
   Repeated wakes on an unchanged path must not cause network-change sweeps.
7. Verify that genuinely expired credentials still trigger login and remove
   the tunnel routes. Offline startup authentication is a separate change.
8. Disconnect the VPN during a handover and verify it stays disconnected with
   On Demand disabled.

Check the extension log for `Network event:` and the core's
`network change: connections marked stale` messages. Simulator tests cannot
validate carrier handovers or live VPN traffic.

### Running on Apple TV

> **Note:** The app cannot run in the tvOS simulator. To test the app, a physical device running tvOS 17.0 or later needs to be [paired with Xcode](https://support.apple.com/en-us/101262).

## Other project repositories

NetBird project is composed of multiple repositories:
- NetBird: https://github.com/netbirdio/netbird, contains the code for the agents and control plane services.
- Dashboard: https://github.com/netbirdio/dashboard, contains the Administration UI for the management service
- Documentations: https://github.com/netbirdio/docs, contains the documentation from https://netbird.io/docs
- Android Client: https://github.com/netbirdio/android-client
- iOS/tvOS Client: https://github.com/netbirdio/ios-client (this repository)

Network events include their source (`path`, `dataSIM`, or `wake`) and whether
they were unchanged, initial, unavailable, recovered, or changed. AppLogger adds
timestamps; no SIM identifiers or address values are added to these diagnostics.
