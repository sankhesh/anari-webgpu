# Copyright 2026 Kitware, Inc.
# SPDX-License-Identifier: Apache-2.0

find_package(anari REQUIRED)

if(WIN32)
  set(_library_path_variable PATH)
elseif(APPLE)
  set(_library_path_variable DYLD_LIBRARY_PATH)
else()
  set(_library_path_variable LD_LIBRARY_PATH)
endif()
set(_library_path
  "${_library_path_variable}=path_list_prepend:$<TARGET_FILE_DIR:anari_library_webgpu>"
  "${_library_path_variable}=path_list_prepend:$<TARGET_FILE_DIR:SlangKit::SlangKit>"
  "${_library_path_variable}=path_list_prepend:$<TARGET_FILE_DIR:anari::anari>"
)

if(MSVC)
  add_compile_options(/UNDEBUG)
else()
  add_compile_options(-UNDEBUG)
endif()

set(TEST_SOURCES
  test_object_lifecycle.cpp
  test_materials.cpp
  test_lights.cpp
  test_triangle_rendering.cpp
  test_mesh_rendering.cpp
  test_volume_rendering.cpp
  test_cubemap.cpp
  test_gltf_scene.cpp
  test_multi_light_rendering.cpp
  test_pbr_rendering.cpp
  test_quad_rendering.cpp
  test_sampler_rendering.cpp
  test_light_rendering.cpp
  test_round_rendering.cpp
  test_frame_channels.cpp
  test_frame_features.cpp
  test_translucency.cpp
  test_area_lights.cpp
  test_isosurface.cpp
  test_omnidirectional.cpp
  test_fields.cpp
  test_unstructured.cpp
)

foreach(test_src ${TEST_SOURCES})
  get_filename_component(test_name ${test_src} NAME_WE)
  add_executable(${test_name} ${test_src})
  target_link_libraries(${test_name} PRIVATE anari::anari)
  target_compile_features(${test_name} PRIVATE cxx_std_17)
  add_test(NAME ${test_name} COMMAND ${test_name})
  set_tests_properties(${test_name} PROPERTIES
    ENVIRONMENT "ANARI_WEBGPU_DISABLE=1"
    ENVIRONMENT_MODIFICATION "${_library_path}"
  )
  add_test(NAME ${test_name}_gpu COMMAND ${test_name})
  set_tests_properties(${test_name}_gpu PROPERTIES
    ENVIRONMENT "ANARI_WEBGPU_TEST_GPU=1"
    ENVIRONMENT_MODIFICATION "${_library_path}"
    SKIP_RETURN_CODE 77
  )
endforeach()
target_include_directories(test_fields SYSTEM PRIVATE "${_nanovdb_include_dir}")

add_executable(test_slang_material test_slang_material.cpp)
target_link_libraries(test_slang_material PRIVATE anari::anari)
target_compile_features(test_slang_material PRIVATE cxx_std_17)
add_test(NAME test_slang_material COMMAND test_slang_material)
set_tests_properties(test_slang_material PROPERTIES
  ENVIRONMENT_MODIFICATION "${_library_path}"
  SKIP_RETURN_CODE 77
)

add_executable(test_buffer_cache test_buffer_cache.cpp)
target_link_libraries(test_buffer_cache PRIVATE anari::anari)
target_compile_features(test_buffer_cache PRIVATE cxx_std_17)
add_test(NAME test_buffer_cache COMMAND test_buffer_cache)
set_tests_properties(test_buffer_cache PROPERTIES
  ENVIRONMENT_MODIFICATION "${_library_path}"
  SKIP_RETURN_CODE 77
)

add_executable(test_tet_mesh test_tet_mesh.cpp "${PROJECT_SOURCE_DIR}/spatial_field/TetMesh.cpp")
target_include_directories(test_tet_mesh PRIVATE "${PROJECT_SOURCE_DIR}")
target_link_libraries(test_tet_mesh PRIVATE anari::helium)
target_compile_features(test_tet_mesh PRIVATE cxx_std_17)
add_test(NAME test_tet_mesh COMMAND test_tet_mesh)
set_tests_properties(test_tet_mesh PROPERTIES ENVIRONMENT_MODIFICATION "${_library_path}")

add_executable(test_shaders test_shaders.cpp)
target_link_libraries(test_shaders PRIVATE anari_webgpu_shaders)
target_compile_features(test_shaders PRIVATE cxx_std_17)
target_compile_definitions(test_shaders PRIVATE
  ANARI_WEBGPU_SOURCE_DIR="${PROJECT_SOURCE_DIR}")
add_test(NAME test_shaders COMMAND test_shaders)

file(MAKE_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}/generated")
add_test(NAME test_generated_wgsl_up_to_date
  COMMAND anari_webgpu_generate_wgsl "${CMAKE_CURRENT_BINARY_DIR}/generated"
    --check "${PROJECT_SOURCE_DIR}/generated")
set_tests_properties(test_generated_wgsl_up_to_date PROPERTIES SKIP_RETURN_CODE 77)
