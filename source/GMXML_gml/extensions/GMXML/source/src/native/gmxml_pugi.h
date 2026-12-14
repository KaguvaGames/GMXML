// pugixml with this extension's settings. Always include this, never pugixml.hpp.
#pragma once

#define PUGIXML_NO_EXCEPTIONS            // the WebAssembly build has none: one way of handling errors everywhere
#define PUGIXML_XPATH_DEPTH_LIMIT 256    // brackets inside brackets in a query: the parser of queries is recursive
#define pugi gmxml_pugixml               // another extension's pugixml can't clash with ours in one iOS app

#include "pugixml/src/pugixml.hpp"
