file(GLOB SOURCES CONFIGURE_DEPENDS src/*.cc)

_cross_stitched_add_library(DataFormats_SoATemplate
  SHARED
  HEADERS
  SOURCES ${SOURCES}
  PUBLIC
    Boost::boost
    Stitched::FWCore_Reflection
    Stitched::FWCore_Utilities)

if(BUILD_TESTING)
  # Host tests. The .cu/.hip tests are GPU-only; SoAStreamer_t is commented out
  # in the BuildFile (ROOT bug).
  _cross_stitched_add_test(SoAUnitTests
    SOURCES test/SoAUnitTests.cc
    LIBS CrossStitched::DataFormats_SoATemplate)
  _cross_stitched_add_test(SoACustomizedMethods_t
    SOURCES test/SoACustomizedMethods_t.cc
    LIBS CrossStitched::DataFormats_SoATemplate)
  _cross_stitched_add_test(SoAMap
    SOURCES test/AssociationMapSoA_t.cc
    LIBS
      CrossStitched::DataFormats_Portable
      CrossStitched::DataFormats_SoATemplate
      Eigen3::Eigen)

  # Tests also using Eigen, as <test name>:<test source>
  foreach(_test
      SoABlocks_t:SoABlocks_t.cc
      SoAGenericBlocks_t:SoAGenericBlocksView_t.cc
      SoAGenericNestedBlocks_t:SoAGenericNestedBlocksView_t.cc
      SoAGenericView_t:SoAGenericView_t.cc
      SoAStreamInternal_t:SoAStreamInternal_t.cc)
    string(REPLACE ":" ";" _test "${_test}")
    list(GET _test 0 _name)
    list(GET _test 1 _source)
    _cross_stitched_add_test(${_name}
      SOURCES test/${_source}
      LIBS CrossStitched::DataFormats_SoATemplate Eigen3::Eigen)
  endforeach()

  # Test-only dictionary: built, but not installed.
  add_library(FakeSoADict SHARED)
  target_include_directories(FakeSoADict PRIVATE ${PROJECT_SOURCE_DIR})
  target_link_libraries(FakeSoADict PRIVATE ROOT::Core)
  stitched_generate_dictionary(FakeSoADict_dict
    ${CMAKE_CURRENT_SOURCE_DIR}/test/classes.h
    LINKDEF ${CMAKE_CURRENT_SOURCE_DIR}/test/classes_def.xml
    MODULE FakeSoADict
    NOINSTALL
    OPTIONS --reflex)
endif()
