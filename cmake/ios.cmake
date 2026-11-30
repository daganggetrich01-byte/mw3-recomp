# iOS packaging for the runtime target (configure with -G Xcode and
# -DCMAKE_SYSTEM_NAME=iOS; see ios/README-IOS.md).
#
# The runtime is an executable here, as on the desktop, packed as an app
# bundle. The game library is NOT built on the device (Android's on-device
# toolchain cannot exist on iOS): it is built on a Mac from the player's own
# disc image and embedded in the bundle's Frameworks folder before signing.

function(mw2_ios_configure target)
    set(MW2_IOS_BUNDLE_ID "com.example.mw3recomp" CACHE STRING "iOS bundle identifier")
    set(MW2_IOS_TEAM_ID   "" CACHE STRING "Apple developer team id used to sign")
    set(MW2_IOS_MIN       "16.0" CACHE STRING "Minimum iOS version")

    set(MW2_IOS_DIR "${CMAKE_SOURCE_DIR}/ios")
    set(MW2_IOS_PLIST "${CMAKE_BINARY_DIR}/Info.plist")
    configure_file("${MW2_IOS_DIR}/Info.plist.in" "${MW2_IOS_PLIST}" @ONLY)

    set_target_properties(${target} PROPERTIES
        MACOSX_BUNDLE TRUE
        MACOSX_BUNDLE_INFO_PLIST "${MW2_IOS_PLIST}"
        XCODE_ATTRIBUTE_PRODUCT_BUNDLE_IDENTIFIER "${MW2_IOS_BUNDLE_ID}"
        XCODE_ATTRIBUTE_DEVELOPMENT_TEAM "${MW2_IOS_TEAM_ID}"
        XCODE_ATTRIBUTE_IPHONEOS_DEPLOYMENT_TARGET "${MW2_IOS_MIN}"
        XCODE_ATTRIBUTE_TARGETED_DEVICE_FAMILY "1,2"
        XCODE_ATTRIBUTE_CODE_SIGN_ENTITLEMENTS "${MW2_IOS_DIR}/mw3.entitlements"
        XCODE_ATTRIBUTE_ENABLE_BITCODE NO)

    # Memory and the kernel's view of it (guest_memory.cpp reserves 4 GiB).
    target_compile_definitions(${target} PRIVATE MW2_IOS=1)
endfunction()
