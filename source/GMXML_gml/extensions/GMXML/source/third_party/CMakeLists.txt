cmake_minimum_required(VERSION 3.18)

# =============================================================================
# third_party: pugixml 1.16 (MIT), unmodified, in pugixml/ (its download and checksum are in VERSION.txt).
#  - src/native/gmxml_pugi.h sets its options; src/native/gmxml_pugi.cpp compiles it, straight into our library: static libraries
#    (iOS) do not absorb the static libraries they link.
# =============================================================================

add_library(ext_third_party INTERFACE)
# SYSTEM: our strict build must not see warnings from the headers
target_include_directories(ext_third_party SYSTEM INTERFACE "${CMAKE_CURRENT_LIST_DIR}")
