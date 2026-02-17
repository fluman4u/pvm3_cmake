# PVM3 CMake 构建系统使用指南

## 概述

本文档介绍如何使用新的 CMake 构建系统编译 PVM3，该系统自动检测并处理 RPC/XDR 库依赖问题。

## 系统要求

- **CMake**: 版本 3.12 或更高
- **C 编译器**: GCC 7+ 或 Clang 6+ (支持 C99 标准)
- **可选**: Fortran 编译器 (如需编译 Fortran 库)

## RPC/XDR 依赖处理策略

CMake 构建系统会按以下优先级自动检测 RPC/XDR 库：

```
┌─────────────────────────────────────────────────────────────┐
│                    RPC/XDR 检测流程                          │
├─────────────────────────────────────────────────────────────┤
│  1. 检测 TI-RPC (libtirpc)                                   │
│     ├── 找到 → 使用系统 TI-RPC 库                            │
│     └── 未找到 → 继续                                        │
│                                                              │
│  2. 检测传统 RPC (rpc/xdr.h)                                 │
│     ├── 找到 → 使用系统 RPC 库                               │
│     └── 未找到 → 继续                                        │
│                                                              │
│  3. 使用内置 XDR 实现                                        │
│     └── 无需外部依赖                                         │
└─────────────────────────────────────────────────────────────┘
```

## 快速开始

### 方式一：使用 TI-RPC 库（推荐）

```bash
# Ubuntu/Debian
sudo apt-get install libtirpc-dev build-essential cmake

# Fedora/RHEL/CentOS
sudo dnf install libtirpc-devel gcc cmake

# Arch Linux
sudo pacman -S libtirpc cmake

# 构建项目
mkdir build && cd build
cmake ..
make -j$(nproc)
sudo make install
```

### 方式二：使用内置 XDR 实现（无需额外依赖）

```bash
# 无需安装任何 RPC 库
mkdir build && cd build
cmake -DPVM_USE_BUILTIN_XDR=ON ..
make -j$(nproc)
sudo make install
```

## CMake 配置选项

| 选项                    | 默认值          | 说明            |
| --------------------- | ------------ | ------------- |
| `PVM_USE_BUILTIN_XDR` | OFF          | 强制使用内置 XDR 实现 |
| `PVM_BUILD_EXAMPLES`  | ON           | 编译示例程序        |
| `PVM_BUILD_FORTRAN`   | OFF          | 编译 Fortran 库  |
| `PVM_ENABLE_SHARED`   | OFF          | 编译共享库         |
| `PVM_ENABLE_DEBUG`    | OFF          | 启用调试输出        |
| `PVM_RSH_COMMAND`     | /usr/bin/ssh | 远程 shell 命令路径 |

### 配置示例

```bash
# 最小化构建（仅核心库）
cmake -DPVM_BUILD_EXAMPLES=OFF -DPVM_BUILD_FORTRAN=OFF ..

# 使用内置 XDR，启用共享库
cmake -DPVM_USE_BUILTIN_XDR=ON -DPVM_ENABLE_SHARED=ON ..

# 指定安装路径
cmake -DCMAKE_INSTALL_PREFIX=/opt/pvm3 ..

# 使用 rsh 替代 ssh
cmake -DPVM_RSH_COMMAND=/usr/bin/rsh ..

# 完整构建（包含 Fortran 支持）
cmake -DPVM_BUILD_FORTRAN=ON -DPVM_ENABLE_SHARED=ON ..
```

## 构建目标

```bash
# 编译所有目标
make all

# 仅编译核心库
make pvm3_static

# 编译守护进程
make pvmd3

# 编译控制台
make pvm

# 编译组服务库
make gpvm3_static

# 安装
make install

# 打包
make package
```

## 目录结构

构建完成后的目录结构：

```
build/
├── bin/
│   ├── pvm              # PVM 控制台
│   ├── pvmd3            # PVM 守护进程
│   ├── pvmgs            # 组服务器
│   └── examples/        # 示例程序
├── lib/
│   ├── libpvm3.a        # PVM 核心库
│   ├── libgpvm3.a       # 组操作库
│   ├── libpvm_xdr.a     # 内置 XDR 库（如使用）
│   └── libfpvm3.a       # Fortran 库（如启用）
└── include/
    └── pvm_config.h     # 配置头文件
```

## 环境变量设置

构建完成后，需要设置以下环境变量：

```bash
# 添加到 ~/.bashrc 或 ~/.zshrc
export PVM_ROOT=/usr/local
export PVM_ARCH=LINUX
export PATH=$PVM_ROOT/bin:$PATH
export LD_LIBRARY_PATH=$PVM_ROOT/lib:$LD_LIBRARY_PATH  # 如使用共享库
```

## 各发行版详细说明

### Ubuntu/Debian

```bash
# 安装依赖
sudo apt-get update
sudo apt-get install -y build-essential cmake libtirpc-dev

# 可选：Fortran 支持
sudo apt-get install -y gfortran

# 可选：readline 支持（更好的控制台体验）
sudo apt-get install -y libreadline-dev

# 构建
mkdir build && cd build
cmake ..
make -j$(nproc)
sudo make install
```

### Fedora/RHEL/CentOS

```bash
# 安装依赖
sudo dnf install -y gcc cmake libtirpc-devel

# 可选：Fortran 支持
sudo dnf install -y gcc-gfortran

# 构建
mkdir build && cd build
cmake ..
make -j$(nproc)
sudo make install
```

### Arch Linux

```bash
# 安装依赖
sudo pacman -S base-devel cmake libtirpc

# 可选：Fortran 支持
sudo pacman -S gcc-fortran

# 构建
mkdir build && cd build
cmake ..
make -j$(nproc)
sudo make install
```

### Alpine Linux

```bash
# 安装依赖
apk add build-base cmake libtirpc-dev

# 构建
mkdir build && cd build
cmake ..
make -j$(nproc)
make install DESTDIR=/tmp/pvm3
```

## 故障排除

### 问题 1: 找不到 rpc/xdr.h

**错误信息**:

```
fatal error: rpc/types.h: No such file or directory
```

**解决方案**:

```bash
# 方案 A: 安装 TI-RPC
sudo apt-get install libtirpc-dev

# 方案 B: 使用内置 XDR
cmake -DPVM_USE_BUILTIN_XDR=ON ..
```

### 问题 2: TI-RPC 链接错误

**错误信息**:

```
undefined reference to `xdr_void'
```

**解决方案**:

```bash
# 确保正确链接 TI-RPC
cmake -DPVM_USE_BUILTIN_XDR=OFF ..
make clean
make
```

### 问题 3: 64 位系统兼容性

**解决方案**:

```bash
# 确保使用正确的编译选项
cmake -DCMAKE_C_FLAGS="-m64" ..
```

### 问题 4: Fortran 编译失败

**解决方案**:

```bash
# 确保安装了 Fortran 编译器
sudo apt-get install gfortran

# 或禁用 Fortran 支持
cmake -DPVM_BUILD_FORTRAN=OFF ..
```

## 与原有 Makefile 系统的对比

| 特性         | 原 Makefile  | 新 CMake |
| ---------- | ----------- | ------- |
| 跨平台支持      | 有限（60+配置文件） | 完整支持    |
| 依赖检测       | 手动配置        | 自动检测    |
| RPC/XDR 处理 | 硬编码         | 智能检测    |
| 构建目录       | 源码内         | 独立目录    |
| IDE 支持     | 无           | 支持      |
| 安装规则       | 手动          | 自动化     |
| 打包支持       | 无           | CPack   |

## 开发者注意事项

### 添加新源文件

编辑对应目录的 `CMakeLists.txt`：

```cmake
# 在 src/CMakeLists.txt 中添加
set(LIBPVM_SOURCES
    ...
    ${PVM_SRC_DIR}/new_file.c  # 添加新文件
)
```

### 添加新的配置选项

在根 `CMakeLists.txt` 中添加：

```cmake
option(NEW_OPTION "选项描述" OFF)

if(NEW_OPTION)
    list(APPEND PVM_DEFINES "NEW_FEATURE")
endif()
```

### 添加新的检测

```cmake
check_include_file("new_header.h" HAVE_NEW_HEADER)
check_function_exists("new_func" HAVE_NEW_FUNC)

if(HAVE_NEW_HEADER)
    list(APPEND PVM_DEFINES "HAVENEWHEADER")
endif()
```

## 联系与支持

如有问题，请参考：

- PVM 官方文档: http://www.csm.ornl.gov/pvm/pvm_home.html
- 项目 README 文件
