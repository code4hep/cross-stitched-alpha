# Host library (modulePrevalidate.cc) carrying the headers.
file(GLOB HOST_SOURCES CONFIGURE_DEPENDS src/*.cc)
_cross_stitched_add_library(HeterogeneousCore_AlpakaCore
  SHARED
  HEADERS
  SOURCES ${HOST_SOURCES}
  PUBLIC
    CrossStitched::HeterogeneousCore_AlpakaInterface
    Stitched::FWCore_Concurrency
    Stitched::FWCore_Framework
    Stitched::FWCore_ParameterSet
    Stitched::FWCore_ServiceRegistry)

# serial_sync library (src/alpaka/*.cc)
file(GLOB SERIAL_SOURCES CONFIGURE_DEPENDS src/alpaka/*.cc)
_cross_stitched_add_library(HeterogeneousCore_AlpakaCore
  SHARED
  SUFFIX _serial_sync
  SOURCES ${SERIAL_SOURCES}
  PUBLIC
    CrossStitched::alpaka_serial_sync
    CrossStitched::DataFormats_AlpakaCommon_serial_sync
    CrossStitched::HeterogeneousCore_AlpakaCore)

# Plugins: the host AlpakaBackendFilter and ModuleTypeResolverAlpaka, and the
# serial_sync AlpakaBackendProducer. stitched_generate_plugin() also stages and
# installs python/ (ProcessAcceleratorAlpaka*.py).
file(GLOB PLUGIN_SOURCES CONFIGURE_DEPENDS plugins/*.cc)
stitched_generate_plugin(
  TARGET cross_stitched_HeterogeneousCore_AlpakaCore_plugins
  SOURCES ${PLUGIN_SOURCES}
  LINK_LIBRARIES
    CrossStitched::HeterogeneousCore_AlpakaInterface
    Stitched::FWCore_Framework
    Stitched::FWCore_MessageLogger
    Stitched::FWCore_ParameterSet
    Stitched::FWCore_Utilities)

file(GLOB SERIAL_PLUGIN_SOURCES CONFIGURE_DEPENDS plugins/alpaka/*.cc)
stitched_generate_plugin(
  TARGET cross_stitched_HeterogeneousCore_AlpakaCore_plugins_serial_sync
  SOURCES ${SERIAL_PLUGIN_SOURCES}
  LINK_LIBRARIES
    CrossStitched::HeterogeneousCore_AlpakaCore_serial_sync
    CrossStitched::HeterogeneousCore_AlpakaInterface
    Stitched::FWCore_Framework
    Stitched::FWCore_ParameterSet
    Stitched::FWCore_Utilities)

if(BUILD_TESTING)
  _cross_stitched_add_test(testAlpakaFriendlyClassNames
    SOURCES test/alpaka/testFriendlyClassNames.cc
    LIBS
      CrossStitched::alpaka_serial_sync
      Stitched::FWCore_Utilities)

  # No SCRAM equivalent: covers python/ and the plugins while the tests below
  # are disabled.
  _cross_stitched_add_cmsrun_test(testLoadProcessAcceleratorAlpaka
    CONFIG ${CMAKE_CURRENT_SOURCE_DIR}/test/testLoadProcessAcceleratorAlpaka.py)

  # Disabled: Stitched has neither Configuration.StandardSequences.Accelerators_cff
  # nor the edmtest::MustRunIntProducer and FailingProducer modules.
  foreach(_test testAlpakaBackendFilter testProcessAcceleratorAlpaka)
    _cross_stitched_add_cmsrun_test(${_test}
      CONFIG ${CMAKE_CURRENT_SOURCE_DIR}/test/${_test}.py
      BACKEND
      DISABLED "Accelerators_cff, MustRunIntProducer, FailingProducer")
  endforeach()

  # Disabled: as above, and Stitched does not install edmConfigDump.
  add_test(NAME testProcessAcceleratorAlpakaDump
           COMMAND sh -c "edmConfigDump '${CMAKE_CURRENT_SOURCE_DIR}/test/testProcessAcceleratorAlpaka.py' > dump.py && cmsRun dump.py")
  set_tests_properties(testProcessAcceleratorAlpakaDump PROPERTIES DISABLED TRUE)
endif()
