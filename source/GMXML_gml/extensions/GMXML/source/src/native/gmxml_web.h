// HTML5: the game's buffers live outside WebAssembly's memory, and tools/web/bridge.js copies just the bytes named here
#pragma once

#include <cstddef>
#include <cstdint>

#if defined(__EMSCRIPTEN__)
extern "C" void gmx_reading(const void* p, std::uint32_t bytes);
extern "C" void gmx_written(const void* p, std::uint32_t bytes);
extern "C" char* gmx_original(const char* file, const char* bytes, std::uint32_t size, std::uint32_t* textSize); // see bridge.js
inline void webReading(const void* p, std::size_t n)
{
    if (n)
        gmx_reading(p, static_cast<std::uint32_t>(n));
}
inline void webWritten(const void* p, std::size_t n)
{
    if (n)
        gmx_written(p, static_cast<std::uint32_t>(n));
}
#else
inline void webReading(const void*, std::size_t) {}
inline void webWritten(const void*, std::size_t) {}
#endif
