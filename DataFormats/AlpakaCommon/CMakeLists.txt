# Alpaka-only package (src/alpaka/*.cc): serial_sync library carrying the headers.
file(GLOB SOURCES CONFIGURE_DEPENDS src/alpaka/*.cc)

_cross_stitched_add_library(DataFormats_AlpakaCommon
  SHARED
  SUFFIX _serial_sync
  HEADERS
  SOURCES ${SOURCES}
  PUBLIC
    CrossStitched::alpaka_serial_sync
    CrossStitched::HeterogeneousCore_AlpakaInterface
    Stitched::DataFormats_Common
    Stitched::FWCore_Utilities)
