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

# Deferred to a later step, together with the plugins it needs:
#  - python/ (ProcessAcceleratorAlpaka*.py) is not installed yet: it imports
#    HeterogeneousCore.Common.PlatformStatus and needs the
#    ModuleTypeResolverAlpaka plugin, neither of which is shipped here. Add
#    stitched_install_python() together with an installed-tree test that loads it.
#  - plugins (AlpakaBackendFilter, ModuleTypeResolverAlpaka, AlpakaBackendProducer),
#    testAlpakaFriendlyClassNames and the cmsRun tests.
