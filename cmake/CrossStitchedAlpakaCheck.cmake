# Shared by the top-level build and the installed CrossStitchedConfig.cmake.
#
# CrossStitched is built for the alpaka serial_sync backend only, and
# HeterogeneousCore/AlpakaInterface/interface/config.h #errors out when more
# than one ALPAKA_ACC_*_ENABLED symbol is defined. alpaka::alpaka exports one
# such definition per backend enabled via alpaka_ACC_*_ENABLE, so detect any
# backend other than the serial one.
#
# cross_stitched_check_alpaka_backends(<out-var>)
#   Sets <out-var> to an error message, or to the empty string if compatible.
function(cross_stitched_check_alpaka_backends out)
  set(_msg "")
  if(TARGET alpaka::alpaka)
    get_target_property(_defs alpaka::alpaka INTERFACE_COMPILE_DEFINITIONS)
    set(_other "")
    foreach(_d IN LISTS _defs)
      if(_d MATCHES "^ALPAKA_ACC_.*_ENABLED$" AND NOT _d STREQUAL "ALPAKA_ACC_CPU_B_SEQ_T_SEQ_ENABLED")
        list(APPEND _other "${_d}")
      endif()
    endforeach()
    if(_other)
      string(REPLACE ";" ", " _other "${_other}")
      string(CONCAT _msg
        "CrossStitched supports only the alpaka serial_sync backend, but alpaka::alpaka "
        "also enables: ${_other}. Disable the other alpaka_ACC_*_ENABLE options.")
    endif()
  endif()
  set(${out} "${_msg}" PARENT_SCOPE)
endfunction()
