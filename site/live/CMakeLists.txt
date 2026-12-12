# Copyright 2026 The anari-webgpu Authors
# SPDX-License-Identifier: Apache-2.0

set(ANARI_WEBGPU_LIVE_ASYNC "JSPI" CACHE STRING
  "How the live demo yields to the browser: JSPI or ASYNCIFY")
set_property(CACHE ANARI_WEBGPU_LIVE_ASYNC PROPERTY STRINGS JSPI ASYNCIFY)

set(_live_exports live_init,live_scene,live_resize,live_render)
if(ANARI_WEBGPU_LIVE_ASYNC STREQUAL "ASYNCIFY")
  set(_live_async "-sASYNCIFY=1" "-sASYNCIFY_STACK_SIZE=65536")
else()
  set(_live_async "-sJSPI=1" "-sJSPI_EXPORTS=${_live_exports}")
endif()

add_executable(live live.cpp)
target_link_libraries(live PRIVATE anari::anari_static anari_library_webgpu)
target_link_options(live PRIVATE
  ${_live_async}
  "-sMODULARIZE=1"
  "-sEXPORT_NAME=createLive"
  "-sENVIRONMENT=web"
  "-sALLOW_MEMORY_GROWTH=1"
  "-sEXPORTED_RUNTIME_METHODS=ccall,HEAPU8"
  "--no-entry")
set_target_properties(live PROPERTIES
  RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/live")

add_custom_command(TARGET live POST_BUILD
  COMMAND "${CMAKE_COMMAND}" -E copy_if_different
          "${CMAKE_CURRENT_SOURCE_DIR}/index.html" "${CMAKE_BINARY_DIR}/live/index.html"
  VERBATIM)
