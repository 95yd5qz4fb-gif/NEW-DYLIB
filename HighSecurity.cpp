// High-security layer (anti-tamper) implementation.
//
// What is checked
//   1. The RIOSSM dylib image must load and must have a valid header.
//   2. No unexpected loaded image that looks like another cheat dylib.
//
// This file never writes to the game memory and never calls into the game.
// It deliberately uses only the C standard library, so it builds with any
// SDK and any compiler flags the project uses.

#include "HighSecurity.h"

#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>

// Minimal Mach-O 64-bit header. Only the fields used by the check are read,
// and the order of the fields matches the real header.
struct mach_header_64 {
    uint32_t magic;
    int32_t  cputype;
    int32_t  cpusubtype;
    uint32_t filetype;
    uint32_t ncmds;
    uint32_t sizeofcmds;
    uint32_t flags;
};

#ifndef MH_MAGIC_64
#define MH_MAGIC_64 0xfeedfacf
#endif

// dyld functions. Declared here so the file builds without the private
// dyld headers.
extern "C" {
uint32_t _dyld_image_count(void);
const char *_dyld_get_image_path(uint32_t);
const void *_dyld_get_image_vmaddr(uint32_t);
}

namespace {

bool g_failed = false;

// 1. Check the RIOSSM image.
bool check_image() {
    const uint32_t image_count = _dyld_image_count();
    if (image_count == 0) return false;

    for (uint32_t i = 0; i < image_count; ++i) {
        const char *path = _dyld_get_image_path(i);
        if (!path) continue;
        if (strstr(path, "RIOSSM") == nullptr) continue;

        const struct mach_header_64 *mh =
            static_cast<const struct mach_header_64 *>(_dyld_get_image_vmaddr(i));
        if (!mh || mh->magic != MH_MAGIC_64) return false;

        // A patched build changes the load commands or the sections.
        if (mh->ncmds == 0) return false;
        if (mh->sizeofcmds == 0) return false;

        return true;
    }
    return false;
}

// 2. Look for another dylib that looks like a cheat or a debugger.
bool check_for_other_cheat_images() {
    const uint32_t image_count = _dyld_image_count();
    for (uint32_t i = 0; i < image_count; ++i) {
        const char *path = _dyld_get_image_path(i);
        if (!path) continue;
        if (strstr(path, "RIOSSM") != nullptr) continue;
        if (strstr(path, "frida") != nullptr) return false;
        if (strstr(path, "CydiaSubstrate") != nullptr) return false;
        if (strstr(path, "Substrate") != nullptr) return false;
        if (strstr(path, "Dobby") != nullptr) return false;
    }
    return true;
}

void log_and_kill(const char *why) {
    if (g_failed) return;
    g_failed = true;

    // One short line on stderr. The game may use stdout, so write to stderr only.
    fprintf(stderr, "[HS] check failed: %s\n", why ? why : "unknown");

    // Clean exit: no hooks, no crash dump.
    _exit(42);
}

} // namespace

extern "C" void highsecurity_run_checks(bool forged) {
    if (g_failed) return;

    if (forged) {
        log_and_kill("forced debug path");
        return;
    }

    if (!check_image())                 log_and_kill("RIOSSM image missing or broken");
    if (!check_for_other_cheat_images()) log_and_kill("unexpected library loaded");
}

extern "C" bool highsecurity_should_kill() {
    return g_failed;
}

const char *highsecurity_tag() {
    return "highsecurity";
}