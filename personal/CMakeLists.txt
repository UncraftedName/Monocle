add_executable(monocle_personal "src/main.cpp")
target_link_libraries(monocle_personal monocle_lib)
target_compile_options(monocle_personal PRIVATE /W4 /wd4505)
target_include_directories(monocle_personal PRIVATE "../monocle_test/src")
