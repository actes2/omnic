#ifndef OMNI_SLICE_H
#define OMNI_SLICE_H

#include <stddef.h>
#include <stdint.h>
#include <stdbool.h>

#define OMNI_SLICE_MAGIC 0x534C49434F4D4EFFULL
#define OMNI_SLICE_FLAG_STR_ELEMS 1u
#define OMNI_SLICE_FLAG_F64_ELEMS 2u

#define OMNI_SLICE_KIND_INT  0u
#define OMNI_SLICE_KIND_STR  1u
#define OMNI_SLICE_KIND_F64  2u
#define OMNI_SLICE_KIND_NULL 3u
#define OMNI_SLICE_KIND_PTR  4u

typedef struct {
    uint64_t magic;
    uint32_t rc;
    uint32_t flags;
    int64_t* data;
    size_t len;
    size_t cap;
    uint8_t* kinds;
} OmniSlice;

static inline bool __omni_is_slice_ptr(const void* ptr) {
    const unsigned char* p = (const unsigned char*)ptr;
#if defined(__linux__) && (defined(__x86_64__) || defined(__aarch64__))
    if (!p || (uintptr_t)p < 0x100000000000ULL || (uintptr_t)p > 0x00007FFFFFFFFFFFULL) return false;
#else
    if (!p || (uintptr_t)p < 4096) return false;
#if UINTPTR_MAX > 0xFFFFFFFFu
    if (((uintptr_t)p >> 48) != 0u) return false;
#endif
#endif
    if ((((uintptr_t)p & 7u) != 0u) || p[0] != 0xFF) return false;
    return ((const OmniSlice*)ptr)->magic == OMNI_SLICE_MAGIC;
}

OmniSlice* __omni_slice_create(size_t initial_cap);
void __omni_slice_append(OmniSlice* slice, int64_t val);
void __omni_slice_append_typed(OmniSlice* slice, int64_t val, int64_t kind);
int64_t __omni_slice_get_kind(OmniSlice* slice, int64_t index);
const char* __omni_slice_elem_type(OmniSlice* slice, int64_t index);
void __omni_slice_print_at(OmniSlice* slice, int64_t index);
int64_t __omni_slice_get(OmniSlice* slice, int64_t index);
void __omni_slice_set(OmniSlice* slice, int64_t index, int64_t val);
size_t __omni_slice_len(OmniSlice* slice);
int64_t __omni_slice_pop(OmniSlice* slice);
OmniSlice* __omni_slice_subslice(OmniSlice* slice, int64_t start, int64_t end, int64_t step, int64_t has_start, int64_t has_end);
int64_t __omni_slice_contains(OmniSlice* slice, int64_t val, int64_t is_str);
void __omni_slice_set_flags(OmniSlice* slice, int64_t flags);
void __omni_slice_print(OmniSlice* slice);
void __omni_slice_destroy(OmniSlice* slice);

#endif // OMNI_SLICE_H
