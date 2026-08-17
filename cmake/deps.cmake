find_package(PkgConfig REQUIRED)
pkg_check_modules(flac REQUIRED flac)
pkg_check_modules(ogg REQUIRED ogg)
pkg_check_modules(vorbis REQUIRED vorbis)
pkg_check_modules(vorbisenc REQUIRED vorbisenc)

pkg_check_modules(soxr REQUIRED IMPORTED_TARGET soxr)

include(FetchContent)

# ============================================================
# ИСПОЛЬЗУЕМ СИСТЕМНЫЕ БИБЛИОТЕКИ (НЕ СКАЧИВАЕМ)
# ============================================================

# Protobuf - используем системный
# include(cmake/protobuf.cmake)  # ЗАКОММЕНТИРОВАНО

# Armadillo - используем системный
# include(cmake/armadillo.cmake)  # ЗАКОММЕНТИРОВАНО

# Benchmark - опционально
# include(cmake/benchmark.cmake)  # ЗАКОММЕНТИРОВАНО

# Скачиваем только то, чего нет в MSYS2
include(cmake/pffft.cmake)      # Нет в MSYS2
include(cmake/libsvm.cmake)     # Нет в MSYS2
include(cmake/visqol.cmake)     # Нет в MSYS2

# libsndfile - используем системный
# FetchContent_Declare(libsndfile ...)  # ЗАКОММЕНТИРОВАНО
# FetchContent_MakeAvailable(libsndfile)

# googletest - используем системный (или скачиваем, если нет)
# FetchContent_Declare(googletest ...)  # ЗАКОММЕНТИРОВАНО
# FetchContent_MakeAvailable(googletest)