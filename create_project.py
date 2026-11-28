#!/usr/bin/env python3
"""
Generate a minimal Xcode project for WhatsApp5s
"""
import os
import uuid

PROJECT_NAME = "WhatsApp5s"
BUNDLE_ID = "com.karth.WhatsApp5s"
DEPLOYMENT_TARGET = "12.0"
SWIFT_VERSION = "5.5"

def generate_uuid():
    return uuid.uuid4().hex.upper()[:24]

def write_project_file():
    # Create project structure
    project_dir = "WhatsApp5s.xcodeproj"
    os.makedirs(project_dir, exist_ok=True)

    # Generate unique IDs
    project_id = generate_uuid()
    target_id = generate_uuid()
    build_config_list_id = generate_uuid()
    debug_config_id = generate_uuid()
    release_config_id = generate_uuid()
    sources_build_phase_id = generate_uuid()
    resources_build_phase_id = generate_uuid()
    frameworks_build_phase_id = generate_uuid()
    products_group_id = generate_uuid()
    main_group_id = generate_uuid()

    # File IDs
    appdelegate_id = generate_uuid()
    chat_id = generate_uuid()
    apiresponse_id = generate_uuid()
    keychain_id = generate_uuid()
    whatsapp_id = generate_uuid()
    auth_id = generate_uuid()
    chatlist_id = generate_uuid()
    chattable_id = generate_uuid()
    info_plist_id = generate_uuid()
    launch_storyboard_id = generate_uuid()

    # Build file IDs
    bf_appdelegate = generate_uuid()
    bf_chat = generate_uuid()
    bf_apiresponse = generate_uuid()
    bf_keychain = generate_uuid()
    bf_whatsapp = generate_uuid()
    bf_auth = generate_uuid()
    bf_chatlist = generate_uuid()
    bf_chattable = generate_uuid()
    bf_info = generate_uuid()
    bf_launch = generate_uuid()

    # Group IDs
    app_group = generate_uuid()
    services_group = generate_uuid()
    models_group = generate_uuid()
    viewcontrollers_group = generate_uuid()
    views_group = generate_uuid()
    resources_group = generate_uuid()
    config_group = generate_uuid()

    # Product
    product_id = generate_uuid()

    project_content = f"""// !$*UTF8*$!
{{
\tarchiveVersion = 1;
\tclasses = {{
\t}};
\tobjectVersion = 54;
\tobjects = {{
\n\t\t/* Begin PBXBuildFile section */
\t\t{bf_appdelegate} /* AppDelegate.swift in Sources */ = {{isa = PBXBuildFile; fileRef = {appdelegate_id}; }};
\t\t{bf_chat} /* Chat.swift in Sources */ = {{isa = PBXBuildFile; fileRef = {chat_id}; }};
\t\t{bf_apiresponse} /* APIResponse.swift in Sources */ = {{isa = PBXBuildFile; fileRef = {apiresponse_id}; }};
\t\t{bf_keychain} /* KeychainService.swift in Sources */ = {{isa = PBXBuildFile; fileRef = {keychain_id}; }};
\t\t{bf_whatsapp} /* WhatsAppService.swift in Sources */ = {{isa = PBXBuildFile; fileRef = {whatsapp_id}; }};
\t\t{bf_auth} /* AuthenticationService.swift in Sources */ = {{isa = PBXBuildFile; fileRef = {auth_id}; }};
\t\t{bf_chatlist} /* ChatListViewController.swift in Sources */ = {{isa = PBXBuildFile; fileRef = {chatlist_id}; }};
\t\t{bf_chattable} /* ChatTableViewCell.swift in Sources */ = {{isa = PBXBuildFile; fileRef = {chattable_id}; }};
\t\t{bf_info} /* Info.plist in Resources */ = {{isa = PBXBuildFile; fileRef = {info_plist_id}; }};
\t\t{bf_launch} /* LaunchScreen.storyboard in Resources */ = {{isa = PBXBuildFile; fileRef = {launch_storyboard_id}; }};
\t\t/* End PBXBuildFile section */
\n\t\t/* Begin PBXFileReference section */
\t\t{appdelegate_id} /* AppDelegate.swift */ = {{isa = PBXFileReference; fileEncoding = 4; lastKnownFileType = sourcecode.swift; path = AppDelegate.swift; sourceTree = SOURCE_ROOT; }};
\t\t{chat_id} /* Chat.swift */ = {{isa = PBXFileReference; fileEncoding = 4; lastKnownFileType = sourcecode.swift; path = Chat.swift; sourceTree = SOURCE_ROOT; }};
\t\t{apiresponse_id} /* APIResponse.swift */ = {{isa = PBXFileReference; fileEncoding = 4; lastKnownFileType = sourcecode.swift; path = APIResponse.swift; sourceTree = SOURCE_ROOT; }};
\t\t{keychain_id} /* KeychainService.swift */ = {{isa = PBXFileReference; fileEncoding = 4; lastKnownFileType = sourcecode.swift; path = KeychainService.swift; sourceTree = SOURCE_ROOT; }};
\t\t{whatsapp_id} /* WhatsAppService.swift */ = {{isa = PBXFileReference; fileEncoding = 4; lastKnownFileType = sourcecode.swift; path = WhatsAppService.swift; sourceTree = SOURCE_ROOT; }};
\t\t{auth_id} /* AuthenticationService.swift */ = {{isa = PBXFileReference; fileEncoding = 4; lastKnownFileType = sourcecode.swift; path = AuthenticationService.swift; sourceTree = SOURCE_ROOT; }};
\t\t{chatlist_id} /* ChatListViewController.swift */ = {{isa = PBXFileReference; fileEncoding = 4; lastKnownFileType = sourcecode.swift; path = ChatListViewController.swift; sourceTree = SOURCE_ROOT; }};
\t\t{chattable_id} /* ChatTableViewCell.swift */ = {{isa = PBXFileReference; fileEncoding = 4; lastKnownFileType = sourcecode.swift; path = ChatTableViewCell.swift; sourceTree = SOURCE_ROOT; }};
\t\t{info_plist_id} /* Info.plist */ = {{isa = PBXFileReference; fileEncoding = 4; lastKnownFileType = content.plist; path = Info.plist; sourceTree = SOURCE_ROOT; }};
\t\t{launch_storyboard_id} /* LaunchScreen.storyboard */ = {{isa = PBXFileReference; fileEncoding = 4; lastKnownFileType = storyboard; path = LaunchScreen.storyboard; sourceTree = SOURCE_ROOT; }};
\t\t{product_id} /* WhatsApp5s.app */ = {{isa = PBXFileReference; explicitFileType = wrapper.application; includeInIndex = 0; path = WhatsApp5s.app; sourceTree = BUILT_PRODUCTS_DIR; }};
\t\t/* End PBXFileReference section */
\n\t\t/* Begin PBXGroup section */
\t\t{main_group_id} /* WhatsApp5s */ = {{
\t\t\tisa = PBXGroup;
\t\t\tchildren = (
\t\t\t\t{app_group} /* App */,
\t\t\t\t{models_group} /* Models */,
\t\t\t\t{services_group} /* Services */,
\t\t\t\t{viewcontrollers_group} /* ViewControllers */,
\t\t\t\t{views_group} /* Views */,
\t\t\t\t{resources_group} /* Resources */,
\t\t\t\t{config_group} /* Configuration */,
\t\t\t);
\t\t\tpath = WhatsApp5s;
\t\t\tsourceTree = SOURCE_ROOT;
\t\t}};
\t\t{products_group_id} /* Products */ = {{
\t\t\tisa = PBXGroup;
\t\t\tchildren = (
\t\t\t\t{product_id} /* WhatsApp5s.app */,
\t\t\t);
\t\t\tpath = Products;
\t\t\tsourceTree = BUILT_PRODUCTS_DIR;
\t\t}};
\t\t{app_group} /* App */ = {{
\t\t\tisa = PBXGroup;
\t\t\tchildren = (
\t\t\t\t{appdelegate_id} /* AppDelegate.swift */,
\t\t\t);
\t\t\tpath = App;
\t\t\tsourceTree = SOURCE_ROOT;
\t\t}};
\t\t{models_group} /* Models */ = {{
\t\t\tisa = PBXGroup;
\t\t\tchildren = (
\t\t\t\t{chat_id} /* Chat.swift */,
\t\t\t\t{apiresponse_id} /* APIResponse.swift */,
\t\t\t);
\t\t\tpath = Models;
\t\t\tsourceTree = SOURCE_ROOT;
\t\t}};
\t\t{services_group} /* Services */ = {{
\t\t\tisa = PBXGroup;
\t\t\tchildren = (
\t\t\t\t{keychain_id} /* KeychainService.swift */,
\t\t\t\t{whatsapp_id} /* WhatsAppService.swift */,
\t\t\t\t{auth_id} /* AuthenticationService.swift */,
\t\t\t);
\t\t\tpath = Services;
\t\t\tsourceTree = SOURCE_ROOT;
\t\t}};
\t\t{viewcontrollers_group} /* ViewControllers */ = {{
\t\t\tisa = PBXGroup;
\t\t\tchildren = (
\t\t\t\t{chatlist_id} /* ChatListViewController.swift */,
\t\t\t);
\t\t\tpath = ViewControllers;
\t\t\tsourceTree = SOURCE_ROOT;
\t\t}};
\t\t{views_group} /* Views */ = {{
\t\t\tisa = PBXGroup;
\t\t\tchildren = (
\t\t\t\t{chattable_id} /* ChatTableViewCell.swift */,
\t\t\t);
\t\t\tpath = Views;
\t\t\tsourceTree = SOURCE_ROOT;
\t\t}};
\t\t{resources_group} /* Resources */ = {{
\t\t\tisa = PBXGroup;
\t\t\tchildren = (
\t\t\t\t{info_plist_id} /* Info.plist */,
\t\t\t\t{launch_storyboard_id} /* LaunchScreen.storyboard */,
\t\t\t);
\t\t\tpath = Resources;
\t\t\tsourceTree = SOURCE_ROOT;
\t\t}};
\t\t{config_group} /* Configuration */ = {{
\t\t\tisa = PBXGroup;
\t\t\tchildren = (
\t\t\t);
\t\t\tpath = Configuration;
\t\t\tsourceTree = SOURCE_ROOT;
\t\t}};
\t\t/* End PBXGroup section */
\n\t\t/* Begin PBXNativeTarget section */
\t\t{target_id} /* WhatsApp5s */ = {{
\t\t\tisa = PBXNativeTarget;
\t\t\tbuildConfigurationList = {build_config_list_id} /* Build configuration list for WhatsApp5s */;
\t\t\tbuildPhases = (
\t\t\t\t{sources_build_phase_id} /* Sources */,
\t\t\t\t{resources_build_phase_id} /* Resources */,
\t\t\t\t{frameworks_build_phase_id} /* Frameworks */,
\t\t\t);
\t\t\tbuildRules = (
\t\t\t);
\t\t\tdependencies = (
\t\t\t);
\t\t\tname = WhatsApp5s;
\t\t\tproductName = WhatsApp5s;
\t\t\tproductReference = {product_id};
\t\t\tproductType = "com.apple.product-type.application";
\t\t}};
\t\t/* End PBXNativeTarget section */
\n\t\t/* Begin PBXProject section */
\t\t{project_id} /* Project object */ = {{
\t\t\tisa = PBXProject;
\t\t\tattributes = {{
\t\t\t\tLastUpgradeCheck = 150000;
\t\t\t\tTargetAttributes = {{
\t\t\t\t\t{target_id} = {{
\t\t\t\t\t\tDevelopmentTeam = "";
\t\t\t\t\t}};
\t\t\t\t}};
\t\t\t}};
\t\t\tbuildConfigurationList = {build_config_list_id} /* Build configuration list for WhatsApp5s */;
\t\t\tcompatibilityVersion = "13.0";
\t\t\tdevelopmentRegion = en;
\t\t\thasScannedForEncodings = 0;
\t\t\tknownRegions = (
\t\t\t\ten,
\t\t\t\tBase,
\t\t\t);
\t\t\tmainGroup = {main_group_id};
\t\t\tprojectDirPath = "";
\t\t\tprojectRoot = "";
\t\t\ttargets = (
\t\t\t\t{target_id} /* WhatsApp5s */,
\t\t\t);
\t\t}};
\t\t/* End PBXProject section */
\n\t\t/* Begin PBXSourcesBuildPhase section */
\t\t{sources_build_phase_id} /* Sources */ = {{
\t\t\tisa = PBXSourcesBuildPhase;
\t\t\tbuildActionMask = 2147483647;
\t\t\tfiles = (
\t\t\t\t{bf_appdelegate} /* AppDelegate.swift in Sources */,
\t\t\t\t{bf_chat} /* Chat.swift in Sources */,
\t\t\t\t{bf_apiresponse} /* APIResponse.swift in Sources */,
\t\t\t\t{bf_keychain} /* KeychainService.swift in Sources */,
\t\t\t\t{bf_whatsapp} /* WhatsAppService.swift in Sources */,
\t\t\t\t{bf_auth} /* AuthenticationService.swift in Sources */,
\t\t\t\t{bf_chatlist} /* ChatListViewController.swift in Sources */,
\t\t\t\t{bf_chattable} /* ChatTableViewCell.swift in Sources */,
\t\t\t);
\t\t\trunOnlyForDeploymentPostprocessing = 0;
\t\t}};
\t\t/* End PBXSourcesBuildPhase section */
\n\t\t/* Begin PBXResourcesBuildPhase section */
\t\t{resources_build_phase_id} /* Resources */ = {{
\t\t\tisa = PBXResourcesBuildPhase;
\t\t\tbuildActionMask = 2147483647;
\t\t\tfiles = (
\t\t\t\t{bf_info} /* Info.plist in Resources */,
\t\t\t\t{bf_launch} /* LaunchScreen.storyboard in Resources */,
\t\t\t);
\t\t\trunOnlyForDeploymentPostprocessing = 0;
\t\t}};
\t\t/* End PBXResourcesBuildPhase section */
\n\t\t/* Begin PBXFrameworksBuildPhase section */
\t\t{frameworks_build_phase_id} /* Frameworks */ = {{
\t\t\tisa = PBXFrameworksBuildPhase;
\t\t\tbuildActionMask = 2147483647;
\t\t\tfiles = (
\t\t\t);
\t\t\trunOnlyForDeploymentPostprocessing = 0;
\t\t}};
\t\t/* End PBXFrameworksBuildPhase section */
\n\t\t/* Begin XCBuildConfiguration section */
\t\t{debug_config_id} /* Debug */ = {{
\t\t\tisa = XCBuildConfiguration;
\t\t\tbuildSettings = {{
\t\t\t\tALWAYS_SEARCH_USER_PATHS = NO;
\t\t\t\tCLANG_ANALYZER_NONNULL = YES;
\t\t\t\tCLANG_ANALYZER_NUMBER_OBJECT_CONVERSION = YES_AGGRESSIVE;
\t\t\t\tCLANG_CXX_LANGUAGE_STANDARD = gnu++11;
\t\t\t\tCLANG_CXX_LIBRARY = libc++;
\t\t\t\tCLANG_ENABLE_MODULES = YES;
\t\t\t\tCLANG_ENABLE_OBJC_ARC = YES;
\t\t\t\tCLANG_ENABLE_OBJC_WEAK = YES;
\t\t\t\tCLANG_WARN_BLOCK_CAPTURE_AUTOMATIC_LEAK = YES;
\t\t\t\tCLANG_WARN_BOOL_CONVERSION = YES;
\t\t\t\tCLANG_WARN_COMMA = YES;
\t\t\t\tCLANG_WARN_CONSTANT_CONVERSION = YES;
\t\t\t\tCLANG_WARN_DEPRECATED_OBJC_IMPLEMENTATIONS = YES;
\t\t\t\tCLANG_WARN_DIRECT_OBJC_ISA_USAGE = YES_ERROR;
\t\t\t\tCLANG_WARN_DOCUMENTATION_COMMENTS = YES;
\t\t\t\tCLANG_WARN_EMPTY_BODY = YES;
\t\t\t\tCLANG_WARN_ENUM_CONVERSION = YES;
\t\t\t\tCLANG_WARN_INFINITE_RECURSION = YES;
\t\t\t\tCLANG_WARN_INT_CONVERSION = YES;
\t\t\t\tCLANG_WARN_OBJC_ROOT_CLASS = YES_ERROR;
\t\t\t\tCLANG_WARN_QUOTED_STRING_IN_MULTILINE = YES;
\t\t\t\tCLANG_WARN_SHORTHAND_PROPERTY_PADDING = YES;
\t\t\t\tCLANG_WARN_STRING_CONVERSION = YES;
\t\t\t\tCLANG_WARN_SUSPICIOUS_MOVE = YES;
\t\t\t\tCLANG_WARN_UNGUARDED_AVAILABILITY = YES_AGGRESSIVE;
\t\t\t\tCLANG_WARN_UNGUARDED_AVAILABILITY_RECURSIVE = YES;
\t\t\t\tCLANG_WARN_UNREACHABLE_CODE = YES_AGGRESSIVE;
\t\t\t\tCLANG_WARN_UNUSED_FUNCTION = YES;
\t\t\t\tCLANG_WARN_UNUSED_GETTER = YES;
\t\t\t\tCLANG_WARN_UNUSED_PROPERTY = YES;
\t\t\t\tCLANG_WARN_UNUSED_VALUE = YES;
\t\t\t\tCLANG_WARN_UNUSED_VARIABLE = YES;
\t\t\t\tCODE_SIGNING_ALLOWED = NO;
\t\t\t\tCODE_SIGNING_REQUIRED = NO;
\t\t\t\tCODE_SIGN_STYLE = None;
\t\t\t\tCOPY_PHASE_STRIP = NO;
\t\t\t\tDEBUG_INFORMATION_FORMAT = dwarf;
\t\t\t\tENABLE_STRICT_OBJC_MSGSEND = YES;
\t\t\t\tENABLE_TESTABILITY = YES;
\t\t\t\tGCC_C_LANGUAGE_STANDARD = gnu11;
\t\t\t\tGCC_NO_COMMON = YES;
\t\t\t\tGCC_WARN_64_TO_32_BIT_CONVERSION = YES;
\t\t\t\tGCC_WARN_ABOUT_RETURN_TYPE = YES_ERROR;
\t\t\t\tGCC_WARN_UNINITIALIZED_AUTOS = YES_AGGRESSIVE;
\t\t\t\tGCC_WARN_UNUSED_FUNCTION = YES;
\t\t\t\tGCC_WARN_UNUSED_GETTER = YES;
\t\t\t\tIPHONEOS_DEPLOYMENT_TARGET = {DEPLOYMENT_TARGET};
\t\t\t\tONLY_ACTIVE_ARCH = YES;
\t\t\t\tOPTIMIZATION_LEVEL = 0;
\t\t\t\tPRODUCT_BUNDLE_IDENTIFIER = {BUNDLE_ID};
\t\t\t\tPRODUCT_NAME = {PROJECT_NAME};
\t\t\t\tSDKROOT = iphoneos;
\t\t\t\tSWIFT_ACTIVE_COMPILATION_CONDITIONS = DEBUG;
\t\t\t\tSWIFT_VERSION = {SWIFT_VERSION};
\t\t\t\tTARGETED_DEVICE_FAMILY = "1,2";
\t\t\t}};
\t\t\tname = Debug;
\t\t}};
\t\t{release_config_id} /* Release */ = {{
\t\t\tisa = XCBuildConfiguration;
\t\t\tbuildSettings = {{
\t\t\t\tALWAYS_SEARCH_USER_PATHS = NO;
\t\t\t\tCLANG_ANALYZER_NONNULL = YES;
\t\t\t\tCLANG_ANALYZER_NUMBER_OBJECT_CONVERSION = YES_AGGRESSIVE;
\t\t\t\tCLANG_CXX_LANGUAGE_STANDARD = gnu++11;
\t\t\t\tCLANG_CXX_LIBRARY = libc++;
\t\t\t\tCLANG_ENABLE_MODULES = YES;
\t\t\t\tCLANG_ENABLE_OBJC_ARC = YES;
\t\t\t\tCLANG_ENABLE_OBJC_WEAK = YES;
\t\t\t\tCLANG_WARN_BLOCK_CAPTURE_AUTOMATIC_LEAK = YES;
\t\t\t\tCLANG_WARN_BOOL_CONVERSION = YES;
\t\t\t\tCLANG_WARN_COMMA = YES;
\t\t\t\tCLANG_WARN_CONSTANT_CONVERSION = YES;
\t\t\t\tCLANG_WARN_DEPRECATED_OBJC_IMPLEMENTATIONS = YES;
\t\t\t\tCLANG_WARN_DIRECT_OBJC_ISA_USAGE = YES_ERROR;
\t\t\t\tCLANG_WARN_DOCUMENTATION_COMMENTS = YES;
\t\t\t\tCLANG_WARN_EMPTY_BODY = YES;
\t\t\t\tCLANG_WARN_ENUM_CONVERSION = YES;
\t\t\t\tCLANG_WARN_INFINITE_RECURSION = YES;
\t\t\t\tCLANG_WARN_INT_CONVERSION = YES;
\t\t\t\tCLANG_WARN_OBJC_ROOT_CLASS = YES_ERROR;
\t\t\t\tCLANG_WARN_QUOTED_STRING_IN_MULTILINE = YES;
\t\t\t\tCLANG_WARN_SHORTHAND_PROPERTY_PADDING = YES;
\t\t\t\tCLANG_WARN_STRING_CONVERSION = YES;
\t\t\t\tCLANG_WARN_SUSPICIOUS_MOVE = YES;
\t\t\t\tCLANG_WARN_UNGUARDED_AVAILABILITY = YES_AGGRESSIVE;
\t\t\t\tCLANG_WARN_UNGUARDED_AVAILABILITY_RECURSIVE = YES;
\t\t\t\tCLANG_WARN_UNREACHABLE_CODE = YES_AGGRESSIVE;
\t\t\t\tCLANG_WARN_UNUSED_FUNCTION = YES;
\t\t\t\tCLANG_WARN_UNUSED_GETTER = YES;
\t\t\t\tCLANG_WARN_UNUSED_PROPERTY = YES;
\t\t\t\tCLANG_WARN_UNUSED_VALUE = YES;
\t\t\t\tCLANG_WARN_UNUSED_VARIABLE = YES;
\t\t\t\tCODE_SIGNING_ALLOWED = NO;
\t\t\t\tCODE_SIGNING_REQUIRED = NO;
\t\t\t\tCODE_SIGN_STYLE = None;
\t\t\t\tCOPY_PHASE_STRIP = YES;
\t\t\t\tDEBUG_INFORMATION_FORMAT = dSYM;
\t\t\t\tENABLE_NS_ASSERTIONS = NO;
\t\t\t\tENABLE_STRICT_OBJC_MSGSEND = YES;
\t\t\t\tGCC_C_LANGUAGE_STANDARD = gnu11;
\t\t\t\tGCC_NO_COMMON = YES;
\t\t\t\tGCC_WARN_64_TO_32_BIT_CONVERSION = YES;
\t\t\t\tGCC_WARN_ABOUT_RETURN_TYPE = YES_ERROR;
\t\t\t\tGCC_WARN_UNINITIALIZED_AUTOS = YES_AGGRESSIVE;
\t\t\t\tGCC_WARN_UNUSED_FUNCTION = YES;
\t\t\t\tGCC_WARN_UNUSED_GETTER = YES;
\t\t\t\tIPHONEOS_DEPLOYMENT_TARGET = {DEPLOYMENT_TARGET};
\t\t\t\tONLY_ACTIVE_ARCH = NO;
\t\t\t\tOPTIMIZATION_LEVEL = 1;
\t\t\t\tPRODUCT_BUNDLE_IDENTIFIER = {BUNDLE_ID};
\t\t\t\tPRODUCT_NAME = {PROJECT_NAME};
\t\t\t\tSDKROOT = iphoneos;
\t\t\t\tSWIFT_ACTIVE_COMPILATION_CONDITIONS = RELEASE;
\t\t\t\tSWIFT_VERSION = {SWIFT_VERSION};
\t\t\t\tTARGETED_DEVICE_FAMILY = "1,2";
\t\t\t}};
\t\t\tname = Release;
\t\t}};
\t\t/* End XCBuildConfiguration section */
\n\t\t/* Begin XCConfigurationList section */
\t\t{build_config_list_id} /* Build configuration list for WhatsApp5s */ = {{
\t\t\tisa = XCConfigurationList;
\t\t\tbuildConfigurations = (
\t\t\t\t{debug_config_id} /* Debug */,
\t\t\t\t{release_config_id} /* Release */,
\t\t\t);
\t\t\tdefaultConfigurationIsVisible = 0;
\t\t\tdefaultConfigurationName = Release;
\t\t}};
\t\t/* End XCConfigurationList section */
\t}};
\trootObject = {project_id};
}}
"""

    with open(os.path.join(project_dir, "project.pbxproj"), "w") as f:
        f.write(project_content)

    print(f"Created {project_dir}/project.pbxproj")

def write_workspace():
    workspace_dir = "WhatsApp5s.xcworkspace/xcshareddata"
    os.makedirs(workspace_dir, exist_ok=True)

    workspace_content = f"""<?xml version="1.0" encoding="UTF-8"?>
<Workspace version = "1.0">
\t<FileRef location = "group:WhatsApp5s.xcodeproj" />
</Workspace>
"""

    with open(os.path.join(workspace_dir, "WorkspaceSettings.xcsettings"), "w") as f:
        f.write("")

    with open("WhatsApp5s.xcworkspace/contents.xcworkspacedata", "w") as f:
        f.write(workspace_content)

    print("Created WhatsApp5s.xcworkspace/contents.xcworkspacedata")

if __name__ == "__main__":
    write_project_file()
    write_workspace()
    print("Done!")