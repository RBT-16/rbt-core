include_guard()

include(CheckCCompilerFlag)

find_package(Git QUIET)

find_program(CCACHE_PROGRAM ccache)

function(test_and_add_flag target)
	# Usage: test_and_add_flag(target flag [LINK] [REQUIRED])
	# LINK: optional, adds flag to linker too
	# REQUIRED: optional, throw fatal error if flag is unsupported

	set(_options LINK REQUIRED)
	cmake_parse_arguments(ARG "${_options}" "" "" ${ARGN})

	set(_flag "${ARG_UNPARSED_ARGUMENTS}")
	string(MAKE_C_IDENTIFIER "COMPILER_HAS_${_flag}" _var)
	if(ARG_LINK)
		set(CMAKE_REQUIRED_LINK_OPTIONS "${_flag}")
	endif()
	CHECK_C_COMPILER_FLAG("${_flag}" ${_var})
	unset(CMAKE_REQUIRED_LINK_OPTIONS)

	set(_result "Failed")
	if(${_var})
		target_compile_options(${target} PRIVATE ${_flag})
		if(ARG_LINK)
			target_link_options(${target} PRIVATE ${_flag})
		endif()

		set(_result "Success")
	elseif(ARG_REQUIRED)
		message(FATAL_ERROR "Required flag '${_flag}' not supported by compiler.")
	endif()

	message(STATUS "Testing if ${_flag} can be used -- ${_result}")
endfunction()

function(enable_tools target)
	if(CCACHE_PROGRAM)
		set_target_properties(
			${target} PROPERTIES C_COMPILER_LAUNCHER "${CCACHE_PROGRAM}")
	endif()
endfunction()

function(enable_sanitizers target)
	if(NOT CMAKE_BUILD_TYPE STREQUAL "Debug")
		message(WARNING "Sanitizers should only be used in Debug mode.")
	endif()

	if(ENABLE_ASAN AND ENABLE_TSAN)
		message(WARNING
			"Compiling with both AddressSanitizer and ThreadSanitizer is not recommended!")
	endif()

	test_and_add_flag(${target} "-fno-omit-frame-pointer")

	if(ENABLE_ASAN)
		test_and_add_flag(${target} "-fsanitize=address" LINK REQUIRED)
	endif()
	if(ENABLE_UBSAN)
		test_and_add_flag(${target} "-fsanitize=undefined" LINK REQUIRED)
	endif()
	if(ENABLE_TSAN)
		test_and_add_flag(${target} "-fsanitize=thread" LINK REQUIRED)
	endif()
endfunction()

function(set_default_flags target)
	# Usage: set_default_flags(target [AS_ERRORS] [NOEXTENSIONS])
	# AS_ERRORS: optional, enable '-Werror'
	# NOEXTENSIONS: optional, disable gnu extensions

	set(_options AS_ERRORS NOEXTENSIONS)
	cmake_parse_arguments(ARGS "${_options}" "" "" ${ARGN})

	set(_flags -Wall -Wextra -Wpedantic)
	if(ARGS_AS_ERRORS)
		list(APPEND _flags -Werror)
	endif()
	if(ARGS_NOEXTENSIONS)
		list(APPEND _flags -pedantic-errors)
	endif()

	target_compile_options(${target} PRIVATE ${_flags})
endfunction()


function(get_git_version version)
	if(NOT GIT_FOUND)
		set(${version} "0.0.0-unknown" PARENT_SCOPE)
		return()
	endif()

	execute_process(
		COMMAND ${GIT_EXECUTABLE} describe --tags --always --dirty
		WORKING_DIRECTORY ${CMAKE_CURRENT_SOURCE_DIR}
		OUTPUT_VARIABLE GIT_OUT
		ERROR_QUIET
		OUTPUT_STRIP_TRAILING_WHITESPACE
	)

	if(GIT_OUT STREQUAL "")
		set(${version} "0.0.0-nogit" PARENT_SCOPE)
	else()
		# Strip `v` from version tag
		string(REGEX REPLACE "^v" "" stripped "${GIT_OUT}")
		set(${version} "${stripped}" PARENT_SCOPE)
	endif()
endfunction()
