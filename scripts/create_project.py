from pathlib import Path
import json

# Stable identifiers keep the generated Xcode project easy to review.
def uid(n): return f'{n:024X}'
objects={}
def add(n, text): objects[uid(n)]=text; return uid(n)
app,tests,ui=uid(10),uid(11),uid(12)
add(1, f'isa = PBXProject; attributes = {{ BuildIndependentTargetsInParallel = YES; LastSwiftUpdateCheck = 2660; LastUpgradeCheck = 2660; TargetAttributes = {{ {app} = {{ CreatedOnToolsVersion = 26.6; }}; {tests} = {{ CreatedOnToolsVersion = 26.6; TestTargetID = {app}; }}; {ui} = {{ CreatedOnToolsVersion = 26.6; TestTargetID = {app}; }}; }}; }}; buildConfigurationList = {uid(50)}; compatibilityVersion = "Xcode 16.0"; developmentRegion = en; hasScannedForEncodings = 0; knownRegions = (en, Base); mainGroup = {uid(2)}; preferredProjectObjectVersion = 77; productRefGroup = {uid(3)}; projectDirPath = ""; projectRoot = ""; targets = ({app}, {tests}, {ui});')
add(2, f'isa = PBXGroup; children = ({uid(4)}, {uid(5)}, {uid(6)}, {uid(3)}); sourceTree = "<group>";')
add(3, f'isa = PBXGroup; children = ({uid(20)}, {uid(21)}, {uid(22)}); name = Products; sourceTree = "<group>";')
for i,name in [(4,'Afterglow'),(5,'AfterglowTests'),(6,'AfterglowUITests')]:
    add(i, f'isa = PBXFileSystemSynchronizedRootGroup; path = {name}; sourceTree = "<group>";')
for i,name,kind in [(20,'Afterglow.app','wrapper.application'),(21,'AfterglowTests.xctest','wrapper.cfbundle'),(22,'AfterglowUITests.xctest','wrapper.cfbundle')]:
    add(i,f'isa = PBXFileReference; explicitFileType = {kind}; includeInIndex = 0; path = {name}; sourceTree = BUILT_PRODUCTS_DIR;')
for idx,name,group,product,ptype in [(10,'Afterglow',4,20,'application'),(11,'AfterglowTests',5,21,'bundle.unit-test'),(12,'AfterglowUITests',6,22,'bundle.ui-testing')]:
    phase=100+idx*3
    for off,typ in enumerate(['Sources','Frameworks','Resources']):
        add(phase+off, f'isa = PBX{typ}BuildPhase; buildActionMask = 2147483647; files = (); runOnlyForDeploymentPostprocessing = 0;')
    deps=''
    if idx!=10:
        add(200+idx, f'isa = PBXContainerItemProxy; containerPortal = {uid(1)}; proxyType = 1; remoteGlobalIDString = {app}; remoteInfo = Afterglow;')
        add(220+idx, f'isa = PBXTargetDependency; target = {app}; targetProxy = {uid(200+idx)};')
        deps=uid(220+idx)
    add(idx,f'isa = PBXNativeTarget; buildConfigurationList = {uid(50+idx)}; buildPhases = ({uid(phase)}, {uid(phase+1)}, {uid(phase+2)}); buildRules = (); dependencies = ({deps}); fileSystemSynchronizedGroups = ({uid(group)}); name = {name}; packageProductDependencies = (); productName = {name}; productReference = {uid(product)}; productType = "com.apple.product-type.{ptype}";')
base='ALWAYS_SEARCH_USER_PATHS = NO; CLANG_ENABLE_MODULES = YES; CLANG_ENABLE_OBJC_ARC = YES; CLANG_WARN_BOOL_CONVERSION = YES; CLANG_WARN_CONSTANT_CONVERSION = YES; CLANG_WARN_DOCUMENTATION_COMMENTS = YES; CLANG_WARN_UNREACHABLE_CODE = YES; COPY_PHASE_STRIP = NO; ENABLE_STRICT_OBJC_MSGSEND = YES; GCC_C_LANGUAGE_STANDARD = gnu17; IPHONEOS_DEPLOYMENT_TARGET = 18.0; SDKROOT = iphoneos; SWIFT_VERSION = 5.0;'
for i,name in [(40,'Debug'),(41,'Release')]:
    extra='DEBUG_INFORMATION_FORMAT = dwarf; ENABLE_TESTABILITY = YES; GCC_OPTIMIZATION_LEVEL = 0; GCC_PREPROCESSOR_DEFINITIONS = ("DEBUG=1", "$(inherited)"); ONLY_ACTIVE_ARCH = YES; SWIFT_ACTIVE_COMPILATION_CONDITIONS = "DEBUG $(inherited)"; SWIFT_OPTIMIZATION_LEVEL = "-Onone";' if name=='Debug' else 'DEBUG_INFORMATION_FORMAT = "dwarf-with-dsym"; SWIFT_COMPILATION_MODE = wholemodule; SWIFT_OPTIMIZATION_LEVEL = "-O"; VALIDATE_PRODUCT = YES;'
    add(i,f'isa = XCBuildConfiguration; buildSettings = {{ {base} {extra} }}; name = {name};')
add(50,f'isa = XCConfigurationList; buildConfigurations = ({uid(40)}, {uid(41)}); defaultConfigurationIsVisible = 0; defaultConfigurationName = Release;')
for idx,name in [(10,'Afterglow'),(11,'AfterglowTests'),(12,'AfterglowUITests')]:
    for off,conf in enumerate(['Debug','Release']):
        settings=f'CODE_SIGN_STYLE = Automatic; DEVELOPMENT_TEAM = 36Z7299V35; CURRENT_PROJECT_VERSION = 3; GENERATE_INFOPLIST_FILE = YES; MARKETING_VERSION = 1.1.0; PRODUCT_BUNDLE_IDENTIFIER = com.akaethan.afterglow{("."+name) if idx!=10 else ""}; PRODUCT_NAME = "$(TARGET_NAME)"; SUPPORTED_PLATFORMS = "iphoneos iphonesimulator"; SWIFT_EMIT_LOC_STRINGS = YES; TARGETED_DEVICE_FAMILY = 1;'
        if idx==10:
            settings+=' ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon; INFOPLIST_KEY_CFBundleDisplayName = Afterglow; INFOPLIST_KEY_ITSAppUsesNonExemptEncryption = NO; INFOPLIST_KEY_LSApplicationCategoryType = "public.app-category.photography"; INFOPLIST_KEY_UIApplicationSceneManifest_Generation = YES; INFOPLIST_KEY_UIApplicationSupportsIndirectInputEvents = YES; INFOPLIST_KEY_UILaunchScreen_Generation = YES; INFOPLIST_KEY_UISupportedInterfaceOrientations = UIInterfaceOrientationPortrait; INFOPLIST_KEY_NSPhotoLibraryAddUsageDescription = "Save the finished covers you choose to your photo library."; LD_RUNPATH_SEARCH_PATHS = ("$(inherited)", "@executable_path/Frameworks");'
        elif idx==11:
            settings+=' BUNDLE_LOADER = "$(TEST_HOST)"; TEST_HOST = "$(BUILT_PRODUCTS_DIR)/Afterglow.app/$(BUNDLE_EXECUTABLE_FOLDER_PATH)/Afterglow";'
        else: settings+=' TEST_TARGET_NAME = Afterglow;'
        add(300+idx*2+off,f'isa = XCBuildConfiguration; buildSettings = {{ {settings} }}; name = {conf};')
    add(50+idx,f'isa = XCConfigurationList; buildConfigurations = ({uid(300+idx*2)}, {uid(301+idx*2)}); defaultConfigurationIsVisible = 0; defaultConfigurationName = Release;')
content='// !$*UTF8*$!\n{\narchiveVersion = 1;\nclasses = {};\nobjectVersion = 77;\nobjects = {\n'
for key,val in objects.items(): content+=f'{key} = {{ {val} }};\n'
content+='};\nrootObject = '+uid(1)+';\n}\n'
Path('Afterglow.xcodeproj/project.pbxproj').write_text(content)
ref=lambda id,name: f'<BuildableReference BuildableIdentifier="primary" BlueprintIdentifier="{uid(id)}" BuildableName="{name}" BlueprintName="{name.split(".")[0]}" ReferencedContainer="container:Afterglow.xcodeproj"/>'
scheme=f'''<?xml version="1.0" encoding="UTF-8"?>
<Scheme LastUpgradeVersion="2660" version="1.3">
<BuildAction parallelizeBuildables="YES" buildImplicitDependencies="YES"><BuildActionEntries><BuildActionEntry buildForTesting="YES" buildForRunning="YES" buildForProfiling="YES" buildForArchiving="YES" buildForAnalyzing="YES">{ref(10,'Afterglow.app')}</BuildActionEntry></BuildActionEntries></BuildAction>
<TestAction buildConfiguration="Debug" selectedDebuggerIdentifier="Xcode.DebuggerFoundation.Debugger.LLDB" selectedLauncherIdentifier="Xcode.IDEFoundation.Launcher.LLDB" shouldUseLaunchSchemeArgsEnv="YES"><Testables><TestableReference skipped="NO">{ref(11,'AfterglowTests.xctest')}</TestableReference><TestableReference skipped="NO">{ref(12,'AfterglowUITests.xctest')}</TestableReference></Testables><StoreKitConfigurationFileReference identifier="../../AfterglowTests/Afterglow.storekit"/></TestAction>
<LaunchAction buildConfiguration="Debug" selectedDebuggerIdentifier="Xcode.DebuggerFoundation.Debugger.LLDB" selectedLauncherIdentifier="Xcode.IDEFoundation.Launcher.LLDB" launchStyle="0" useCustomWorkingDirectory="NO" ignoresPersistentStateOnLaunch="NO" debugDocumentVersioning="YES" debugServiceExtension="internal" allowLocationSimulation="YES"><BuildableProductRunnable runnableDebuggingMode="0">{ref(10,'Afterglow.app')}</BuildableProductRunnable><StoreKitConfigurationFileReference identifier="../../AfterglowTests/Afterglow.storekit"/></LaunchAction>
<ProfileAction buildConfiguration="Release" shouldUseLaunchSchemeArgsEnv="YES" savedToolIdentifier="" useCustomWorkingDirectory="NO" debugDocumentVersioning="YES"><BuildableProductRunnable runnableDebuggingMode="0">{ref(10,'Afterglow.app')}</BuildableProductRunnable></ProfileAction>
<AnalyzeAction buildConfiguration="Debug"/>
<ArchiveAction buildConfiguration="Release" revealArchiveInOrganizer="YES"/>
</Scheme>'''
Path('Afterglow.xcodeproj/xcshareddata/xcschemes/Afterglow.xcscheme').write_text(scheme)
products=[]
for i,period,price,name in [(1,'P1Y','14.99','Yearly'),(2,'P1M','2.99','Monthly')]:
    products.append({'adHocOffers':[], 'codeOffers':[], 'displayPrice':price, 'familyShareable':False, 'groupNumber':1,'internalID':str(100000+i),'introductoryOffer':None,'localizations':[{'description':'All three signature cover styles and 2160 px exports.','displayName':'Afterglow Plus '+name,'locale':'en_US'}],'productID':'com.afterglow.app.plus.'+name.lower(),'recurringSubscriptionPeriod':period,'referenceName':'Afterglow Plus '+name,'subscriptionGroupID':'200001','type':'RecurringSubscription','winBackOffers':[]})
config={'identifier':'AFTERGLOW-LOCAL-STORE','nonRenewingSubscriptions':[],'products':[],'settings':{'_applicationInternalID':'','_developerTeamID':'','_failTransactionsEnabled':False,'_locale':'en_US','_storefront':'USA','_storeKitErrors':[]},'subscriptionGroups':[{'id':'200001','localizations':[{'description':'Every style. A little more extraordinary.','displayName':'Afterglow Plus','locale':'en_US'}],'name':'Afterglow Plus','subscriptions':products}],'version':{'major':3,'minor':0}}
Path('AfterglowTests/Afterglow.storekit').write_text(json.dumps(config,indent=2))
print('Created native app, unit-test, and UI-test targets with a local StoreKit catalog.')
