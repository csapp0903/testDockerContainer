# =============================================================================
# 文件: aarch64-toolchain.cmake
# 说明: CMake 交叉编译工具链文件，用于在 x86 主机上为 RK3588 (aarch64) 编译程序
# =============================================================================

# -----------------------------------------------------------------------------
# 目标系统信息
# 告诉 CMake 目标平台是 Linux 操作系统，处理器架构为 aarch64 (ARM 64位)
# 这会影响 CMake 内部的平台检测逻辑和默认搜索路径
# -----------------------------------------------------------------------------
set(CMAKE_SYSTEM_NAME Linux)
set(CMAKE_SYSTEM_PROCESSOR aarch64)

# -----------------------------------------------------------------------------
# 指定交叉编译器
# 使用 ARM 官方提供的 aarch64-none-linux-gnu 工具链
# 需要确保这两个编译器可执行文件在系统 PATH 中可被找到
# -----------------------------------------------------------------------------
# set(CMAKE_C_COMPILER aarch64-none-linux-gnu-gcc)
# set(CMAKE_CXX_COMPILER aarch64-none-linux-gnu-g++)
set(CMAKE_C_COMPILER aarch64-none-linux-gnu-gcc CACHE FILEPATH "C Compiler")
set(CMAKE_CXX_COMPILER aarch64-none-linux-gnu-g++ CACHE FILEPATH "CXX Compiler")

# -----------------------------------------------------------------------------
# 指定 Sysroot (系统根目录)
# Sysroot 包含了目标板 (RK3588) 的根文件系统副本，包括头文件和库文件
# 编译器会在此目录下查找系统头文件和链接库，而非宿主机的 /usr/include 和 /usr/lib
# -----------------------------------------------------------------------------
set(CMAKE_SYSROOT /opt/rk3588-sdk/sysroot)

# -----------------------------------------------------------------------------
# 搜索策略配置
# PROGRAM  -> NEVER: 可执行工具 (如 moc, rcc) 从宿主机查找，不从 Sysroot 找
# LIBRARY  -> ONLY:  库文件仅从 Sysroot 中查找，避免链接到宿主机的 x86 库
# INCLUDE  -> ONLY:  头文件仅从 Sysroot 中查找，避免包含宿主机的 x86 头文件
# PACKAGE  -> ONLY:  CMake 包配置文件 (.cmake) 仅从 Sysroot 中查找
# -----------------------------------------------------------------------------
set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)

# -----------------------------------------------------------------------------
# Qt 工具路径
# 交叉编译 Qt 项目时，moc / rcc / uic 等代码生成工具需要在宿主机 (x86) 上运行
# 这里指定宿主机上 Qt5 工具的安装路径，让 CMake 能找到原生版本的这些工具
# -----------------------------------------------------------------------------
set(CMAKE_PROGRAM_PATH /usr/lib/qt5/bin /usr/bin)

# -----------------------------------------------------------------------------
# Multiarch 目录名称
# Debian/Ubuntu 使用 multiarch 架构来组织不同平台的库和头文件
# 例如 aarch64 的库存放在 /usr/lib/aarch64-linux-gnu/ 下
# 定义此变量供后续路径拼接使用
# -----------------------------------------------------------------------------
set(MULTIARCH_DIR "aarch64-linux-gnu")

# -----------------------------------------------------------------------------
# C 编译器标志
# -B<path>:     指定编译器的辅助搜索路径 (用于查找 crt*.o 等启动文件和库)
#   - 第一个 -B 指向 Sysroot 下的 /usr/lib/aarch64-linux-gnu/
#   - 第二个 -B 指向 Sysroot 下的 /lib/aarch64-linux-gnu/
# -isystem:     将路径添加为系统头文件搜索路径，解决 sys/cdefs.h 等底层头文件找不到的问题
# CACHE STRING "" FORCE: 强制写入 CMake 缓存，确保不会被后续操作覆盖
# -----------------------------------------------------------------------------
set(CMAKE_C_FLAGS "${CMAKE_C_FLAGS} -B${CMAKE_SYSROOT}/usr/lib/${MULTIARCH_DIR}/ -B${CMAKE_SYSROOT}/lib/${MULTIARCH_DIR}/ -isystem ${CMAKE_SYSROOT}/usr/include/${MULTIARCH_DIR}" CACHE STRING "" FORCE)

# -----------------------------------------------------------------------------
# C++ 编译器标志 (同上，适用于 C++ 编译)
# -----------------------------------------------------------------------------
set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -B${CMAKE_SYSROOT}/usr/lib/${MULTIARCH_DIR}/ -B${CMAKE_SYSROOT}/lib/${MULTIARCH_DIR}/ -isystem ${CMAKE_SYSROOT}/usr/include/${MULTIARCH_DIR}" CACHE STRING "" FORCE)

# -----------------------------------------------------------------------------
# 系统库搜索路径
# 将 multiarch 子目录追加到 CMake 的系统库搜索路径列表中
# 使 find_library() 等命令能在 Sysroot 的 aarch64 专属目录中找到正确的库
# -----------------------------------------------------------------------------
list(APPEND CMAKE_SYSTEM_LIBRARY_PATH "/usr/lib/${MULTIARCH_DIR}" "/lib/${MULTIARCH_DIR}")

# -----------------------------------------------------------------------------
# 系统头文件搜索路径
# 将 multiarch 子目录追加到 CMake 的系统头文件搜索路径列表中
# 使 find_path() 等命令能找到 aarch64 专属的头文件
# -----------------------------------------------------------------------------
list(APPEND CMAKE_SYSTEM_INCLUDE_PATH "/usr/include/${MULTIARCH_DIR}")

# -----------------------------------------------------------------------------
# 可执行文件链接器标志
# -Wl,-rpath-link=<path>: 告诉链接器在指定路径中查找被间接依赖的共享库
#   这解决了链接时 "cannot find libXXX.so" 的问题 (间接依赖库的查找)
#   - 第一个路径: Sysroot 下的 /usr/lib/aarch64-linux-gnu/
#   - 第二个路径: Sysroot 下的 /lib/aarch64-linux-gnu/
# CACHE STRING "..." FORCE: 强制写入缓存
# -----------------------------------------------------------------------------
set(CMAKE_EXE_LINKER_FLAGS "${CMAKE_EXE_LINKER_FLAGS} -Wl,-rpath-link=${CMAKE_SYSROOT}/usr/lib/${MULTIARCH_DIR} -Wl,-rpath-link=${CMAKE_SYSROOT}/lib/${MULTIARCH_DIR}" CACHE STRING "Executable Linker Flags" FORCE)

# -----------------------------------------------------------------------------
# 共享库链接器标志 (同上，适用于编译 .so 动态库时的链接)
# -----------------------------------------------------------------------------
set(CMAKE_SHARED_LINKER_FLAGS "${CMAKE_SHARED_LINKER_FLAGS} -Wl,-rpath-link=${CMAKE_SYSROOT}/usr/lib/${MULTIARCH_DIR} -Wl,-rpath-link=${CMAKE_SYSROOT}/lib/${MULTIARCH_DIR}" CACHE STRING "Shared Linker Flags" FORCE)

