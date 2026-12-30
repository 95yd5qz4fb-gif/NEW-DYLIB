# NEW-DYLIB

RIOSSM / Sh4ko menu for Free Fire (`com.dts.freefireth`), Theos tweak, rootless
package. Ported from `bilalslaoui2098-hub/NEW-DYLIB`.

## What changed in this build

The upstream build only worked through its own licence service: on start it
reported to the server, registered the device (UDID), asked for an access key,
and opened a WebSocket session. The aimbot loop and the menu were created inside
the auth callback, so without a valid key nothing appeared.

This build has no device authorization and no keys:

| area | before | now |
| --- | --- | --- |
| start-up | telemetry -> framework hash gate -> UDID gate -> key prompt -> WS auth -> loop | loop + menu after 1.5 s |
| device id | `/request_open_id`, `/check_openid` | not requested |
| key | prompt, WS auth, expiry/ban handling | not requested |
| plan | from the server, `pro` locked the premium rows | always `pro` |
| network | licence server + telemetry | none, `monite_http_post_raw` returns NO |
| anti-tamper | `HighSecurity` killed the process on Frida/Substrate, every frame | removed |
| exit paths | gate failure killed the process | no process suicide |

Everything else is upstream: the same offsets, ESP, aimbot, fly, fast weapon
swap, menu and localisation.

## Build

```sh
export THEOS=~/theos
make package FINALPACKAGE=1
```

The GitHub workflow builds the same package on a `macos-15` runner and uploads
the `.deb` as an artifact.

## Install

Rootless jailbreak: install the `.deb` from Releases, or inject
`RIOSSM.dylib` into the game IPA and keep `RIOSSM.plist` next to it.
