#!/usr/bin/env python3
"""Generate a multi-target Xcode project for host apps + blocking stubs."""

from __future__ import annotations

from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PROJECT = ROOT / "apps" / "RemoveDistractions.xcodeproj"

# Stable-ish ids for readable diffs when regenerating infrequently
IDS = {
    "project": "A10000000000000000000001",
    "root": "A10000000000000000000002",
    "products": "A10000000000000000000003",
    "packages": "A10000000000000000000004",
    # Mac host
    "mac_group": "A10000000000000000000010",
    "mac_src_group": "A10000000000000000000011",
    "mac_res_group": "A10000000000000000000012",
    "mac_app": "A10000000000000000000013",
    "mac_info": "A10000000000000000000014",
    "mac_ent": "A10000000000000000000015",
    "mac_product": "A10000000000000000000016",
    "mac_ent_personal": "A10000000000000000000017",
    "mac_installer": "A10000000000000000000018",
    "mac_publisher": "A10000000000000000000019",
    "mac_target": "A10000000000000000000030",
    "mac_sources": "A10000000000000000000031",
    "mac_resources": "A10000000000000000000032",
    "mac_frameworks": "A10000000000000000000033",
    "mac_embed": "A10000000000000000000034",
    "mac_config_list": "A10000000000000000000050",
    "mac_debug": "A10000000000000000000051",
    "mac_release": "A10000000000000000000052",
    # iOS host
    "ios_group": "A10000000000000000000020",
    "ios_src_group": "A10000000000000000000021",
    "ios_res_group": "A10000000000000000000022",
    "ios_app": "A10000000000000000000023",
    "ios_info": "A10000000000000000000024",
    "ios_ent": "A10000000000000000000025",
    "ios_ent_personal": "A10000000000000000000026",
    "ios_product": "A10000000000000000000027",
    "ios_target": "A10000000000000000000040",
    "ios_sources": "A10000000000000000000041",
    "ios_resources": "A10000000000000000000042",
    "ios_frameworks": "A10000000000000000000043",
    "ios_embed": "A10000000000000000000044",
    "ios_config_list": "A10000000000000000000060",
    "ios_debug": "A10000000000000000000061",
    "ios_release": "A10000000000000000000062",
    # Project configs + packages
    "project_config_list": "A10000000000000000000070",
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
    # Mac content filter system extension
    "cf_group": "A10000000000000000000100",
    "cf_src_group": "A10000000000000000000101",
    "cf_res_group": "A10000000000000000000102",
    "cf_main": "A10000000000000000000103",
    "cf_data": "A10000000000000000000104",
    "cf_blockpage_swift": "A10000000000000000000105",
    "cf_info": "A10000000000000000000106",
    "cf_ent": "A10000000000000000000107",
    "cf_ent_personal": "A10000000000000000000108",
    "cf_blockpage": "A10000000000000000000109",
    "cf_product": "A10000000000000000000110",
    "cf_target": "A10000000000000000000120",
    "cf_sources": "A10000000000000000000121",
    "cf_resources": "A10000000000000000000122",
    "cf_frameworks": "A10000000000000000000123",
    "cf_config_list": "A10000000000000000000130",
    "cf_debug": "A10000000000000000000131",
    "cf_release": "A10000000000000000000132",
    "cf_proxy": "A10000000000000000000140",
    "cf_dependency": "A10000000000000000000141",
    "cf_embed_file": "A10000000000000000000142",
    "cf_package_dep": "A10000000000000000000143",
    "cf_product_dep": "A10000000000000000000144",
    # iOS Shield Configuration
    "sc_group": "A10000000000000000000200",
    "sc_src_group": "A10000000000000000000201",
    "sc_res_group": "A10000000000000000000202",
    "sc_src": "A10000000000000000000203",
    "sc_info": "A10000000000000000000204",
    "sc_ent": "A10000000000000000000205",
    "sc_ent_personal": "A10000000000000000000206",
    "sc_product": "A10000000000000000000207",
    "sc_target": "A10000000000000000000210",
    "sc_sources": "A10000000000000000000211",
    "sc_resources": "A10000000000000000000212",
    "sc_frameworks": "A10000000000000000000213",
    "sc_config_list": "A10000000000000000000220",
    "sc_debug": "A10000000000000000000221",
    "sc_release": "A10000000000000000000222",
    "sc_proxy": "A10000000000000000000230",
    "sc_dependency": "A10000000000000000000231",
    "sc_embed_file": "A10000000000000000000232",
    # iOS Shield Action
    "sa_group": "A10000000000000000000300",
    "sa_src_group": "A10000000000000000000301",
    "sa_res_group": "A10000000000000000000302",
    "sa_src": "A10000000000000000000303",
    "sa_info": "A10000000000000000000304",
    "sa_ent": "A10000000000000000000305",
    "sa_ent_personal": "A10000000000000000000306",
    "sa_product": "A10000000000000000000307",
    "sa_target": "A10000000000000000000310",
    "sa_sources": "A10000000000000000000311",
    "sa_resources": "A10000000000000000000312",
    "sa_frameworks": "A10000000000000000000313",
    "sa_config_list": "A10000000000000000000320",
    "sa_debug": "A10000000000000000000321",
    "sa_release": "A10000000000000000000322",
    "sa_proxy": "A10000000000000000000330",
    "sa_dependency": "A10000000000000000000331",
    "sa_embed_file": "A10000000000000000000332",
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
		{i['mac_installer']} /* ContentFilterInstaller.swift in Sources */ = {{isa = PBXBuildFile; fileRef = {i['mac_installer']}F /* ContentFilterInstaller.swift */; }};
		{i['mac_publisher']} /* DomainBlockingPublisher.swift in Sources */ = {{isa = PBXBuildFile; fileRef = {i['mac_publisher']}F /* DomainBlockingPublisher.swift */; }};
		{i['ios_app']} /* RemoveDistractionsiOSApp.swift in Sources */ = {{isa = PBXBuildFile; fileRef = {i['ios_app']}F /* RemoveDistractionsiOSApp.swift */; }};
		{i['mac_product_dep']} /* RemoveDistractionsModels in Frameworks */ = {{isa = PBXBuildFile; productRef = {i['mac_package_dep']} /* RemoveDistractionsModels */; }};
		{i['ios_product_dep']} /* RemoveDistractionsModels in Frameworks */ = {{isa = PBXBuildFile; productRef = {i['ios_package_dep']} /* RemoveDistractionsModels */; }};
		{i['mac_sync_product_dep']} /* RemoveDistractionsSync in Frameworks */ = {{isa = PBXBuildFile; productRef = {i['mac_sync_package_dep']} /* RemoveDistractionsSync */; }};
		{i['ios_sync_product_dep']} /* RemoveDistractionsSync in Frameworks */ = {{isa = PBXBuildFile; productRef = {i['ios_sync_package_dep']} /* RemoveDistractionsSync */; }};
		{i['cf_product_dep']} /* RemoveDistractionsModels in Frameworks */ = {{isa = PBXBuildFile; productRef = {i['cf_package_dep']} /* RemoveDistractionsModels */; }};
		{i['cf_main']} /* main.swift in Sources */ = {{isa = PBXBuildFile; fileRef = {i['cf_main']}F /* main.swift */; }};
		{i['cf_data']} /* FilterDataProvider.swift in Sources */ = {{isa = PBXBuildFile; fileRef = {i['cf_data']}F /* FilterDataProvider.swift */; }};
		{i['cf_blockpage_swift']} /* BlockPage.swift in Sources */ = {{isa = PBXBuildFile; fileRef = {i['cf_blockpage_swift']}F /* BlockPage.swift */; }};
		{i['cf_blockpage']} /* BlockPage.html in Resources */ = {{isa = PBXBuildFile; fileRef = {i['cf_blockpage']}F /* BlockPage.html */; }};
		{i['cf_embed_file']} /* ContentFilter.systemextension in Embed System Extensions */ = {{isa = PBXBuildFile; fileRef = {i['cf_product']} /* ContentFilter.systemextension */; settings = {{ATTRIBUTES = (RemoveHeadersOnCopy, ); }}; }};
		{i['sc_src']} /* ShieldConfigurationExtension.swift in Sources */ = {{isa = PBXBuildFile; fileRef = {i['sc_src']}F /* ShieldConfigurationExtension.swift */; }};
		{i['sa_src']} /* ShieldActionExtension.swift in Sources */ = {{isa = PBXBuildFile; fileRef = {i['sa_src']}F /* ShieldActionExtension.swift */; }};
		{i['sc_embed_file']} /* ShieldConfiguration.appex in Embed Foundation Extensions */ = {{isa = PBXBuildFile; fileRef = {i['sc_product']} /* ShieldConfiguration.appex */; settings = {{ATTRIBUTES = (RemoveHeadersOnCopy, ); }}; }};
		{i['sa_embed_file']} /* ShieldAction.appex in Embed Foundation Extensions */ = {{isa = PBXBuildFile; fileRef = {i['sa_product']} /* ShieldAction.appex */; settings = {{ATTRIBUTES = (RemoveHeadersOnCopy, ); }}; }};
/* End PBXBuildFile section */

/* Begin PBXContainerItemProxy section */
		{i['cf_proxy']} /* PBXContainerItemProxy */ = {{
			isa = PBXContainerItemProxy;
			containerPortal = {i['project']} /* Project object */;
			proxyType = 1;
			remoteGlobalIDString = {i['cf_target']};
			remoteInfo = ContentFilter;
		}};
		{i['sc_proxy']} /* PBXContainerItemProxy */ = {{
			isa = PBXContainerItemProxy;
			containerPortal = {i['project']} /* Project object */;
			proxyType = 1;
			remoteGlobalIDString = {i['sc_target']};
			remoteInfo = ShieldConfiguration;
		}};
		{i['sa_proxy']} /* PBXContainerItemProxy */ = {{
			isa = PBXContainerItemProxy;
			containerPortal = {i['project']} /* Project object */;
			proxyType = 1;
			remoteGlobalIDString = {i['sa_target']};
			remoteInfo = ShieldAction;
		}};
/* End PBXContainerItemProxy section */

/* Begin PBXCopyFilesBuildPhase section */
		{i['mac_embed']} /* Embed System Extensions */ = {{
			isa = PBXCopyFilesBuildPhase;
			buildActionMask = 2147483647;
			dstPath = "$(CONTENTS_FOLDER_PATH)/Library/SystemExtensions";
			dstSubfolderSpec = 16;
			files = (
				{i['cf_embed_file']} /* ContentFilter.systemextension in Embed System Extensions */,
			);
			name = "Embed System Extensions";
			runOnlyForDeploymentPostprocessing = 0;
		}};
		{i['ios_embed']} /* Embed Foundation Extensions */ = {{
			isa = PBXCopyFilesBuildPhase;
			buildActionMask = 2147483647;
			dstPath = "";
			dstSubfolderSpec = 13;
			files = (
				{i['sc_embed_file']} /* ShieldConfiguration.appex in Embed Foundation Extensions */,
				{i['sa_embed_file']} /* ShieldAction.appex in Embed Foundation Extensions */,
			);
			name = "Embed Foundation Extensions";
			runOnlyForDeploymentPostprocessing = 0;
		}};
/* End PBXCopyFilesBuildPhase section */

/* Begin PBXFileReference section */
		{i['mac_app']}F /* RemoveDistractionsMacApp.swift */ = {{isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = RemoveDistractionsMacApp.swift; sourceTree = "<group>"; }};
		{i['mac_installer']}F /* ContentFilterInstaller.swift */ = {{isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = ContentFilterInstaller.swift; sourceTree = "<group>"; }};
		{i['mac_publisher']}F /* DomainBlockingPublisher.swift */ = {{isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = DomainBlockingPublisher.swift; sourceTree = "<group>"; }};
		{i['ios_app']}F /* RemoveDistractionsiOSApp.swift */ = {{isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = RemoveDistractionsiOSApp.swift; sourceTree = "<group>"; }};
		{i['mac_info']} /* Info.plist */ = {{isa = PBXFileReference; lastKnownFileType = text.plist.xml; path = Info.plist; sourceTree = "<group>"; }};
		{i['ios_info']} /* Info.plist */ = {{isa = PBXFileReference; lastKnownFileType = text.plist.xml; path = Info.plist; sourceTree = "<group>"; }};
		{i['mac_ent']} /* RemoveDistractionsMac.entitlements */ = {{isa = PBXFileReference; lastKnownFileType = text.plist.entitlements; path = RemoveDistractionsMac.entitlements; sourceTree = "<group>"; }};
		{i['mac_ent_personal']} /* RemoveDistractionsMac.personal-team.entitlements */ = {{isa = PBXFileReference; lastKnownFileType = text.plist.entitlements; path = "RemoveDistractionsMac.personal-team.entitlements"; sourceTree = "<group>"; }};
		{i['ios_ent']} /* RemoveDistractionsiOS.entitlements */ = {{isa = PBXFileReference; lastKnownFileType = text.plist.entitlements; path = RemoveDistractionsiOS.entitlements; sourceTree = "<group>"; }};
		{i['ios_ent_personal']} /* RemoveDistractionsiOS.personal-team.entitlements */ = {{isa = PBXFileReference; lastKnownFileType = text.plist.entitlements; path = "RemoveDistractionsiOS.personal-team.entitlements"; sourceTree = "<group>"; }};
		{i['mac_product']} /* RemoveDistractionsMac.app */ = {{isa = PBXFileReference; explicitFileType = wrapper.application; includeInIndex = 0; path = RemoveDistractionsMac.app; sourceTree = BUILT_PRODUCTS_DIR; }};
		{i['ios_product']} /* RemoveDistractionsiOS.app */ = {{isa = PBXFileReference; explicitFileType = wrapper.application; includeInIndex = 0; path = RemoveDistractionsiOS.app; sourceTree = BUILT_PRODUCTS_DIR; }};
		{i['cf_main']}F /* main.swift */ = {{isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = main.swift; sourceTree = "<group>"; }};
		{i['cf_data']}F /* FilterDataProvider.swift */ = {{isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = FilterDataProvider.swift; sourceTree = "<group>"; }};
		{i['cf_blockpage_swift']}F /* BlockPage.swift */ = {{isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = BlockPage.swift; sourceTree = "<group>"; }};
		{i['cf_info']} /* Info.plist */ = {{isa = PBXFileReference; lastKnownFileType = text.plist.xml; path = Info.plist; sourceTree = "<group>"; }};
		{i['cf_ent']} /* ContentFilter.entitlements */ = {{isa = PBXFileReference; lastKnownFileType = text.plist.entitlements; path = ContentFilter.entitlements; sourceTree = "<group>"; }};
		{i['cf_ent_personal']} /* ContentFilter.personal-team.entitlements */ = {{isa = PBXFileReference; lastKnownFileType = text.plist.entitlements; path = "ContentFilter.personal-team.entitlements"; sourceTree = "<group>"; }};
		{i['cf_blockpage']}F /* BlockPage.html */ = {{isa = PBXFileReference; lastKnownFileType = text.html; path = BlockPage.html; sourceTree = "<group>"; }};
		{i['cf_product']} /* ContentFilter.systemextension */ = {{isa = PBXFileReference; explicitFileType = "wrapper.system-extension"; includeInIndex = 0; path = ContentFilter.systemextension; sourceTree = BUILT_PRODUCTS_DIR; }};
		{i['sc_src']}F /* ShieldConfigurationExtension.swift */ = {{isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = ShieldConfigurationExtension.swift; sourceTree = "<group>"; }};
		{i['sc_info']} /* Info.plist */ = {{isa = PBXFileReference; lastKnownFileType = text.plist.xml; path = Info.plist; sourceTree = "<group>"; }};
		{i['sc_ent']} /* ShieldConfiguration.entitlements */ = {{isa = PBXFileReference; lastKnownFileType = text.plist.entitlements; path = ShieldConfiguration.entitlements; sourceTree = "<group>"; }};
		{i['sc_ent_personal']} /* ShieldConfiguration.personal-team.entitlements */ = {{isa = PBXFileReference; lastKnownFileType = text.plist.entitlements; path = "ShieldConfiguration.personal-team.entitlements"; sourceTree = "<group>"; }};
		{i['sc_product']} /* ShieldConfiguration.appex */ = {{isa = PBXFileReference; explicitFileType = "wrapper.app-extension"; includeInIndex = 0; path = ShieldConfiguration.appex; sourceTree = BUILT_PRODUCTS_DIR; }};
		{i['sa_src']}F /* ShieldActionExtension.swift */ = {{isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = ShieldActionExtension.swift; sourceTree = "<group>"; }};
		{i['sa_info']} /* Info.plist */ = {{isa = PBXFileReference; lastKnownFileType = text.plist.xml; path = Info.plist; sourceTree = "<group>"; }};
		{i['sa_ent']} /* ShieldAction.entitlements */ = {{isa = PBXFileReference; lastKnownFileType = text.plist.entitlements; path = ShieldAction.entitlements; sourceTree = "<group>"; }};
		{i['sa_ent_personal']} /* ShieldAction.personal-team.entitlements */ = {{isa = PBXFileReference; lastKnownFileType = text.plist.entitlements; path = "ShieldAction.personal-team.entitlements"; sourceTree = "<group>"; }};
		{i['sa_product']} /* ShieldAction.appex */ = {{isa = PBXFileReference; explicitFileType = "wrapper.app-extension"; includeInIndex = 0; path = ShieldAction.appex; sourceTree = BUILT_PRODUCTS_DIR; }};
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
		{i['cf_frameworks']} /* Frameworks */ = {{
			isa = PBXFrameworksBuildPhase;
			buildActionMask = 2147483647;
			files = (
				{i['cf_product_dep']} /* RemoveDistractionsModels in Frameworks */,
			);
			runOnlyForDeploymentPostprocessing = 0;
		}};
		{i['sc_frameworks']} /* Frameworks */ = {{
			isa = PBXFrameworksBuildPhase;
			buildActionMask = 2147483647;
			files = (
			);
			runOnlyForDeploymentPostprocessing = 0;
		}};
		{i['sa_frameworks']} /* Frameworks */ = {{
			isa = PBXFrameworksBuildPhase;
			buildActionMask = 2147483647;
			files = (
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
				{i['cf_product']} /* ContentFilter.systemextension */,
				{i['sc_product']} /* ShieldConfiguration.appex */,
				{i['sa_product']} /* ShieldAction.appex */,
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
				{i['cf_group']} /* ContentFilterExtension */,
			);
			path = RemoveDistractionsMac;
			sourceTree = "<group>";
		}};
		{i['mac_src_group']} /* Sources */ = {{
			isa = PBXGroup;
			children = (
				{i['mac_app']}F /* RemoveDistractionsMacApp.swift */,
				{i['mac_installer']}F /* ContentFilterInstaller.swift */,
				{i['mac_publisher']}F /* DomainBlockingPublisher.swift */,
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
		{i['cf_group']} /* ContentFilterExtension */ = {{
			isa = PBXGroup;
			children = (
				{i['cf_src_group']} /* Sources */,
				{i['cf_res_group']} /* Resources */,
			);
			path = ContentFilterExtension;
			sourceTree = "<group>";
		}};
		{i['cf_src_group']} /* Sources */ = {{
			isa = PBXGroup;
			children = (
				{i['cf_main']}F /* main.swift */,
				{i['cf_data']}F /* FilterDataProvider.swift */,
				{i['cf_blockpage_swift']}F /* BlockPage.swift */,
			);
			path = Sources;
			sourceTree = "<group>";
		}};
		{i['cf_res_group']} /* Resources */ = {{
			isa = PBXGroup;
			children = (
				{i['cf_info']} /* Info.plist */,
				{i['cf_ent']} /* ContentFilter.entitlements */,
				{i['cf_ent_personal']} /* ContentFilter.personal-team.entitlements */,
				{i['cf_blockpage']}F /* BlockPage.html */,
			);
			path = Resources;
			sourceTree = "<group>";
		}};
		{i['ios_group']} /* RemoveDistractionsiOS */ = {{
			isa = PBXGroup;
			children = (
				{i['ios_src_group']} /* Sources */,
				{i['ios_res_group']} /* Resources */,
				{i['sc_group']} /* ShieldConfigurationExtension */,
				{i['sa_group']} /* ShieldActionExtension */,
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
		{i['sc_group']} /* ShieldConfigurationExtension */ = {{
			isa = PBXGroup;
			children = (
				{i['sc_src_group']} /* Sources */,
				{i['sc_res_group']} /* Resources */,
			);
			path = ShieldConfigurationExtension;
			sourceTree = "<group>";
		}};
		{i['sc_src_group']} /* Sources */ = {{
			isa = PBXGroup;
			children = (
				{i['sc_src']}F /* ShieldConfigurationExtension.swift */,
			);
			path = Sources;
			sourceTree = "<group>";
		}};
		{i['sc_res_group']} /* Resources */ = {{
			isa = PBXGroup;
			children = (
				{i['sc_info']} /* Info.plist */,
				{i['sc_ent']} /* ShieldConfiguration.entitlements */,
				{i['sc_ent_personal']} /* ShieldConfiguration.personal-team.entitlements */,
			);
			path = Resources;
			sourceTree = "<group>";
		}};
		{i['sa_group']} /* ShieldActionExtension */ = {{
			isa = PBXGroup;
			children = (
				{i['sa_src_group']} /* Sources */,
				{i['sa_res_group']} /* Resources */,
			);
			path = ShieldActionExtension;
			sourceTree = "<group>";
		}};
		{i['sa_src_group']} /* Sources */ = {{
			isa = PBXGroup;
			children = (
				{i['sa_src']}F /* ShieldActionExtension.swift */,
			);
			path = Sources;
			sourceTree = "<group>";
		}};
		{i['sa_res_group']} /* Resources */ = {{
			isa = PBXGroup;
			children = (
				{i['sa_info']} /* Info.plist */,
				{i['sa_ent']} /* ShieldAction.entitlements */,
				{i['sa_ent_personal']} /* ShieldAction.personal-team.entitlements */,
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
				{i['mac_embed']} /* Embed System Extensions */,
			);
			buildRules = (
			);
			dependencies = (
				{i['cf_dependency']} /* PBXTargetDependency */,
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
				{i['ios_embed']} /* Embed Foundation Extensions */,
			);
			buildRules = (
			);
			dependencies = (
				{i['sc_dependency']} /* PBXTargetDependency */,
				{i['sa_dependency']} /* PBXTargetDependency */,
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
		{i['cf_target']} /* ContentFilter */ = {{
			isa = PBXNativeTarget;
			buildConfigurationList = {i['cf_config_list']} /* Build configuration list for PBXNativeTarget "ContentFilter" */;
			buildPhases = (
				{i['cf_sources']} /* Sources */,
				{i['cf_frameworks']} /* Frameworks */,
				{i['cf_resources']} /* Resources */,
			);
			buildRules = (
			);
			dependencies = (
			);
			name = ContentFilter;
			packageProductDependencies = (
				{i['cf_package_dep']} /* RemoveDistractionsModels */,
			);
			productName = ContentFilter;
			productReference = {i['cf_product']} /* ContentFilter.systemextension */;
			productType = "com.apple.product-type.system-extension";
		}};
		{i['sc_target']} /* ShieldConfiguration */ = {{
			isa = PBXNativeTarget;
			buildConfigurationList = {i['sc_config_list']} /* Build configuration list for PBXNativeTarget "ShieldConfiguration" */;
			buildPhases = (
				{i['sc_sources']} /* Sources */,
				{i['sc_frameworks']} /* Frameworks */,
				{i['sc_resources']} /* Resources */,
			);
			buildRules = (
			);
			dependencies = (
			);
			name = ShieldConfiguration;
			productName = ShieldConfiguration;
			productReference = {i['sc_product']} /* ShieldConfiguration.appex */;
			productType = "com.apple.product-type.app-extension";
		}};
		{i['sa_target']} /* ShieldAction */ = {{
			isa = PBXNativeTarget;
			buildConfigurationList = {i['sa_config_list']} /* Build configuration list for PBXNativeTarget "ShieldAction" */;
			buildPhases = (
				{i['sa_sources']} /* Sources */,
				{i['sa_frameworks']} /* Frameworks */,
				{i['sa_resources']} /* Resources */,
			);
			buildRules = (
			);
			dependencies = (
			);
			name = ShieldAction;
			productName = ShieldAction;
			productReference = {i['sa_product']} /* ShieldAction.appex */;
			productType = "com.apple.product-type.app-extension";
		}};
/* End PBXNativeTarget section */

/* Begin PBXProject section */
		{i['project']} /* Project object */ = {{
			isa = PBXProject;
			attributes = {{
				BuildIndependentTargetsInParallel = 1;
				LastSwiftUpdateCheck = 1600;
				LastUpgradeCheck = 1600;
				TargetAttributes = {{
					{i['mac_target']} = {{
						CreatedOnToolsVersion = 16.0;
					}};
					{i['ios_target']} = {{
						CreatedOnToolsVersion = 16.0;
					}};
					{i['cf_target']} = {{
						CreatedOnToolsVersion = 16.0;
					}};
					{i['sc_target']} = {{
						CreatedOnToolsVersion = 16.0;
					}};
					{i['sa_target']} = {{
						CreatedOnToolsVersion = 16.0;
					}};
				}};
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
				{i['cf_target']} /* ContentFilter */,
				{i['sc_target']} /* ShieldConfiguration */,
				{i['sa_target']} /* ShieldAction */,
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
		{i['cf_resources']} /* Resources */ = {{
			isa = PBXResourcesBuildPhase;
			buildActionMask = 2147483647;
			files = (
				{i['cf_blockpage']} /* BlockPage.html in Resources */,
			);
			runOnlyForDeploymentPostprocessing = 0;
		}};
		{i['sc_resources']} /* Resources */ = {{
			isa = PBXResourcesBuildPhase;
			buildActionMask = 2147483647;
			files = (
			);
			runOnlyForDeploymentPostprocessing = 0;
		}};
		{i['sa_resources']} /* Resources */ = {{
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
				{i['mac_installer']} /* ContentFilterInstaller.swift in Sources */,
				{i['mac_publisher']} /* DomainBlockingPublisher.swift in Sources */,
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
		{i['cf_sources']} /* Sources */ = {{
			isa = PBXSourcesBuildPhase;
			buildActionMask = 2147483647;
			files = (
				{i['cf_main']} /* main.swift in Sources */,
				{i['cf_data']} /* FilterDataProvider.swift in Sources */,
				{i['cf_blockpage_swift']} /* BlockPage.swift in Sources */,
			);
			runOnlyForDeploymentPostprocessing = 0;
		}};
		{i['sc_sources']} /* Sources */ = {{
			isa = PBXSourcesBuildPhase;
			buildActionMask = 2147483647;
			files = (
				{i['sc_src']} /* ShieldConfigurationExtension.swift in Sources */,
			);
			runOnlyForDeploymentPostprocessing = 0;
		}};
		{i['sa_sources']} /* Sources */ = {{
			isa = PBXSourcesBuildPhase;
			buildActionMask = 2147483647;
			files = (
				{i['sa_src']} /* ShieldActionExtension.swift in Sources */,
			);
			runOnlyForDeploymentPostprocessing = 0;
		}};
/* End PBXSourcesBuildPhase section */

/* Begin PBXTargetDependency section */
		{i['cf_dependency']} /* PBXTargetDependency */ = {{
			isa = PBXTargetDependency;
			target = {i['cf_target']} /* ContentFilter */;
			targetProxy = {i['cf_proxy']} /* PBXContainerItemProxy */;
		}};
		{i['sc_dependency']} /* PBXTargetDependency */ = {{
			isa = PBXTargetDependency;
			target = {i['sc_target']} /* ShieldConfiguration */;
			targetProxy = {i['sc_proxy']} /* PBXContainerItemProxy */;
		}};
		{i['sa_dependency']} /* PBXTargetDependency */ = {{
			isa = PBXTargetDependency;
			target = {i['sa_target']} /* ShieldAction */;
			targetProxy = {i['sa_proxy']} /* PBXContainerItemProxy */;
		}};
/* End PBXTargetDependency section */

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
				PRODUCT_BUNDLE_IDENTIFIER = app.removedistracted.mac;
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
				PRODUCT_BUNDLE_IDENTIFIER = app.removedistracted.mac;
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
				PRODUCT_BUNDLE_IDENTIFIER = app.removedistracted.ios;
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
				PRODUCT_BUNDLE_IDENTIFIER = app.removedistracted.ios;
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
		{i['cf_debug']} /* Debug */ = {{
			isa = XCBuildConfiguration;
			buildSettings = {{
				CODE_SIGN_ENTITLEMENTS = "RemoveDistractionsMac/ContentFilterExtension/Resources/ContentFilter.personal-team.entitlements";
				CODE_SIGN_STYLE = Automatic;
				CURRENT_PROJECT_VERSION = 1;
				ENABLE_HARDENED_RUNTIME = YES;
				GENERATE_INFOPLIST_FILE = NO;
				INFOPLIST_FILE = RemoveDistractionsMac/ContentFilterExtension/Resources/Info.plist;
				MACOSX_DEPLOYMENT_TARGET = 14.0;
				MARKETING_VERSION = 0.1.0;
				PRODUCT_BUNDLE_IDENTIFIER = app.removedistracted.mac.contentfilter;
				PRODUCT_NAME = ContentFilter;
				SDKROOT = macosx;
				SKIP_INSTALL = YES;
				SWIFT_EMIT_LOC_STRINGS = YES;
				SWIFT_VERSION = 5.0;
			}};
			name = Debug;
		}};
		{i['cf_release']} /* Release */ = {{
			isa = XCBuildConfiguration;
			buildSettings = {{
				CODE_SIGN_ENTITLEMENTS = RemoveDistractionsMac/ContentFilterExtension/Resources/ContentFilter.entitlements;
				CODE_SIGN_STYLE = Automatic;
				CURRENT_PROJECT_VERSION = 1;
				ENABLE_HARDENED_RUNTIME = YES;
				GENERATE_INFOPLIST_FILE = NO;
				INFOPLIST_FILE = RemoveDistractionsMac/ContentFilterExtension/Resources/Info.plist;
				MACOSX_DEPLOYMENT_TARGET = 14.0;
				MARKETING_VERSION = 0.1.0;
				PRODUCT_BUNDLE_IDENTIFIER = app.removedistracted.mac.contentfilter;
				PRODUCT_NAME = ContentFilter;
				SDKROOT = macosx;
				SKIP_INSTALL = YES;
				SWIFT_EMIT_LOC_STRINGS = YES;
				SWIFT_VERSION = 5.0;
			}};
			name = Release;
		}};
		{i['sc_debug']} /* Debug */ = {{
			isa = XCBuildConfiguration;
			buildSettings = {{
				APPLICATION_EXTENSION_API_ONLY = YES;
				CODE_SIGN_ENTITLEMENTS = "RemoveDistractionsiOS/ShieldConfigurationExtension/Resources/ShieldConfiguration.personal-team.entitlements";
				CODE_SIGN_STYLE = Automatic;
				CURRENT_PROJECT_VERSION = 1;
				GENERATE_INFOPLIST_FILE = NO;
				INFOPLIST_FILE = RemoveDistractionsiOS/ShieldConfigurationExtension/Resources/Info.plist;
				IPHONEOS_DEPLOYMENT_TARGET = 17.0;
				LD_RUNPATH_SEARCH_PATHS = (
					"$(inherited)",
					"@executable_path/Frameworks",
					"@executable_path/../../Frameworks",
				);
				MARKETING_VERSION = 0.1.0;
				PRODUCT_BUNDLE_IDENTIFIER = app.removedistracted.ios.shieldconfiguration;
				PRODUCT_NAME = ShieldConfiguration;
				SDKROOT = iphoneos;
				SKIP_INSTALL = YES;
				SUPPORTED_PLATFORMS = "iphoneos iphonesimulator";
				SWIFT_EMIT_LOC_STRINGS = YES;
				SWIFT_VERSION = 5.0;
				TARGETED_DEVICE_FAMILY = 1;
			}};
			name = Debug;
		}};
		{i['sc_release']} /* Release */ = {{
			isa = XCBuildConfiguration;
			buildSettings = {{
				APPLICATION_EXTENSION_API_ONLY = YES;
				CODE_SIGN_ENTITLEMENTS = RemoveDistractionsiOS/ShieldConfigurationExtension/Resources/ShieldConfiguration.entitlements;
				CODE_SIGN_STYLE = Automatic;
				CURRENT_PROJECT_VERSION = 1;
				GENERATE_INFOPLIST_FILE = NO;
				INFOPLIST_FILE = RemoveDistractionsiOS/ShieldConfigurationExtension/Resources/Info.plist;
				IPHONEOS_DEPLOYMENT_TARGET = 17.0;
				LD_RUNPATH_SEARCH_PATHS = (
					"$(inherited)",
					"@executable_path/Frameworks",
					"@executable_path/../../Frameworks",
				);
				MARKETING_VERSION = 0.1.0;
				PRODUCT_BUNDLE_IDENTIFIER = app.removedistracted.ios.shieldconfiguration;
				PRODUCT_NAME = ShieldConfiguration;
				SDKROOT = iphoneos;
				SKIP_INSTALL = YES;
				SUPPORTED_PLATFORMS = "iphoneos iphonesimulator";
				SWIFT_EMIT_LOC_STRINGS = YES;
				SWIFT_VERSION = 5.0;
				TARGETED_DEVICE_FAMILY = 1;
			}};
			name = Release;
		}};
		{i['sa_debug']} /* Debug */ = {{
			isa = XCBuildConfiguration;
			buildSettings = {{
				APPLICATION_EXTENSION_API_ONLY = YES;
				CODE_SIGN_ENTITLEMENTS = "RemoveDistractionsiOS/ShieldActionExtension/Resources/ShieldAction.personal-team.entitlements";
				CODE_SIGN_STYLE = Automatic;
				CURRENT_PROJECT_VERSION = 1;
				GENERATE_INFOPLIST_FILE = NO;
				INFOPLIST_FILE = RemoveDistractionsiOS/ShieldActionExtension/Resources/Info.plist;
				IPHONEOS_DEPLOYMENT_TARGET = 17.0;
				LD_RUNPATH_SEARCH_PATHS = (
					"$(inherited)",
					"@executable_path/Frameworks",
					"@executable_path/../../Frameworks",
				);
				MARKETING_VERSION = 0.1.0;
				PRODUCT_BUNDLE_IDENTIFIER = app.removedistracted.ios.shieldaction;
				PRODUCT_NAME = ShieldAction;
				SDKROOT = iphoneos;
				SKIP_INSTALL = YES;
				SUPPORTED_PLATFORMS = "iphoneos iphonesimulator";
				SWIFT_EMIT_LOC_STRINGS = YES;
				SWIFT_VERSION = 5.0;
				TARGETED_DEVICE_FAMILY = 1;
			}};
			name = Debug;
		}};
		{i['sa_release']} /* Release */ = {{
			isa = XCBuildConfiguration;
			buildSettings = {{
				APPLICATION_EXTENSION_API_ONLY = YES;
				CODE_SIGN_ENTITLEMENTS = RemoveDistractionsiOS/ShieldActionExtension/Resources/ShieldAction.entitlements;
				CODE_SIGN_STYLE = Automatic;
				CURRENT_PROJECT_VERSION = 1;
				GENERATE_INFOPLIST_FILE = NO;
				INFOPLIST_FILE = RemoveDistractionsiOS/ShieldActionExtension/Resources/Info.plist;
				IPHONEOS_DEPLOYMENT_TARGET = 17.0;
				LD_RUNPATH_SEARCH_PATHS = (
					"$(inherited)",
					"@executable_path/Frameworks",
					"@executable_path/../../Frameworks",
				);
				MARKETING_VERSION = 0.1.0;
				PRODUCT_BUNDLE_IDENTIFIER = app.removedistracted.ios.shieldaction;
				PRODUCT_NAME = ShieldAction;
				SDKROOT = iphoneos;
				SKIP_INSTALL = YES;
				SUPPORTED_PLATFORMS = "iphoneos iphonesimulator";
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
		{i['cf_config_list']} /* Build configuration list for PBXNativeTarget "ContentFilter" */ = {{
			isa = XCConfigurationList;
			buildConfigurations = (
				{i['cf_debug']} /* Debug */,
				{i['cf_release']} /* Release */,
			);
			defaultConfigurationIsVisible = 0;
			defaultConfigurationName = Release;
		}};
		{i['sc_config_list']} /* Build configuration list for PBXNativeTarget "ShieldConfiguration" */ = {{
			isa = XCConfigurationList;
			buildConfigurations = (
				{i['sc_debug']} /* Debug */,
				{i['sc_release']} /* Release */,
			);
			defaultConfigurationIsVisible = 0;
			defaultConfigurationName = Release;
		}};
		{i['sa_config_list']} /* Build configuration list for PBXNativeTarget "ShieldAction" */ = {{
			isa = XCConfigurationList;
			buildConfigurations = (
				{i['sa_debug']} /* Debug */,
				{i['sa_release']} /* Release */,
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
		{i['cf_package_dep']} /* RemoveDistractionsModels */ = {{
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
