#!/usr/bin/env python
import os

env = SConscript("godot-cpp/SConstruct", {"api_version": "4.7"})

env.Append(CPPPATH=["src/", "third_party/cui/"])
# Keep UTF-8 source literals intact so Chinese UI text is not double-encoded.
env.Append(CXXFLAGS=["-finput-charset=UTF-8", "-fexec-charset=UTF-8", "-std=c++17"])
# The CUI amalgamation is C99 with a few platform APIs that need explicit import libs on MinGW.
env.Append(LIBS=["dwmapi", "imm32", "ole32", "shell32", "gdi32", "user32", "advapi32", "shlwapi", "oleaut32", "uuid", "winmm", "opengl32", "comdlg32"])

sources = Glob("src/*.cpp")
sources += Glob("third_party/cui/cui.c")

library = env.SharedLibrary(
    "bin/libcui_godot{}{}".format(env["suffix"], env["SHLIBSUFFIX"]),
    source=sources,
)

env.NoCache(library)
Default(library)
