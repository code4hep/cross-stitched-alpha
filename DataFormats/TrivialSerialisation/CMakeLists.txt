# Header-only library.
_cross_stitched_add_library(DataFormats_TrivialSerialisation
  INTERFACE
  HEADERS)

if(BUILD_TESTING)
  file(GLOB TEST_SOURCES CONFIGURE_DEPENDS test/test_catch2_*.cc)
  _cross_stitched_add_test(TestDataFormatsTrivialSerialisation
    SOURCES ${TEST_SOURCES}
    LIBS CrossStitched::DataFormats_TrivialSerialisation)
endif()
