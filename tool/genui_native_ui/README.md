# Native Web acceptance

These fixtures are manual integration acceptance, outside G and paid model
evaluation. They never load the production app entry point, chat database or
credentials. `integration_test/genui_web_sandbox_test.dart` uses production
controller/policy code, a trusted test-only parent observer, synthetic HTTP/TLS
listeners and one temporary executable file canary. The observer is absent from
the product wrapper. No application JS channel or runtime switch is installed.

Run on a supported, unlocked device with the same pinned Flutter SDK:

```sh
flutter drive --no-pub --driver=test_driver/integration_test.dart \
  --target=integration_test/genui_web_sandbox_test.dart -d DEVICE
```

The ordinary WebView must first execute the same file canary through both a
local path and its `file://localhost` URI, reach the HTTP endpoint and connect
to the TLS listener. Only then can zero preview requests count as
evidence. Every probe records `GENUI_WEB_CASE`; the final report contains the
requests, native navigation decisions and CSP enforcement events. The platform
decorators inherit the actual plugin classes and return the production policy's
decision unchanged. They do not grant capabilities or simulate native requests.

Five cases additionally require native input: `gesture-link`, `gesture-popup`,
`gesture-download`, `gesture-file` and `gesture-protocol`. If Flutter's pointer
injection cannot reach the embedded native view, the test prints
`GENUI_WEB_NATIVE_TAP` and waits for the matching `Run gesture-…` button to be
clicked. Use native UI automation or an operator; the Android test device may
use adb input. The test requires both `event.isTrusted` and
`navigator.userActivation.isActive`; a JavaScript click cannot pass. Keep the
device awake for this run and restore its previous setting afterwards.

The Dart fixture judges the security result independently; the native input
path does not read any other app's data.

Chromium reports an empty URI for opaque custom-scheme CSP targets. A fresh
preview containing exactly that one attempted navigation, with exactly one
enforcing `frame-src` event, is recorded separately from a native delegate
rejection. HTTP/TLS counters alone do not establish protocol or local-file
rejection. The localhost file authority check is not a remote SMB/UNC test.
File checks use the positive canary plus continued original-document heartbeat
where the engine retains the blocked child document. A blocked Chromium
navigation may replace that child with an error document, so heartbeat absence
alone is not success.

No test here proves absolute offline operation or covers WebRTC; that residual
risk is explicitly accepted by the proposal.
