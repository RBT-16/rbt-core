cmake_minimum_required(VERSION 4.2)

include("CMakeOptions.cmake")
include("cmake/Base.cmake")
include("cmake/Common.cmake")

project(rbtcore LANGUAGES C)

if(NOT CMAKE_C_COMPILER_ID MATCHES "GNU|Clang")
	message(
		FATAL_ERROR "Unknown compiler! Supported compilers are: GCC and Clang.")
endif()

add_library(${PROJECT_NAME} STATIC)
add_library(rbt::core ALIAS ${PROJECT_NAME})

if(PROJECT_IS_TOP_LEVEL)
	if(ENABLE_CCACHE)
		enable_tools(${PROJECT_NAME})
	endif()
	if(ENABLE_ASAN OR ENABLE_UBSAN OR ENABLE_TSAN)
		enable_sanitizers(${PROJECT_NAME})
	endif()

	set_default_flags(${PROJECT_NAME} NOEXTENSIONS)
	if(WARNINGS_AS_ERRORS)
		set_default_flags(${PROJECT_NAME} AS_ERRORS)
	endif()

	if(BUILD_TESTS)
		add_subdirectory("${PROJECT_SOURCE_DIR}/tests")
	endif()
endif()

target_compile_features(${PROJECT_NAME} PRIVATE c_std_23)
set_target_properties(${PROJECT_NAME} PROPERTIES C_EXTENSIONS OFF)
target_sources(
	${PROJECT_NAME}
	PRIVATE
		"${PROJECT_SOURCE_DIR}/src/libs/rbt/cpu/bus.h"
		"${PROJECT_SOURCE_DIR}/src/libs/rbt/cpu/cpu.h"
		"${PROJECT_SOURCE_DIR}/src/libs/rbt/cpu/types.h"
		"${PROJECT_SOURCE_DIR}/src/libs/rbt/basic_types.h"
		"${PROJECT_SOURCE_DIR}/src/libs/rbt/error_codes.h"
		"${PROJECT_SOURCE_DIR}/src/libs/rbt/utils.h"
		"${PROJECT_SOURCE_DIR}/src/libs/rbt/cpu/bus.c"
		"${PROJECT_SOURCE_DIR}/src/libs/rbt/cpu/bus_internal.h"
		"${PROJECT_SOURCE_DIR}/src/libs/rbt/cpu/cpu.c"
		"${PROJECT_SOURCE_DIR}/src/libs/rbt/cpu/cpu_execute.inc"
		"${PROJECT_SOURCE_DIR}/src/libs/rbt/cpu/cpu_internal.h"
		"${PROJECT_SOURCE_DIR}/src/libs/rbt/cpu/decode.c"
		"${PROJECT_SOURCE_DIR}/src/libs/rbt/cpu/decode.h"
		"${PROJECT_SOURCE_DIR}/src/libs/rbt/cpu/effective_address.c"
		"${PROJECT_SOURCE_DIR}/src/libs/rbt/cpu/effective_address.h"
		"${PROJECT_SOURCE_DIR}/src/libs/rbt/cpu/timing.c"
		"${PROJECT_SOURCE_DIR}/src/libs/rbt/cpu/timing.h"
		"${PROJECT_SOURCE_DIR}/src/libs/rbt/error.c"
		"${PROJECT_SOURCE_DIR}/src/libs/rbt/error.h"
		"${PROJECT_SOURCE_DIR}/src/libs/rbt/utils.c"
)
target_include_directories(
	${PROJECT_NAME}
	PUBLIC "${PROJECT_SOURCE_DIR}/src/libs"
)
