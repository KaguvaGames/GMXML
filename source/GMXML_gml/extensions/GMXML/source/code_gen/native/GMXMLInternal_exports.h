// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include "core/GMExtUtils.h"

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMXML_queue_buffer(char* __arg_buffer, double __arg_buffer_length);

GMEXPORT char* __EXT_NATIVE__xml_get_version();
GMEXPORT double __EXT_NATIVE__xml_is_ready();
GMEXPORT double __EXT_NATIVE__xml_last_error_code();
GMEXPORT char* __EXT_NATIVE__xml_last_error();
GMEXPORT double __EXT_NATIVE__xml_error_line();
GMEXPORT double __EXT_NATIVE__xml_error_column();
GMEXPORT double __EXT_NATIVE__xml_set_limits(double max_depth, double max_megabytes);
GMEXPORT double __EXT_NATIVE__xml_get_info(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__xml_shutdown();
GMEXPORT double __EXT_NATIVE____xml_fail(double code, char* message);
GMEXPORT double __EXT_NATIVE____xml_take(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT char* __EXT_NATIVE____xml_take_string();
GMEXPORT char* __EXT_NATIVE__xml_number_to_string(double value);
GMEXPORT double __EXT_NATIVE____xml_create();
GMEXPORT double __EXT_NATIVE____xml_load_string(char* text, double flags);
GMEXPORT double __EXT_NATIVE____xml_load_buffer(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__xml_clone(double document);
GMEXPORT double __EXT_NATIVE__xml_destroy(double handle);
GMEXPORT double __EXT_NATIVE__xml_exists(double handle);
GMEXPORT double __EXT_NATIVE____xml_save(double node, double format, double encoding, char* indent);
GMEXPORT double __EXT_NATIVE__xml_get_type(double node);
GMEXPORT char* __EXT_NATIVE__xml_get_name(double node);
GMEXPORT char* __EXT_NATIVE__xml_get_value(double node);
GMEXPORT double __EXT_NATIVE____xml_has_text(double node);
GMEXPORT char* __EXT_NATIVE____xml_get_text(double node);
GMEXPORT char* __EXT_NATIVE__xml_get_all_text(double node);
GMEXPORT double __EXT_NATIVE____xml_get_number(double node, double fallback);
GMEXPORT double __EXT_NATIVE____xml_get_bool(double node, double fallback);
GMEXPORT char* __EXT_NATIVE__xml_get_path(double node);
GMEXPORT double __EXT_NATIVE__xml_get_line(double node);
GMEXPORT double __EXT_NATIVE__xml_get_depth(double node);
GMEXPORT double __EXT_NATIVE__xml_root(double node);
GMEXPORT double __EXT_NATIVE__xml_document(double node);
GMEXPORT double __EXT_NATIVE__xml_parent(double node);
GMEXPORT double __EXT_NATIVE____xml_first_child(double node, char* name);
GMEXPORT double __EXT_NATIVE____xml_last_child(double node, char* name);
GMEXPORT double __EXT_NATIVE____xml_next(double node, char* name);
GMEXPORT double __EXT_NATIVE____xml_previous(double node, char* name);
GMEXPORT double __EXT_NATIVE____xml_child(double node, char* name, double index);
GMEXPORT double __EXT_NATIVE____xml_child_count(double node, char* name);
GMEXPORT double __EXT_NATIVE__xml_first_node(double node);
GMEXPORT double __EXT_NATIVE__xml_last_node(double node);
GMEXPORT double __EXT_NATIVE__xml_next_node(double node);
GMEXPORT double __EXT_NATIVE__xml_previous_node(double node);
GMEXPORT double __EXT_NATIVE____xml_collect(double node, double what, char* name);
GMEXPORT double __EXT_NATIVE__xml_attribute_exists(double node, char* name);
GMEXPORT double __EXT_NATIVE__xml_attribute_count(double node);
GMEXPORT double __EXT_NATIVE__xml_attribute_first(double node);
GMEXPORT double __EXT_NATIVE__xml_attribute_find(double node, char* name);
GMEXPORT char* __EXT_NATIVE____xml_attribute_get(double node, char* name, char* fallback);
GMEXPORT double __EXT_NATIVE____xml_attribute_get_number(double node, char* name, double fallback);
GMEXPORT double __EXT_NATIVE____xml_attribute_get_bool(double node, char* name, double fallback);
GMEXPORT double __EXT_NATIVE____xml_attribute_set(double node, char* name, char* value);
GMEXPORT double __EXT_NATIVE__xml_attribute_remove(double node, char* name);
GMEXPORT double __EXT_NATIVE__xml_attribute_clear(double node);
GMEXPORT double __EXT_NATIVE__xml_set_name(double node, char* name);
GMEXPORT double __EXT_NATIVE____xml_set_value(double node, char* value);
GMEXPORT double __EXT_NATIVE____xml_set_text(double node, char* text);
GMEXPORT double __EXT_NATIVE____xml_add(double parent, double type, char* text, double before);
GMEXPORT double __EXT_NATIVE____xml_add_xml(double parent, char* text, double flags, double before);
GMEXPORT double __EXT_NATIVE____xml_copy(double node, double parent, double before);
GMEXPORT double __EXT_NATIVE____xml_move(double node, double parent, double before);
GMEXPORT double __EXT_NATIVE__xml_remove(double node);
GMEXPORT double __EXT_NATIVE__xml_clear(double node);
GMEXPORT double __EXT_NATIVE____xml_query_create(char* xpath);
GMEXPORT double __EXT_NATIVE____xml_query_adhoc(char* xpath);
GMEXPORT double __EXT_NATIVE____xml_query_set_string(double query, char* name, char* value);
GMEXPORT double __EXT_NATIVE____xml_query_set_number(double query, char* name, double value);
GMEXPORT double __EXT_NATIVE____xml_query_set_bool(double query, char* name, double value);
GMEXPORT double __EXT_NATIVE____xml_query_set_nodes(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____xml_select(double query, double node);
GMEXPORT double __EXT_NATIVE____xml_select_first(double query, double node);
GMEXPORT double __EXT_NATIVE____xml_query_type(double query);
GMEXPORT double __EXT_NATIVE____xml_evaluate_number(double query, double node);
GMEXPORT char* __EXT_NATIVE____xml_evaluate_string(double query, double node);
GMEXPORT double __EXT_NATIVE____xml_evaluate_bool(double query, double node);
GMEXPORT double __EXT_NATIVE____xml_to_json(char* __arg_buffer, double __arg_buffer_length);

