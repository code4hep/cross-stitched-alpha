# Host library (src/classes.cc: read rules) carrying the headers and the
# dictionary. The per-backend dictionaries are GPU-only (ALPAKA_BACKENDS="!serial").
_cross_stitched_add_library(DataFormats_PortableTestObjects
  SHARED
  HEADERS
  SOURCES src/classes.cc
  PUBLIC
    CrossStitched::DataFormats_Portable
    CrossStitched::DataFormats_SoATemplate
    CrossStitched::HeterogeneousCore_AlpakaInterface
    Eigen3::Eigen
    ROOT::Core
    Stitched::DataFormats_Common)
stitched_generate_dictionary(cross_stitched_DataFormats_PortableTestObjects_dict
  ${CMAKE_CURRENT_SOURCE_DIR}/src/classes.h
  LINKDEF ${CMAKE_CURRENT_SOURCE_DIR}/src/classes_def.xml
  MODULE cross_stitched_DataFormats_PortableTestObjects
  OPTIONS --reflex)

# TrivialSerialisation plugins, host and serial_sync
stitched_generate_plugin(
  TARGET cross_stitched_DataFormats_PortableTestObjects_plugins
  SOURCES ${CMAKE_CURRENT_SOURCE_DIR}/plugins/TrivialSerialisation.cc
  LINK_LIBRARIES
    CrossStitched::DataFormats_PortableTestObjects
    CrossStitched::HeterogeneousCore_TrivialSerialisation)

file(GLOB SERIAL_PLUGIN_SOURCES CONFIGURE_DEPENDS plugins/alpaka/*.cc)
stitched_generate_plugin(
  TARGET cross_stitched_DataFormats_PortableTestObjects_plugins_serial_sync
  SOURCES ${SERIAL_PLUGIN_SOURCES}
  LINK_LIBRARIES
    CrossStitched::DataFormats_PortableTestObjects
    CrossStitched::HeterogeneousCore_TrivialSerialisation_serial_sync)

if(BUILD_TESTING)
  _cross_stitched_add_test(testSoA
    SOURCES test/TestSoA.cc
    LIBS
      CrossStitched::DataFormats_PortableTestObjects
      CrossStitched::HeterogeneousCore_AlpakaInterface)

  # Disabled: edmTypeInfo is not installed by Stitched, and the script also
  # calls 'scram tool info'.
  add_test(NAME DataFormatsPortableTestObjectsEdmTypeInfo
           COMMAND bash -e ${CMAKE_CURRENT_SOURCE_DIR}/test/run_edmTypeInfo.sh)
  set_tests_properties(DataFormatsPortableTestObjectsEdmTypeInfo PROPERTIES DISABLED TRUE)
endif()
