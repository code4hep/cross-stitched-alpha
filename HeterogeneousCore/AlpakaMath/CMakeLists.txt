# Header-only library.
_cross_stitched_add_library(HeterogeneousCore_AlpakaMath
  INTERFACE
  HEADERS
  PUBLIC
    CrossStitched::alpaka_common)

if(BUILD_TESTING)
  _cross_stitched_add_test(alpakaTestDeltaPhi
    SOURCES test/alpaka/testDeltaPhi.dev.cc
    LIBS
      CrossStitched::alpaka_serial_sync
      CrossStitched::HeterogeneousCore_AlpakaInterface
      CrossStitched::HeterogeneousCore_AlpakaMath)
endif()
