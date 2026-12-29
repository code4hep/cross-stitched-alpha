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

# Plugins: host ngt::GenericCloner and serial_sync ngt::GenericClonerPortable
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

file(GLOB SERIAL_PLUGIN_SOURCES CONFIGURE_DEPENDS plugins/alpaka/*.cc)
stitched_generate_plugin(
  TARGET cross_stitched_HeterogeneousCore_TrivialSerialisation_plugins_serial_sync
  SOURCES ${SERIAL_PLUGIN_SOURCES}
  LINK_LIBRARIES
    CrossStitched::DataFormats_AlpakaCommon_serial_sync
    CrossStitched::HeterogeneousCore_AlpakaCore_serial_sync
    CrossStitched::HeterogeneousCore_AlpakaInterface
    CrossStitched::HeterogeneousCore_TrivialSerialisation_serial_sync
    ROOT::Core
    ROOT::RIO
    Stitched::FWCore_Framework
    Stitched::FWCore_MessageLogger
    Stitched::FWCore_ParameterSet
    Stitched::FWCore_Reflection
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

  # Disabled: Stitched does not have the TransientIntProducer module.
  _cross_stitched_add_cmsrun_test(TestHeterogeneousCoreTrivialSerialisationGenericCloner
    CONFIG ${CMAKE_CURRENT_SOURCE_DIR}/test/testGenericCloner_cfg.py
    DISABLED "TransientIntProducer")

  # Until then, run the same configuration without its transient-product part,
  # which is the end of the file.
  set(_config ${CMAKE_CURRENT_SOURCE_DIR}/test/testGenericCloner_cfg.py)
  set(_reduced ${CMAKE_CURRENT_BINARY_DIR}/testGenericClonerNoTransient_cfg.py)
  set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS ${_config})
  file(READ ${_config} _content)
  string(FIND "${_content}" "# will not clone a transient product" _end)
  if(_end EQUAL -1)
    message(FATAL_ERROR "Cannot find the transient-product part of ${_config}")
  endif()
  string(SUBSTRING "${_content}" 0 ${_end} _content)
  file(WRITE ${_reduced} "${_content}")
  _cross_stitched_add_cmsrun_test(TestHeterogeneousCoreTrivialSerialisationGenericClonerNoTransient
    CONFIG ${_reduced})

  # Disabled: Stitched has neither Configuration.StandardSequences.Accelerators_cff
  # nor the TestAlpakaProducer/Analyzer/ObjectAnalyzer modules
  # (CMSSW HeterogeneousCore/AlpakaTest).
  _cross_stitched_add_cmsrun_test(TestHeterogeneousCoreTrivialSerialisationGenericClonerHost
    CONFIG ${CMAKE_CURRENT_SOURCE_DIR}/test/testGenericClonerHost_cfg.py
    DISABLED "Accelerators_cff, HeterogeneousCore/AlpakaTest")
  _cross_stitched_add_cmsrun_test(TestHeterogeneousCoreTrivialSerialisationGenericClonerPortable
    CONFIG ${CMAKE_CURRENT_SOURCE_DIR}/test/testGenericClonerPortable_cfg.py
    BACKEND
    DISABLED "Accelerators_cff, HeterogeneousCore/AlpakaTest")
endif()
