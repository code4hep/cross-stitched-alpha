cmake_minimum_required(VERSION 3.23...4.0)

project(CrossStitched VERSION 1.0.0 LANGUAGES CXX)

# StitchedConfig.cmake calls find_dependency(Boost); use BoostConfig.cmake
# and the BOOST_ROOT env var consistently (silences the dev warnings).
# The policies are newer than the declared minimum, so guard them.
if(POLICY CMP0167)
  cmake_policy(SET CMP0167 NEW)
endif()
if(POLICY CMP0144)
  cmake_policy(SET CMP0144 NEW)
endif()

# The plugin cache written by edmPluginRefresh sits next to the plugin, but
# Stitched's install rule and the CTest environment expect it in
# ${CMAKE_BINARY_DIR}/lib. Multi-config generators append /<CONFIG> to that
# directory, so they are not supported.
get_property(_cross_stitched_multi_config GLOBAL PROPERTY GENERATOR_IS_MULTI_CONFIG)
if(_cross_stitched_multi_config)
  message(FATAL_ERROR "Multi-config generators (e.g. Ninja Multi-Config) are not supported: "
                      "use a single-config generator and set CMAKE_BUILD_TYPE.")
endif()

# ---------------------------------------------------------------------------
# Options (GPU / Triton backends are not supported yet)
# ---------------------------------------------------------------------------
option(CROSS_STITCHED_ENABLE_CUDA "Build the CUDA backend (not yet supported)" OFF)
option(CROSS_STITCHED_ENABLE_ROCM "Build the ROCm backend (not yet supported)" OFF)
option(CROSS_STITCHED_ENABLE_TRITON "Build SonicTriton (not yet supported)" OFF)
foreach(_opt CUDA ROCM TRITON)
  if(CROSS_STITCHED_ENABLE_${_opt})
    message(FATAL_ERROR "CROSS_STITCHED_ENABLE_${_opt}=ON is not yet supported: "
                        "only the alpaka serial_sync backend can be built.")
  endif()
endforeach()

include(CTest)

if(NOT CMAKE_BUILD_TYPE AND NOT CMAKE_CONFIGURATION_TYPES)
  set(CMAKE_BUILD_TYPE "Release" CACHE STRING "Build type" FORCE)
endif()

# C++20, to match Stitched
set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

set(CMAKE_LIBRARY_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/lib)
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/bin)

add_compile_options(-Wall -Werror=return-type -Wno-attributes)
add_link_options(LINKER:-z,defs)

# ---------------------------------------------------------------------------
# Dependencies (keep in sync with cmake/CrossStitchedConfig.cmake.in)
# ---------------------------------------------------------------------------
find_package(alpaka 2.2.0 REQUIRED)
find_package(Boost REQUIRED)
if(BUILD_TESTING)
  find_package(Catch2 3 REQUIRED)
endif()
find_package(Eigen3 REQUIRED)
find_package(fmt REQUIRED)
find_package(Python3 REQUIRED COMPONENTS Interpreter Development)
find_package(ROOT REQUIRED COMPONENTS Core Hist RIO Tree)
find_package(Stitched REQUIRED)

include(GNUInstallDirs)
include(CMakePackageConfigHelpers)
include(cmake/CrossStitchedHelpers.cmake)

# Reject upstream alpaka backends that conflict with the serial backend.
include(cmake/CrossStitchedAlpakaCheck.cmake)
cross_stitched_check_alpaka_backends(_cross_stitched_alpaka_conflict)
if(_cross_stitched_alpaka_conflict)
  message(FATAL_ERROR "${_cross_stitched_alpaka_conflict}")
endif()

# ---------------------------------------------------------------------------
# Alpaka flag targets. Same defines as the CMSSW alpaka tool files:
#  - alpaka.xml (all alpaka users, including dictionaries)
#  - alpaka-serial.xml (serial backend only)
# ---------------------------------------------------------------------------
add_library(cross_stitched_alpaka_common INTERFACE)
add_library(CrossStitched::alpaka_common ALIAS cross_stitched_alpaka_common)
# alpakaConfig.cmake defines a real (non-imported) INTERFACE target 'alpaka' with
# the ALIAS alpaka::alpaka, which cannot be part of an export set. Consumers get
# alpaka::alpaka from find_dependency(alpaka) in CrossStitchedConfig.cmake.
target_link_libraries(cross_stitched_alpaka_common INTERFACE
  $<BUILD_INTERFACE:alpaka::alpaka>
  $<INSTALL_INTERFACE:$<1:alpaka::alpaka>>)
target_compile_definitions(cross_stitched_alpaka_common INTERFACE
  ALPAKA_DEFAULT_HOST_MEMORY_ALIGNMENT=128
  ALPAKA_DISABLE_VENDOR_RNG
  ALPAKA_HAS_STD_ATOMIC_REF)
set_target_properties(cross_stitched_alpaka_common PROPERTIES EXPORT_NAME alpaka_common)

add_library(cross_stitched_alpaka_serial_sync INTERFACE)
add_library(CrossStitched::alpaka_serial_sync ALIAS cross_stitched_alpaka_serial_sync)
target_link_libraries(cross_stitched_alpaka_serial_sync INTERFACE cross_stitched_alpaka_common)
target_compile_definitions(cross_stitched_alpaka_serial_sync INTERFACE
  ALPAKA_ACC_CPU_B_SEQ_T_SEQ_ENABLED)
set_target_properties(cross_stitched_alpaka_serial_sync PROPERTIES EXPORT_NAME alpaka_serial_sync)

install(TARGETS cross_stitched_alpaka_common cross_stitched_alpaka_serial_sync
        EXPORT CrossStitchedTargets)

# ---------------------------------------------------------------------------
# Packages
# ---------------------------------------------------------------------------
add_subdirectory(DataFormats/AlpakaCommon)
add_subdirectory(DataFormats/Portable)
add_subdirectory(DataFormats/PortableTestObjects)
add_subdirectory(DataFormats/SoATemplate)
add_subdirectory(DataFormats/TrivialSerialisation)
add_subdirectory(HeterogeneousCore/AlpakaCore)
add_subdirectory(HeterogeneousCore/AlpakaInterface)
add_subdirectory(HeterogeneousCore/AlpakaMath)
add_subdirectory(HeterogeneousCore/AlpakaServices)
add_subdirectory(HeterogeneousCore/Common)
add_subdirectory(HeterogeneousCore/CUDACore)
add_subdirectory(HeterogeneousCore/CUDAServices)
add_subdirectory(HeterogeneousCore/CUDAUtilities)
add_subdirectory(HeterogeneousCore/ROCmCore)
add_subdirectory(HeterogeneousCore/ROCmServices)
add_subdirectory(HeterogeneousCore/ROCmUtilities)
add_subdirectory(HeterogeneousCore/SonicCore)
add_subdirectory(HeterogeneousCore/TrivialSerialisation)
# HeterogeneousCore/SonicTriton is not added until CROSS_STITCHED_ENABLE_TRITON
# is supported.

# ---------------------------------------------------------------------------
# Installation and package configuration
# ---------------------------------------------------------------------------
set(CROSS_STITCHED_CONFIG_INSTALL_DIR ${CMAKE_INSTALL_LIBDIR}/cmake/CrossStitched)

install(EXPORT CrossStitchedTargets
        FILE CrossStitchedTargets.cmake
        NAMESPACE CrossStitched::
        DESTINATION ${CROSS_STITCHED_CONFIG_INSTALL_DIR})

configure_package_config_file(
  ${CMAKE_CURRENT_SOURCE_DIR}/cmake/CrossStitchedConfig.cmake.in
  ${CMAKE_CURRENT_BINARY_DIR}/CrossStitchedConfig.cmake
  INSTALL_DESTINATION ${CROSS_STITCHED_CONFIG_INSTALL_DIR})
write_basic_package_version_file(
  ${CMAKE_CURRENT_BINARY_DIR}/CrossStitchedConfigVersion.cmake
  VERSION ${PROJECT_VERSION}
  COMPATIBILITY SameMajorVersion)
install(FILES
  ${CMAKE_CURRENT_BINARY_DIR}/CrossStitchedConfig.cmake
  ${CMAKE_CURRENT_BINARY_DIR}/CrossStitchedConfigVersion.cmake
  DESTINATION ${CROSS_STITCHED_CONFIG_INSTALL_DIR})

install(FILES ${CMAKE_CURRENT_SOURCE_DIR}/cmake/CrossStitchedAlpakaCheck.cmake
        DESTINATION ${CROSS_STITCHED_CONFIG_INSTALL_DIR})

# Environment scripts (sh and csh), as in Stitched: the install prefix is fixed
# at configure time. Stitched's own environment (stitched_env.sh/.csh) must
# already be set up. Every configure-time value is quoted before substitution.
_cross_stitched_shell_quote(CROSS_STITCHED_Q_PREFIX "${CMAKE_INSTALL_PREFIX}")
_cross_stitched_csh_quote(CROSS_STITCHED_CSH_Q_PREFIX "${CMAKE_INSTALL_PREFIX}")
configure_file(${CMAKE_CURRENT_SOURCE_DIR}/cross_stitched_env.sh.in
               ${CMAKE_CURRENT_BINARY_DIR}/cross_stitched_env.sh @ONLY)
configure_file(${CMAKE_CURRENT_SOURCE_DIR}/cross_stitched_env.csh.in
               ${CMAKE_CURRENT_BINARY_DIR}/cross_stitched_env.csh @ONLY)
install(PROGRAMS
  ${CMAKE_CURRENT_BINARY_DIR}/cross_stitched_env.sh
  ${CMAKE_CURRENT_BINARY_DIR}/cross_stitched_env.csh
  DESTINATION ${CMAKE_INSTALL_BINDIR})
