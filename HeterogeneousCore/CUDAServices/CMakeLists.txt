# Without CUDA: only the service interface header, which needs no CUDA. The
# library (numberOfDevices) and the plugins are not built yet.
install(FILES interface/CUDAInterface.h
        DESTINATION ${CMAKE_INSTALL_INCLUDEDIR}/HeterogeneousCore/CUDAServices/interface)
