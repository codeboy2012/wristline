# Wristline

A watchOS client for [Matrix](https://www.matrix.org), built on top of [pixlwave/Matrix](https://github.com/pixlwave/Matrix).

Read rooms and send messages & reactions from your wrist. Targets watchOS 10.

Wristline is a rebranded fork of [Watch The Matrix](https://github.com/pixlwave/Watch-The-Matrix) by [pixlwave](https://github.com/pixlwave), which is also the upstream project for the [App Store and TestFlight builds](https://matrix.to/#/#watchthe:matrix.org). This fork is maintained separately and is not affiliated with upstream.

## Features

Upstream's feature matrix (as listed on [matrix.org](https://matrix.org/ecosystem/clients/watch-the-matrix)) describes what this codebase implements:

- ✅ Supported
- ❌ Not supported

### Stable Features

| Feature | Supported | Notes |
| --- | --- | --- |
| End-to-end encryption | ❌ | End-to-end encryption, including media and calls if supported. Encrypted rooms are currently disabled. |
| Spaces | ❌ | Browse, join and manage Matrix spaces. Space rooms are detected and hidden from the room list. |
| Voice and Video Calls (1:1) | ❌ | 1-to-1 voice/video calls. |
| Threads | ❌ | Read, start and participate in threads. Replies are supported, threaded conversations are not. |
| Legacy SSO | ❌ | Log in with Single Sign-On using the legacy API. |
| Voice and Video Calls (Jitsi) | ❌ | Jitsi-based group calls. |
| Multi-Account | ❌ | Log into multiple accounts at the same time using a single client instance. One account at a time is supported. |
| Multi-Language | ✅ | Client user interface supports multiple languages. English, German, Spanish and French are included. |
| OAuth 2.0 | ❌ | Log in using the new API based on the OAuth 2.0/OIDC standard. Sign in uses the legacy username/password API. |
| Invisible Cryptography | ❌ | Simplified client user experience and improved security by enforcing device verification per MSC4153. |
| Emoji and Image Packs | ❌ | Send and display "custom emoji" and stickers. Create, share, manage and subscribe to packs introduced by MSC2545. |

### Experimental Features

| Feature | Supported | Notes |
| --- | --- | --- |
| Voice and Video Calls (MatrixRTC) | ❌ | Matrix-native voice/video calls based on MSC4143 MatrixRTC. |
| Simplified Sliding Sync | ❌ | Swift and efficient login and messaging using the next generation API from MSC4186. The app uses the standard `/sync` endpoint. |

## Instructions

On the sign in screen, enter your username in its complete form such as @user:server.org and your homeserver should be discovered automatically. If not, a field will appear for you to enter it manually (ensure to include https:// at the start). If you're signing in to the matrix.org homeserver, you can alternatively just enter the first part of your username.

## Building

All dependencies are handled by Xcode as Swift packages. To build Wristline, open the Xcode project and click run:

```
git clone https://github.com/codeboy2012/wristline
cd wristline
xed .
```

The watch app target is `Wristline WatchKit App`. It is a watchOS-only app (`WKWatchOnly`), so Xcode installs it directly to an Apple Watch through its paired iPhone.

### Signing on a free Apple ID

The project keeps upstream's bundle identifiers and development team. To run it on your own devices without a paid Apple Developer Program membership, set your own team and bundle identifiers in Signing & Capabilities for both targets, and remove the `Associated Domains` capability: it requires a paid membership and this fork does not need it. Free (Personal Team) provisioning profiles expire after seven days, so the app has to be reinstalled from Xcode weekly.

## Licence

MPL-2.0, inherited from upstream. See [LICENSE](LICENSE).
