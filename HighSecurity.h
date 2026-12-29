// High-security layer (anti-tamper).
//
// This module checks that the process looks normal when the cheat is active:
//   - the RIOSSM dylib image is loaded and its header is intact,
//   - no debugger or cheat helper library is loaded alongside it.
//
// If a check fails it writes a short log line and exits the process cleanly.
// It does not patch, hook or modify the game code.

#pragma once

// Run the checks. `forged` is true when the caller is in a forced/debug path.
extern "C" void highsecurity_run_checks(bool forged);
// True when the last check failed and the process was killed.
extern "C" bool highsecurity_should_kill();
// Short log tag used by the checks.
const char *highsecurity_tag();
