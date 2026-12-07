# Alpaka-only package (src/alpaka/*.cc): serial_sync library carrying the headers.
file(GLOB SOURCES CONFIGURE_DEPENDS src/alpaka/*.cc)
_cross_stitched_add_library(HeterogeneousCore_AlpakaServices
  SHARED
  SUFFIX _serial_sync
  HEADERS
  SOURCES ${SOURCES}
  PUBLIC
    Boost::boost
    CrossStitched::alpaka_serial_sync
    CrossStitched::HeterogeneousCore_AlpakaCore_serial_sync
    CrossStitched::HeterogeneousCore_AlpakaInterface
    Stitched::FWCore_MessageLogger
    Stitched::FWCore_ParameterSet)

# Plugin: generates AlpakaServiceSerialSync_cfi via edmWriteConfigs and
# registers itself in the project plugin cache.
file(GLOB PLUGIN_SOURCES CONFIGURE_DEPENDS plugins/alpaka/*.cc)
stitched_generate_plugin(
  TARGET cross_stitched_HeterogeneousCore_AlpakaServices_plugins_serial_sync
  SOURCES ${PLUGIN_SOURCES}
  LINK_LIBRARIES
    CrossStitched::HeterogeneousCore_AlpakaInterface
    CrossStitched::HeterogeneousCore_AlpakaServices_serial_sync
    Stitched::FWCore_ServiceRegistry)

# python/ (customiseAlpakaServiceMemoryFilling.py); the generated *_cfi.py are
# staged by stitched_generate_plugin above.
stitched_install_python()

if(BUILD_TESTING)
  _cross_stitched_add_cmsrun_test(testAlpakaServiceSerialSync
    CONFIG ${CMAKE_CURRENT_SOURCE_DIR}/test/testAlpakaServiceSerialSync.py
    BACKEND)
  # testAlpakaServiceCudaAsync / testAlpakaServiceROCmAsync: omitted (GPU-only).
endif()
