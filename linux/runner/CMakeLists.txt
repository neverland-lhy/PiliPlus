cmake_minimum_required(VERSION 3.13)
project(runner LANGUAGES CXX)

# Define the application target. To change its name, change BINARY_NAME in the
# top-level CMakeLists.txt, not the value here, or `flutter run` will no longer
# work.
#
# Any new source files that you add to the application should be added here.
add_executable(${BINARY_NAME}
  "main.cc"
  "my_application.cc"
  "plugins/linux_context_menu.cc"
  "${FLUTTER_MANAGED_DIR}/generated_plugin_registrant.cc"
)

# Apply the standard set of build settings. This can be removed for applications
# that need different build settings.
apply_standard_settings(${BINARY_NAME})

# Add preprocessor definitions for the application ID.
add_definitions(-DAPPLICATION_ID="${APPLICATION_ID}")

# Add dependency libraries. Add any application-specific dependencies here.
#
# Flutter 3.50's engine exports libunwind entry points (_Unwind_RaiseException,
# _Unwind_Resume). Because the engine precedes libgcc_s in the global symbol
# scope, every later library binds unwinding to the engine's static copy;
# libmpv's LuaJIT then crashes on the first Lua error. Linking libgcc_s first
# makes the system unwinder win, as it did with Flutter 3.47.
target_link_options(${BINARY_NAME} PRIVATE "-Wl,--no-as-needed" "-lgcc_s")
target_link_libraries(${BINARY_NAME} PRIVATE flutter)
target_link_libraries(${BINARY_NAME} PRIVATE PkgConfig::GTK)

target_include_directories(${BINARY_NAME} PRIVATE "${CMAKE_SOURCE_DIR}")
