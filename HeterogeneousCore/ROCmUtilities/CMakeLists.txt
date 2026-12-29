# Without ROCm: only the fallback programs (bin/*_fallback.cpp), as in CMSSW.
# The library and its tests are GPU-only.
foreach(_bin rocmComputeCapabilities rocmIsEnabled)
  add_executable(cross_stitched_${_bin} bin/${_bin}_fallback.cpp)
  set_target_properties(cross_stitched_${_bin} PROPERTIES OUTPUT_NAME ${_bin})
  install(TARGETS cross_stitched_${_bin} RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR})
endforeach()
target_link_libraries(cross_stitched_rocmIsEnabled
  PRIVATE CrossStitched::HeterogeneousCore_Common)
