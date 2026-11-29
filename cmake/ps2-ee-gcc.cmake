# CMake toolchain file for PS2 EE targets built with the GCC toolchain of a ps2build SDK install.
# For the LLVM toolchain use ps2-ee-llvm.cmake.

# Installed at <sdk>/cmake/, so the SDK folder is one level up.
get_filename_component(PS2_SDK_ROOT "${CMAKE_CURRENT_LIST_DIR}/.." ABSOLUTE)
if(NOT IS_DIRECTORY "${PS2_SDK_ROOT}/packages" AND NOT IS_DIRECTORY "${PS2_SDK_ROOT}/packages-llvm")
    message(FATAL_ERROR "${PS2_SDK_ROOT} is not a ps2build SDK folder. Use this file from <sdk>/cmake/ and do not copy it.")
endif()

# Tool suffix follows the host OS, not the target.
if(CMAKE_HOST_WIN32)
    set(PS2_EXE_SUFFIX ".exe")
else()
    set(PS2_EXE_SUFFIX "")
endif()

set(CMAKE_SYSTEM_NAME Generic)
set(CMAKE_SYSTEM_PROCESSOR mips)

# Upstream CMakeLists.txt files branch on a plain PS2 variable.
set(PS2 TRUE)

set(CMAKE_C_COMPILER   "${PS2_SDK_ROOT}/toolchain/ee/bin/mips64r5900el-ps2-elf-gcc${PS2_EXE_SUFFIX}")
set(CMAKE_CXX_COMPILER "${PS2_SDK_ROOT}/toolchain/ee/bin/mips64r5900el-ps2-elf-g++${PS2_EXE_SUFFIX}")
set(CMAKE_AR           "${PS2_SDK_ROOT}/toolchain/ee/bin/mips64r5900el-ps2-elf-ar${PS2_EXE_SUFFIX}" CACHE FILEPATH "")
set(CMAKE_RANLIB       "${PS2_SDK_ROOT}/toolchain/ee/bin/mips64r5900el-ps2-elf-ranlib${PS2_EXE_SUFFIX}" CACHE FILEPATH "")

# Covers long object and library lists. Include and library flags go through the @files below.
set(CMAKE_NINJA_FORCE_RESPONSE_FILE 1 CACHE INTERNAL "")

# No default crt0 to link the compiler check against.
set(CMAKE_TRY_COMPILE_TARGET_TYPE STATIC_LIBRARY)

# Shared headers such as tamtypes.h are always on the include path.
set(CMAKE_COMMON_INCLUDE "${PS2_SDK_ROOT}/packages/core/common/include")

# Packages go on -idirafter so the compiler's own libc headers win a name collision. core is listed first.
set(_PS2_PACKAGES "${PS2_SDK_ROOT}/packages")
set(_PS2_CORE_INC "")
set(_PS2_PKG_INC "")
set(_PS2_PKG_LIB "")
# Also globs one level under include/ for packages that declare several include_dirs (ps2ip).
file(GLOB _PS2_CORE_INC_DIRS "${_PS2_PACKAGES}/core/*/include")
file(GLOB _PS2_CORE_INC_SUBDIRS LIST_DIRECTORIES true "${_PS2_PACKAGES}/core/*/include/*")
foreach(_dir ${_PS2_CORE_INC_DIRS})
  if(NOT _dir STREQUAL "${CMAKE_COMMON_INCLUDE}")
    list(APPEND _PS2_CORE_INC "-idirafter" "${_dir}")
  endif()
endforeach()
foreach(_dir ${_PS2_CORE_INC_SUBDIRS})
  if(IS_DIRECTORY "${_dir}")
    list(APPEND _PS2_CORE_INC "-idirafter" "${_dir}")
  endif()
endforeach()
file(GLOB _PS2_PKG_INC_DIRS "${_PS2_PACKAGES}/world/*/include")
file(GLOB _PS2_PKG_INC_SUBDIRS LIST_DIRECTORIES true "${_PS2_PACKAGES}/world/*/include/*")
foreach(_dir ${_PS2_PKG_INC_DIRS})
  list(APPEND _PS2_PKG_INC "-idirafter" "${_dir}")
endforeach()
foreach(_dir ${_PS2_PKG_INC_SUBDIRS})
  if(IS_DIRECTORY "${_dir}")
    list(APPEND _PS2_PKG_INC "-idirafter" "${_dir}")
  endif()
endforeach()
file(GLOB _PS2_PKG_LIB_DIRS "${_PS2_PACKAGES}/core/*/lib" "${_PS2_PACKAGES}/world/*/lib")
list(APPEND _PS2_PKG_LIB "-L${_PS2_PACKAGES}/core/startup/ee/lib")
foreach(_dir ${_PS2_PKG_LIB_DIRS})
  list(APPEND _PS2_PKG_LIB "-L${_dir}")
endforeach()
# Flags go in GCC @files to stay under the Windows command-line length limit.
set(_PS2_INC_RSP "${CMAKE_BINARY_DIR}/ps2_includes.rsp")
set(_PS2_LIB_RSP "${CMAKE_BINARY_DIR}/ps2_libdirs.rsp")
set(_PS2_INC_RSP_CONTENT "")
foreach(_flag ${_PS2_CORE_INC} ${_PS2_PKG_INC})
  string(APPEND _PS2_INC_RSP_CONTENT "\"${_flag}\"\n")
endforeach()
file(WRITE "${_PS2_INC_RSP}" "${_PS2_INC_RSP_CONTENT}")
set(_PS2_LIB_RSP_CONTENT "")
foreach(_flag ${_PS2_PKG_LIB})
  string(APPEND _PS2_LIB_RSP_CONTENT "\"${_flag}\"\n")
endforeach()
file(WRITE "${_PS2_LIB_RSP}" "${_PS2_LIB_RSP_CONTENT}")
set(_PS2_ALL_INC_STR "@${_PS2_INC_RSP}")
set(_PS2_PKG_LIB_STR "@${_PS2_LIB_RSP}")

# Upstream code checks _EE, __PS2__ or PS2 depending on the file.
set(CMAKE_C_FLAGS_INIT   "-D_EE -D__PS2__ -DPS2 -G0 -I${CMAKE_COMMON_INCLUDE} ${_PS2_ALL_INC_STR}")
set(CMAKE_CXX_FLAGS_INIT "-D_EE -D__PS2__ -DPS2 -G0 -I${CMAKE_COMMON_INCLUDE} ${_PS2_ALL_INC_STR}")

# The toolchain has no crt0 and no default libraries. The startup package gives both.
set(PS2_EE_LINKFILE "${_PS2_PACKAGES}/core/startup/share/ee/linkfile" CACHE FILEPATH "Linker script for EE executables")
set(_PS2_DEFAULT_LIBS "-Wl,--start-group -lc -lm -lcdvd -lpthread -lpthreadglue -lcglue -lkernel -lgcc -Wl,--end-group")
set(_PS2_LINK "<FLAGS> <LINK_FLAGS> -nostartfiles -T${PS2_EE_LINKFILE} -o <TARGET> <OBJECTS> ${_PS2_PKG_LIB_STR} -lstartup <LINK_LIBRARIES>")
set(CMAKE_C_LINK_EXECUTABLE   "<CMAKE_C_COMPILER> ${_PS2_LINK} ${_PS2_DEFAULT_LIBS}")
set(CMAKE_CXX_LINK_EXECUTABLE "<CMAKE_CXX_COMPILER> ${_PS2_LINK} -lstdc++ ${_PS2_DEFAULT_LIBS}")
set(CMAKE_EXE_LINKER_FLAGS_INIT "-Wl,--gc-sections -Wl,-zmax-page-size=128")

set_property(GLOBAL PROPERTY TARGET_SUPPORTS_SHARED_LIBS FALSE)

# Search only this SDK, never the host's /usr.
set(CMAKE_FIND_ROOT_PATH "${PS2_SDK_ROOT}/toolchain/ee" "${PS2_SDK_ROOT}/packages")
set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)

# ps2pkgconf resolves pkg-config queries from package.yaml manifests.
set(PKG_CONFIG_EXECUTABLE "${PS2_SDK_ROOT}/tools/ps2pkgconf${PS2_EXE_SUFFIX}" CACHE FILEPATH "")
