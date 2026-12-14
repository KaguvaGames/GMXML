{
  "$GMExtension": "",
  "%Name": "GMXML",
  "androidactivityinject": null,
  "androidclassname": "GMXML",
  "androidcodeinjection": "",
  "androidinject": null,
  "androidmanifestinject": null,
  "androidPermissions": [],
  "androidProps": true,
  "androidsourcedir": "",
  "author": "",
  "classname": "GMXML",
  "copyToTargets": -1,
  "description": "Read, change, search and write XML (pugixml)",
  "exportToGame": true,
  "extensionVersion": "1.0.0",
  "files": [
    {
      "$GMExtensionFile": "v1",
      "%Name": "",
      "constants": [],
      "copyToTargets": -1,
      "filename": "GMXML.ext",
      "final": "xml_shutdown",
      "functions": [
        {
          "$GMExtensionFunction": "",
          "%Name": "xml_get_version",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__xml_get_version",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "xml_get_version",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "xml_is_ready",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__xml_is_ready",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "xml_is_ready",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "xml_last_error_code",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__xml_last_error_code",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "xml_last_error_code",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "xml_last_error",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__xml_last_error",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "xml_last_error",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "xml_error_line",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__xml_error_line",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "xml_error_line",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "xml_error_column",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__xml_error_column",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "xml_error_column",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "xml_set_limits",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} max_depth\n@param {Real} max_megabytes\n@returns {Real}",
          "externalName": "__EXT_NATIVE__xml_set_limits",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "xml_set_limits",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__xml_get_info",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__xml_get_info",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__xml_get_info",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "xml_shutdown",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__xml_shutdown",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "xml_shutdown",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__xml_fail",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} code\n@param {String} message\n@returns {Real}",
          "externalName": "__EXT_NATIVE____xml_fail",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__xml_fail",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____xml_take",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____xml_take",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____xml_take",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__xml_take_string",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE____xml_take_string",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__xml_take_string",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "xml_number_to_string",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} value\n@returns {String}",
          "externalName": "__EXT_NATIVE__xml_number_to_string",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "xml_number_to_string",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__xml_create",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE____xml_create",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__xml_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__xml_load_string",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {String} text\n@param {Real} flags\n@returns {Real}",
          "externalName": "__EXT_NATIVE____xml_load_string",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__xml_load_string",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____xml_load_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____xml_load_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____xml_load_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "xml_clone",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} document\n@returns {Real}",
          "externalName": "__EXT_NATIVE__xml_clone",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "xml_clone",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "xml_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} handle\n@returns {Real}",
          "externalName": "__EXT_NATIVE__xml_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "xml_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "xml_exists",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} handle\n@returns {Real}",
          "externalName": "__EXT_NATIVE__xml_exists",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "xml_exists",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__xml_save",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            1
          ],
          "documentation": "@param {Real} node\n@param {Real} format\n@param {Real} encoding\n@param {String} indent\n@returns {Real}",
          "externalName": "__EXT_NATIVE____xml_save",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__xml_save",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "xml_get_type",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} node\n@returns {Real}",
          "externalName": "__EXT_NATIVE__xml_get_type",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "xml_get_type",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "xml_get_name",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} node\n@returns {String}",
          "externalName": "__EXT_NATIVE__xml_get_name",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "xml_get_name",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "xml_get_value",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} node\n@returns {String}",
          "externalName": "__EXT_NATIVE__xml_get_value",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "xml_get_value",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__xml_has_text",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} node\n@returns {Real}",
          "externalName": "__EXT_NATIVE____xml_has_text",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__xml_has_text",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__xml_get_text",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} node\n@returns {String}",
          "externalName": "__EXT_NATIVE____xml_get_text",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__xml_get_text",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "xml_get_all_text",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} node\n@returns {String}",
          "externalName": "__EXT_NATIVE__xml_get_all_text",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "xml_get_all_text",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__xml_get_number",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} node\n@param {Real} fallback\n@returns {Real}",
          "externalName": "__EXT_NATIVE____xml_get_number",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__xml_get_number",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__xml_get_bool",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} node\n@param {Real} fallback\n@returns {Real}",
          "externalName": "__EXT_NATIVE____xml_get_bool",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__xml_get_bool",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "xml_get_path",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} node\n@returns {String}",
          "externalName": "__EXT_NATIVE__xml_get_path",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "xml_get_path",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "xml_get_line",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} node\n@returns {Real}",
          "externalName": "__EXT_NATIVE__xml_get_line",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "xml_get_line",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "xml_get_depth",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} node\n@returns {Real}",
          "externalName": "__EXT_NATIVE__xml_get_depth",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "xml_get_depth",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "xml_root",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} node\n@returns {Real}",
          "externalName": "__EXT_NATIVE__xml_root",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "xml_root",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "xml_document",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} node\n@returns {Real}",
          "externalName": "__EXT_NATIVE__xml_document",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "xml_document",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "xml_parent",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} node\n@returns {Real}",
          "externalName": "__EXT_NATIVE__xml_parent",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "xml_parent",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__xml_first_child",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} node\n@param {String} name\n@returns {Real}",
          "externalName": "__EXT_NATIVE____xml_first_child",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__xml_first_child",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__xml_last_child",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} node\n@param {String} name\n@returns {Real}",
          "externalName": "__EXT_NATIVE____xml_last_child",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__xml_last_child",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__xml_next",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} node\n@param {String} name\n@returns {Real}",
          "externalName": "__EXT_NATIVE____xml_next",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__xml_next",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__xml_previous",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} node\n@param {String} name\n@returns {Real}",
          "externalName": "__EXT_NATIVE____xml_previous",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__xml_previous",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__xml_child",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} node\n@param {String} name\n@param {Real} index\n@returns {Real}",
          "externalName": "__EXT_NATIVE____xml_child",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__xml_child",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__xml_child_count",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} node\n@param {String} name\n@returns {Real}",
          "externalName": "__EXT_NATIVE____xml_child_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__xml_child_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "xml_first_node",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} node\n@returns {Real}",
          "externalName": "__EXT_NATIVE__xml_first_node",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "xml_first_node",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "xml_last_node",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} node\n@returns {Real}",
          "externalName": "__EXT_NATIVE__xml_last_node",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "xml_last_node",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "xml_next_node",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} node\n@returns {Real}",
          "externalName": "__EXT_NATIVE__xml_next_node",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "xml_next_node",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "xml_previous_node",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} node\n@returns {Real}",
          "externalName": "__EXT_NATIVE__xml_previous_node",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "xml_previous_node",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__xml_collect",
          "argCount": 3,
          "args": [
            2,
            2,
            1
          ],
          "documentation": "@param {Real} node\n@param {Real} what\n@param {String} name\n@returns {Real}",
          "externalName": "__EXT_NATIVE____xml_collect",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__xml_collect",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "xml_attribute_exists",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} node\n@param {String} name\n@returns {Real}",
          "externalName": "__EXT_NATIVE__xml_attribute_exists",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "xml_attribute_exists",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "xml_attribute_count",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} node\n@returns {Real}",
          "externalName": "__EXT_NATIVE__xml_attribute_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "xml_attribute_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "xml_attribute_first",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} node\n@returns {Real}",
          "externalName": "__EXT_NATIVE__xml_attribute_first",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "xml_attribute_first",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "xml_attribute_find",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} node\n@param {String} name\n@returns {Real}",
          "externalName": "__EXT_NATIVE__xml_attribute_find",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "xml_attribute_find",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__xml_attribute_get",
          "argCount": 3,
          "args": [
            2,
            1,
            1
          ],
          "documentation": "@param {Real} node\n@param {String} name\n@param {String} fallback\n@returns {String}",
          "externalName": "__EXT_NATIVE____xml_attribute_get",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__xml_attribute_get",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__xml_attribute_get_number",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} node\n@param {String} name\n@param {Real} fallback\n@returns {Real}",
          "externalName": "__EXT_NATIVE____xml_attribute_get_number",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__xml_attribute_get_number",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__xml_attribute_get_bool",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} node\n@param {String} name\n@param {Real} fallback\n@returns {Real}",
          "externalName": "__EXT_NATIVE____xml_attribute_get_bool",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__xml_attribute_get_bool",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__xml_attribute_set",
          "argCount": 3,
          "args": [
            2,
            1,
            1
          ],
          "documentation": "@param {Real} node\n@param {String} name\n@param {String} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE____xml_attribute_set",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__xml_attribute_set",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "xml_attribute_remove",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} node\n@param {String} name\n@returns {Real}",
          "externalName": "__EXT_NATIVE__xml_attribute_remove",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "xml_attribute_remove",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "xml_attribute_clear",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} node\n@returns {Real}",
          "externalName": "__EXT_NATIVE__xml_attribute_clear",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "xml_attribute_clear",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "xml_set_name",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} node\n@param {String} name\n@returns {Real}",
          "externalName": "__EXT_NATIVE__xml_set_name",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "xml_set_name",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__xml_set_value",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} node\n@param {String} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE____xml_set_value",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__xml_set_value",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__xml_set_text",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} node\n@param {String} text\n@returns {Real}",
          "externalName": "__EXT_NATIVE____xml_set_text",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__xml_set_text",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__xml_add",
          "argCount": 4,
          "args": [
            2,
            2,
            1,
            2
          ],
          "documentation": "@param {Real} parent\n@param {Real} type\n@param {String} text\n@param {Real} before\n@returns {Real}",
          "externalName": "__EXT_NATIVE____xml_add",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__xml_add",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__xml_add_xml",
          "argCount": 4,
          "args": [
            2,
            1,
            2,
            2
          ],
          "documentation": "@param {Real} parent\n@param {String} text\n@param {Real} flags\n@param {Real} before\n@returns {Real}",
          "externalName": "__EXT_NATIVE____xml_add_xml",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__xml_add_xml",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__xml_copy",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} node\n@param {Real} parent\n@param {Real} before\n@returns {Real}",
          "externalName": "__EXT_NATIVE____xml_copy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__xml_copy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__xml_move",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} node\n@param {Real} parent\n@param {Real} before\n@returns {Real}",
          "externalName": "__EXT_NATIVE____xml_move",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__xml_move",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "xml_remove",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} node\n@returns {Real}",
          "externalName": "__EXT_NATIVE__xml_remove",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "xml_remove",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "xml_clear",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} node\n@returns {Real}",
          "externalName": "__EXT_NATIVE__xml_clear",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "xml_clear",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__xml_query_create",
          "argCount": 1,
          "args": [
            1
          ],
          "documentation": "@param {String} xpath\n@returns {Real}",
          "externalName": "__EXT_NATIVE____xml_query_create",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__xml_query_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__xml_query_adhoc",
          "argCount": 1,
          "args": [
            1
          ],
          "documentation": "@param {String} xpath\n@returns {Real}",
          "externalName": "__EXT_NATIVE____xml_query_adhoc",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__xml_query_adhoc",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__xml_query_set_string",
          "argCount": 3,
          "args": [
            2,
            1,
            1
          ],
          "documentation": "@param {Real} query\n@param {String} name\n@param {String} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE____xml_query_set_string",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__xml_query_set_string",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__xml_query_set_number",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} query\n@param {String} name\n@param {Real} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE____xml_query_set_number",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__xml_query_set_number",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__xml_query_set_bool",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} query\n@param {String} name\n@param {Real} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE____xml_query_set_bool",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__xml_query_set_bool",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____xml_query_set_nodes",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____xml_query_set_nodes",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____xml_query_set_nodes",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__xml_select",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} query\n@param {Real} node\n@returns {Real}",
          "externalName": "__EXT_NATIVE____xml_select",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__xml_select",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__xml_select_first",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} query\n@param {Real} node\n@returns {Real}",
          "externalName": "__EXT_NATIVE____xml_select_first",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__xml_select_first",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__xml_query_type",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} query\n@returns {Real}",
          "externalName": "__EXT_NATIVE____xml_query_type",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__xml_query_type",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__xml_evaluate_number",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} query\n@param {Real} node\n@returns {Real}",
          "externalName": "__EXT_NATIVE____xml_evaluate_number",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__xml_evaluate_number",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__xml_evaluate_string",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} query\n@param {Real} node\n@returns {String}",
          "externalName": "__EXT_NATIVE____xml_evaluate_string",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__xml_evaluate_string",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__xml_evaluate_bool",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} query\n@param {Real} node\n@returns {Real}",
          "externalName": "__EXT_NATIVE____xml_evaluate_bool",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__xml_evaluate_bool",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____xml_to_json",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____xml_to_json",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____xml_to_json",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMXML_queue_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMXML_queue_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMXML_queue_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        }
      ],
      "init": "",
      "kind": 4,
      "name": "",
      "origname": "",
      "ProxyFiles": [
        {
          "$GMProxyFile": "",
          "%Name": "GMXML.js",
          "name": "GMXML.js",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 5
        },
        {
          "$GMProxyFile": "",
          "%Name": "GMXML.dll",
          "name": "GMXML.dll",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 6
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMXML.dylib",
          "name": "libGMXML.dylib",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 1
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMXML.so",
          "name": "libGMXML.so",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 7
        }
      ],
      "resourceType": "GMExtensionFile",
      "resourceVersion": "2.0",
      "uncompress": false,
      "usesRunnerInterface": false
    }
  ],
  "gradleinject": null,
  "hasConvertedCodeInjection": true,
  "helpfile": "",
  "HTML5CodeInjection": "",
  "html5Props": false,
  "IncludedResources": [],
  "installdir": "",
  "iosCocoaPodDependencies": "",
  "iosCocoaPods": "",
  "ioscodeinjection": "",
  "iosdelegatename": "",
  "iosplistinject": "",
  "iosProps": true,
  "iosSystemFrameworkEntries": [],
  "iosThirdPartyFrameworkEntries": [
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "GMXML.xcframework",
      "embed": 0,
      "name": "GMXML.xcframework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    }
  ],
  "license": "Zlib",
  "maccompilerflags": "",
  "maclinkerflags": "-ObjC",
  "macsourcedir": "",
  "name": "GMXML",
  "options": [],
  "optionsFile": "options.json",
  "packageId": "",
  "parent": {
    "name": "GMXML",
    "path": "folders/GMXML.yy"
  },
  "productId": "",
  "resourceType": "GMExtension",
  "resourceVersion": "2.0",
  "sourcedir": "",
  "supportedTargets": -1,
  "tvosclassname": null,
  "tvosCocoaPodDependencies": "",
  "tvosCocoaPods": "",
  "tvoscodeinjection": "",
  "tvosdelegatename": null,
  "tvosmaccompilerflags": "",
  "tvosmaclinkerflags": "",
  "tvosplistinject": null,
  "tvosProps": false,
  "tvosSystemFrameworkEntries": [],
  "tvosThirdPartyFrameworkEntries": []
}