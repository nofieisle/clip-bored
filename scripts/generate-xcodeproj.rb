#!/usr/bin/env ruby

require "digest/sha1"
require "fileutils"

ROOT_DIR = File.expand_path("..", __dir__)
PROJECT_NAME = "ClipBored"
PROJECT_DIR = File.join(ROOT_DIR, "#{PROJECT_NAME}.xcodeproj")
WORKSPACE_DIR = File.join(PROJECT_DIR, "project.xcworkspace")
SCHEME_DIR = File.join(PROJECT_DIR, "xcshareddata", "xcschemes")

APP_TARGET_ID = "A00000000000000000000001"
TEST_TARGET_ID = "A00000000000000000000002"
PROJECT_ID = "A00000000000000000000003"
MAIN_GROUP_ID = "A00000000000000000000004"
PRODUCTS_GROUP_ID = "A00000000000000000000005"
APP_GROUP_ID = "A00000000000000000000006"
TESTS_GROUP_ID = "A00000000000000000000007"
CONFIG_GROUP_ID = "A00000000000000000000008"
RESOURCES_GROUP_ID = "A00000000000000000000009"
PROJECT_CONFIG_LIST_ID = "A0000000000000000000000A"
APP_CONFIG_LIST_ID = "A0000000000000000000000B"
TEST_CONFIG_LIST_ID = "A0000000000000000000000C"
APP_SOURCES_PHASE_ID = "A0000000000000000000000D"
APP_FRAMEWORKS_PHASE_ID = "A0000000000000000000000E"
APP_RESOURCES_PHASE_ID = "A0000000000000000000000F"
TEST_SOURCES_PHASE_ID = "A00000000000000000000010"
TEST_FRAMEWORKS_PHASE_ID = "A00000000000000000000011"
TEST_RESOURCES_PHASE_ID = "A00000000000000000000012"
APP_PRODUCT_REF_ID = "A00000000000000000000013"
TEST_PRODUCT_REF_ID = "A00000000000000000000014"
CONTAINER_PROXY_ID = "A00000000000000000000015"
TARGET_DEPENDENCY_ID = "A00000000000000000000016"
PROJECT_DEBUG_CONFIG_ID = "A00000000000000000000017"
PROJECT_RELEASE_CONFIG_ID = "A00000000000000000000018"
APP_DEBUG_CONFIG_ID = "A00000000000000000000019"
APP_RELEASE_CONFIG_ID = "A0000000000000000000001A"
TEST_DEBUG_CONFIG_ID = "A0000000000000000000001B"
TEST_RELEASE_CONFIG_ID = "A0000000000000000000001C"

APP_SOURCES = Dir.glob(File.join(ROOT_DIR, "ClipBored", "*.swift")).sort
TEST_SOURCES = Dir.glob(File.join(ROOT_DIR, "ClipBoredTests", "*.swift")).sort

def xid(label)
  Digest::SHA1.hexdigest(label)[0, 24].upcase
end

def rel(path)
  path.delete_prefix("#{ROOT_DIR}/")
end

APP_SOURCE_REFS = APP_SOURCES.to_h { |path| [path, xid("fileref:#{rel(path)}")] }
APP_SOURCE_BUILDS = APP_SOURCES.to_h { |path| [path, xid("build:app:#{rel(path)}")] }
TEST_SOURCE_REFS = TEST_SOURCES.to_h { |path| [path, xid("fileref:#{rel(path)}")] }
TEST_SOURCE_BUILDS = TEST_SOURCES.to_h { |path| [path, xid("build:test:#{rel(path)}")] }

INFO_PLIST_PATH = File.join(ROOT_DIR, "ClipBored", "Resources", "Info.plist")
BASE_XCCONFIG_PATH = File.join(ROOT_DIR, "Config", "Base.xcconfig")
DEBUG_XCCONFIG_PATH = File.join(ROOT_DIR, "Config", "Debug.xcconfig")
RELEASE_XCCONFIG_PATH = File.join(ROOT_DIR, "Config", "Release.xcconfig")

INFO_PLIST_REF_ID = xid("fileref:#{rel(INFO_PLIST_PATH)}")
BASE_XCCONFIG_REF_ID = xid("fileref:#{rel(BASE_XCCONFIG_PATH)}")
DEBUG_XCCONFIG_REF_ID = xid("fileref:#{rel(DEBUG_XCCONFIG_PATH)}")
RELEASE_XCCONFIG_REF_ID = xid("fileref:#{rel(RELEASE_XCCONFIG_PATH)}")

def file_ref(id, name:, path:, type:)
  <<~TEXT
  		#{id} = {isa = PBXFileReference; lastKnownFileType = #{type}; name = #{name}; path = #{path}; sourceTree = "<group>"; };
  TEXT
end

objects = []

APP_SOURCE_REFS.each do |path, id|
  basename = File.basename(path)
  objects << file_ref(id, name: basename, path: basename, type: "sourcecode.swift")
end

TEST_SOURCE_REFS.each do |path, id|
  basename = File.basename(path)
  objects << file_ref(id, name: basename, path: basename, type: "sourcecode.swift")
end

objects << file_ref(INFO_PLIST_REF_ID, name: "Info.plist", path: "Info.plist", type: "text.plist.xml")
objects << file_ref(BASE_XCCONFIG_REF_ID, name: "Base.xcconfig", path: "Base.xcconfig", type: "text.xcconfig")
objects << file_ref(DEBUG_XCCONFIG_REF_ID, name: "Debug.xcconfig", path: "Debug.xcconfig", type: "text.xcconfig")
objects << file_ref(RELEASE_XCCONFIG_REF_ID, name: "Release.xcconfig", path: "Release.xcconfig", type: "text.xcconfig")
objects << <<~TEXT
		#{APP_PRODUCT_REF_ID} = {isa = PBXFileReference; explicitFileType = wrapper.application; path = ClipBored.app; sourceTree = BUILT_PRODUCTS_DIR; };
		#{TEST_PRODUCT_REF_ID} = {isa = PBXFileReference; explicitFileType = wrapper.cfbundle; path = ClipBoredTests.xctest; sourceTree = BUILT_PRODUCTS_DIR; };
TEXT

APP_SOURCE_BUILDS.each do |path, id|
  objects << <<~TEXT
		#{id} = {isa = PBXBuildFile; fileRef = #{APP_SOURCE_REFS.fetch(path)}; };
  TEXT
end

TEST_SOURCE_BUILDS.each do |path, id|
  objects << <<~TEXT
		#{id} = {isa = PBXBuildFile; fileRef = #{TEST_SOURCE_REFS.fetch(path)}; };
  TEXT
end

objects << <<~TEXT
		#{MAIN_GROUP_ID} = {
			isa = PBXGroup;
			children = (
				#{APP_GROUP_ID},
				#{TESTS_GROUP_ID},
				#{CONFIG_GROUP_ID},
				#{PRODUCTS_GROUP_ID},
			);
			sourceTree = "<group>";
		};
		#{APP_GROUP_ID} = {
			isa = PBXGroup;
			children = (
				#{APP_SOURCE_REFS.values.join(",\n\t\t\t\t")},
				#{RESOURCES_GROUP_ID},
			);
			path = ClipBored;
			sourceTree = "<group>";
		};
		#{RESOURCES_GROUP_ID} = {
			isa = PBXGroup;
			children = (
				#{INFO_PLIST_REF_ID},
			);
			path = Resources;
			sourceTree = "<group>";
		};
		#{TESTS_GROUP_ID} = {
			isa = PBXGroup;
			children = (
				#{TEST_SOURCE_REFS.values.join(",\n\t\t\t\t")},
			);
			path = ClipBoredTests;
			sourceTree = "<group>";
		};
		#{CONFIG_GROUP_ID} = {
			isa = PBXGroup;
			children = (
				#{BASE_XCCONFIG_REF_ID},
				#{DEBUG_XCCONFIG_REF_ID},
				#{RELEASE_XCCONFIG_REF_ID},
			);
			path = Config;
			sourceTree = "<group>";
		};
		#{PRODUCTS_GROUP_ID} = {
			isa = PBXGroup;
			children = (
				#{APP_PRODUCT_REF_ID},
				#{TEST_PRODUCT_REF_ID},
			);
			name = Products;
			sourceTree = "<group>";
		};
TEXT

objects << <<~TEXT
		#{APP_SOURCES_PHASE_ID} = {
			isa = PBXSourcesBuildPhase;
			buildActionMask = 2147483647;
			files = (
				#{APP_SOURCE_BUILDS.values.join(",\n\t\t\t\t")},
			);
			runOnlyForDeploymentPostprocessing = 0;
		};
		#{APP_FRAMEWORKS_PHASE_ID} = {
			isa = PBXFrameworksBuildPhase;
			buildActionMask = 2147483647;
			files = (
			);
			runOnlyForDeploymentPostprocessing = 0;
		};
		#{APP_RESOURCES_PHASE_ID} = {
			isa = PBXResourcesBuildPhase;
			buildActionMask = 2147483647;
			files = (
			);
			runOnlyForDeploymentPostprocessing = 0;
		};
		#{TEST_SOURCES_PHASE_ID} = {
			isa = PBXSourcesBuildPhase;
			buildActionMask = 2147483647;
			files = (
				#{TEST_SOURCE_BUILDS.values.join(",\n\t\t\t\t")},
			);
			runOnlyForDeploymentPostprocessing = 0;
		};
		#{TEST_FRAMEWORKS_PHASE_ID} = {
			isa = PBXFrameworksBuildPhase;
			buildActionMask = 2147483647;
			files = (
			);
			runOnlyForDeploymentPostprocessing = 0;
		};
		#{TEST_RESOURCES_PHASE_ID} = {
			isa = PBXResourcesBuildPhase;
			buildActionMask = 2147483647;
			files = (
			);
			runOnlyForDeploymentPostprocessing = 0;
		};
TEXT

objects << <<~TEXT
		#{CONTAINER_PROXY_ID} = {
			isa = PBXContainerItemProxy;
			containerPortal = #{PROJECT_ID};
			proxyType = 1;
			remoteGlobalIDString = #{APP_TARGET_ID};
			remoteInfo = ClipBored;
		};
		#{TARGET_DEPENDENCY_ID} = {
			isa = PBXTargetDependency;
			target = #{APP_TARGET_ID};
			targetProxy = #{CONTAINER_PROXY_ID};
		};
TEXT

objects << <<~TEXT
		#{APP_TARGET_ID} = {
			isa = PBXNativeTarget;
			buildConfigurationList = #{APP_CONFIG_LIST_ID};
			buildPhases = (
				#{APP_SOURCES_PHASE_ID},
				#{APP_FRAMEWORKS_PHASE_ID},
				#{APP_RESOURCES_PHASE_ID},
			);
			buildRules = (
			);
			dependencies = (
			);
			name = ClipBored;
			productName = ClipBored;
			productReference = #{APP_PRODUCT_REF_ID};
			productType = "com.apple.product-type.application";
		};
		#{TEST_TARGET_ID} = {
			isa = PBXNativeTarget;
			buildConfigurationList = #{TEST_CONFIG_LIST_ID};
			buildPhases = (
				#{TEST_SOURCES_PHASE_ID},
				#{TEST_FRAMEWORKS_PHASE_ID},
				#{TEST_RESOURCES_PHASE_ID},
			);
			buildRules = (
			);
			dependencies = (
				#{TARGET_DEPENDENCY_ID},
			);
			name = ClipBoredTests;
			productName = ClipBoredTests;
			productReference = #{TEST_PRODUCT_REF_ID};
			productType = "com.apple.product-type.bundle.unit-test";
		};
TEXT

objects << <<~TEXT
		#{PROJECT_DEBUG_CONFIG_ID} = {
			isa = XCBuildConfiguration;
			buildSettings = {
			};
			name = Debug;
		};
		#{PROJECT_RELEASE_CONFIG_ID} = {
			isa = XCBuildConfiguration;
			buildSettings = {
			};
			name = Release;
		};
		#{APP_DEBUG_CONFIG_ID} = {
			isa = XCBuildConfiguration;
			baseConfigurationReference = #{DEBUG_XCCONFIG_REF_ID};
			buildSettings = {
			};
			name = Debug;
		};
		#{APP_RELEASE_CONFIG_ID} = {
			isa = XCBuildConfiguration;
			baseConfigurationReference = #{RELEASE_XCCONFIG_REF_ID};
			buildSettings = {
			};
			name = Release;
		};
		#{TEST_DEBUG_CONFIG_ID} = {
			isa = XCBuildConfiguration;
			buildSettings = {
				BUNDLE_LOADER = "$(TEST_HOST)";
				CODE_SIGN_STYLE = Automatic;
				GENERATE_INFOPLIST_FILE = YES;
				MACOSX_DEPLOYMENT_TARGET = 14.0;
				PRODUCT_BUNDLE_IDENTIFIER = io.github.clipbored.tests;
				PRODUCT_NAME = "$(TARGET_NAME)";
				SWIFT_VERSION = 6.0;
				TEST_HOST = "$(BUILT_PRODUCTS_DIR)/ClipBored.app/Contents/MacOS/ClipBored";
			};
			name = Debug;
		};
		#{TEST_RELEASE_CONFIG_ID} = {
			isa = XCBuildConfiguration;
			buildSettings = {
				BUNDLE_LOADER = "$(TEST_HOST)";
				CODE_SIGN_STYLE = Automatic;
				GENERATE_INFOPLIST_FILE = YES;
				MACOSX_DEPLOYMENT_TARGET = 14.0;
				PRODUCT_BUNDLE_IDENTIFIER = io.github.clipbored.tests;
				PRODUCT_NAME = "$(TARGET_NAME)";
				SWIFT_VERSION = 6.0;
				TEST_HOST = "$(BUILT_PRODUCTS_DIR)/ClipBored.app/Contents/MacOS/ClipBored";
			};
			name = Release;
		};
		#{PROJECT_CONFIG_LIST_ID} = {
			isa = XCConfigurationList;
			buildConfigurations = (
				#{PROJECT_DEBUG_CONFIG_ID},
				#{PROJECT_RELEASE_CONFIG_ID},
			);
			defaultConfigurationIsVisible = 0;
			defaultConfigurationName = Release;
		};
		#{APP_CONFIG_LIST_ID} = {
			isa = XCConfigurationList;
			buildConfigurations = (
				#{APP_DEBUG_CONFIG_ID},
				#{APP_RELEASE_CONFIG_ID},
			);
			defaultConfigurationIsVisible = 0;
			defaultConfigurationName = Release;
		};
		#{TEST_CONFIG_LIST_ID} = {
			isa = XCConfigurationList;
			buildConfigurations = (
				#{TEST_DEBUG_CONFIG_ID},
				#{TEST_RELEASE_CONFIG_ID},
			);
			defaultConfigurationIsVisible = 0;
			defaultConfigurationName = Release;
		};
TEXT

objects << <<~TEXT
		#{PROJECT_ID} = {
			isa = PBXProject;
			attributes = {
				BuildIndependentTargetsInParallel = 1;
				LastSwiftUpdateCheck = 1610;
				LastUpgradeCheck = 1610;
				TargetAttributes = {
					#{APP_TARGET_ID} = {
						CreatedOnToolsVersion = 16.1;
						ProvisioningStyle = Automatic;
					};
					#{TEST_TARGET_ID} = {
						CreatedOnToolsVersion = 16.1;
						TestTargetID = #{APP_TARGET_ID};
					};
				};
			};
			buildConfigurationList = #{PROJECT_CONFIG_LIST_ID};
			compatibilityVersion = "Xcode 15.0";
			developmentRegion = en;
			hasScannedForEncodings = 0;
			knownRegions = (
				en,
				Base,
			);
			mainGroup = #{MAIN_GROUP_ID};
			productRefGroup = #{PRODUCTS_GROUP_ID};
			projectDirPath = "";
			projectRoot = "";
			targets = (
				#{APP_TARGET_ID},
				#{TEST_TARGET_ID},
			);
		};
TEXT

project_contents = <<~PBXPROJ
// !$*UTF8*$!
{
	archiveVersion = 1;
	classes = {
	};
	objectVersion = 56;
	objects = {
#{objects.join("\n")}
	};
	rootObject = #{PROJECT_ID};
}
PBXPROJ

workspace_contents = <<~XML
<?xml version="1.0" encoding="UTF-8"?>
<Workspace
   version = "1.0">
   <FileRef
      location = "self:">
   </FileRef>
</Workspace>
XML

scheme_contents = <<~XML
<?xml version="1.0" encoding="UTF-8"?>
<Scheme
   LastUpgradeVersion = "1610"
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
            <BuildableReference
               BuildableIdentifier = "primary"
               BlueprintIdentifier = "#{APP_TARGET_ID}"
               BuildableName = "ClipBored.app"
               BlueprintName = "ClipBored"
               ReferencedContainer = "container:ClipBored.xcodeproj">
            </BuildableReference>
         </BuildActionEntry>
         <BuildActionEntry
            buildForTesting = "YES"
            buildForRunning = "NO"
            buildForProfiling = "NO"
            buildForArchiving = "NO"
            buildForAnalyzing = "YES">
            <BuildableReference
               BuildableIdentifier = "primary"
               BlueprintIdentifier = "#{TEST_TARGET_ID}"
               BuildableName = "ClipBoredTests.xctest"
               BlueprintName = "ClipBoredTests"
               ReferencedContainer = "container:ClipBored.xcodeproj">
            </BuildableReference>
         </BuildActionEntry>
      </BuildActionEntries>
   </BuildAction>
   <TestAction
      buildConfiguration = "Debug"
      selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB"
      selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB"
      shouldUseLaunchSchemeArgsEnv = "YES">
      <Testables>
         <TestableReference
            skipped = "NO">
            <BuildableReference
               BuildableIdentifier = "primary"
               BlueprintIdentifier = "#{TEST_TARGET_ID}"
               BuildableName = "ClipBoredTests.xctest"
               BlueprintName = "ClipBoredTests"
               ReferencedContainer = "container:ClipBored.xcodeproj">
            </BuildableReference>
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
         <BuildableReference
            BuildableIdentifier = "primary"
            BlueprintIdentifier = "#{APP_TARGET_ID}"
            BuildableName = "ClipBored.app"
            BlueprintName = "ClipBored"
            ReferencedContainer = "container:ClipBored.xcodeproj">
         </BuildableReference>
      </BuildableProductRunnable>
   </LaunchAction>
   <ProfileAction
      buildConfiguration = "Release"
      shouldUseLaunchSchemeArgsEnv = "YES"
      savedToolIdentifier = ""
      useCustomWorkingDirectory = "NO"
      debugDocumentVersioning = "YES">
      <BuildableProductRunnable
         runnableDebuggingMode = "0">
         <BuildableReference
            BuildableIdentifier = "primary"
            BlueprintIdentifier = "#{APP_TARGET_ID}"
            BuildableName = "ClipBored.app"
            BlueprintName = "ClipBored"
            ReferencedContainer = "container:ClipBored.xcodeproj">
         </BuildableReference>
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
XML

FileUtils.mkdir_p(WORKSPACE_DIR)
FileUtils.mkdir_p(SCHEME_DIR)
File.write(File.join(PROJECT_DIR, "project.pbxproj"), project_contents)
File.write(File.join(WORKSPACE_DIR, "contents.xcworkspacedata"), workspace_contents)
File.write(File.join(SCHEME_DIR, "#{PROJECT_NAME}.xcscheme"), scheme_contents)

puts "Generated #{PROJECT_DIR}"
