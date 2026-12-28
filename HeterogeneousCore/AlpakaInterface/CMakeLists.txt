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
  # Host test (no alpaka backend)
  _cross_stitched_add_test(alpakaTestBackend
    SOURCES test/testBackend.cc
    LIBS CrossStitched::HeterogeneousCore_AlpakaInterface)

  # serial_sync tests, as <test name>:<test/alpaka source>
  foreach(_test
      alpakaCopyBufferToDevice:testCopyBufferToDevice.dev.cc
      alpakaMoveToDeviceAsync:testMoveToDeviceAsync.dev.cc
      alpakaTestAtomicPairCounter:testAtomicPairCounter.dev.cc
      alpakaTestBuffer:testBuffer.dev.cc
      alpakaTestHistoContainer:testHistoContainer.dev.cc
      alpakaTestIndependentKernel:testIndependentKernel.dev.cc
      alpakaTestKernel:testKernel.dev.cc
      alpakaTestOneHistoContainer:testOneHistoContainer.dev.cc
      alpakaTestOneRadixSort:testOneRadixSort.dev.cc
      alpakaTestOneToManyAssoc:testOneToManyAssoc.dev.cc
      alpakaTestPrefixScan:testPrefixScan.dev.cc
      alpakaTestRadixSort:testRadixSort.dev.cc
      alpakaTestSimpleVector:testSimpleVector.dev.cc
      alpakaTestVec:testVec.cc
      alpakaWorkDivision:testWorkDivision.dev.cc)
    string(REPLACE ":" ";" _test "${_test}")
    list(GET _test 0 _name)
    list(GET _test 1 _source)
    _cross_stitched_add_test(${_name}
      SOURCES test/alpaka/${_source}
      LIBS CrossStitched::alpaka_serial_sync CrossStitched::HeterogeneousCore_AlpakaInterface)
  endforeach()
endif()
