#!/usr/bin/env python
# Compila la extensión nativa de Atlas War (simulación en C++).
#   scons platform=linux target=template_debug
#   scons platform=android arch=arm64 target=template_debug
import os

# Caché de objetos compilados entre ejecuciones de CI (SCONS_CACHE=ruta).
if os.environ.get("SCONS_CACHE"):
    CacheDir(os.environ["SCONS_CACHE"])

# Solo las clases de Godot que usa la extensión (ver native/build_profile.json).
ARGUMENTS.setdefault("build_profile", "native/build_profile.json")

env = SConscript("extern/godot-cpp/SConstruct")
env.Append(CPPPATH=["native/src/"])
sources = Glob("native/src/*.cpp")
library = env.SharedLibrary(
    "bin/libatlaswar{}{}".format(env["suffix"], env["SHLIBSUFFIX"]),
    source=sources,
)
Default(library)
