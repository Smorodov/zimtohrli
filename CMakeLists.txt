cmake_minimum_required(VERSION 3.27)

project(Zimtohrli)
set(CMAKE_POSITION_INDEPENDENT_CODE ON)
set(CMAKE_CXX_CLANG_TIDY "")

add_compile_options(-fPIC)

set(CMAKE_C_FLAGS "${CMAKE_C_FLAGS} -march=native -O3")
set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -march=native -O3")

# ============================================================
# ИСПОЛЬЗУЕМ СИСТЕМНЫЕ БИБЛИОТЕКИ ИЗ MSYS2
# ============================================================

set(CMAKE_PREFIX_PATH "E:/msys64/ucrt64" ${CMAKE_PREFIX_PATH})

find_package(Protobuf REQUIRED)
find_package(absl REQUIRED)
find_package(Armadillo REQUIRED)

find_package(PkgConfig REQUIRED)
pkg_check_modules(FFTW REQUIRED fftw3)
pkg_check_modules(FLAC REQUIRED flac)
pkg_check_modules(OGG REQUIRED ogg)
pkg_check_modules(VORBIS REQUIRED vorbis)
pkg_check_modules(OPUS REQUIRED opus)

find_library(MPG123_LIBRARY NAMES libmpg123.dll.a mpg123)
if(MPG123_LIBRARY)
    set(MPG123_LIBRARIES ${MPG123_LIBRARY})
    message(STATUS "Found MPG123: ${MPG123_LIBRARY}")
else()
    message(STATUS "MPG123 not found")
    set(MPG123_LIBRARIES "")
endif()

pkg_check_modules(LAME REQUIRED lame)

include(cmake/deps.cmake)

enable_testing()
include(GoogleTest)

add_library(zimtohrli_visqol_adapter STATIC
    cpp/zimt/visqol_model.h
    cpp/zimt/visqol_model.cc
    cpp/zimt/visqol.h
    cpp/zimt/visqol.cc
    cpp/zimt/resample.h
    cpp/zimt/zimtohrli.h
)
target_include_directories(zimtohrli_visqol_adapter PUBLIC cpp)
target_link_libraries(zimtohrli_visqol_adapter PRIVATE visqol PkgConfig::soxr)
target_link_libraries(zimtohrli_visqol_adapter PUBLIC absl::span)
target_compile_options(zimtohrli_visqol_adapter PRIVATE 
    -freciprocal-math -fno-signed-zeros -fno-math-errno)

find_package(Python3 COMPONENTS Interpreter Development)
add_library(zimtohrli_pyohrli SHARED
   cpp/zimt/zimtohrli.h
   cpp/zimt/pyohrli.cc
)
target_include_directories(zimtohrli_pyohrli PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/cpp)
set_target_properties(zimtohrli_pyohrli PROPERTIES
   PREFIX ""
   OUTPUT_NAME _pyohrli.so
   SUFFIX ""
)
target_link_libraries(zimtohrli_pyohrli Python3::Python)

add_library(zimtohrli_goohrli_glue STATIC
    cpp/zimt/goohrli.cc
)
target_include_directories(zimtohrli_goohrli_glue PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/cpp ${CMAKE_CURRENT_SOURCE_DIR}/go/goohrli ${CMAKE_CURRENT_SOURCE_DIR}/go/gosqol)
target_link_libraries(zimtohrli_goohrli_glue zimtohrli_visqol_adapter PkgConfig::soxr)
target_compile_options(zimtohrli_goohrli_glue PRIVATE 
    -fassociative-math -freciprocal-math -fno-signed-zeros -fno-math-errno)

set(zimtohrli_goohrli_object ${CMAKE_CURRENT_BINARY_DIR}/goohrli.o)
set(zimtohrli_goohrli_archive_build ${CMAKE_CURRENT_BINARY_DIR}/goohrli.a)
set(zimtohrli_goohrli_archive ${CMAKE_CURRENT_SOURCE_DIR}/go/goohrli/goohrli.a)

if (NOT WIN32)
    add_custom_command(
        OUTPUT ${zimtohrli_goohrli_archive_build}
        COMMAND ${CMAKE_LINKER} -r
            $$\(find ${CMAKE_CURRENT_BINARY_DIR}/CMakeFiles/zimtohrli_goohrli_glue.dir/ -name \"*.o\"\)
            $$\(find ${CMAKE_CURRENT_BINARY_DIR}/CMakeFiles/zimtohrli_visqol_adapter.dir/ -name \"*.o\"\)
            $$\(find ${CMAKE_CURRENT_BINARY_DIR}/CMakeFiles/visqol.dir/ -name \"*.o\"\)
            $$\(find ${CMAKE_CURRENT_BINARY_DIR}/CMakeFiles/visqol_proto.dir/ -name \"*.o\"\)
            $$\(find ${CMAKE_CURRENT_BINARY_DIR}/CMakeFiles/libsvm.dir/ -name \"*.o\"\)
            $$\(find ${CMAKE_CURRENT_BINARY_DIR}/CMakeFiles/pffft.dir/ -name \"*.o\"\)
            $$\(find ${libsndfile_BINARY_DIR}/CMakeFiles/sndfile.dir/ -name \"*.o\"\)
            $$\(find ${protobuf_BINARY_DIR} -name \"*.o\" ! -ipath \"*/google/protobuf/compiler/main.cc.o\"\)
            -o ${zimtohrli_goohrli_object}
        COMMAND ${CMAKE_AR} rcs ${zimtohrli_goohrli_archive_build} ${zimtohrli_goohrli_object}
        COMMAND ${CMAKE_COMMAND} -E copy ${zimtohrli_goohrli_archive_build} ${zimtohrli_goohrli_archive}
        DEPENDS zimtohrli_goohrli_glue zimtohrli_visqol_adapter
    )
    add_custom_target(zimtohrli_goohrli ALL DEPENDS ${zimtohrli_goohrli_archive_build})
endif()

add_executable(zimtohrli_compare
    cpp/zimt/audio.cc
    cpp/zimt/compare.cc
)
target_include_directories(zimtohrli_compare PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/cpp)

target_link_libraries(zimtohrli_compare 
    sndfile 
    absl::statusor 
    absl::check 
    absl::flags_parse 
    PkgConfig::soxr
    ${FLAC_LIBRARIES}
    ${OGG_LIBRARIES}
    ${VORBIS_LIBRARIES}
    ${OPUS_LIBRARIES}
    ${MPG123_LIBRARIES}
    ${LAME_LIBRARIES}
    ogg
    vorbis
    vorbisenc
)

set_target_properties(zimtohrli_compare PROPERTIES
    PREFIX ""
    OUTPUT_NAME compare
    SUFFIX ""
)
target_compile_options(zimtohrli_compare PRIVATE 
    -fassociative-math -freciprocal-math -fno-signed-zeros -fno-math-errno)

option(BUILD_ZIMTOHRLI_TESTS "Build Zimtohrli test binaries." OFF)
if (BUILD_ZIMTOHRLI_TESTS)
include(cmake/tests.cmake)
endif()