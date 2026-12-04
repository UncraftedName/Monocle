#pragma once

#include "monocle_config.hpp"

#include <stdint.h>

/*! \class small_prng
\brief From http://burtleburtle.net/bob/rand/smallprng.html, a not awful fast random number source.
*/
class small_prng {
protected:
    uint32_t a;
    uint32_t b;
    uint32_t c;
    uint32_t d;

    static inline uint32_t rot(uint32_t x, uint32_t k) noexcept
    {
        return (((x) << (k)) | ((x) >> (32 - (k))));
    }

public:
    using value_type = uint32_t;

    explicit small_prng(uint32_t seed = 0xdeadbeef) noexcept
    {
        a = 0xf1ea5eed;
        b = c = d = seed;
        for (size_t i = 0; i < 20; ++i)
            (*this)();
    }

    inline uint32_t operator()() noexcept
    {
        uint32_t e = a - rot(b, 27);
        a = b ^ rot(c, 17);
        b = c + d;
        c = d + e;
        d = e + a;
        return d;
    }

    inline bool next_bool()
    {
        return (*this)() & (value_type)1;
    }

    // [a, b)
    int next_int(int low, int high)
    {
        MON_ASSERT(high > low);
        return (*this)() % (value_type)(high - low) + low;
    }

    // [a, b]
    float next_float(float low, float high)
    {
        MON_ASSERT(high > low);
        return (*this)() / static_cast<float>(UINT32_MAX) * (high - low) + low;
    }

    template <typename Container>
    auto& next_elem(const Container& container)
    {
        return container[next_int(0, (uint32_t)container.size())];
    }
};
