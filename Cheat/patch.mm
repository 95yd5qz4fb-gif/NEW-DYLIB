#include "patch.h"
#include <string.h> // strstr/strncmp
#include <mach-o/loader.h>
#include <mach/mach.h>
#include <mach/vm_prot.h>
#include <dlfcn.h>
#include <unistd.h>

extern void monite_trace(const char *tag);

// ---------------------------------------------------------------------------
// Base fix for the prebuilt Bypass/MoniteAPI.a
//
// The archive has its own copy of getAbsoluteAddress/getBaseInfo. getBaseInfo
// takes the FIRST image under the app bundle, which is the FreeFire
// executable, and adds that slide to every offset. The offsets in the client
// are UnityFramework addresses, so the result lands past the end of the
// executable (in malloc memory) and the game crashes when it calls it.
//
// We cannot change the archive. Instead we hide the executable name from
// _dyld_get_image_name, so the archive's getBaseInfo picks UnityFramework.
// ---------------------------------------------------------------------------

typedef const char *(*MoniteImageName)(uint32_t index);

static MoniteImageName g_monite_real_image_name = NULL;

// Hide every image inside the app bundle except UnityFramework, so the
// archive's getBaseInfo picks UnityFramework and not the executable.
static bool monite_is_hidden_image(const char *path) {
    if (!path) return false;
    if (!strstr(path, ".app/")) return false;
    const char tail[] = "/UnityFramework.framework/UnityFramework";
    const size_t tl = sizeof(tail) - 1;
    const size_t len = strlen(path);
    if (len >= tl && strcmp(path + (len - tl), tail) == 0) return false;
    return true;
}

static const char *monite_image_name_hook(uint32_t index) {
    const char *name = g_monite_real_image_name ? g_monite_real_image_name(index) : NULL;
    if (monite_is_hidden_image(name)) return "/usr/lib/monite-hidden";
    return name;
}

// Header and slide of the image that contains this code.
static const struct mach_header_64 *monite_own_header(uintptr_t *slideOut) {
    const uintptr_t self = (uintptr_t)&monite_own_header;
    const uint32_t count = _dyld_image_count();
    for (uint32_t i = 0; i < count; i++) {
        const struct mach_header_64 *mh = (const struct mach_header_64 *)_dyld_get_image_header(i);
        if (!mh || mh->magic != MH_MAGIC_64) continue;
        const uintptr_t slide = (uintptr_t)_dyld_get_image_vmaddr_slide(i);
        const uint8_t *p = (const uint8_t *)mh + sizeof(struct mach_header_64);
        for (uint32_t k = 0; k < mh->ncmds; k++) {
            const struct load_command *lc = (const struct load_command *)p;
            if (lc->cmdsize == 0) break;
            if (lc->cmd == LC_SEGMENT_64) {
                const struct segment_command_64 *sg = (const struct segment_command_64 *)lc;
                if ((sg->initprot & VM_PROT_EXECUTE) &&
                    self >= slide + (uintptr_t)sg->vmaddr &&
                    self < slide + (uintptr_t)sg->vmaddr + (uintptr_t)sg->vmsize) {
                    if (slideOut) *slideOut = slide;
                    return mh;
                }
            }
            p += lc->cmdsize;
        }
    }
    return NULL;
}

// Replace every pointer equal to `from` in the data of this image.
static bool monite_replace_pointer(const void *from, void *to) {
    if (!from) return false;
    uintptr_t slide = 0;
    const struct mach_header_64 *mh = monite_own_header(&slide);
    if (!mh) return false;

    const vm_size_t pageSize = (vm_size_t)getpagesize();
    bool found = false;

    const uint8_t *p = (const uint8_t *)mh + sizeof(struct mach_header_64);
    for (uint32_t i = 0; i < mh->ncmds; i++) {
        const struct load_command *lc = (const struct load_command *)p;
        if (lc->cmdsize == 0) break;
        if (lc->cmd == LC_SEGMENT_64) {
            const struct segment_command_64 *sg = (const struct segment_command_64 *)lc;
            const bool code = (sg->initprot & VM_PROT_EXECUTE) != 0;
            const bool linkedit = strncmp(sg->segname, "__LINKEDIT", 16) == 0;
            if (!code && !linkedit && sg->filesize >= sizeof(uintptr_t)) {
                uintptr_t *words = (uintptr_t *)(slide + (uintptr_t)sg->vmaddr);
                const size_t count = (size_t)(sg->filesize / sizeof(uintptr_t));
                for (size_t k = 0; k < count; k++) {
                    if (words[k] != (uintptr_t)from) continue;
                    uintptr_t page = (uintptr_t)&words[k] & ~(uintptr_t)(pageSize - 1);
                    if (vm_protect(mach_task_self(), (mach_vm_address_t)page, pageSize, false,
                                   VM_PROT_READ | VM_PROT_WRITE | VM_PROT_COPY) != KERN_SUCCESS)
                        continue;
                    words[k] = (uintptr_t)to;
                    found = true;
                }
            }
        }
        p += lc->cmdsize;
    }
    return found;
}

// 0 = not run, 1 = hook installed, 2 = hook failed.
int monite_base_fix_state = 0;

__attribute__((constructor)) static void monite_install_base_fix(void) {
    MoniteImageName real = (MoniteImageName)dlsym(RTLD_DEFAULT, "dyld_get_image_name");
    if (!real) {
        monite_base_fix_state = 2;
        return;
    }
    // Let dyld fill the lazy slot once, then swap the pointer inside our image.
    (void)real(0);
    const bool ok = monite_replace_pointer((const void *)real, (void *)monite_image_name_hook);
    // Only store the real pointer after the scan: the scan would also hit this
    // variable and turn the hook into a one-way recursion.
    g_monite_real_image_name = real;
    monite_base_fix_state = ok ? 1 : 2;
}

bool getType(unsigned int data) {
    int a = data & 0xffff8000;
    int b = a + 0x00008000;
    int c = b & 0xffff7fff;
    return c;
}

void* get_image_header(const char* image_name, intptr_t* slide) {
    uint32_t count = _dyld_image_count();
    for (uint32_t i = 0; i < count; i++) {
        const char* name = _dyld_get_image_name(i);
        if (name && strstr(name, image_name)) {
            if (slide) *slide = _dyld_get_image_vmaddr_slide(i);
            return (void*)_dyld_get_image_header(i);
        }
    }
    return NULL;
}

MemoryFileInfo getBaseInfo(void) {
    MemoryFileInfo _info = {};
    std::string applicationsPath = "/private/var/containers/Bundle/Application";
    for (uint32_t i = 0; i < _dyld_image_count(); i++) {
        const char* name = _dyld_get_image_name(i);
        if (!name) continue;
        std::string fullpath(name);
        if (strncmp(fullpath.c_str(), applicationsPath.c_str(), applicationsPath.size()) == 0) {
            _info.index   = i;
            _info.header  = _dyld_get_image_header(i);
            _info.name    = _dyld_get_image_name(i);
            _info.address = _dyld_get_image_vmaddr_slide(i);
            break;
        }
    }
    return _info;
}

#ifdef __cplusplus
MemoryFileInfo getMemoryFileInfo(const std::string& fileName) {
    MemoryFileInfo _info = {};
    const uint32_t imageCount = _dyld_image_count();
    for (uint32_t i = 0; i < imageCount; i++) {
        const char* name = _dyld_get_image_name(i);
        if (!name) continue;
        std::string fullpath(name);
        if (fullpath.length() < fileName.length()) continue;
        // termina com fileName?
        if (fullpath.compare(fullpath.length() - fileName.length(), fileName.length(), fileName) != 0)
            continue;

        _info.index   = i;
        _info.header  = _dyld_get_image_header(i);
        _info.name    = _dyld_get_image_name(i);
        _info.address = _dyld_get_image_vmaddr_slide(i);
        break;
    }
    return _info;
}
#endif

// Wrapper C (aceita const char*)
MemoryFileInfo getMemoryFileInfoC(const char* fileName) {
#ifdef __cplusplus
    if (fileName && *fileName) {
        return getMemoryFileInfo(std::string(fileName));
    } else {
        // Sem nome → retorna vazio
        MemoryFileInfo empty = {};
        return empty;
    }
#else
    // Se compilado como C puro, devolve vazio
    MemoryFileInfo empty = {};
    (void)fileName;
    return empty;
#endif
}

typedef struct {
    uintptr_t lo;
    uintptr_t hi;
} MoniteExecRange;

// Collect the executable segments of one image (in vmaddr space).
static int monite_exec_ranges(const struct mach_header_64 *mh,
                              MoniteExecRange *out, int maxOut, uintptr_t *textVmaddr) {
    if (!mh || mh->magic != MH_MAGIC_64) return 0;
    const uint8_t *p = (const uint8_t *)mh + sizeof(struct mach_header_64);
    int n = 0;
    if (textVmaddr) *textVmaddr = 0;
    for (uint32_t i = 0; i < mh->ncmds; i++) {
        const struct load_command *lc = (const struct load_command *)p;
        if (lc->cmdsize == 0) break;
        if (lc->cmd == LC_SEGMENT_64) {
            const struct segment_command_64 *sg = (const struct segment_command_64 *)lc;
            if (textVmaddr && *textVmaddr == 0 && strncmp(sg->segname, "__TEXT", 16) == 0)
                *textVmaddr = (uintptr_t)sg->vmaddr;
            if ((sg->initprot & VM_PROT_EXECUTE) && n < maxOut) {
                out[n].lo = (uintptr_t)sg->vmaddr;
                out[n].hi = (uintptr_t)(sg->vmaddr + sg->vmsize);
                n++;
            }
        }
        p += lc->cmdsize;
    }
    return n;
}

// Resolve an offset against one image and keep only addresses that are real code.
// Two base conventions are tried: dyld slide, and mach header load address.
static uintptr_t monite_resolve_in(const char *suffix, uintptr_t address) {
    const uint32_t count = _dyld_image_count();
    const size_t fl = strlen(suffix);
    for (uint32_t i = 0; i < count; i++) {
        const char *name = _dyld_get_image_name(i);
        if (!name) continue;
        const size_t nl = strlen(name);
        if (nl < fl) continue;
        if (strcmp(name + (nl - fl), suffix) != 0) continue;

        const struct mach_header_64 *mh = (const struct mach_header_64 *)_dyld_get_image_header(i);
        if (!mh || mh->magic != MH_MAGIC_64) return 0;

        MoniteExecRange ranges[16];
        uintptr_t textVm = 0;
        const int n = monite_exec_ranges(mh, ranges, 16, &textVm);

        const uintptr_t bases[2] = {
            (uintptr_t)_dyld_get_image_vmaddr_slide(i),
            textVm ? (uintptr_t)mh - textVm : (uintptr_t)mh
        };
        for (int b = 0; b < 2; b++) {
            const uintptr_t addr = bases[b] + address;
            for (int k = 0; k < n; k++) {
                if (addr >= bases[b] + ranges[k].lo && addr < bases[b] + ranges[k].hi)
                    return addr;
            }
        }
        return 0;
    }
    return 0;
}

uintptr_t getAbsoluteAddress(const char* fileName, uintptr_t address) {
    const char *suffix = (fileName && *fileName) ? fileName : "UnityFramework";
    const uintptr_t addr = monite_resolve_in(suffix, address);
    if (addr == 0) {
        static int reported = 0;
        if (reported < 12) {
            reported++;
            monite_trace("offset_null");
        }
    }
    return addr;
}

bool vm(long long offset, unsigned int data) {
    const char* fileName = NULL;
    uintptr_t address = getAbsoluteAddress(fileName, (uintptr_t)offset);
    if (address == 0) return false;

    kern_return_t err;
    mach_port_t port = mach_task_self();

    err = vm_protect(port, (mach_vm_address_t)address, sizeof(data), false,
                     VM_PROT_READ | VM_PROT_WRITE | VM_PROT_COPY);
    if (err != KERN_SUCCESS) return false;

    if (getType(data)) {
        data = CFSwapInt32(data);
        err = vm_write(port, (mach_vm_address_t)address, (vm_offset_t)&data, sizeof(data));
    } else {
        unsigned short v16 = (unsigned short)data;
        v16 = CFSwapInt16(v16);
        err = vm_write(port, (mach_vm_address_t)address, (vm_offset_t)&v16, sizeof(v16));
    }
    if (err != KERN_SUCCESS) return false;

    err = vm_protect(port, (mach_vm_address_t)address, sizeof(data), false,
                     VM_PROT_READ | VM_PROT_EXECUTE);
    if (err != KERN_SUCCESS) return false;

    return true;
}

uint64_t getRealOffset(uint64_t offset) {
    return (uint64_t)getAbsoluteAddress(NULL, (uintptr_t)offset);
}
