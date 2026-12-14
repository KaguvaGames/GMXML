package ${YYAndroidPackageName};
import static com.gamemaker.ExtensionCore.ExtBridge.GMXMLBridge.*;
import java.lang.String;
import java.nio.ByteBuffer;

public class GMXMLInternal extends RunnerSocial {
    public double __EXT_NATIVE__GMXML_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__GMXML_queue_buffer(__arg_buffer, __arg_buffer_length);
    }
    public String __EXT_NATIVE__xml_get_version()
    {
        return __EXT_JNI__xml_get_version();
    }
    public double __EXT_NATIVE__xml_is_ready()
    {
        return __EXT_JNI__xml_is_ready();
    }
    public double __EXT_NATIVE__xml_last_error_code()
    {
        return __EXT_JNI__xml_last_error_code();
    }
    public String __EXT_NATIVE__xml_last_error()
    {
        return __EXT_JNI__xml_last_error();
    }
    public double __EXT_NATIVE__xml_error_line()
    {
        return __EXT_JNI__xml_error_line();
    }
    public double __EXT_NATIVE__xml_error_column()
    {
        return __EXT_JNI__xml_error_column();
    }
    public double __EXT_NATIVE__xml_set_limits(double max_depth, double max_megabytes)
    {
        return __EXT_JNI__xml_set_limits(max_depth, max_megabytes);
    }
    public double __EXT_NATIVE__xml_get_info(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__xml_get_info(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__xml_shutdown()
    {
        return __EXT_JNI__xml_shutdown();
    }
    public double __EXT_NATIVE____xml_fail(double code, String message)
    {
        return __EXT_JNI____xml_fail(code, message);
    }
    public double __EXT_NATIVE____xml_take(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____xml_take(__arg_buffer, __arg_buffer_length);
    }
    public String __EXT_NATIVE____xml_take_string()
    {
        return __EXT_JNI____xml_take_string();
    }
    public String __EXT_NATIVE__xml_number_to_string(double value)
    {
        return __EXT_JNI__xml_number_to_string(value);
    }
    public double __EXT_NATIVE____xml_create()
    {
        return __EXT_JNI____xml_create();
    }
    public double __EXT_NATIVE____xml_load_string(String text, double flags)
    {
        return __EXT_JNI____xml_load_string(text, flags);
    }
    public double __EXT_NATIVE____xml_load_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____xml_load_buffer(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__xml_clone(double document)
    {
        return __EXT_JNI__xml_clone(document);
    }
    public double __EXT_NATIVE__xml_destroy(double handle)
    {
        return __EXT_JNI__xml_destroy(handle);
    }
    public double __EXT_NATIVE__xml_exists(double handle)
    {
        return __EXT_JNI__xml_exists(handle);
    }
    public double __EXT_NATIVE____xml_save(double node, double format, double encoding, String indent)
    {
        return __EXT_JNI____xml_save(node, format, encoding, indent);
    }
    public double __EXT_NATIVE__xml_get_type(double node)
    {
        return __EXT_JNI__xml_get_type(node);
    }
    public String __EXT_NATIVE__xml_get_name(double node)
    {
        return __EXT_JNI__xml_get_name(node);
    }
    public String __EXT_NATIVE__xml_get_value(double node)
    {
        return __EXT_JNI__xml_get_value(node);
    }
    public double __EXT_NATIVE____xml_has_text(double node)
    {
        return __EXT_JNI____xml_has_text(node);
    }
    public String __EXT_NATIVE____xml_get_text(double node)
    {
        return __EXT_JNI____xml_get_text(node);
    }
    public String __EXT_NATIVE__xml_get_all_text(double node)
    {
        return __EXT_JNI__xml_get_all_text(node);
    }
    public double __EXT_NATIVE____xml_get_number(double node, double fallback)
    {
        return __EXT_JNI____xml_get_number(node, fallback);
    }
    public double __EXT_NATIVE____xml_get_bool(double node, double fallback)
    {
        return __EXT_JNI____xml_get_bool(node, fallback);
    }
    public String __EXT_NATIVE__xml_get_path(double node)
    {
        return __EXT_JNI__xml_get_path(node);
    }
    public double __EXT_NATIVE__xml_get_line(double node)
    {
        return __EXT_JNI__xml_get_line(node);
    }
    public double __EXT_NATIVE__xml_get_depth(double node)
    {
        return __EXT_JNI__xml_get_depth(node);
    }
    public double __EXT_NATIVE__xml_root(double node)
    {
        return __EXT_JNI__xml_root(node);
    }
    public double __EXT_NATIVE__xml_document(double node)
    {
        return __EXT_JNI__xml_document(node);
    }
    public double __EXT_NATIVE__xml_parent(double node)
    {
        return __EXT_JNI__xml_parent(node);
    }
    public double __EXT_NATIVE____xml_first_child(double node, String name)
    {
        return __EXT_JNI____xml_first_child(node, name);
    }
    public double __EXT_NATIVE____xml_last_child(double node, String name)
    {
        return __EXT_JNI____xml_last_child(node, name);
    }
    public double __EXT_NATIVE____xml_next(double node, String name)
    {
        return __EXT_JNI____xml_next(node, name);
    }
    public double __EXT_NATIVE____xml_previous(double node, String name)
    {
        return __EXT_JNI____xml_previous(node, name);
    }
    public double __EXT_NATIVE____xml_child(double node, String name, double index)
    {
        return __EXT_JNI____xml_child(node, name, index);
    }
    public double __EXT_NATIVE____xml_child_count(double node, String name)
    {
        return __EXT_JNI____xml_child_count(node, name);
    }
    public double __EXT_NATIVE__xml_first_node(double node)
    {
        return __EXT_JNI__xml_first_node(node);
    }
    public double __EXT_NATIVE__xml_last_node(double node)
    {
        return __EXT_JNI__xml_last_node(node);
    }
    public double __EXT_NATIVE__xml_next_node(double node)
    {
        return __EXT_JNI__xml_next_node(node);
    }
    public double __EXT_NATIVE__xml_previous_node(double node)
    {
        return __EXT_JNI__xml_previous_node(node);
    }
    public double __EXT_NATIVE____xml_collect(double node, double what, String name)
    {
        return __EXT_JNI____xml_collect(node, what, name);
    }
    public double __EXT_NATIVE__xml_attribute_exists(double node, String name)
    {
        return __EXT_JNI__xml_attribute_exists(node, name);
    }
    public double __EXT_NATIVE__xml_attribute_count(double node)
    {
        return __EXT_JNI__xml_attribute_count(node);
    }
    public double __EXT_NATIVE__xml_attribute_first(double node)
    {
        return __EXT_JNI__xml_attribute_first(node);
    }
    public double __EXT_NATIVE__xml_attribute_find(double node, String name)
    {
        return __EXT_JNI__xml_attribute_find(node, name);
    }
    public String __EXT_NATIVE____xml_attribute_get(double node, String name, String fallback)
    {
        return __EXT_JNI____xml_attribute_get(node, name, fallback);
    }
    public double __EXT_NATIVE____xml_attribute_get_number(double node, String name, double fallback)
    {
        return __EXT_JNI____xml_attribute_get_number(node, name, fallback);
    }
    public double __EXT_NATIVE____xml_attribute_get_bool(double node, String name, double fallback)
    {
        return __EXT_JNI____xml_attribute_get_bool(node, name, fallback);
    }
    public double __EXT_NATIVE____xml_attribute_set(double node, String name, String value)
    {
        return __EXT_JNI____xml_attribute_set(node, name, value);
    }
    public double __EXT_NATIVE__xml_attribute_remove(double node, String name)
    {
        return __EXT_JNI__xml_attribute_remove(node, name);
    }
    public double __EXT_NATIVE__xml_attribute_clear(double node)
    {
        return __EXT_JNI__xml_attribute_clear(node);
    }
    public double __EXT_NATIVE__xml_set_name(double node, String name)
    {
        return __EXT_JNI__xml_set_name(node, name);
    }
    public double __EXT_NATIVE____xml_set_value(double node, String value)
    {
        return __EXT_JNI____xml_set_value(node, value);
    }
    public double __EXT_NATIVE____xml_set_text(double node, String text)
    {
        return __EXT_JNI____xml_set_text(node, text);
    }
    public double __EXT_NATIVE____xml_add(double parent, double type, String text, double before)
    {
        return __EXT_JNI____xml_add(parent, type, text, before);
    }
    public double __EXT_NATIVE____xml_add_xml(double parent, String text, double flags, double before)
    {
        return __EXT_JNI____xml_add_xml(parent, text, flags, before);
    }
    public double __EXT_NATIVE____xml_copy(double node, double parent, double before)
    {
        return __EXT_JNI____xml_copy(node, parent, before);
    }
    public double __EXT_NATIVE____xml_move(double node, double parent, double before)
    {
        return __EXT_JNI____xml_move(node, parent, before);
    }
    public double __EXT_NATIVE__xml_remove(double node)
    {
        return __EXT_JNI__xml_remove(node);
    }
    public double __EXT_NATIVE__xml_clear(double node)
    {
        return __EXT_JNI__xml_clear(node);
    }
    public double __EXT_NATIVE____xml_query_create(String xpath)
    {
        return __EXT_JNI____xml_query_create(xpath);
    }
    public double __EXT_NATIVE____xml_query_adhoc(String xpath)
    {
        return __EXT_JNI____xml_query_adhoc(xpath);
    }
    public double __EXT_NATIVE____xml_query_set_string(double query, String name, String value)
    {
        return __EXT_JNI____xml_query_set_string(query, name, value);
    }
    public double __EXT_NATIVE____xml_query_set_number(double query, String name, double value)
    {
        return __EXT_JNI____xml_query_set_number(query, name, value);
    }
    public double __EXT_NATIVE____xml_query_set_bool(double query, String name, double value)
    {
        return __EXT_JNI____xml_query_set_bool(query, name, value);
    }
    public double __EXT_NATIVE____xml_query_set_nodes(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____xml_query_set_nodes(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____xml_select(double query, double node)
    {
        return __EXT_JNI____xml_select(query, node);
    }
    public double __EXT_NATIVE____xml_select_first(double query, double node)
    {
        return __EXT_JNI____xml_select_first(query, node);
    }
    public double __EXT_NATIVE____xml_query_type(double query)
    {
        return __EXT_JNI____xml_query_type(query);
    }
    public double __EXT_NATIVE____xml_evaluate_number(double query, double node)
    {
        return __EXT_JNI____xml_evaluate_number(query, node);
    }
    public String __EXT_NATIVE____xml_evaluate_string(double query, double node)
    {
        return __EXT_JNI____xml_evaluate_string(query, node);
    }
    public double __EXT_NATIVE____xml_evaluate_bool(double query, double node)
    {
        return __EXT_JNI____xml_evaluate_bool(query, node);
    }
    public double __EXT_NATIVE____xml_to_json(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____xml_to_json(__arg_buffer, __arg_buffer_length);
    }
}