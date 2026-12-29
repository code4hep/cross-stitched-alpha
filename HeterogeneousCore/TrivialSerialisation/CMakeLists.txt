# Host library (src/*.cc) carrying the headers.
file(GLOB HOST_SOURCES CONFIGURE_DEPENDS src/*.cc)
_cross_stitched_add_library(HeterogeneousCore_TrivialSerialisation
  SHARED
  HEADERS
  SOURCES ${HOST_SOURCES}
  PUBLIC
    Boost::boost
    CrossStitched::DataFormats_TrivialSerialisation
    CrossStitched::HeterogeneousCore_AlpakaInterface
    Stitched::DataFormats_Common
    Stitched::FWCore_PluginManager
    Stitched::FWCore_Utilities)

# serial_sync library (src/alpaka/*.cc)
file(GLOB SERIAL_SOURCES CONFIGURE_DEPENDS src/alpaka/*.cc)
_cross_stitched_add_library(HeterogeneousCore_TrivialSerialisation
  SHARED
  SUFFIX _serial_sync
  SOURCES ${SERIAL_SOURCES}
  PUBLIC
    CrossStitched::alpaka_serial_sync
    CrossStitched::DataFormats_AlpakaCommon_serial_sync
    CrossStitched::HeterogeneousCore_TrivialSerialisation)

# Host plugin (ngt::GenericCloner). The serial plugin (GenericClonerPortable)
# and the cmsRun tests are not built yet.
stitched_generate_plugin(
  TARGET cross_stitched_HeterogeneousCore_TrivialSerialisation_plugins
  SOURCES ${CMAKE_CURRENT_SOURCE_DIR}/plugins/GenericCloner.cc
  LINK_LIBRARIES
    CrossStitched::DataFormats_Portable
    CrossStitched::HeterogeneousCore_TrivialSerialisation
    Stitched::DataFormats_Provenance
    Stitched::FWCore_Framework
    Stitched::FWCore_ParameterSet
    Stitched::FWCore_PluginManager
    Stitched::FWCore_Utilities)

if(BUILD_TESTING)
  # Host test
  file(GLOB TEST_SOURCES CONFIGURE_DEPENDS test/test_catch2_*.cc)
  _cross_stitched_add_test(TestHeterogeneousCoreTrivialSerialisation
    PLUGINS
    SOURCES ${TEST_SOURCES}
    LIBS
      CrossStitched::DataFormats_TrivialSerialisation
      CrossStitched::HeterogeneousCore_TrivialSerialisation
      Stitched::DataFormats_Common
      Stitched::FWCore_PluginManager)

  # serial_sync test
  file(GLOB TEST_SOURCES CONFIGURE_DEPENDS test/alpaka/test_catch2_*.cc)
  _cross_stitched_add_test(TestHeterogeneousCoreTrivialSerialisationPortable
    PLUGINS
    SOURCES ${TEST_SOURCES}
    LIBS
      CrossStitched::alpaka_serial_sync
      CrossStitched::DataFormats_AlpakaCommon_serial_sync
      CrossStitched::DataFormats_Portable
      CrossStitched::DataFormats_PortableTestObjects
      CrossStitched::DataFormats_TrivialSerialisation
      CrossStitched::HeterogeneousCore_AlpakaInterface
      CrossStitched::HeterogeneousCore_TrivialSerialisation_serial_sync
      Eigen3::Eigen
      Stitched::DataFormats_Common
      Stitched::FWCore_PluginManager)
endif()
