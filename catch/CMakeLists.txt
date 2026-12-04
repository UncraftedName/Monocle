# increase console width to allow cmd commands to online be on one line
add_compile_definitions(
	CATCH_AMALGAMATED_CUSTOM_MAIN
	CATCH_CONFIG_CONSOLE_WIDTH=200
)

add_library(catch STATIC "src/catch_amalgamated.cpp")

target_include_directories(catch PUBLIC src)
