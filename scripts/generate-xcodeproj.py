#!/usr/bin/env python3
"""Generate a minimal multi-target Xcode project for the scaffold apps."""

from __future__ import annotations

import uuid
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PROJECT = ROOT / "apps" / "RemoveDistractions.xcodeproj"


def xid() -> str:
    return uuid.uuid4().hex[:24].upper()


# Stable-ish ids for readability in diffs when regenerating infrequently
IDS = {
    "project": "A10000000000000000000001",
    "root": "A10000000000000000000002",
    "products": "A10000000000000000000003",
    "packages": "A10000000000000000000004",
    "mac_group": "A10000000000000000000010",
    "ios_group": "A10000000000000000000020",
    "mac_src_group": "A10000000000000000000011",
    "ios_src_group": "A10000000000000000000021",
    "mac_res_group": "A10000000000000000000012",
    "ios_res_group": "A10000000000000000000022",
    "mac_app": "A10000000000000000000013",
    "ios_app": "A10000000000000000000023",
    "mac_info": "A10000000000000000000014",
    "ios_info": "A10000000000000000000024",
    "mac_ent": "A10000000000000000000015",
    "mac_ent_personal": "A10000000000000000000017",
    "ios_ent": "A10000000000000000000025",
    "ios_ent_personal": "A10000000000000000000026",
    "mac_product": "A10000000000000000000016",
    "ios_product": "A10000000000000000000027",
    "mac_target": "A10000000000000000000030",
    "ios_target": "A10000000000000000000040",
    "mac_sources": "A10000000000000000000031",
    "mac_resources": "A10000000000000000000032",
    "mac_frameworks": "A10000000000000000000033",
    "ios_sources": "A10000000000000000000041",
    "ios_resources": "A10000000000000000000042",
    "ios_frameworks": "A10000000000000000000043",
    "mac_config_list": "A10000000000000000000050",
    "ios_config_list": "A10000000000000000000060",
    "project_config_list": "A10000000000000000000070",
    "mac_debug": "A10000000000000000000051",
    "mac_release": "A10000000000000000000052",
    "ios_debug": "A10000000000000000000061",
    "ios_release": "A10000000000000000000062",
    "project_debug": "A10000000000000000000071",
    "project_release": "A10000000000000000000072",
    "package_ref": "A10000000000000000000080",
    "mac_package_dep": "A10000000000000000000081",
    "ios_package_dep": "A10000000000000000000082",
    "mac_product_dep": "A10000000000000000000083",
    "ios_product_dep": "A10000000000000000000084",
    "sync_package_ref": "A10000000000000000000085",
    "mac_sync_package_dep": "A10000000000000000000086",
    "ios_sync_package_dep": "A10000000000000000000087",
    "mac_sync_product_dep": "A10000000000000000000088",
    "ios_sync_product_dep": "A10000000000000000000089",
}


def build() -> str:
    i = IDS
    return f"""// !$*UTF8*$!
{{
	archiveVersion = 1;
	classes = {{
	}};
	objectVersion = 56;
	objects = {{

/* Begin PBXBuildFile section */
		{i['mac_app']} /* RemoveDistractionsMacApp.swift in Sources */ = {{isa = PBXBuildFile; fileRef = {i['mac_app']}F /* RemoveDistractionsMacApp.swift */; }};
		{i['ios_app']} /* RemoveDistractionsiOSApp.swift in Sources */ = {{isa = PBXBuildFile; fileRef = {i['ios_app']}F /* RemoveDistractionsiOSApp.swift */; }};
		{i['mac_product_dep']} /* RemoveDistractionsModels in Frameworks */ = {{isa = PBXBuildFile; productRef = {i['mac_package_dep']} /* RemoveDistractionsModels */; }};
		{i['ios_product_dep']} /* RemoveDistractionsModels in Frameworks */ = {{isa = PBXBuildFile; productRef = {i['ios_package_dep']} /* RemoveDistractionsModels */; }};
		{i['mac_sync_product_dep']} /* RemoveDistractionsSync in Frameworks */ = {{isa = PBXBuildFile; productRef = {i['mac_sync_package_dep']} /* RemoveDistractionsSync */; }};
		{i['ios_sync_product_dep']} /* RemoveDistractionsSync in Frameworks */ = {{isa = PBXBuildFile; productRef = {i['ios_sync_package_dep']} /* RemoveDistractionsSync */; }};
/* End PBXBuildFile section */

/* Begin PBXFileReference section */
		{i['mac_app']}F /* RemoveDistractionsMacApp.swift */ = {{isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = RemoveDistractionsMacApp.swift; sourceTree = "<group>"; }};
		{i['ios_app']}F /* RemoveDistractionsiOSApp.swift */ = {{isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = RemoveDistractionsiOSApp.swift; sourceTree = "<group>"; }};
		{i['mac_info']} /* Info.plist */ = {{isa = PBXFileReference; lastKnownFileType = text.plist.xml; path = Info.plist; sourceTree = "<group>"; }};
		{i['ios_info']} /* Info.plist */ = {{isa = PBXFileReference; lastKnownFileType = text.plist.xml; path = Info.plist; sourceTree = "<group>"; }};
		{i['mac_ent']} /* RemoveDistractionsMac.entitlements */ = {{isa = PBXFileReference; lastKnownFileType = text.plist.entitlements; path = RemoveDistractionsMac.entitlements; sourceTree = "<group>"; }};
		{i['mac_ent_personal']} /* RemoveDistractionsMac.personal-team.entitlements */ = {{isa = PBXFileReference; lastKnownFileType = text.plist.entitlements; path = "RemoveDistractionsMac.personal-team.entitlements"; sourceTree = "<group>"; }};
		{i['ios_ent']} /* RemoveDistractionsiOS.entitlements */ = {{isa = PBXFileReference; lastKnownFileType = text.plist.entitlements; path = RemoveDistractionsiOS.entitlements; sourceTree = "<group>"; }};
		{i['ios_ent_personal']} /* RemoveDistractionsiOS.personal-team.entitlements */ = {{isa = PBXFileReference; lastKnownFileType = text.plist.entitlements; path = "RemoveDistractionsiOS.personal-team.entitlements"; sourceTree = "<group>"; }};
		{i['mac_product']} /* RemoveDistractionsMac.app */ = {{isa = PBXFileReference; explicitFileType = wrapper.application; includeInIndex = 0; path = RemoveDistractionsMac.app; sourceTree = BUILT_PRODUCTS_DIR; }};
		{i['ios_product']} /* RemoveDistractionsiOS.app */ = {{isa = PBXFileReference; explicitFileType = wrapper.application; includeInIndex = 0; path = RemoveDistractionsiOS.app; sourceTree = BUILT_PRODUCTS_DIR; }};
/* End PBXFileReference section */

/* Begin PBXFrameworksBuildPhase section */
		{i['mac_frameworks']} /* Frameworks */ = {{
			isa = PBXFrameworksBuildPhase;
			buildActionMask = 2147483647;
			files = (
				{i['mac_product_dep']} /* RemoveDistractionsModels in Frameworks */,
				{i['mac_sync_product_dep']} /* RemoveDistractionsSync in Frameworks */,
			);
			runOnlyForDeploymentPostprocessing = 0;
		}};
		{i['ios_frameworks']} /* Frameworks */ = {{
			isa = PBXFrameworksBuildPhase;
			buildActionMask = 2147483647;
			files = (
				{i['ios_product_dep']} /* RemoveDistractionsModels in Frameworks */,
				{i['ios_sync_product_dep']} /* RemoveDistractionsSync in Frameworks */,
			);
			runOnlyForDeploymentPostprocessing = 0;
		}};
/* End PBXFrameworksBuildPhase section */

/* Begin PBXGroup section */
		{i['root']} = {{
			isa = PBXGroup;
			children = (
				{i['mac_group']} /* RemoveDistractionsMac */,
				{i['ios_group']} /* RemoveDistractionsiOS */,
				{i['products']} /* Products */,
				{i['packages']} /* Packages */,
			);
			sourceTree = "<group>";
		}};
		{i['products']} /* Products */ = {{
			isa = PBXGroup;
			children = (
				{i['mac_product']} /* RemoveDistractionsMac.app */,
				{i['ios_product']} /* RemoveDistractionsiOS.app */,
			);
			name = Products;
			sourceTree = "<group>";
		}};
		{i['packages']} /* Packages */ = {{
			isa = PBXGroup;
			children = (
			);
			name = Packages;
			sourceTree = "<group>";
		}};
		{i['mac_group']} /* RemoveDistractionsMac */ = {{
			isa = PBXGroup;
			children = (
				{i['mac_src_group']} /* Sources */,
				{i['mac_res_group']} /* Resources */,
			);
			path = RemoveDistractionsMac;
			sourceTree = "<group>";
		}};
		{i['mac_src_group']} /* Sources */ = {{
			isa = PBXGroup;
			children = (
				{i['mac_app']}F /* RemoveDistractionsMacApp.swift */,
			);
			path = Sources;
			sourceTree = "<group>";
		}};
		{i['mac_res_group']} /* Resources */ = {{
			isa = PBXGroup;
			children = (
				{i['mac_info']} /* Info.plist */,
				{i['mac_ent']} /* RemoveDistractionsMac.entitlements */,
				{i['mac_ent_personal']} /* RemoveDistractionsMac.personal-team.entitlements */,
			);
			path = Resources;
			sourceTree = "<group>";
		}};
		{i['ios_group']} /* RemoveDistractionsiOS */ = {{
			isa = PBXGroup;
			children = (
				{i['ios_src_group']} /* Sources */,
				{i['ios_res_group']} /* Resources */,
			);
			path = RemoveDistractionsiOS;
			sourceTree = "<group>";
		}};
		{i['ios_src_group']} /* Sources */ = {{
			isa = PBXGroup;
			children = (
				{i['ios_app']}F /* RemoveDistractionsiOSApp.swift */,
			);
			path = Sources;
			sourceTree = "<group>";
		}};
		{i['ios_res_group']} /* Resources */ = {{
			isa = PBXGroup;
			children = (
				{i['ios_info']} /* Info.plist */,
				{i['ios_ent']} /* RemoveDistractionsiOS.entitlements */,
				{i['ios_ent_personal']} /* RemoveDistractionsiOS.personal-team.entitlements */,
			);
			path = Resources;
			sourceTree = "<group>";
		}};
/* End PBXGroup section */

/* Begin PBXNativeTarget section */
		{i['mac_target']} /* RemoveDistractionsMac */ = {{
			isa = PBXNativeTarget;
			buildConfigurationList = {i['mac_config_list']} /* Build configuration list for PBXNativeTarget "RemoveDistractionsMac" */;
			buildPhases = (
				{i['mac_sources']} /* Sources */,
				{i['mac_frameworks']} /* Frameworks */,
				{i['mac_resources']} /* Resources */,
			);
			buildRules = (
			);
			dependencies = (
			);
			name = RemoveDistractionsMac;
			packageProductDependencies = (
				{i['mac_package_dep']} /* RemoveDistractionsModels */,
				{i['mac_sync_package_dep']} /* RemoveDistractionsSync */,
			);
			productName = RemoveDistractionsMac;
			productReference = {i['mac_product']} /* RemoveDistractionsMac.app */;
			productType = "com.apple.product-type.application";
		}};
		{i['ios_target']} /* RemoveDistractionsiOS */ = {{
			isa = PBXNativeTarget;
			buildConfigurationList = {i['ios_config_list']} /* Build configuration list for PBXNativeTarget "RemoveDistractionsiOS" */;
			buildPhases = (
				{i['ios_sources']} /* Sources */,
				{i['ios_frameworks']} /* Frameworks */,
				{i['ios_resources']} /* Resources */,
			);
			buildRules = (
			);
			dependencies = (
			);
			name = RemoveDistractionsiOS;
			packageProductDependencies = (
				{i['ios_package_dep']} /* RemoveDistractionsModels */,
				{i['ios_sync_package_dep']} /* RemoveDistractionsSync */,
			);
			productName = RemoveDistractionsiOS;
			productReference = {i['ios_product']} /* RemoveDistractionsiOS.app */;
			productType = "com.apple.product-type.application";
		}};
/* End PBXNativeTarget section */

/* Begin PBXProject section */
		{i['project']} /* Project object */ = {{
			isa = PBXProject;
			attributes = {{
				BuildIndependentTargetsInParallel = 1;
				LastSwiftUpdateCheck = 1600;
				LastUpgradeCheck = 1600;
			}};
			buildConfigurationList = {i['project_config_list']} /* Build configuration list for PBXProject "RemoveDistractions" */;
			compatibilityVersion = "Xcode 14.0";
			developmentRegion = en;
			hasScannedForEncodings = 0;
			knownRegions = (
				en,
				Base,
			);
			mainGroup = {i['root']};
			packageReferences = (
				{i['package_ref']} /* XCLocalSwiftPackageReference "../Packages/RemoveDistractionsModels" */,
				{i['sync_package_ref']} /* XCLocalSwiftPackageReference "../Packages/RemoveDistractionsSync" */,
			);
			productRefGroup = {i['products']} /* Products */;
			projectDirPath = "";
			projectRoot = "";
			targets = (
				{i['mac_target']} /* RemoveDistractionsMac */,
				{i['ios_target']} /* RemoveDistractionsiOS */,
			);
		}};
/* End PBXProject section */

/* Begin PBXResourcesBuildPhase section */
		{i['mac_resources']} /* Resources */ = {{
			isa = PBXResourcesBuildPhase;
			buildActionMask = 2147483647;
			files = (
			);
			runOnlyForDeploymentPostprocessing = 0;
		}};
		{i['ios_resources']} /* Resources */ = {{
			isa = PBXResourcesBuildPhase;
			buildActionMask = 2147483647;
			files = (
			);
			runOnlyForDeploymentPostprocessing = 0;
		}};
/* End PBXResourcesBuildPhase section */

/* Begin PBXSourcesBuildPhase section */
		{i['mac_sources']} /* Sources */ = {{
			isa = PBXSourcesBuildPhase;
			buildActionMask = 2147483647;
			files = (
				{i['mac_app']} /* RemoveDistractionsMacApp.swift in Sources */,
			);
			runOnlyForDeploymentPostprocessing = 0;
		}};
		{i['ios_sources']} /* Sources */ = {{
			isa = PBXSourcesBuildPhase;
			buildActionMask = 2147483647;
			files = (
				{i['ios_app']} /* RemoveDistractionsiOSApp.swift in Sources */,
			);
			runOnlyForDeploymentPostprocessing = 0;
		}};
/* End PBXSourcesBuildPhase section */

/* Begin XCBuildConfiguration section */
		{i['project_debug']} /* Debug */ = {{
			isa = XCBuildConfiguration;
			buildSettings = {{
				ALWAYS_SEARCH_USER_PATHS = NO;
				CLANG_ENABLE_MODULES = YES;
				COPY_PHASE_STRIP = NO;
				DEBUG_INFORMATION_FORMAT = dwarf;
				ENABLE_TESTABILITY = YES;
				GCC_DYNAMIC_NO_PIC = NO;
				ONLY_ACTIVE_ARCH = YES;
				SWIFT_ACTIVE_COMPILATION_CONDITIONS = DEBUG;
				SWIFT_OPTIMIZATION_LEVEL = "-Onone";
			}};
			name = Debug;
		}};
		{i['project_release']} /* Release */ = {{
			isa = XCBuildConfiguration;
			buildSettings = {{
				ALWAYS_SEARCH_USER_PATHS = NO;
				CLANG_ENABLE_MODULES = YES;
				COPY_PHASE_STRIP = NO;
				DEBUG_INFORMATION_FORMAT = "dwarf-with-dsym";
				SWIFT_COMPILATION_MODE = wholemodule;
			}};
			name = Release;
		}};
		{i['mac_debug']} /* Debug */ = {{
			isa = XCBuildConfiguration;
			buildSettings = {{
				CODE_SIGN_ENTITLEMENTS = "RemoveDistractionsMac/Resources/RemoveDistractionsMac.personal-team.entitlements";
				CODE_SIGN_STYLE = Automatic;
				COMBINE_HIDPI_IMAGES = YES;
				CURRENT_PROJECT_VERSION = 1;
				ENABLE_HARDENED_RUNTIME = YES;
				GENERATE_INFOPLIST_FILE = NO;
				INFOPLIST_FILE = RemoveDistractionsMac/Resources/Info.plist;
				LD_RUNPATH_SEARCH_PATHS = (
					"$(inherited)",
					"@executable_path/../Frameworks",
				);
				MACOSX_DEPLOYMENT_TARGET = 14.0;
				MARKETING_VERSION = 0.1.0;
				PRODUCT_BUNDLE_IDENTIFIER = app.removedistractions.mac;
				PRODUCT_NAME = "$(TARGET_NAME)";
				SDKROOT = macosx;
				SWIFT_EMIT_LOC_STRINGS = YES;
				SWIFT_VERSION = 5.0;
			}};
			name = Debug;
		}};
		{i['mac_release']} /* Release */ = {{
			isa = XCBuildConfiguration;
			buildSettings = {{
				CODE_SIGN_ENTITLEMENTS = RemoveDistractionsMac/Resources/RemoveDistractionsMac.entitlements;
				CODE_SIGN_STYLE = Automatic;
				COMBINE_HIDPI_IMAGES = YES;
				CURRENT_PROJECT_VERSION = 1;
				ENABLE_HARDENED_RUNTIME = YES;
				GENERATE_INFOPLIST_FILE = NO;
				INFOPLIST_FILE = RemoveDistractionsMac/Resources/Info.plist;
				LD_RUNPATH_SEARCH_PATHS = (
					"$(inherited)",
					"@executable_path/../Frameworks",
				);
				MACOSX_DEPLOYMENT_TARGET = 14.0;
				MARKETING_VERSION = 0.1.0;
				PRODUCT_BUNDLE_IDENTIFIER = app.removedistractions.mac;
				PRODUCT_NAME = "$(TARGET_NAME)";
				SDKROOT = macosx;
				SWIFT_EMIT_LOC_STRINGS = YES;
				SWIFT_VERSION = 5.0;
			}};
			name = Release;
		}};
		{i['ios_debug']} /* Debug */ = {{
			isa = XCBuildConfiguration;
			buildSettings = {{
				CODE_SIGN_ENTITLEMENTS = "RemoveDistractionsiOS/Resources/RemoveDistractionsiOS.personal-team.entitlements";
				CODE_SIGN_STYLE = Automatic;
				CURRENT_PROJECT_VERSION = 1;
				GENERATE_INFOPLIST_FILE = NO;
				INFOPLIST_FILE = RemoveDistractionsiOS/Resources/Info.plist;
				IPHONEOS_DEPLOYMENT_TARGET = 17.0;
				LD_RUNPATH_SEARCH_PATHS = (
					"$(inherited)",
					"@executable_path/Frameworks",
				);
				MARKETING_VERSION = 0.1.0;
				PRODUCT_BUNDLE_IDENTIFIER = app.removedistractions.ios;
				PRODUCT_NAME = "$(TARGET_NAME)";
				SDKROOT = iphoneos;
				SUPPORTED_PLATFORMS = "iphoneos iphonesimulator";
				SUPPORTS_MACCATALYST = NO;
				SWIFT_EMIT_LOC_STRINGS = YES;
				SWIFT_VERSION = 5.0;
				TARGETED_DEVICE_FAMILY = 1;
			}};
			name = Debug;
		}};
		{i['ios_release']} /* Release */ = {{
			isa = XCBuildConfiguration;
			buildSettings = {{
				CODE_SIGN_ENTITLEMENTS = RemoveDistractionsiOS/Resources/RemoveDistractionsiOS.entitlements;
				CODE_SIGN_STYLE = Automatic;
				CURRENT_PROJECT_VERSION = 1;
				GENERATE_INFOPLIST_FILE = NO;
				INFOPLIST_FILE = RemoveDistractionsiOS/Resources/Info.plist;
				IPHONEOS_DEPLOYMENT_TARGET = 17.0;
				LD_RUNPATH_SEARCH_PATHS = (
					"$(inherited)",
					"@executable_path/Frameworks",
				);
				MARKETING_VERSION = 0.1.0;
				PRODUCT_BUNDLE_IDENTIFIER = app.removedistractions.ios;
				PRODUCT_NAME = "$(TARGET_NAME)";
				SDKROOT = iphoneos;
				SUPPORTED_PLATFORMS = "iphoneos iphonesimulator";
				SUPPORTS_MACCATALYST = NO;
				SWIFT_EMIT_LOC_STRINGS = YES;
				SWIFT_VERSION = 5.0;
				TARGETED_DEVICE_FAMILY = 1;
			}};
			name = Release;
		}};
/* End XCBuildConfiguration section */

/* Begin XCConfigurationList section */
		{i['project_config_list']} /* Build configuration list for PBXProject "RemoveDistractions" */ = {{
			isa = XCConfigurationList;
			buildConfigurations = (
				{i['project_debug']} /* Debug */,
				{i['project_release']} /* Release */,
			);
			defaultConfigurationIsVisible = 0;
			defaultConfigurationName = Release;
		}};
		{i['mac_config_list']} /* Build configuration list for PBXNativeTarget "RemoveDistractionsMac" */ = {{
			isa = XCConfigurationList;
			buildConfigurations = (
				{i['mac_debug']} /* Debug */,
				{i['mac_release']} /* Release */,
			);
			defaultConfigurationIsVisible = 0;
			defaultConfigurationName = Release;
		}};
		{i['ios_config_list']} /* Build configuration list for PBXNativeTarget "RemoveDistractionsiOS" */ = {{
			isa = XCConfigurationList;
			buildConfigurations = (
				{i['ios_debug']} /* Debug */,
				{i['ios_release']} /* Release */,
			);
			defaultConfigurationIsVisible = 0;
			defaultConfigurationName = Release;
		}};
/* End XCConfigurationList section */

/* Begin XCLocalSwiftPackageReference section */
		{i['package_ref']} /* XCLocalSwiftPackageReference "../Packages/RemoveDistractionsModels" */ = {{
			isa = XCLocalSwiftPackageReference;
			relativePath = ../Packages/RemoveDistractionsModels;
		}};
		{i['sync_package_ref']} /* XCLocalSwiftPackageReference "../Packages/RemoveDistractionsSync" */ = {{
			isa = XCLocalSwiftPackageReference;
			relativePath = ../Packages/RemoveDistractionsSync;
		}};
/* End XCLocalSwiftPackageReference section */

/* Begin XCSwiftPackageProductDependency section */
		{i['mac_package_dep']} /* RemoveDistractionsModels */ = {{
			isa = XCSwiftPackageProductDependency;
			package = {i['package_ref']} /* XCLocalSwiftPackageReference "../Packages/RemoveDistractionsModels" */;
			productName = RemoveDistractionsModels;
		}};
		{i['ios_package_dep']} /* RemoveDistractionsModels */ = {{
			isa = XCSwiftPackageProductDependency;
			package = {i['package_ref']} /* XCLocalSwiftPackageReference "../Packages/RemoveDistractionsModels" */;
			productName = RemoveDistractionsModels;
		}};
		{i['mac_sync_package_dep']} /* RemoveDistractionsSync */ = {{
			isa = XCSwiftPackageProductDependency;
			package = {i['sync_package_ref']} /* XCLocalSwiftPackageReference "../Packages/RemoveDistractionsSync" */;
			productName = RemoveDistractionsSync;
		}};
		{i['ios_sync_package_dep']} /* RemoveDistractionsSync */ = {{
			isa = XCSwiftPackageProductDependency;
			package = {i['sync_package_ref']} /* XCLocalSwiftPackageReference "../Packages/RemoveDistractionsSync" */;
			productName = RemoveDistractionsSync;
		}};
/* End XCSwiftPackageProductDependency section */
	}};
	rootObject = {i['project']} /* Project object */;
}}
"""


def main() -> None:
    PROJECT.mkdir(parents=True, exist_ok=True)
    pbx = PROJECT / "project.pbxproj"
    pbx.write_text(build())
    print(f"Wrote {pbx}")


if __name__ == "__main__":
    main()
