# Host-only library (Backend.cc, prefixScan.cc) + all headers.
file(GLOB SOURCES CONFIGURE_DEPENDS src/*.cc)

_cross_stitched_add_library(HeterogeneousCore_AlpakaInterface
  SHARED
  HEADERS
  SOURCES ${SOURCES}
  PUBLIC
    Boost::boost
    CrossStitched::alpaka_common
    fmt::fmt
    Stitched::FWCore_Utilities)

if(BUILD_TESTING)
  _cross_stitched_add_test(alpakaTestKernel
    SOURCES test/alpaka/testKernel.dev.cc
    LIBS CrossStitched::alpaka_serial_sync CrossStitched::HeterogeneousCore_AlpakaInterface)
endif()
