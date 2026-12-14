package com.gamemaker.ExtensionCore.ExtBridge;
import java.lang.String;
import java.nio.ByteBuffer;
import ${YYAndroidPackageName}.GMExtUtils;

public final class GMXMLBridge {
    static {
        // this is the extension lib name
        System.loadLibrary("GMXML");
        nativeRegister();
    }
    // this registers the native functions on the C++ layer
    private static native void nativeRegister();

    public static String __EXT_JAVA__GetExtensionOption(String extName, String optName)
    {
        return GMExtUtils.GetExtensionOption(extName, optName);
    }

    public static native double __EXT_JNI__GMXML_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native String __EXT_JNI__xml_get_version();
    public static native double __EXT_JNI__xml_is_ready();
    public static native double __EXT_JNI__xml_last_error_code();
    public static native String __EXT_JNI__xml_last_error();
    public static native double __EXT_JNI__xml_error_line();
    public static native double __EXT_JNI__xml_error_column();
    public static native double __EXT_JNI__xml_set_limits(double max_depth, double max_megabytes);
    public static native double __EXT_JNI__xml_get_info(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__xml_shutdown();
    public static native double __EXT_JNI____xml_fail(double code, String message);
    public static native double __EXT_JNI____xml_take(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native String __EXT_JNI____xml_take_string();
    public static native String __EXT_JNI__xml_number_to_string(double value);
    public static native double __EXT_JNI____xml_create();
    public static native double __EXT_JNI____xml_load_string(String text, double flags);
    public static native double __EXT_JNI____xml_load_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__xml_clone(double document);
    public static native double __EXT_JNI__xml_destroy(double handle);
    public static native double __EXT_JNI__xml_exists(double handle);
    public static native double __EXT_JNI____xml_save(double node, double format, double encoding, String indent);
    public static native double __EXT_JNI__xml_get_type(double node);
    public static native String __EXT_JNI__xml_get_name(double node);
    public static native String __EXT_JNI__xml_get_value(double node);
    public static native double __EXT_JNI____xml_has_text(double node);
    public static native String __EXT_JNI____xml_get_text(double node);
    public static native String __EXT_JNI__xml_get_all_text(double node);
    public static native double __EXT_JNI____xml_get_number(double node, double fallback);
    public static native double __EXT_JNI____xml_get_bool(double node, double fallback);
    public static native String __EXT_JNI__xml_get_path(double node);
    public static native double __EXT_JNI__xml_get_line(double node);
    public static native double __EXT_JNI__xml_get_depth(double node);
    public static native double __EXT_JNI__xml_root(double node);
    public static native double __EXT_JNI__xml_document(double node);
    public static native double __EXT_JNI__xml_parent(double node);
    public static native double __EXT_JNI____xml_first_child(double node, String name);
    public static native double __EXT_JNI____xml_last_child(double node, String name);
    public static native double __EXT_JNI____xml_next(double node, String name);
    public static native double __EXT_JNI____xml_previous(double node, String name);
    public static native double __EXT_JNI____xml_child(double node, String name, double index);
    public static native double __EXT_JNI____xml_child_count(double node, String name);
    public static native double __EXT_JNI__xml_first_node(double node);
    public static native double __EXT_JNI__xml_last_node(double node);
    public static native double __EXT_JNI__xml_next_node(double node);
    public static native double __EXT_JNI__xml_previous_node(double node);
    public static native double __EXT_JNI____xml_collect(double node, double what, String name);
    public static native double __EXT_JNI__xml_attribute_exists(double node, String name);
    public static native double __EXT_JNI__xml_attribute_count(double node);
    public static native double __EXT_JNI__xml_attribute_first(double node);
    public static native double __EXT_JNI__xml_attribute_find(double node, String name);
    public static native String __EXT_JNI____xml_attribute_get(double node, String name, String fallback);
    public static native double __EXT_JNI____xml_attribute_get_number(double node, String name, double fallback);
    public static native double __EXT_JNI____xml_attribute_get_bool(double node, String name, double fallback);
    public static native double __EXT_JNI____xml_attribute_set(double node, String name, String value);
    public static native double __EXT_JNI__xml_attribute_remove(double node, String name);
    public static native double __EXT_JNI__xml_attribute_clear(double node);
    public static native double __EXT_JNI__xml_set_name(double node, String name);
    public static native double __EXT_JNI____xml_set_value(double node, String value);
    public static native double __EXT_JNI____xml_set_text(double node, String text);
    public static native double __EXT_JNI____xml_add(double parent, double type, String text, double before);
    public static native double __EXT_JNI____xml_add_xml(double parent, String text, double flags, double before);
    public static native double __EXT_JNI____xml_copy(double node, double parent, double before);
    public static native double __EXT_JNI____xml_move(double node, double parent, double before);
    public static native double __EXT_JNI__xml_remove(double node);
    public static native double __EXT_JNI__xml_clear(double node);
    public static native double __EXT_JNI____xml_query_create(String xpath);
    public static native double __EXT_JNI____xml_query_adhoc(String xpath);
    public static native double __EXT_JNI____xml_query_set_string(double query, String name, String value);
    public static native double __EXT_JNI____xml_query_set_number(double query, String name, double value);
    public static native double __EXT_JNI____xml_query_set_bool(double query, String name, double value);
    public static native double __EXT_JNI____xml_query_set_nodes(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____xml_select(double query, double node);
    public static native double __EXT_JNI____xml_select_first(double query, double node);
    public static native double __EXT_JNI____xml_query_type(double query);
    public static native double __EXT_JNI____xml_evaluate_number(double query, double node);
    public static native String __EXT_JNI____xml_evaluate_string(double query, double node);
    public static native double __EXT_JNI____xml_evaluate_bool(double query, double node);
    public static native double __EXT_JNI____xml_to_json(ByteBuffer __arg_buffer, double __arg_buffer_length);
}