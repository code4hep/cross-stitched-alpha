# Header-only library.
_cross_stitched_add_library(DataFormats_TrivialSerialisation
  INTERFACE
  HEADERS)

# TrivialSerialisation plugin for the fundamental and std types
stitched_generate_plugin(
  TARGET cross_stitched_DataFormats_TrivialSerialisation_plugins
  SOURCES ${CMAKE_CURRENT_SOURCE_DIR}/plugins/TrivialSerialisation.cc
  LINK_LIBRARIES
    CrossStitched::DataFormats_TrivialSerialisation
    CrossStitched::HeterogeneousCore_TrivialSerialisation)

if(BUILD_TESTING)
  file(GLOB TEST_SOURCES CONFIGURE_DEPENDS test/test_catch2_*.cc)
  _cross_stitched_add_test(TestDataFormatsTrivialSerialisation
    SOURCES ${TEST_SOURCES}
    LIBS CrossStitched::DataFormats_TrivialSerialisation)

  # serial_sync test
  _cross_stitched_add_test(TestDataFormatsTrivialSerialisationPortable
    SOURCES test/alpaka/test_catch2_MemoryCopyTraitsPortable.dev.cc
    LIBS
      CrossStitched::alpaka_serial_sync
      CrossStitched::DataFormats_Portable
      CrossStitched::DataFormats_PortableTestObjects
      CrossStitched::DataFormats_TrivialSerialisation
      CrossStitched::HeterogeneousCore_AlpakaInterface
      Eigen3::Eigen)
endif()
