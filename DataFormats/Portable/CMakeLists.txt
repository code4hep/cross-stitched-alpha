# Header-only library.
_cross_stitched_add_library(DataFormats_Portable
  INTERFACE
  HEADERS
  PUBLIC
    CrossStitched::alpaka_common
    CrossStitched::DataFormats_TrivialSerialisation
    CrossStitched::HeterogeneousCore_AlpakaInterface
    Stitched::DataFormats_Common
    Stitched::FWCore_Utilities)

# Helpers printing the dictionary declarations for a portable collection.
install(PROGRAMS
  scripts/portableDeviceCollectionHints
  scripts/portableHostCollectionHints
  DESTINATION ${CMAKE_INSTALL_BINDIR})

if(BUILD_TESTING)
  # Host test
  file(GLOB TEST_SOURCES CONFIGURE_DEPENDS test/test_catch2_*.cc)
  _cross_stitched_add_test(TestDataFormatsPortableOnHost
    SOURCES ${TEST_SOURCES}
    LIBS
      CrossStitched::DataFormats_Portable
      CrossStitched::DataFormats_SoATemplate
      Eigen3::Eigen)

  # serial_sync tests, as <test name>:<test/alpaka source suffix>
  # ("Heterogenous" is the spelling in the BuildFile.)
  foreach(_test
      TestDataFormatsPortableHeterogenous:heterogeneousDeepCopy
      TestDataFormatsPortableMultiView:SoAConstMultiView
      TestDataFormatsPortableNestedBlocks:nestedSoABlocks
      TestDataFormatsPortableSoABlocks:heterogeneousSoABlocks
      TestDataFormatsPortableSoABlocksDeepCopy:heterogeneousDeepCopy_SoABlocks
      TestDataFormatsPortableSoACopy:SoACopy
      TestDataFormatsPortableSoAMethods:SoAMethods)
    string(REPLACE ":" ";" _test "${_test}")
    list(GET _test 0 _name)
    list(GET _test 1 _source)
    _cross_stitched_add_test(${_name}
      SOURCES test/alpaka/test_catch2_${_source}.dev.cc
      LIBS
        CrossStitched::alpaka_serial_sync
        CrossStitched::DataFormats_Portable
        CrossStitched::DataFormats_SoATemplate
        Eigen3::Eigen)
  endforeach()
endif()
