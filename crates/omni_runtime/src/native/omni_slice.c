#include "omni_slice.h"
#include "omni_map.h"
#include "omni_chan.h"
#include "omni_value.h"
#include <stdlib.h>
#include <string.h>
#include <stdio.h>

OmniSlice* __omni_slice_create(size_t initial_cap) {
    if (initial_cap == 0) {
        initial_cap = 4;
    }

    OmniSlice* slice = (OmniSlice*)malloc(sizeof(OmniSlice));
    if (!slice) return NULL;

    slice->data = (int64_t*)malloc(initial_cap * sizeof(int64_t));
    if (!slice->data) {
        free(slice);
        return NULL;
    }
    slice->kinds = (uint8_t*)calloc(initial_cap, sizeof(uint8_t));
    if (!slice->kinds) {
        free(slice->data);
        free(slice);
        return NULL;
    }

    slice->magic = OMNI_SLICE_MAGIC;
    slice->rc = 1;
    slice->flags = 0;
    slice->len = 0;
    slice->cap = initial_cap;
    __omni_reg_track(slice, 2);
    return slice;
}

void __omni_slice_append_typed(OmniSlice* slice, int64_t val, int64_t kind) {
    if (!__omni_is_slice_ptr(slice)) return;

    if (slice->len >= slice->cap) {
        size_t new_cap = slice->cap * 2;
        if (new_cap < 4) new_cap = 4;
        int64_t* new_data = (int64_t*)realloc(slice->data, new_cap * sizeof(int64_t));
        if (!new_data) return;
        slice->data = new_data;
        uint8_t* new_kinds = (uint8_t*)realloc(slice->kinds, new_cap * sizeof(uint8_t));
        if (!new_kinds) return;
        slice->kinds = new_kinds;
        slice->cap = new_cap;
    }

    slice->data[slice->len] = val;
    if (slice->kinds) {
        slice->kinds[slice->len] = (uint8_t)(kind & 0xFF);
    }
    slice->len++;
}

void __omni_slice_append(OmniSlice* slice, int64_t val) {
    if (!__omni_is_slice_ptr(slice)) return;
    int64_t kind = OMNI_SLICE_KIND_INT;
    if ((slice->flags & OMNI_SLICE_FLAG_STR_ELEMS) != 0u) {
        kind = OMNI_SLICE_KIND_STR;
    } else if ((slice->flags & OMNI_SLICE_FLAG_F64_ELEMS) != 0u) {
        kind = OMNI_SLICE_KIND_F64;
    }
    __omni_slice_append_typed(slice, val, kind);
}

int64_t __omni_slice_get_kind(OmniSlice* slice, int64_t index) {
    if (!__omni_is_slice_ptr(slice) || !slice->kinds) return OMNI_SLICE_KIND_INT;
    if (index < 0) index += (int64_t)slice->len;
    if (index < 0 || (size_t)index >= slice->len) return OMNI_SLICE_KIND_NULL;
    return (int64_t)slice->kinds[index];
}

const char* __omni_slice_elem_type(OmniSlice* slice, int64_t index) {
    if (!__omni_is_slice_ptr(slice)) return "NoneType";
    if (index < 0) index += (int64_t)slice->len;
    if (index < 0 || (size_t)index >= slice->len) return "NoneType";
    uint8_t k = slice->kinds ? slice->kinds[index] : OMNI_SLICE_KIND_INT;
    if (k == OMNI_SLICE_KIND_STR) return "str";
    if (k == OMNI_SLICE_KIND_F64) return "float";
    if (k == OMNI_SLICE_KIND_NULL) return "NoneType";
    if (k == OMNI_SLICE_KIND_PTR) {
        const void* p = (const void*)(uintptr_t)slice->data[index];
        if (__omni_is_slice_ptr(p)) return "list";
        if (__omni_is_map_ptr(p)) return "dict";
        return "object";
    }
    const void* maybe_p = (const void*)(uintptr_t)slice->data[index];
    if (__omni_is_slice_ptr(maybe_p)) return "list";
    if (__omni_is_map_ptr(maybe_p)) return "dict";
    return "int";
}

int64_t __omni_slice_get(OmniSlice* slice, int64_t index) {
    if (!slice || (uintptr_t)slice < 4096) {
        return 0;
    }
#if UINTPTR_MAX > 0xFFFFFFFFu
    if (((uintptr_t)slice >> 48) != 0u) {
        return 0;
    }
#endif
    if (!__omni_is_slice_ptr(slice)) {
        if (__omni_is_map_ptr(slice)) {
            if (__omni_ptr_kind((const void*)(uintptr_t)index) == 6) {
                return __omni_map_get((OmniMap*)slice, (const char*)(uintptr_t)index);
            }
            return __omni_map_get_int((OmniMap*)slice, index);
        }
        if (__omni_is_chan_ptr(slice)) {
            return 0;
        }
        // Polymorphic string-as-array fallback when untyped `i8*` C string reaches `slice_get`
        return (int64_t)(uintptr_t)__omni_str_char_at((const char*)slice, index);
    }
    if (index < 0) {
        index += (int64_t)slice->len;
    }
    if (index < 0 || (size_t)index >= slice->len) {
        return 0;
    }
    return slice->data[index];
}

void __omni_slice_set(OmniSlice* slice, int64_t index, int64_t val) {
    if (!__omni_is_slice_ptr(slice)) {
        return;
    }
    if (index < 0) {
        index += (int64_t)slice->len;
    }
    if (index < 0 || (size_t)index >= slice->len) {
        return;
    }
    slice->data[index] = val;
}

size_t __omni_slice_len(OmniSlice* slice) {
    const unsigned char* p = (const unsigned char*)slice;
    if (!p || (uintptr_t)p < 4096) return 0;
#if UINTPTR_MAX > 0xFFFFFFFFu
    if (((uintptr_t)p >> 48) != 0u) return 0;
#endif
    if (p[0] == 0) return 0;
    if (__omni_is_slice_ptr(slice)) {
        return slice->len;
    }
    if (__omni_is_map_ptr(slice)) {
        return __omni_map_len((OmniMap*)slice);
    }
    if (__omni_is_chan_ptr(slice)) {
        return __omni_chan_len((OmniChan*)slice);
    }
    // Polymorphic string-as-array fallback when untyped `i8*` C string reaches `len(x)`
    return (size_t)__omni_str_len((const char*)slice);
}

int64_t __omni_slice_pop(OmniSlice* slice) {
    if (!__omni_is_slice_ptr(slice) || slice->len == 0) return 0;
    slice->len--;
    return slice->data[slice->len];
}

OmniSlice* __omni_slice_subslice(
    OmniSlice* slice,
    int64_t start,
    int64_t end,
    int64_t step,
    int64_t has_start,
    int64_t has_end
) {
    if (step == 0) step = 1;
    if (!__omni_is_slice_ptr(slice)) {
        if (__omni_ptr_kind((const void*)slice) == 6) {
            char* s_sub = __omni_str_slice_step((const char*)slice, start, end, step, has_start, has_end);
            __omni_c_return_ptr(s_sub);
            return (OmniSlice*)s_sub;
        }
        OmniSlice* empty = __omni_slice_create(4);
        __omni_c_return_ptr(empty);
        return empty;
    }
    int64_t n = (int64_t)slice->len;
    int64_t s, e;
    if (step > 0) {
        s = has_start ? start : 0;
        e = has_end ? end : n;
        if (s < 0) s += n;
        if (s < 0) s = 0;
        if (s > n) s = n;
        if (e < 0) e += n;
        if (e < 0) e = 0;
        if (e > n) e = n;
        size_t cap = (e > s) ? (size_t)((e - s + step - 1) / step) : 4;
        OmniSlice* out = __omni_slice_create(cap < 4 ? 4 : cap);
        if (out) out->flags = slice->flags;
        for (int64_t i = s; i < e; i += step) {
            int64_t k = slice->kinds ? (int64_t)slice->kinds[i] : OMNI_SLICE_KIND_INT;
            __omni_slice_append_typed(out, slice->data[i], k);
        }
        __omni_c_return_ptr(out);
        return out;
    } else {
        s = has_start ? start : (n - 1);
        e = has_end ? end : -1;
        if (has_start) {
            if (s < 0) s += n;
            if (s < -1) s = -1;
            if (s >= n) s = n - 1;
        }
        if (has_end) {
            if (e < 0) e += n;
            if (e < -1) e = -1;
            if (e >= n) e = n - 1;
        }
        OmniSlice* out = __omni_slice_create(n > 4 ? (size_t)n : 4);
        if (out) out->flags = slice->flags;
        for (int64_t i = s; i > e; i += step) {
            if (i >= 0 && i < n) {
                int64_t k = slice->kinds ? (int64_t)slice->kinds[i] : OMNI_SLICE_KIND_INT;
                __omni_slice_append_typed(out, slice->data[i], k);
            }
        }
        __omni_c_return_ptr(out);
        return out;
    }
}

int64_t __omni_slice_contains(OmniSlice* slice, int64_t val, int64_t is_str) {
    if (!slice || (uintptr_t)slice < 4096) return 0;
#if UINTPTR_MAX > 0xFFFFFFFFu
    if (((uintptr_t)slice >> 48) != 0u) return 0;
#endif
    if (__omni_is_map_ptr(slice)) {
        if (is_str) {
            return __omni_map_contains((OmniMap*)slice, (const char*)(uintptr_t)val) ? 1 : 0;
        }
        if ((uintptr_t)val >= 4096
#if UINTPTR_MAX > 0xFFFFFFFFu
            && ((uintptr_t)val >> 48) == 0u
#endif
        ) {
            if (__omni_map_contains((OmniMap*)slice, (const char*)(uintptr_t)val)) return 1;
        }
        return __omni_map_contains_int((OmniMap*)slice, val) ? 1 : 0;
    }
    if (!__omni_is_slice_ptr(slice)) {
        if (is_str && val != 0 && (uintptr_t)val >= 4096) {
            return __omni_str_contains((const char*)slice, (const char*)(uintptr_t)val);
        }
        return 0;
    }
    int val_is_cstr = (!is_str && val != 0 && (uintptr_t)val >= 4096
        && __omni_ptr_kind((void*)(uintptr_t)val) == 6);
    for (size_t i = 0; i < slice->len; i++) {
        int elem_is_str = is_str || (val_is_cstr && (
            (slice->kinds && slice->kinds[i] == OMNI_SLICE_KIND_STR)
            || (slice->flags & OMNI_SLICE_FLAG_STR_ELEMS)
            || (__omni_ptr_kind((void*)(uintptr_t)slice->data[i]) == 6)
        ));
        if (elem_is_str) {
            const char* elem_s = (const char*)(uintptr_t)slice->data[i];
            const char* target_s = (const char*)(uintptr_t)val;
            if (elem_s == target_s) return 1;
            if (elem_s && (uintptr_t)elem_s >= 4096 && target_s && (uintptr_t)target_s >= 4096) {
                if (strcmp(elem_s, target_s) == 0) return 1;
            }
        } else if (slice->data[i] == val) {
            return 1;
        }
    }
    return 0;
}

void __omni_slice_set_flags(OmniSlice* slice, int64_t flags) {
    if (!__omni_is_slice_ptr(slice)) return;
    slice->flags |= (uint32_t)flags;
    if (slice->kinds) {
        uint8_t k = OMNI_SLICE_KIND_INT;
        if ((flags & OMNI_SLICE_FLAG_STR_ELEMS) != 0) k = OMNI_SLICE_KIND_STR;
        else if ((flags & OMNI_SLICE_FLAG_F64_ELEMS) != 0) k = OMNI_SLICE_KIND_F64;
        if (k != OMNI_SLICE_KIND_INT) {
            for (size_t i = 0; i < slice->len; i++) {
                if (slice->kinds[i] == OMNI_SLICE_KIND_INT) {
                    slice->kinds[i] = k;
                }
            }
        }
    }
}

void __omni_slice_print_at(OmniSlice* slice, int64_t index) {
    if (!__omni_is_slice_ptr(slice)) {
        printf("null\n");
        return;
    }
    if (index < 0) index += (int64_t)slice->len;
    if (index < 0 || (size_t)index >= slice->len) {
        printf("null\n");
        return;
    }
    uint8_t k = slice->kinds ? slice->kinds[index] : OMNI_SLICE_KIND_INT;
    int64_t v = slice->data[index];
    if (k == OMNI_SLICE_KIND_NULL) {
        printf("null\n");
    } else if (k == OMNI_SLICE_KIND_STR) {
        const char* es = (const char*)(uintptr_t)v;
        if (es && (uintptr_t)es >= 4096) {
            printf("%s\n", es);
        } else {
            printf("null\n");
        }
    } else if (k == OMNI_SLICE_KIND_F64) {
        double dv = 0.0;
        memcpy(&dv, &v, sizeof(double));
        printf("%.12g\n", dv);
    } else if (k == OMNI_SLICE_KIND_PTR) {
        const void* p = (const void*)(uintptr_t)v;
        if (__omni_is_slice_ptr(p)) {
            __omni_slice_print((OmniSlice*)p);
        } else if (__omni_is_map_ptr(p)) {
            __omni_map_print((OmniMap*)p);
        } else if (p && (uintptr_t)p >= 4096) {
            printf("%s\n", (const char*)p);
        } else {
            printf("null\n");
        }
    } else {
        printf("%lld\n", (long long)v);
    }
}

static inline int omni_slice_is_plausible_str_ptr(uintptr_t v) {
#if defined(__linux__) && (defined(__x86_64__) || defined(__aarch64__))
    return v >= 0x100000000000ULL && v <= 0x00007FFFFFFFFFFFULL;
#else
    return v >= 0x100000ULL;
#endif
}

static void omni_slice_print_inline(OmniSlice* slice, int depth) {
    if (!__omni_is_slice_ptr(slice)) {
        printf("[]");
        return;
    }
    if (depth > 16) {
        printf("[...]");
        return;
    }
    printf("[");
    for (size_t i = 0; i < slice->len; i++) {
        if (i > 0) printf(", ");
        uint8_t k = slice->kinds ? slice->kinds[i] : (
            (slice->flags & OMNI_SLICE_FLAG_STR_ELEMS) != 0u ? OMNI_SLICE_KIND_STR :
            ((slice->flags & OMNI_SLICE_FLAG_F64_ELEMS) != 0u ? OMNI_SLICE_KIND_F64 : OMNI_SLICE_KIND_INT)
        );
        if (k == OMNI_SLICE_KIND_NULL) {
            printf("null");
        } else if (k == OMNI_SLICE_KIND_STR) {
            const char* es = (const char*)(uintptr_t)slice->data[i];
            if (es && omni_slice_is_plausible_str_ptr((uintptr_t)es)) {
                printf("\"%s\"", es);
            } else {
                printf("%lld", (long long)slice->data[i]);
            }
        } else if (k == OMNI_SLICE_KIND_F64) {
            double dv = 0.0;
            memcpy(&dv, &slice->data[i], sizeof(double));
            printf("%.12g", dv);
        } else if (k == OMNI_SLICE_KIND_PTR) {
            const void* p = (const void*)(uintptr_t)slice->data[i];
            if (__omni_is_slice_ptr(p)) {
                omni_slice_print_inline((OmniSlice*)p, depth + 1);
            } else if (p && omni_slice_is_plausible_str_ptr((uintptr_t)p) && !__omni_is_map_ptr(p)) {
                printf("\"%s\"", (const char*)p);
            } else if (p) {
                printf("%lld", (long long)slice->data[i]);
            } else {
                printf("null");
            }
        } else {
            const void* maybe_p = (const void*)(uintptr_t)slice->data[i];
            if (__omni_is_slice_ptr(maybe_p)) {
                omni_slice_print_inline((OmniSlice*)maybe_p, depth + 1);
            } else {
                printf("%lld", (long long)slice->data[i]);
            }
        }
    }
    printf("]");
}

void __omni_slice_print(OmniSlice* slice) {
    if (!__omni_is_slice_ptr(slice)) {
        if (slice && omni_slice_is_plausible_str_ptr((uintptr_t)slice)) {
            printf("%s\n", (const char*)slice);
            return;
        }
        printf("[]\n");
        return;
    }
    omni_slice_print_inline(slice, 0);
    printf("\n");
}

void __omni_slice_destroy(OmniSlice* slice) {
    if (!__omni_is_slice_ptr(slice)) return;
    uint32_t cur = __atomic_load_n(&slice->rc, __ATOMIC_ACQUIRE);
    if (cur == 0xFFFFFFFFu) return;
    if (__atomic_sub_fetch(&slice->rc, 1u, __ATOMIC_ACQ_REL) > 0u) {
        return;
    }
    slice->magic = 0;
    __omni_reg_untrack(slice);
    if (slice->data) {
        free(slice->data);
        slice->data = NULL;
    }
    if (slice->kinds) {
        free(slice->kinds);
        slice->kinds = NULL;
    }
    free(slice);
}

OmniSlice* __omni_slice_copy(OmniSlice* src) {
    size_t cap = (__omni_is_slice_ptr(src) && src->len > 4) ? src->len : 4;
    OmniSlice* dst = __omni_slice_create(cap);
    if (__omni_is_slice_ptr(src)) {
        for (size_t i = 0; i < src->len; i++) {
            uint8_t k = src->kinds ? src->kinds[i] : OMNI_SLICE_KIND_INT;
            __omni_slice_append_typed(dst, src->data[i], (int64_t)k);
        }
    }
    return dst;
}

void __omni_slice_extend(OmniSlice* dst, OmniSlice* src) {
    if (!__omni_is_slice_ptr(dst) || !__omni_is_slice_ptr(src)) return;
    size_t n = src->len;
    for (size_t i = 0; i < n; i++) {
        uint8_t k = src->kinds ? src->kinds[i] : OMNI_SLICE_KIND_INT;
        __omni_slice_append_typed(dst, src->data[i], (int64_t)k);
    }
}

OmniSlice* __omni_pairs_keys(OmniSlice* pairs) {
    OmniSlice* out = __omni_slice_create(4);
    if (!__omni_is_slice_ptr(pairs)) return out;
    for (size_t i = 0; i < pairs->len; i++) {
        OmniSlice* pair = (OmniSlice*)(uintptr_t)pairs->data[i];
        if (__omni_is_slice_ptr(pair) && pair->len >= 1) {
            uint8_t k = pair->kinds ? pair->kinds[0] : OMNI_SLICE_KIND_INT;
            __omni_slice_append_typed(out, pair->data[0], (int64_t)k);
        }
    }
    return out;
}

OmniSlice* __omni_pairs_vals(OmniSlice* pairs) {
    OmniSlice* out = __omni_slice_create(4);
    if (!__omni_is_slice_ptr(pairs)) return out;
    for (size_t i = 0; i < pairs->len; i++) {
        OmniSlice* pair = (OmniSlice*)(uintptr_t)pairs->data[i];
        if (__omni_is_slice_ptr(pair) && pair->len >= 2) {
            uint8_t k = pair->kinds ? pair->kinds[1] : OMNI_SLICE_KIND_INT;
            __omni_slice_append_typed(out, pair->data[1], (int64_t)k);
        }
    }
    return out;
}

extern OmniMap* __omni_map_create(size_t capacity);
extern OmniMap* __omni_map_copy(OmniMap* src);
extern void __omni_map_set_typed(OmniMap* map, const char* key, int64_t val, int64_t kind);
extern void __omni_map_set_int_typed(OmniMap* map, int64_t key, int64_t val, int64_t kind);

OmniMap* __omni_dict_from_pairs(void* src) {
    if (__omni_is_map_ptr(src)) {
        return __omni_map_copy((OmniMap*)src);
    }
    OmniMap* m = __omni_map_create(8);
    if (!__omni_is_slice_ptr(src)) return m;
    OmniSlice* pairs = (OmniSlice*)src;
    for (size_t i = 0; i < pairs->len; i++) {
        OmniSlice* pair = (OmniSlice*)(uintptr_t)pairs->data[i];
        if (__omni_is_slice_ptr(pair) && pair->len >= 2) {
            int64_t k = pair->data[0];
            int64_t v = pair->data[1];
            int64_t vk = (__omni_ptr_kind((void*)(uintptr_t)v) == 6) ? 1 : 0;
            if (__omni_ptr_kind((void*)(uintptr_t)k) == 6) {
                __omni_map_set_typed(m, (const char*)(uintptr_t)k, v, vk);
            } else {
                __omni_map_set_int_typed(m, k, v, vk);
            }
        }
    }
    return m;
}
