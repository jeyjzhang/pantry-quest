#!/usr/bin/env python3
"""
Generates PantryQuest.xcodeproj (project.pbxproj + shared scheme) from the
folders on disk, so the project file never drifts from the source tree.

Run from anywhere after adding, moving or deleting files:

    python3 tools/generate_xcodeproj.py

Swift files become sources, *.xcassets become resources. Object IDs are
derived from file paths, so regenerating is deterministic and diff-friendly.
"""
import hashlib
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PROJECT_NAME = "PantryQuest"
APP_DIR = "PantryQuest"
TEST_DIR = "PantryQuestTests"
BUNDLE_ID = "com.pantryquest.app"
DEPLOYMENT_TARGET = "17.0"
SAMPLE_STORE_ARGUMENT = "-PQUseSampleStore"


def uid(key: str) -> str:
    return hashlib.md5(key.encode("utf-8")).hexdigest()[:24].upper()


def quote(value: str) -> str:
    safe = all(c.isalnum() or c in "._/" for c in value) and value != ""
    if safe:
        return value
    escaped = value.replace("\\", "\\\\").replace('"', '\\"')
    return f'"{escaped}"'


def setting_value(value) -> str:
    if isinstance(value, list):
        inner = "".join(f"\t\t\t\t\t{quote(v)},\n" for v in value)
        return f"(\n{inner}\t\t\t\t)"
    return quote(value)


class Node:
    def __init__(self, name, rel_path, is_dir):
        self.name = name
        self.rel_path = rel_path
        self.is_dir = is_dir
        self.children = []
        self.id = uid(("group:" if is_dir else "file:") + rel_path)


def scan(rel_dir: str) -> Node:
    node = Node(os.path.basename(rel_dir), rel_dir, True)
    abs_dir = os.path.join(ROOT, rel_dir)
    entries = sorted(os.listdir(abs_dir), key=str.lower)
    dirs, files = [], []
    for entry in entries:
        if entry.startswith("."):
            continue
        rel = os.path.join(rel_dir, entry)
        full = os.path.join(ROOT, rel)
        if os.path.isdir(full) and not entry.endswith(".xcassets"):
            dirs.append(scan(rel))
        elif entry.endswith(".swift") or entry.endswith(".xcassets"):
            files.append(Node(entry, rel, False))
    node.children = dirs + files
    return node


def walk_files(node: Node):
    for child in node.children:
        if child.is_dir:
            yield from walk_files(child)
        else:
            yield child


def file_type(name: str) -> str:
    if name.endswith(".swift"):
        return "sourcecode.swift"
    if name.endswith(".xcassets"):
        return "folder.assetcatalog"
    return "text"


def main():
    app_tree = scan(APP_DIR)
    test_tree = scan(TEST_DIR)

    ids = {k: uid(k) for k in [
        "project", "mainGroup", "productsGroup", "appProduct", "testProduct",
        "appTarget", "testTarget", "appSources", "appResources", "appFrameworks",
        "testSources", "testResources", "testFrameworks", "proxy", "targetDependency",
        "projectConfigList", "appConfigList", "testConfigList",
        "projectDebug", "projectRelease", "appDebug", "appRelease", "testDebug", "testRelease",
    ]}

    app_files = list(walk_files(app_tree))
    test_files = list(walk_files(test_tree))

    lines = []
    w = lines.append
    w("// !$*UTF8*$!")
    w("{")
    w("\tarchiveVersion = 1;")
    w("\tclasses = {\n\t};")
    w("\tobjectVersion = 56;")
    w("\tobjects = {")

    # PBXBuildFile
    w("\n/* Begin PBXBuildFile section */")
    for target, files in (("app", app_files), ("test", test_files)):
        for f in files:
            phase = "Resources" if f.name.endswith(".xcassets") else "Sources"
            bid = uid(f"build:{target}:{f.rel_path}")
            w(f"\t\t{bid} /* {f.name} in {phase} */ = {{isa = PBXBuildFile; fileRef = {f.id} /* {f.name} */; }};")
    w("/* End PBXBuildFile section */")

    # PBXContainerItemProxy
    w("\n/* Begin PBXContainerItemProxy section */")
    w(f"\t\t{ids['proxy']} /* PBXContainerItemProxy */ = {{isa = PBXContainerItemProxy; containerPortal = {ids['project']} /* Project object */; proxyType = 1; remoteGlobalIDString = {ids['appTarget']}; remoteInfo = {PROJECT_NAME}; }};")
    w("/* End PBXContainerItemProxy section */")

    # PBXFileReference
    w("\n/* Begin PBXFileReference section */")
    for f in app_files + test_files:
        w(f"\t\t{f.id} /* {f.name} */ = {{isa = PBXFileReference; lastKnownFileType = {file_type(f.name)}; path = {quote(f.name)}; sourceTree = \"<group>\"; }};")
    w(f"\t\t{ids['appProduct']} /* {PROJECT_NAME}.app */ = {{isa = PBXFileReference; explicitFileType = wrapper.application; includeInIndex = 0; path = {PROJECT_NAME}.app; sourceTree = BUILT_PRODUCTS_DIR; }};")
    w(f"\t\t{ids['testProduct']} /* {TEST_DIR}.xctest */ = {{isa = PBXFileReference; explicitFileType = wrapper.cfbundle; includeInIndex = 0; path = {TEST_DIR}.xctest; sourceTree = BUILT_PRODUCTS_DIR; }};")
    w("/* End PBXFileReference section */")

    # PBXFrameworksBuildPhase
    w("\n/* Begin PBXFrameworksBuildPhase section */")
    for key in ("appFrameworks", "testFrameworks"):
        w(f"\t\t{ids[key]} /* Frameworks */ = {{isa = PBXFrameworksBuildPhase; buildActionMask = 2147483647; files = (\n\t\t\t); runOnlyForDeploymentPostprocessing = 0; }};")
    w("/* End PBXFrameworksBuildPhase section */")

    # PBXGroup
    w("\n/* Begin PBXGroup section */")

    def emit_group(node: Node):
        children = "".join(f"\t\t\t\t{c.id} /* {c.name} */,\n" for c in node.children)
        w(f"\t\t{node.id} /* {node.name} */ = {{\n\t\t\tisa = PBXGroup;\n\t\t\tchildren = (\n{children}\t\t\t);\n\t\t\tpath = {quote(node.name)};\n\t\t\tsourceTree = \"<group>\";\n\t\t}};")
        for c in node.children:
            if c.is_dir:
                emit_group(c)

    w(f"\t\t{ids['mainGroup']} = {{\n\t\t\tisa = PBXGroup;\n\t\t\tchildren = (\n\t\t\t\t{app_tree.id} /* {APP_DIR} */,\n\t\t\t\t{test_tree.id} /* {TEST_DIR} */,\n\t\t\t\t{ids['productsGroup']} /* Products */,\n\t\t\t);\n\t\t\tsourceTree = \"<group>\";\n\t\t}};")
    w(f"\t\t{ids['productsGroup']} /* Products */ = {{\n\t\t\tisa = PBXGroup;\n\t\t\tchildren = (\n\t\t\t\t{ids['appProduct']} /* {PROJECT_NAME}.app */,\n\t\t\t\t{ids['testProduct']} /* {TEST_DIR}.xctest */,\n\t\t\t);\n\t\t\tname = Products;\n\t\t\tsourceTree = \"<group>\";\n\t\t}};")
    emit_group(app_tree)
    emit_group(test_tree)
    w("/* End PBXGroup section */")

    # PBXNativeTarget
    w("\n/* Begin PBXNativeTarget section */")
    w(f"\t\t{ids['appTarget']} /* {PROJECT_NAME} */ = {{\n\t\t\tisa = PBXNativeTarget;\n\t\t\tbuildConfigurationList = {ids['appConfigList']};\n\t\t\tbuildPhases = (\n\t\t\t\t{ids['appSources']} /* Sources */,\n\t\t\t\t{ids['appFrameworks']} /* Frameworks */,\n\t\t\t\t{ids['appResources']} /* Resources */,\n\t\t\t);\n\t\t\tbuildRules = (\n\t\t\t);\n\t\t\tdependencies = (\n\t\t\t);\n\t\t\tname = {PROJECT_NAME};\n\t\t\tproductName = {PROJECT_NAME};\n\t\t\tproductReference = {ids['appProduct']} /* {PROJECT_NAME}.app */;\n\t\t\tproductType = \"com.apple.product-type.application\";\n\t\t}};")
    w(f"\t\t{ids['testTarget']} /* {TEST_DIR} */ = {{\n\t\t\tisa = PBXNativeTarget;\n\t\t\tbuildConfigurationList = {ids['testConfigList']};\n\t\t\tbuildPhases = (\n\t\t\t\t{ids['testSources']} /* Sources */,\n\t\t\t\t{ids['testFrameworks']} /* Frameworks */,\n\t\t\t\t{ids['testResources']} /* Resources */,\n\t\t\t);\n\t\t\tbuildRules = (\n\t\t\t);\n\t\t\tdependencies = (\n\t\t\t\t{ids['targetDependency']} /* PBXTargetDependency */,\n\t\t\t);\n\t\t\tname = {TEST_DIR};\n\t\t\tproductName = {TEST_DIR};\n\t\t\tproductReference = {ids['testProduct']} /* {TEST_DIR}.xctest */;\n\t\t\tproductType = \"com.apple.product-type.bundle.unit-test\";\n\t\t}};")
    w("/* End PBXNativeTarget section */")

    # PBXProject
    w("\n/* Begin PBXProject section */")
    w(f"\t\t{ids['project']} /* Project object */ = {{\n\t\t\tisa = PBXProject;\n\t\t\tattributes = {{\n\t\t\t\tBuildIndependentTargetsInParallel = 1;\n\t\t\t\tLastSwiftUpdateCheck = 1540;\n\t\t\t\tLastUpgradeCheck = 1540;\n\t\t\t\tTargetAttributes = {{\n\t\t\t\t\t{ids['appTarget']} = {{\n\t\t\t\t\t\tCreatedOnToolsVersion = 15.4;\n\t\t\t\t\t}};\n\t\t\t\t\t{ids['testTarget']} = {{\n\t\t\t\t\t\tCreatedOnToolsVersion = 15.4;\n\t\t\t\t\t\tTestTargetID = {ids['appTarget']};\n\t\t\t\t\t}};\n\t\t\t\t}};\n\t\t\t}};\n\t\t\tbuildConfigurationList = {ids['projectConfigList']};\n\t\t\tcompatibilityVersion = \"Xcode 14.0\";\n\t\t\tdevelopmentRegion = en;\n\t\t\thasScannedForEncodings = 0;\n\t\t\tknownRegions = (\n\t\t\t\ten,\n\t\t\t\tBase,\n\t\t\t);\n\t\t\tmainGroup = {ids['mainGroup']};\n\t\t\tproductRefGroup = {ids['productsGroup']} /* Products */;\n\t\t\tprojectDirPath = \"\";\n\t\t\tprojectRoot = \"\";\n\t\t\ttargets = (\n\t\t\t\t{ids['appTarget']} /* {PROJECT_NAME} */,\n\t\t\t\t{ids['testTarget']} /* {TEST_DIR} */,\n\t\t\t);\n\t\t}};")
    w("/* End PBXProject section */")

    # Resources / Sources phases
    def emit_phase(isa, phase_id, label, target, files, want_resources):
        entries = ""
        for f in files:
            is_res = f.name.endswith(".xcassets")
            if is_res == want_resources:
                entries += f"\t\t\t\t{uid(f'build:{target}:{f.rel_path}')} /* {f.name} in {label} */,\n"
        w(f"\t\t{phase_id} /* {label} */ = {{\n\t\t\tisa = {isa};\n\t\t\tbuildActionMask = 2147483647;\n\t\t\tfiles = (\n{entries}\t\t\t);\n\t\t\trunOnlyForDeploymentPostprocessing = 0;\n\t\t}};")

    w("\n/* Begin PBXResourcesBuildPhase section */")
    emit_phase("PBXResourcesBuildPhase", ids["appResources"], "Resources", "app", app_files, True)
    emit_phase("PBXResourcesBuildPhase", ids["testResources"], "Resources", "test", test_files, True)
    w("/* End PBXResourcesBuildPhase section */")

    w("\n/* Begin PBXSourcesBuildPhase section */")
    emit_phase("PBXSourcesBuildPhase", ids["appSources"], "Sources", "app", app_files, False)
    emit_phase("PBXSourcesBuildPhase", ids["testSources"], "Sources", "test", test_files, False)
    w("/* End PBXSourcesBuildPhase section */")

    w("\n/* Begin PBXTargetDependency section */")
    w(f"\t\t{ids['targetDependency']} /* PBXTargetDependency */ = {{isa = PBXTargetDependency; target = {ids['appTarget']} /* {PROJECT_NAME} */; targetProxy = {ids['proxy']} /* PBXContainerItemProxy */; }};")
    w("/* End PBXTargetDependency section */")

    # Build configurations
    common_project = {
        "ALWAYS_SEARCH_USER_PATHS": "NO",
        "ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS": "YES",
        "CLANG_ENABLE_MODULES": "YES",
        "CLANG_ENABLE_OBJC_ARC": "YES",
        "CLANG_WARN_DOCUMENTATION_COMMENTS": "YES",
        "CLANG_WARN_UNGUARDED_AVAILABILITY": "YES_AGGRESSIVE",
        "ENABLE_STRICT_OBJC_MSGSEND": "YES",
        "ENABLE_USER_SCRIPT_SANDBOXING": "YES",
        "GCC_NO_COMMON_BLOCKS": "YES",
        "IPHONEOS_DEPLOYMENT_TARGET": DEPLOYMENT_TARGET,
        "LOCALIZATION_PREFERS_STRING_CATALOGS": "YES",
        "SDKROOT": "iphoneos",
    }
    project_debug = dict(common_project, **{
        "COPY_PHASE_STRIP": "NO",
        "DEBUG_INFORMATION_FORMAT": "dwarf",
        "ENABLE_TESTABILITY": "YES",
        "GCC_OPTIMIZATION_LEVEL": "0",
        "GCC_PREPROCESSOR_DEFINITIONS": ["DEBUG=1", "$(inherited)"],
        "MTL_ENABLE_DEBUG_INFO": "INCLUDE_SOURCE",
        "ONLY_ACTIVE_ARCH": "YES",
        "SWIFT_ACTIVE_COMPILATION_CONDITIONS": "DEBUG $(inherited)",
        "SWIFT_OPTIMIZATION_LEVEL": "-Onone",
    })
    project_release = dict(common_project, **{
        "COPY_PHASE_STRIP": "NO",
        "DEBUG_INFORMATION_FORMAT": "dwarf-with-dsym",
        "ENABLE_NS_ASSERTIONS": "NO",
        "MTL_ENABLE_DEBUG_INFO": "NO",
        "SWIFT_COMPILATION_MODE": "wholemodule",
        "VALIDATE_PRODUCT": "YES",
    })
    app_common = {
        "ASSETCATALOG_COMPILER_APPICON_NAME": "AppIcon",
        "ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME": "AccentColor",
        "CODE_SIGN_STYLE": "Automatic",
        "CURRENT_PROJECT_VERSION": "1",
        "ENABLE_PREVIEWS": "YES",
        "GENERATE_INFOPLIST_FILE": "YES",
        "INFOPLIST_KEY_CFBundleDisplayName": "Pantry Quest",
        "INFOPLIST_KEY_LSApplicationCategoryType": "public.app-category.food-and-drink",
        "INFOPLIST_KEY_UIApplicationSceneManifest_Generation": "YES",
        "INFOPLIST_KEY_UIApplicationSupportsIndirectInputEvents": "YES",
        "INFOPLIST_KEY_UILaunchScreen_Generation": "YES",
        "INFOPLIST_KEY_UISupportedInterfaceOrientations_iPhone": "UIInterfaceOrientationPortrait UIInterfaceOrientationLandscapeLeft UIInterfaceOrientationLandscapeRight",
        "LD_RUNPATH_SEARCH_PATHS": ["$(inherited)", "@executable_path/Frameworks"],
        "MARKETING_VERSION": "0.1.0",
        "PRODUCT_BUNDLE_IDENTIFIER": BUNDLE_ID,
        "PRODUCT_NAME": "$(TARGET_NAME)",
        "SWIFT_EMIT_LOC_STRINGS": "YES",
        "SWIFT_VERSION": "5.0",
        "TARGETED_DEVICE_FAMILY": "1",
    }
    test_common = {
        "BUNDLE_LOADER": "$(TEST_HOST)",
        "CODE_SIGN_STYLE": "Automatic",
        "CURRENT_PROJECT_VERSION": "1",
        "GENERATE_INFOPLIST_FILE": "YES",
        "MARKETING_VERSION": "0.1.0",
        "PRODUCT_BUNDLE_IDENTIFIER": BUNDLE_ID + ".tests",
        "PRODUCT_NAME": "$(TARGET_NAME)",
        "SWIFT_EMIT_LOC_STRINGS": "NO",
        "SWIFT_VERSION": "5.0",
        "TARGETED_DEVICE_FAMILY": "1",
        "TEST_HOST": f"$(BUILT_PRODUCTS_DIR)/{PROJECT_NAME}.app/$(BUNDLE_EXECUTABLE_FOLDER_PATH)/{PROJECT_NAME}",
    }

    w("\n/* Begin XCBuildConfiguration section */")

    def emit_config(config_id, name, settings):
        body = "".join(f"\t\t\t\t{k} = {setting_value(v)};\n" for k, v in sorted(settings.items()))
        w(f"\t\t{config_id} /* {name} */ = {{\n\t\t\tisa = XCBuildConfiguration;\n\t\t\tbuildSettings = {{\n{body}\t\t\t}};\n\t\t\tname = {name};\n\t\t}};")

    emit_config(ids["projectDebug"], "Debug", project_debug)
    emit_config(ids["projectRelease"], "Release", project_release)
    emit_config(ids["appDebug"], "Debug", app_common)
    emit_config(ids["appRelease"], "Release", app_common)
    emit_config(ids["testDebug"], "Debug", test_common)
    emit_config(ids["testRelease"], "Release", test_common)
    w("/* End XCBuildConfiguration section */")

    w("\n/* Begin XCConfigurationList section */")
    for list_key, debug_key, release_key in (
        ("projectConfigList", "projectDebug", "projectRelease"),
        ("appConfigList", "appDebug", "appRelease"),
        ("testConfigList", "testDebug", "testRelease"),
    ):
        w(f"\t\t{ids[list_key]} = {{\n\t\t\tisa = XCConfigurationList;\n\t\t\tbuildConfigurations = (\n\t\t\t\t{ids[debug_key]} /* Debug */,\n\t\t\t\t{ids[release_key]} /* Release */,\n\t\t\t);\n\t\t\tdefaultConfigurationIsVisible = 0;\n\t\t\tdefaultConfigurationName = Release;\n\t\t}};")
    w("/* End XCConfigurationList section */")

    w("\t};")
    w(f"\trootObject = {ids['project']} /* Project object */;")
    w("}")

    proj_dir = os.path.join(ROOT, f"{PROJECT_NAME}.xcodeproj")
    os.makedirs(proj_dir, exist_ok=True)
    with open(os.path.join(proj_dir, "project.pbxproj"), "w", encoding="utf-8") as fh:
        fh.write("\n".join(lines) + "\n")

    write_scheme(proj_dir, ids)
    print(f"Wrote {PROJECT_NAME}.xcodeproj with {len(app_files)} app files and {len(test_files)} test files.")


def write_scheme(proj_dir: str, ids: dict):
    container = f"container:{PROJECT_NAME}.xcodeproj"
    app_ref = f'''<BuildableReference
               BuildableIdentifier = "primary"
               BlueprintIdentifier = "{ids['appTarget']}"
               BuildableName = "{PROJECT_NAME}.app"
               BlueprintName = "{PROJECT_NAME}"
               ReferencedContainer = "{container}">
            </BuildableReference>'''
    test_ref = f'''<BuildableReference
               BuildableIdentifier = "primary"
               BlueprintIdentifier = "{ids['testTarget']}"
               BuildableName = "{TEST_DIR}.xctest"
               BlueprintName = "{TEST_DIR}"
               ReferencedContainer = "{container}">
            </BuildableReference>'''
    scheme = f'''<?xml version="1.0" encoding="UTF-8"?>
<Scheme
   LastUpgradeVersion = "1540"
   version = "1.7">
   <BuildAction
      parallelizeBuildables = "YES"
      buildImplicitDependencies = "YES">
      <BuildActionEntries>
         <BuildActionEntry
            buildForTesting = "YES"
            buildForRunning = "YES"
            buildForProfiling = "YES"
            buildForArchiving = "YES"
            buildForAnalyzing = "YES">
            {app_ref}
         </BuildActionEntry>
      </BuildActionEntries>
   </BuildAction>
   <TestAction
      buildConfiguration = "Debug"
      selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB"
      selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB"
      shouldUseLaunchSchemeArgsEnv = "NO">
      <Testables>
         <TestableReference
            skipped = "NO">
            {test_ref}
         </TestableReference>
      </Testables>
   </TestAction>
   <LaunchAction
      buildConfiguration = "Debug"
      selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB"
      selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB"
      launchStyle = "0"
      useCustomWorkingDirectory = "NO"
      ignoresPersistentStateOnLaunch = "NO"
      debugDocumentVersioning = "YES"
      debugServiceExtension = "internal"
      allowLocationSimulation = "YES">
      <BuildableProductRunnable
         runnableDebuggingMode = "0">
         {app_ref}
      </BuildableProductRunnable>
      <CommandLineArguments>
         <CommandLineArgument
            argument = "{SAMPLE_STORE_ARGUMENT}"
            isEnabled = "YES">
         </CommandLineArgument>
      </CommandLineArguments>
   </LaunchAction>
   <ProfileAction
      buildConfiguration = "Release"
      shouldUseLaunchSchemeArgsEnv = "YES"
      savedToolIdentifier = ""
      useCustomWorkingDirectory = "NO"
      debugDocumentVersioning = "YES">
      <BuildableProductRunnable
         runnableDebuggingMode = "0">
         {app_ref}
      </BuildableProductRunnable>
   </ProfileAction>
   <AnalyzeAction
      buildConfiguration = "Debug">
   </AnalyzeAction>
   <ArchiveAction
      buildConfiguration = "Release"
      revealArchiveInOrganizer = "YES">
   </ArchiveAction>
</Scheme>
'''
    scheme_dir = os.path.join(proj_dir, "xcshareddata", "xcschemes")
    os.makedirs(scheme_dir, exist_ok=True)
    with open(os.path.join(scheme_dir, f"{PROJECT_NAME}.xcscheme"), "w", encoding="utf-8") as fh:
        fh.write(scheme)


if __name__ == "__main__":
    main()
