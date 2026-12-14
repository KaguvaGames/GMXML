// ##### extgen :: Auto-generated file do not edit!! #####

#import "GMXMLInternal_ios.h"
#import "native/GMXMLInternal_exports.h"
#import <objc/runtime.h>


extern "C" const char* extOptGetString(char* _ext, char* _opt);

// Adapter: matches const signature expected by the C++ API
static const char* ExtOptGetString(const char* ext, const char* opt)
{
    return extOptGetString(const_cast<char*>(ext), const_cast<char*>(opt));
}

static BOOL GMIsSubclassOf(Class cls, Class base)
{
    for (Class c = cls; c != Nil; c = class_getSuperclass(c)) {
        if (c == base) return YES;
    }
    return NO;
}

static void GMInjectSelectorsIntoSubclass(Class subclass, Class base)
{
    // Build set of methods already defined on subclass
    unsigned subCount = 0;
    Method *subList = class_copyMethodList(subclass, &subCount);

    CFMutableSetRef owned = CFSetCreateMutable(kCFAllocatorDefault, 0, NULL);
    for (unsigned i = 0; i < subCount; ++i) {
        CFSetAddValue(owned, method_getName(subList[i]));
    }

    // Walk base class methods
    unsigned baseCount = 0;
    Method *baseList = class_copyMethodList(base, &baseCount);

    for (unsigned i = 0; i < baseCount; ++i) {
        SEL sel = method_getName(baseList[i]);
        const char *name = sel_getName(sel);

        // Only inject extension selectors (methods prefixed with __EXT_NATIVE__)
        if (!name || strncmp(name, "__EXT_NATIVE__", 13) != 0) continue;

        // Add only if subclass doesn't already have it
        if (!CFSetContainsValue(owned, sel)) {
            IMP imp = method_getImplementation(baseList[i]);
            const char *types = method_getTypeEncoding(baseList[i]);
            if (class_addMethod(subclass, sel, imp, types)) {
                CFSetAddValue(owned, sel);
            }
        }
    }

    if (subList) free(subList);
    if (baseList) free(baseList);
    if (owned) CFRelease(owned);
}

@implementation GMXMLInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMXMLInternal class];

    for (int i = 0; i < num; ++i) {
        Class cls = classes[i];
        if (cls == base) continue;

        // We only care about direct or indirect subclasses
        if (GMIsSubclassOf(cls, base)) {
            GMInjectSelectorsIntoSubclass(cls, base);
        }
    }

    free(classes);

    gm::details::GMRTRunnerInterface ri{};
    ri.ExtOptGetString = &ExtOptGetString;
    GMExtensionInitialise(&ri, sizeof(ri));
}

- (char*)__EXT_NATIVE__xml_get_version
{
    return __EXT_NATIVE__xml_get_version();
}
- (double)__EXT_NATIVE__xml_is_ready
{
    return __EXT_NATIVE__xml_is_ready();
}
- (double)__EXT_NATIVE__xml_last_error_code
{
    return __EXT_NATIVE__xml_last_error_code();
}
- (char*)__EXT_NATIVE__xml_last_error
{
    return __EXT_NATIVE__xml_last_error();
}
- (double)__EXT_NATIVE__xml_error_line
{
    return __EXT_NATIVE__xml_error_line();
}
- (double)__EXT_NATIVE__xml_error_column
{
    return __EXT_NATIVE__xml_error_column();
}
- (double)__EXT_NATIVE__xml_set_limits:(double)max_depth arg1:(double)max_megabytes
{
    return __EXT_NATIVE__xml_set_limits(max_depth, max_megabytes);
}
- (double)__EXT_NATIVE__xml_get_info:(char*)__ret_buffer arg1:(double)__ret_buffer_length
{
    return __EXT_NATIVE__xml_get_info(__ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__xml_shutdown
{
    return __EXT_NATIVE__xml_shutdown();
}
- (double)__EXT_NATIVE____xml_fail:(double)code arg1:(char*)message
{
    return __EXT_NATIVE____xml_fail(code, message);
}
- (double)__EXT_NATIVE____xml_take:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____xml_take(__arg_buffer, __arg_buffer_length);
}
- (char*)__EXT_NATIVE____xml_take_string
{
    return __EXT_NATIVE____xml_take_string();
}
- (char*)__EXT_NATIVE__xml_number_to_string:(double)value
{
    return __EXT_NATIVE__xml_number_to_string(value);
}
- (double)__EXT_NATIVE____xml_create
{
    return __EXT_NATIVE____xml_create();
}
- (double)__EXT_NATIVE____xml_load_string:(char*)text arg1:(double)flags
{
    return __EXT_NATIVE____xml_load_string(text, flags);
}
- (double)__EXT_NATIVE____xml_load_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____xml_load_buffer(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__xml_clone:(double)document
{
    return __EXT_NATIVE__xml_clone(document);
}
- (double)__EXT_NATIVE__xml_destroy:(double)handle
{
    return __EXT_NATIVE__xml_destroy(handle);
}
- (double)__EXT_NATIVE__xml_exists:(double)handle
{
    return __EXT_NATIVE__xml_exists(handle);
}
- (double)__EXT_NATIVE____xml_save:(double)node arg1:(double)format arg2:(double)encoding arg3:(char*)indent
{
    return __EXT_NATIVE____xml_save(node, format, encoding, indent);
}
- (double)__EXT_NATIVE__xml_get_type:(double)node
{
    return __EXT_NATIVE__xml_get_type(node);
}
- (char*)__EXT_NATIVE__xml_get_name:(double)node
{
    return __EXT_NATIVE__xml_get_name(node);
}
- (char*)__EXT_NATIVE__xml_get_value:(double)node
{
    return __EXT_NATIVE__xml_get_value(node);
}
- (double)__EXT_NATIVE____xml_has_text:(double)node
{
    return __EXT_NATIVE____xml_has_text(node);
}
- (char*)__EXT_NATIVE____xml_get_text:(double)node
{
    return __EXT_NATIVE____xml_get_text(node);
}
- (char*)__EXT_NATIVE__xml_get_all_text:(double)node
{
    return __EXT_NATIVE__xml_get_all_text(node);
}
- (double)__EXT_NATIVE____xml_get_number:(double)node arg1:(double)fallback
{
    return __EXT_NATIVE____xml_get_number(node, fallback);
}
- (double)__EXT_NATIVE____xml_get_bool:(double)node arg1:(double)fallback
{
    return __EXT_NATIVE____xml_get_bool(node, fallback);
}
- (char*)__EXT_NATIVE__xml_get_path:(double)node
{
    return __EXT_NATIVE__xml_get_path(node);
}
- (double)__EXT_NATIVE__xml_get_line:(double)node
{
    return __EXT_NATIVE__xml_get_line(node);
}
- (double)__EXT_NATIVE__xml_get_depth:(double)node
{
    return __EXT_NATIVE__xml_get_depth(node);
}
- (double)__EXT_NATIVE__xml_root:(double)node
{
    return __EXT_NATIVE__xml_root(node);
}
- (double)__EXT_NATIVE__xml_document:(double)node
{
    return __EXT_NATIVE__xml_document(node);
}
- (double)__EXT_NATIVE__xml_parent:(double)node
{
    return __EXT_NATIVE__xml_parent(node);
}
- (double)__EXT_NATIVE____xml_first_child:(double)node arg1:(char*)name
{
    return __EXT_NATIVE____xml_first_child(node, name);
}
- (double)__EXT_NATIVE____xml_last_child:(double)node arg1:(char*)name
{
    return __EXT_NATIVE____xml_last_child(node, name);
}
- (double)__EXT_NATIVE____xml_next:(double)node arg1:(char*)name
{
    return __EXT_NATIVE____xml_next(node, name);
}
- (double)__EXT_NATIVE____xml_previous:(double)node arg1:(char*)name
{
    return __EXT_NATIVE____xml_previous(node, name);
}
- (double)__EXT_NATIVE____xml_child:(double)node arg1:(char*)name arg2:(double)index
{
    return __EXT_NATIVE____xml_child(node, name, index);
}
- (double)__EXT_NATIVE____xml_child_count:(double)node arg1:(char*)name
{
    return __EXT_NATIVE____xml_child_count(node, name);
}
- (double)__EXT_NATIVE__xml_first_node:(double)node
{
    return __EXT_NATIVE__xml_first_node(node);
}
- (double)__EXT_NATIVE__xml_last_node:(double)node
{
    return __EXT_NATIVE__xml_last_node(node);
}
- (double)__EXT_NATIVE__xml_next_node:(double)node
{
    return __EXT_NATIVE__xml_next_node(node);
}
- (double)__EXT_NATIVE__xml_previous_node:(double)node
{
    return __EXT_NATIVE__xml_previous_node(node);
}
- (double)__EXT_NATIVE____xml_collect:(double)node arg1:(double)what arg2:(char*)name
{
    return __EXT_NATIVE____xml_collect(node, what, name);
}
- (double)__EXT_NATIVE__xml_attribute_exists:(double)node arg1:(char*)name
{
    return __EXT_NATIVE__xml_attribute_exists(node, name);
}
- (double)__EXT_NATIVE__xml_attribute_count:(double)node
{
    return __EXT_NATIVE__xml_attribute_count(node);
}
- (double)__EXT_NATIVE__xml_attribute_first:(double)node
{
    return __EXT_NATIVE__xml_attribute_first(node);
}
- (double)__EXT_NATIVE__xml_attribute_find:(double)node arg1:(char*)name
{
    return __EXT_NATIVE__xml_attribute_find(node, name);
}
- (char*)__EXT_NATIVE____xml_attribute_get:(double)node arg1:(char*)name arg2:(char*)fallback
{
    return __EXT_NATIVE____xml_attribute_get(node, name, fallback);
}
- (double)__EXT_NATIVE____xml_attribute_get_number:(double)node arg1:(char*)name arg2:(double)fallback
{
    return __EXT_NATIVE____xml_attribute_get_number(node, name, fallback);
}
- (double)__EXT_NATIVE____xml_attribute_get_bool:(double)node arg1:(char*)name arg2:(double)fallback
{
    return __EXT_NATIVE____xml_attribute_get_bool(node, name, fallback);
}
- (double)__EXT_NATIVE____xml_attribute_set:(double)node arg1:(char*)name arg2:(char*)value
{
    return __EXT_NATIVE____xml_attribute_set(node, name, value);
}
- (double)__EXT_NATIVE__xml_attribute_remove:(double)node arg1:(char*)name
{
    return __EXT_NATIVE__xml_attribute_remove(node, name);
}
- (double)__EXT_NATIVE__xml_attribute_clear:(double)node
{
    return __EXT_NATIVE__xml_attribute_clear(node);
}
- (double)__EXT_NATIVE__xml_set_name:(double)node arg1:(char*)name
{
    return __EXT_NATIVE__xml_set_name(node, name);
}
- (double)__EXT_NATIVE____xml_set_value:(double)node arg1:(char*)value
{
    return __EXT_NATIVE____xml_set_value(node, value);
}
- (double)__EXT_NATIVE____xml_set_text:(double)node arg1:(char*)text
{
    return __EXT_NATIVE____xml_set_text(node, text);
}
- (double)__EXT_NATIVE____xml_add:(double)parent arg1:(double)type arg2:(char*)text arg3:(double)before
{
    return __EXT_NATIVE____xml_add(parent, type, text, before);
}
- (double)__EXT_NATIVE____xml_add_xml:(double)parent arg1:(char*)text arg2:(double)flags arg3:(double)before
{
    return __EXT_NATIVE____xml_add_xml(parent, text, flags, before);
}
- (double)__EXT_NATIVE____xml_copy:(double)node arg1:(double)parent arg2:(double)before
{
    return __EXT_NATIVE____xml_copy(node, parent, before);
}
- (double)__EXT_NATIVE____xml_move:(double)node arg1:(double)parent arg2:(double)before
{
    return __EXT_NATIVE____xml_move(node, parent, before);
}
- (double)__EXT_NATIVE__xml_remove:(double)node
{
    return __EXT_NATIVE__xml_remove(node);
}
- (double)__EXT_NATIVE__xml_clear:(double)node
{
    return __EXT_NATIVE__xml_clear(node);
}
- (double)__EXT_NATIVE____xml_query_create:(char*)xpath
{
    return __EXT_NATIVE____xml_query_create(xpath);
}
- (double)__EXT_NATIVE____xml_query_adhoc:(char*)xpath
{
    return __EXT_NATIVE____xml_query_adhoc(xpath);
}
- (double)__EXT_NATIVE____xml_query_set_string:(double)query arg1:(char*)name arg2:(char*)value
{
    return __EXT_NATIVE____xml_query_set_string(query, name, value);
}
- (double)__EXT_NATIVE____xml_query_set_number:(double)query arg1:(char*)name arg2:(double)value
{
    return __EXT_NATIVE____xml_query_set_number(query, name, value);
}
- (double)__EXT_NATIVE____xml_query_set_bool:(double)query arg1:(char*)name arg2:(double)value
{
    return __EXT_NATIVE____xml_query_set_bool(query, name, value);
}
- (double)__EXT_NATIVE____xml_query_set_nodes:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____xml_query_set_nodes(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____xml_select:(double)query arg1:(double)node
{
    return __EXT_NATIVE____xml_select(query, node);
}
- (double)__EXT_NATIVE____xml_select_first:(double)query arg1:(double)node
{
    return __EXT_NATIVE____xml_select_first(query, node);
}
- (double)__EXT_NATIVE____xml_query_type:(double)query
{
    return __EXT_NATIVE____xml_query_type(query);
}
- (double)__EXT_NATIVE____xml_evaluate_number:(double)query arg1:(double)node
{
    return __EXT_NATIVE____xml_evaluate_number(query, node);
}
- (char*)__EXT_NATIVE____xml_evaluate_string:(double)query arg1:(double)node
{
    return __EXT_NATIVE____xml_evaluate_string(query, node);
}
- (double)__EXT_NATIVE____xml_evaluate_bool:(double)query arg1:(double)node
{
    return __EXT_NATIVE____xml_evaluate_bool(query, node);
}
- (double)__EXT_NATIVE____xml_to_json:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____xml_to_json(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__GMXML_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMXML_queue_buffer(__arg_buffer, __arg_buffer_length);
}
@end

