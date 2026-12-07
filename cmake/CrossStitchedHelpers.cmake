# Private helpers for the Cross-Stitched build. Not installed, not public API.

# _cross_stitched_shell_quote(<out-var> <value>)
# Sets <out-var> to <value> as a single-quoted POSIX shell literal, for
# substitution into generated shell scripts.
function(_cross_stitched_shell_quote out value)
  string(REPLACE "'" "'\\''" _q "${value}")
  set(${out} "'${_q}'" PARENT_SCOPE)
endfunction()

# _cross_stitched_csh_quote(<out-var> <value>)
# Same for csh/tcsh: single quotes, with ' and ! (history expansion) escaped
# outside the quotes. Values containing newlines are not supported.
function(_cross_stitched_csh_quote out value)
  if(value MATCHES "\n")
    message(FATAL_ERROR "Cannot quote a value containing a newline for csh: '${value}'")
  endif()
  string(REPLACE "'" "'\\''" _q "${value}")
  string(REPLACE "!" "'\\!'" _q "${_q}")
  set(${out} "'${_q}'" PARENT_SCOPE)
endfunction()

# _cross_stitched_add_library(<Sub_Pkg> <SHARED|INTERFACE>
#     [SUFFIX <_serial_sync>] [HEADERS]
#     [SOURCES ...] [PUBLIC ...] [PRIVATE ...])
#
# Creates target cross_stitched_<Sub_Pkg><SUFFIX> with alias and EXPORT_NAME
# CrossStitched::<Sub_Pkg><SUFFIX>, and installs it into CrossStitchedTargets.
# Exactly one of the library types must be given:
#   SHARED     compiled shared library; SOURCES are required and PUBLIC
#              (usage requirements propagated to consumers) applies.
#   INTERFACE  header-only library; no SOURCES, and all dependencies are
#              INTERFACE (PUBLIC is accepted as a synonym).
# HEADERS: install interface/**/*.h (relative to PROJECT_SOURCE_DIR) in a
# FILE_SET so build-tree and installed include paths agree.
function(_cross_stitched_add_library name)
  cmake_parse_arguments(A "SHARED;INTERFACE;HEADERS" "SUFFIX" "SOURCES;PUBLIC;PRIVATE" ${ARGN})
  if(A_UNPARSED_ARGUMENTS)
    message(FATAL_ERROR "_cross_stitched_add_library(${name}): unknown arguments: ${A_UNPARSED_ARGUMENTS}")
  endif()
  if(A_SHARED AND A_INTERFACE)
    message(FATAL_ERROR "_cross_stitched_add_library(${name}): give SHARED or INTERFACE, not both")
  endif()
  if(NOT A_SHARED AND NOT A_INTERFACE)
    message(FATAL_ERROR "_cross_stitched_add_library(${name}): the library type (SHARED or INTERFACE) is required")
  endif()
  set(_tgt cross_stitched_${name}${A_SUFFIX})
  set(_exp ${name}${A_SUFFIX})
  if(A_INTERFACE)
    if(A_SOURCES OR A_PRIVATE)
      message(FATAL_ERROR "_cross_stitched_add_library(${name}): an INTERFACE library cannot have SOURCES or PRIVATE dependencies")
    endif()
    add_library(${_tgt} INTERFACE)
    set(_vis INTERFACE)
  else()
    if(NOT A_SOURCES)
      message(FATAL_ERROR "_cross_stitched_add_library(${name}): a SHARED library needs SOURCES")
    endif()
    add_library(${_tgt} SHARED ${A_SOURCES})
    set_target_properties(${_tgt} PROPERTIES VERSION 1.0.0 SOVERSION 1)
    set(_vis PUBLIC)
  endif()
  add_library(CrossStitched::${_exp} ALIAS ${_tgt})
  set_target_properties(${_tgt} PROPERTIES EXPORT_NAME ${_exp})

  if(A_HEADERS)
    file(GLOB_RECURSE _hdrs CONFIGURE_DEPENDS "${CMAKE_CURRENT_SOURCE_DIR}/interface/*.h")
    target_sources(${_tgt} ${_vis}
      FILE_SET HEADERS BASE_DIRS ${PROJECT_SOURCE_DIR} FILES ${_hdrs})
  endif()
  if(A_PUBLIC)
    target_link_libraries(${_tgt} ${_vis} ${A_PUBLIC})
  endif()
  if(A_PRIVATE)
    target_link_libraries(${_tgt} PRIVATE ${A_PRIVATE})
  endif()

  if(A_HEADERS)
    install(TARGETS ${_tgt} EXPORT CrossStitchedTargets
            LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
            FILE_SET HEADERS)
  else()
    install(TARGETS ${_tgt} EXPORT CrossStitchedTargets
            LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR})
  endif()
endfunction()

# _cross_stitched_add_test(<name> SOURCES ... LIBS ...)
# Catch2 test executable, run directly by CTest. Links Catch2::Catch2 if a
# source provides its own main (name contains catch2_main / testCatch2Main),
# Catch2::Catch2WithMain otherwise.
function(_cross_stitched_add_test name)
  cmake_parse_arguments(A "" "" "SOURCES;LIBS" ${ARGN})
  add_executable(${name} ${A_SOURCES})
  set(_catch Catch2::Catch2WithMain)
  foreach(_s ${A_SOURCES})
    if(_s MATCHES "catch2_main|testCatch2Main")
      set(_catch Catch2::Catch2)
    endif()
  endforeach()
  target_link_libraries(${name} PRIVATE ${A_LIBS} ${_catch})
  add_test(NAME ${name} COMMAND ${name})
endfunction()

# _cross_stitched_add_cmsrun_test(<name> CONFIG <file.py> [ARGS ...] [BACKEND]
#                     [DISABLED <reason>])
# cmsRun-based test. Requires Stitched's environment (stitched_env.sh, or a
# Spack run environment) in the caller's shell; this only prepends the build
# tree's lib dir, test-plugins dir and python stage.
# BACKEND: sets SCRAM_ALPAKA_BACKEND=SerialSync (the CMSSW name).
# DISABLED: registers the test as DISABLED; <reason> names the blocker.
function(_cross_stitched_add_cmsrun_test name)
  cmake_parse_arguments(A "BACKEND" "CONFIG;DISABLED" "ARGS" ${ARGN})
  add_test(NAME ${name}
           COMMAND ${STITCHED_EXECUTABLES_DIR}/cmsRun ${A_CONFIG} ${A_ARGS})
  set(_env
    "LD_LIBRARY_PATH=path_list_prepend:${CMAKE_LIBRARY_OUTPUT_DIRECTORY}"
    "LD_LIBRARY_PATH=path_list_prepend:${CMAKE_BINARY_DIR}/test-plugins"
    "PYTHONPATH=path_list_prepend:${STITCHED_PYTHON_BUILD_DIR}")
  if(A_BACKEND)
    list(APPEND _env "SCRAM_ALPAKA_BACKEND=set:SerialSync")
  endif()
  set_tests_properties(${name} PROPERTIES ENVIRONMENT_MODIFICATION "${_env}")
  if(A_DISABLED)
    set_tests_properties(${name} PROPERTIES DISABLED TRUE)
  endif()
endfunction()
