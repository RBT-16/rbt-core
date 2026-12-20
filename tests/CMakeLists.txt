enable_testing()

include(FetchContent)
FetchContent_Declare(
	unity
	GIT_REPOSITORY https://github.com/ThrowTheSwitch/Unity.git
	GIT_TAG        v2.7.0
)
FetchContent_MakeAvailable(unity)

include("../CMakeOptions.cmake")
include("../cmake/Base.cmake")
include("../cmake/Common.cmake")

function(add_test_executable test)
	# Usage: add_test_executable(test SOURCES <files...> [INCLUDE_DIRS <dirs...>])
	# SOURCES: required, C source files for test
	# INCLUDE_DIRS: optional, include directories
	set(_multi_values SOURCES INCLUDE_DIRS)
	cmake_parse_arguments(PARSE_ARGV 1 TEST "" "" "${_multi_values}")

	if(NOT TEST_SOURCES)
		message(WARNING "No sources for test target ${test}")
	endif()

	add_executable(${test})
	if(ENABLE_CCACHE)
		enable_tools(${test})
	endif()
	if(WARNINGS_AS_ERRORS)
		set_default_flags(${test} AS_ERRORS NOEXCEPT NORTTI)
	else()
		set_default_flags(${test} NOEXCEPT NORTTI)
	endif()
	if(ENABLE_ASAN OR ENABLE_UBSAN OR ENABLE_TSAN)
		enable_sanitizers(${test})
	endif()

	target_compile_features(${test} PRIVATE c_std_23)
	target_sources(${test} PRIVATE ${TEST_SOURCES})
	if(TEST_INCLUDE_DIRS)
		target_include_directories(${test} PRIVATE ${TEST_INCLUDE_DIRS})
	endif()
	target_include_directories(${test} PRIVATE "${PROJECT_SOURCE_DIR}/src/libs")

	target_sources(${test} PRIVATE ${TEST_SOURCES})
	target_link_libraries(
		${test}
		PRIVATE
			rbt::core
			unity::framework
	)

	add_test(NYTHERION_TESTING ${test})
endfunction()


add_test_executable(test_ea SOURCES "${PROJECT_SOURCE_DIR}/src/tests/test_ea.c")
add_test_executable(test_bus SOURCES "${PROJECT_SOURCE_DIR}/src/tests/test_bus.c")
add_test_executable(test_decode SOURCES "${PROJECT_SOURCE_DIR}/src/tests/test_decode.c")

add_test_executable(test_opcodes
	SOURCES
		"${PROJECT_SOURCE_DIR}/src/tests/test_opcodes/test_opcodes.c"
)
