# Copyright 2026 Kitware, Inc.
# SPDX-License-Identifier: Apache-2.0

cmake_minimum_required(VERSION 3.22)

if(${CMAKE_SOURCE_DIR} STREQUAL ${CMAKE_CURRENT_LIST_DIR})
  set(STANDALONE_SOURCE_TREE TRUE)
else()
  set(STANDALONE_SOURCE_TREE FALSE)
endif()

if(STANDALONE_SOURCE_TREE)
  message(STATUS "CMake version: ${CMAKE_VERSION}")
endif()

# Language setup

set(CMAKE_DISABLE_SOURCE_CHANGES ON)
set(CMAKE_DISABLE_IN_SOURCE_BUILD ON)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

set(CMAKE_POSITION_INDEPENDENT_CODE ON)

set(CMAKE_BUILD_TYPE_INIT Release)

if(APPLE)
  set(CMAKE_INSTALL_RPATH "@loader_path")
else()
  set(CMAKE_INSTALL_RPATH "$ORIGIN")
endif()
set(CMAKE_INSTALL_MESSAGE LAZY)

# Establish project

project(anari_library_webgpu VERSION 0.1.0 LANGUAGES CXX)

set(CMAKE_RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR})
set(CMAKE_ARCHIVE_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR})
set(CMAKE_LIBRARY_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR})

include(GNUInstallDirs)

# Dependencies

find_package(anari REQUIRED)

# WebGPU implementation

set(WEBGPU_BACKEND "" CACHE STRING
  "WebGPU implementation: dawn or wgpu-native; empty uses the first one found")
set_property(CACHE WEBGPU_BACKEND PROPERTY STRINGS "" dawn wgpu-native)

if(EMSCRIPTEN)
  set(_webgpu_backend emscripten)
else()
  if(WEBGPU_BACKEND STREQUAL "dawn")
    find_package(Dawn REQUIRED)
  elseif(WEBGPU_BACKEND STREQUAL "")
    find_package(Dawn QUIET)
  endif()
  if(Dawn_FOUND)
    set(_webgpu_backend dawn)
  elseif(WEBGPU_BACKEND STREQUAL "" OR WEBGPU_BACKEND STREQUAL "wgpu-native")
    find_library(WGPU_NATIVE_LIBRARY NAMES wgpu_native
      HINTS ${WGPU_NATIVE_DIR}/lib $ENV{WGPU_NATIVE_DIR}/lib)
    find_path(WGPU_NATIVE_INCLUDE_DIR NAMES webgpu/webgpu.h
      HINTS ${WGPU_NATIVE_DIR}/include $ENV{WGPU_NATIVE_DIR}/include)
    if(WGPU_NATIVE_LIBRARY AND WGPU_NATIVE_INCLUDE_DIR)
      set(_webgpu_backend wgpu-native)
    endif()
  endif()
  if(NOT _webgpu_backend)
    message(FATAL_ERROR
      "No WebGPU implementation found. Add a Dawn package to "
      "CMAKE_PREFIX_PATH (https://github.com/google/dawn/releases), or set "
      "WGPU_NATIVE_DIR to a wgpu-native release.")
  endif()
endif()
message(STATUS "WebGPU implementation: ${_webgpu_backend}")

find_package(SlangKit 0.1 QUIET)
if(NOT SlangKit_FOUND)
  include(FetchContent)
  set(SLANGKIT_BUILD_TOOLS ON)
  if(EMSCRIPTEN)
    set_property(GLOBAL PROPERTY TARGET_SUPPORTS_SHARED_LIBS FALSE)
    set(SLANGKIT_USE_SLANG OFF)
  endif()
  FetchContent_Declare(SlangKit
    GIT_REPOSITORY https://github.com/sankhesh/SlangKit.git
    GIT_TAG a26cc9ef9a881029779eff054965da537d78bf96)
  FetchContent_MakeAvailable(SlangKit)
endif()

# NanoVDB is header only. It reads the grid of a nanovdb spatial field.

set(ANARI_WEBGPU_NANOVDB_INCLUDE_DIR "" CACHE PATH
  "Directory that holds nanovdb/NanoVDB.h. When empty, the OpenVDB sources are downloaded.")
if(ANARI_WEBGPU_NANOVDB_INCLUDE_DIR)
  set(_nanovdb_include_dir "${ANARI_WEBGPU_NANOVDB_INCLUDE_DIR}")
  set(_nanovdb_license "")
else()
  include(FetchContent)
  FetchContent_Declare(openvdb
    URL https://github.com/AcademySoftwareFoundation/openvdb/archive/refs/tags/v14.0.0.tar.gz
    URL_HASH SHA256=2c38592a42a9dc1f3e9749418cc9d286d88ed912232dafee954ce5156174e5b0
    SOURCE_SUBDIR headers-only)
  FetchContent_MakeAvailable(openvdb)
  set(_nanovdb_include_dir "${openvdb_SOURCE_DIR}/nanovdb")
  set(_nanovdb_license "${openvdb_SOURCE_DIR}/LICENSE")
endif()
if(NOT EXISTS "${_nanovdb_include_dir}/nanovdb/NanoVDB.h")
  message(FATAL_ERROR "No nanovdb/NanoVDB.h in ${_nanovdb_include_dir}")
endif()

# Shaders

set(_shader_dir "${CMAKE_CURRENT_SOURCE_DIR}/shaders")
set(_generated_dir "${CMAKE_CURRENT_SOURCE_DIR}/generated")
set(_sources_header "${CMAKE_CURRENT_BINARY_DIR}/anariShaderSources.h")
set(_wgsl_header "${CMAKE_CURRENT_BINARY_DIR}/anariShaderWGSL.h")
file(GLOB _shader_files CONFIGURE_DEPENDS "${_shader_dir}/*.slang")
file(GLOB _generated_files CONFIGURE_DEPENDS "${_generated_dir}/*.wgsl")

add_custom_command(
  OUTPUT "${_sources_header}"
  COMMAND "${CMAKE_COMMAND}" -DSHADER_DIR=${_shader_dir} -DOUT_HEADER=${_sources_header}
          -DNAMESPACE=anariShaderSources -P "${CMAKE_CURRENT_SOURCE_DIR}/cmake/EmbedShaders.cmake"
  DEPENDS ${_shader_files} "${CMAKE_CURRENT_SOURCE_DIR}/cmake/EmbedShaders.cmake"
  COMMENT "Embedding Slang shader sources into anariShaderSources.h"
  VERBATIM)

add_custom_command(
  OUTPUT "${_wgsl_header}"
  COMMAND "${CMAKE_COMMAND}" -DSHADER_DIR=${_generated_dir} -DOUT_HEADER=${_wgsl_header}
          -DPATTERN=*.wgsl -DNAMESPACE=anariShaderWGSL
          -P "${CMAKE_CURRENT_SOURCE_DIR}/cmake/EmbedShaders.cmake"
  DEPENDS ${_generated_files} "${CMAKE_CURRENT_SOURCE_DIR}/cmake/EmbedShaders.cmake"
  COMMENT "Embedding generated WGSL into anariShaderWGSL.h"
  VERBATIM)

add_library(anari_webgpu_shaders STATIC frame/ShaderPrograms.cpp "${_sources_header}"
                                        "${_wgsl_header}")
target_include_directories(anari_webgpu_shaders PUBLIC "${CMAKE_CURRENT_LIST_DIR}"
                                                PRIVATE "${CMAKE_CURRENT_BINARY_DIR}")
target_link_libraries(anari_webgpu_shaders PUBLIC SlangKit::SlangKit)

if(NOT EMSCRIPTEN)
  add_executable(anari_webgpu_generate_wgsl tools/GenerateWGSL.cpp)
  target_link_libraries(anari_webgpu_generate_wgsl PRIVATE anari_webgpu_shaders)
  add_custom_target(anari_webgpu_update_wgsl
    COMMAND anari_webgpu_generate_wgsl "${_generated_dir}"
    COMMENT "Regenerating generated/*.wgsl from shaders/*.slang"
    VERBATIM)
endif()

# Build device target

if(EMSCRIPTEN)
  set(_library_type STATIC)
else()
  set(_library_type SHARED)
endif()

add_library(
  ${PROJECT_NAME} ${_library_type}
  WebGPUDevice.cpp
  WebGPUDeviceGlobalState.cpp
  WebGPULibrary.cpp
  Object.cpp
  GpuCache.cpp
  camera/Camera.cpp
  frame/Frame.cpp
  geometry/Geometry.cpp
  light/Light.cpp
  material/Material.cpp
  renderer/Renderer.cpp
  sampler/Sampler.cpp
  spatial_field/NanoVDBField.cpp
  spatial_field/SpatialField.cpp
  spatial_field/TetMesh.cpp
  spatial_field/UnstructuredField.cpp
  surface/Surface.cpp
  volume/Volume.cpp
  world/Group.cpp
  world/Instance.cpp
  world/World.cpp)

target_link_libraries(${PROJECT_NAME} PRIVATE anari::helium SlangKit::SlangKit anari_webgpu_shaders)
target_compile_definitions(
  ${PROJECT_NAME}
  PRIVATE ANARI_WEBGPU_VERSION_MAJOR=${PROJECT_VERSION_MAJOR}
          ANARI_WEBGPU_VERSION_MINOR=${PROJECT_VERSION_MINOR}
          ANARI_WEBGPU_VERSION_PATCH=${PROJECT_VERSION_PATCH}
          ANARI_WEBGPU_VERSION_STRING="${PROJECT_VERSION}")

# Link WebGPU
if(_webgpu_backend STREQUAL "emscripten")
  target_compile_options(${PROJECT_NAME} PRIVATE "--use-port=emdawnwebgpu")
  target_link_options(${PROJECT_NAME} INTERFACE "--use-port=emdawnwebgpu")
elseif(_webgpu_backend STREQUAL "dawn")
  target_link_libraries(${PROJECT_NAME} PRIVATE dawn::webgpu_dawn)
else()
  target_link_libraries(${PROJECT_NAME} PRIVATE ${WGPU_NATIVE_LIBRARY})
  target_include_directories(${PROJECT_NAME} PRIVATE ${WGPU_NATIVE_INCLUDE_DIR})
endif()

include(GenerateExportHeader)
generate_export_header(${PROJECT_NAME} EXPORT_MACRO_NAME "WEBGPU_EXPORT")

target_include_directories(${PROJECT_NAME} PRIVATE $<BUILD_INTERFACE:${CMAKE_CURRENT_LIST_DIR}>
                                                   $<BUILD_INTERFACE:${CMAKE_CURRENT_BINARY_DIR}>)
target_include_directories(${PROJECT_NAME} SYSTEM PRIVATE "${_nanovdb_include_dir}")

# Code generation

anari_generate_queries(
  DEVICE_TARGET
  ${PROJECT_NAME}
  CPP_NAMESPACE
  anari_webgpu
  JSON_DEFINITIONS_FILE
  ${CMAKE_CURRENT_SOURCE_DIR}/WebGPUDefinitions.json
  JSON_ROOT_LOCATION
  ${CMAKE_CURRENT_SOURCE_DIR}/extensions)

# Install


# Tests
option(BUILD_TESTS "Build test executables" ON)
if(BUILD_TESTS AND NOT EMSCRIPTEN)
  enable_testing()
  add_subdirectory(tests)
endif()

install(
  TARGETS ${PROJECT_NAME}
  LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
  RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
  ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR})
install(FILES LICENSE DESTINATION ${CMAKE_INSTALL_DATADIR}/anari-webgpu/licenses)
if(_nanovdb_license)
  install(FILES "${_nanovdb_license}" DESTINATION ${CMAKE_INSTALL_DATADIR}/anari-webgpu/licenses
    RENAME LICENSE-OpenVDB)
endif()

# Example application

option(BUILD_WEBGPU_EXAMPLE "Build the example application" ON)

if(BUILD_WEBGPU_EXAMPLE AND NOT EMSCRIPTEN)
  add_executable(anari_webgpu_example examples/render_triangle.cpp)
  target_link_libraries(anari_webgpu_example PRIVATE anari::anari)
  target_include_directories(anari_webgpu_example
                             PRIVATE $<BUILD_INTERFACE:${CMAKE_CURRENT_LIST_DIR}>)
  
  add_executable(pbr_surface_demo examples/pbr_surface_demo.cpp)
  target_link_libraries(pbr_surface_demo PRIVATE anari::anari)
  target_include_directories(pbr_surface_demo
                             PRIVATE $<BUILD_INTERFACE:${CMAKE_CURRENT_LIST_DIR}>)

  add_executable(surface_demo_simple examples/surface_demo_simple.cpp)
  target_link_libraries(surface_demo_simple PRIVATE anari::anari)
  target_include_directories(surface_demo_simple
                             PRIVATE $<BUILD_INTERFACE:${CMAKE_CURRENT_LIST_DIR}>)

  add_executable(scivis_volume_demo examples/scivis_volume_demo.cpp)
  target_link_libraries(scivis_volume_demo PRIVATE anari::anari)
  target_include_directories(scivis_volume_demo
                             PRIVATE $<BUILD_INTERFACE:${CMAKE_CURRENT_LIST_DIR}>)

  find_path(NETCDF_INCLUDE_DIR NAMES netcdf.h
    HINTS /opt/homebrew/include /usr/local/include)
  find_library(NETCDF_LIBRARY NAMES netcdf
    HINTS /opt/homebrew/lib /usr/local/lib)

  if(NETCDF_INCLUDE_DIR AND NETCDF_LIBRARY)
    add_executable(exodus_disk_demo examples/exodus_disk_demo.cpp)
    target_link_libraries(exodus_disk_demo PRIVATE anari::anari "${NETCDF_LIBRARY}")
    target_include_directories(exodus_disk_demo
                               PRIVATE $<BUILD_INTERFACE:${CMAKE_CURRENT_LIST_DIR}>
                                       "${NETCDF_INCLUDE_DIR}")
    message(STATUS "anari-webgpu: netCDF found — building exodus_disk_demo")
  else()
    message(STATUS "anari-webgpu: netCDF not found — skipping exodus_disk_demo")
  endif()
endif()

# Live browser demo

option(BUILD_WEBGPU_LIVE_DEMO "Build the live browser demo (Emscripten only)" ON)

if(BUILD_WEBGPU_LIVE_DEMO AND EMSCRIPTEN)
  add_subdirectory(site/live)
endif()
