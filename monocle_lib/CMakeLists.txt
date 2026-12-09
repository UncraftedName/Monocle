set(SRC_FILES
	"src/game/source_math.cpp"
	"src/game/source_math_strings.cpp"
	"src/teleport_chain/ent_to_portal.cpp"
	"src/teleport_chain/generate.cpp"
	"src/teleport_chain/debug/csv_precision_compare.cpp"
	"src/teleport_chain/debug/gv_flow_control.cpp"
	"src/teleport_chain/debug/minidump.cpp"
)

add_library(monocle_lib STATIC ${SRC_FILES})

target_compile_options(monocle_lib PRIVATE
	$<$<COMPILE_LANGUAGE:C,CXX>:/W4;/wd4820>
)

target_compile_definitions(monocle_lib PUBLIC
	MON_LIB_VERSION_MAJOR=${MON_LIB_VERSION_MAJOR}
	MON_LIB_VERSION_MINOR=${MON_LIB_VERSION_MINOR}
)

target_include_directories(monocle_lib PUBLIC
	src
)

if(CMAKE_SIZEOF_VOID_P EQUAL 8)
	set(ASM_SRC_FILES
		"src/game/asm/x64/math_consts.asm"
		"src/game/asm/x64/source_math_5135.asm"
		"src/game/asm/x64/source_math_9862575.asm"
	)
else()
	set(ASM_SRC_FILES
		"src/game/asm/x86/math_consts.asm"
		"src/game/asm/x86/source_math_5135.asm"
		"src/game/asm/x86/source_math_9862575.asm"
	)
endif()

target_sources(monocle_lib PRIVATE ${ASM_SRC_FILES})

target_link_options(monocle_lib PUBLIC
	/NATVIS:${CMAKE_CURRENT_LIST_DIR}/dbg.natvis
	/SAFESEH:NO
)
