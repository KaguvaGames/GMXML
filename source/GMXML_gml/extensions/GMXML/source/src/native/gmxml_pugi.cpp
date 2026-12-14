// Compiles pugixml into this library, without changes to its files
#include "gmxml_pugi.h"

#if defined(_MSC_VER)
#pragma warning(push, 0)
#pragma warning(disable : 4702)
#elif defined(__clang__)
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wpragmas"
#pragma clang diagnostic ignored "-Wunknown-warning-option"
#pragma clang diagnostic ignored "-Wzero-as-null-pointer-constant"
#endif

#include "pugixml/src/pugixml.cpp"

#if defined(_MSC_VER)
#pragma warning(pop)
#elif defined(__clang__)
#pragma clang diagnostic pop
#endif
