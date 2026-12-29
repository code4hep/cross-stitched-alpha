file(GLOB SOURCES CONFIGURE_DEPENDS src/*.cc)
_cross_stitched_add_library(HeterogeneousCore_SonicCore
  SHARED
  HEADERS
  SOURCES ${SOURCES}
  PUBLIC
    Stitched::FWCore_Concurrency
    Stitched::FWCore_Framework
    Stitched::FWCore_MessageLogger
    Stitched::FWCore_ParameterSet
    Stitched::FWCore_Utilities)

if(BUILD_TESTING)
  _cross_stitched_add_test_plugin(cross_stitched_HeterogeneousCore_SonicCore_test_plugins
    SOURCES
      test/SonicDummyFilter.cc
      test/SonicDummyOneAnalyzer.cc
      test/SonicDummyProducer.cc
    LIBS
      CrossStitched::HeterogeneousCore_SonicCore
      Stitched::DataFormats_TestObjects
      Stitched::FWCore_Framework
      Stitched::FWCore_ParameterSet
      Stitched::FWCore_Utilities)

  _cross_stitched_add_cmsrun_test(TestHeterogeneousCoreSonicCoreOneAnalyzer
    CONFIG ${CMAKE_CURRENT_SOURCE_DIR}/test/sonicTestAna_cfg.py)

  # Disabled: Stitched does not have the IntTestAnalyzer module.
  foreach(_type Producer Filter)
    _cross_stitched_add_cmsrun_test(TestHeterogeneousCoreSonicCore${_type}
      CONFIG ${CMAKE_CURRENT_SOURCE_DIR}/test/sonicTest_cfg.py
      ARGS --moduleType ${_type}
      DISABLED "IntTestAnalyzer")
  endforeach()
endif()
