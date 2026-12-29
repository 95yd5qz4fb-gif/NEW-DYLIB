#include "patch.h"
#include <string.h> // strstr/strncmp
#include <mach-o/loader.h>
#include <mach/mach.h>
#include <mach/vm_prot.h>
#include <dlfcn.h>
#include <unistd.h>

extern void monite_trace(const char *tag);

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
