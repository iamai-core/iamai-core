# Core
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/bin)

# Static link MSVC runtime
if(MSVC)
    set(CMAKE_MSVC_RUNTIME_LIBRARY "MultiThreaded$<$<CONFIG:Debug>:Debug>")
endif()

# build llama.cpp
# # Copy CUDA DLLs from CUDA installation directory to output directory
# set(CUDA_DLL_VERSION "12")
# add_custom_target(copy_cuda_dlls ALL
#     COMMAND ${CMAKE_COMMAND} -E make_directory ${CMAKE_RUNTIME_OUTPUT_DIRECTORY}/$<CONFIG>
#     COMMAND ${CMAKE_COMMAND} -E copy_if_different
#         "$ENV{CUDA_PATH}/bin/cudart64_${CUDA_DLL_VERSION}.dll"
#         "$ENV{CUDA_PATH}/bin/cublas64_${CUDA_DLL_VERSION}.dll"
#         "$ENV{CUDA_PATH}/bin/cublasLt64_${CUDA_DLL_VERSION}.dll"
#         ${CMAKE_RUNTIME_OUTPUT_DIRECTORY}/$<CONFIG>
#     COMMENT "Copying CUDA DLLs to bin/${CONFIG} directory"
# )

# Enable acceleration
# option(GGML_CUDA                            "ggml: use CUDA"                                  ON)
# option(GGML_CUDA_F16                        "ggml: use 16 bit floats for some calculations"   ON)

# Metal acceleration for macOS (Apple Silicon)
if(APPLE)
    option(GGML_METAL                           "ggml: use Metal"                                 ON)
    option(GGML_METAL_USE_BF16                  "ggml: use bfloat if available"                   ON)
endif()

option(BUILD_SHARED_LIBS "build shared libraries" OFF)
add_subdirectory(${CMAKE_SOURCE_DIR}/llama.cpp ${CMAKE_BINARY_DIR}/llama.cpp-build)


## iamai-core dll/so/dylib
add_library(iamai-core-lib SHARED
    interface-lib.cpp
    interface.cpp
    # folder-manager.cpp
)
set_target_properties(iamai-core-lib PROPERTIES
    OUTPUT_NAME "iamai-core"
    PREFIX ""
)
target_link_libraries(iamai-core-lib PRIVATE
    llama
)


## example/test iamai-core dll/so/dylib
add_executable(test-library
    test-library.cpp
    win.rc
)
add_dependencies(test-library iamai-core-lib)


## example/test using includes
add_executable(test-include
    test-include.cpp
    interface.cpp
    # folder-manager.cpp
    win.rc
)
target_link_libraries(test-include PRIVATE
    llama
)
