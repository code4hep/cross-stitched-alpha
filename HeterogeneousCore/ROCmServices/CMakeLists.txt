# Without ROCm: only the service interface header, which needs no ROCm. The
# plugins are not built yet.
install(FILES interface/ROCmInterface.h
        DESTINATION ${CMAKE_INSTALL_INCLUDEDIR}/HeterogeneousCore/ROCmServices/interface)
