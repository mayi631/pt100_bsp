# PT100：Q576 打印头与共享 MCU GPIO

## 代码归属

沿用 `patches/0057-osdrv--build-rtl8188fu-v515-usb-module.patch` 的组织方式：SDK 驱动源码与编译接入一并放入可复现的补丁；板级配置保留在 BSP overlay 中。BSP 不再单独维护一份 `osdrv/` 源码或预编译模块。

| 位置 | 内容 |
| --- | --- |
| `patches/0058-osdrv--build-pt100-q576-printhead-module.patch` | 向 SDK 的 `osdrv/interdrv/pt100_head/` 添加完整驱动、协议及 ioctl 头文件，并接入 osdrv 编译、安装和清理流程 |
| `patches/0059-linux_5.10--hyn-reset-support-mcu-gpio.patch` | 仅将 Hynitron 触摸复位的三处 GPIO 写操作改为可睡眠访问，适配 I²C MCU GPIO 控制器 |
| `build/boards/cv184x/cv1842cp_pt100_spinand/` | 设备树、引脚复用和上电安全状态 |
| `ramdisk/rootfs/overlay/cv1842cp_pt100_spinand/` | 模块加载顺序、USB 角色脚本及共享 MCU USB 辅助程序 |
| 独立的 `sophcam` 仓库 | 应用管理 API、图像打印模块、测试入口及其文档，不属于 BSP 补丁 |

0058 生成 `pt100_mcu.ko`、`pt100_encoder.ko` 和 `pt100_head.ko`。三个模块分别管理 I²C0 地址 `0x1c` 的共享 MCU、AB 相编码器中断计数和 Q576 打印头。应用使用 ioctl，不直接接管打印头 GPIO/SPI 或共享 MCU 寄存器。

## 应用与构建

新工作区按 BSP README 流程拉取指定 SDK 基线、应用 `patches/`，再同步板级文件。以下命令在 SDK 根目录运行：

```sh
./pt100_bsp/scripts/repos --applypatch
./pt100_bsp/scripts/sync.sh
export TPU_REL=1
source build/envsetup_soc.sh
defconfig cv1842cp_pt100_spinand
build_all
```

`--applypatch` 会检查 SDK 基线，可能提示重置并应用补丁；已有未提交修改的开发环境不要直接运行。本次规范化检查只在隔离目录验证补丁，不执行该命令，不产生提交。

仅 `CONFIG_CV1842CP_PT100_SPINAND=y` 时将打印头加入 osdrv 默认构建列表。驱动目标使用现有 `MAKE_KO`，随 SDK 编译和安装至原有 ko 输出目录；标准 `clean` 会遍历驱动目录。补丁内不包含 `.ko`、`.o`、`.cmd`、`Module.symvers` 等构建产物，也不引用 BSP 外挂源码路径。

`sync.sh` 只同步已有的 `build`、`ramdisk`、`cvi_alios` 板级目录，不能替代 SDK 源码补丁。应用构建和主机测试均从 `osdrv/interdrv/pt100_head/include/` 引用匹配的 ioctl 定义。

固件需要配套更新 U-Boot、设备树、模块和应用，不能仅复制测试程序。`print_test` 分支配套使用 `sophcam` 的同名分支。应用安装时将校验过的 `pt100-encoder-v9.ko` 和 `pt100-head-v9.ko` 放到 `/mnt/data/`。`loadsystemko.sh` 在加载 `pt100_mcu` 后校验这两个文件，先加载编码器，再以 `balance_hv_sides=1 display_irq=53` 加载打印头，之后加载 `hyn_ts`。回退到系统打印头模块不代表 V9 相册打印可用。MCU 绑定后，USB 角色控制通过共享驱动接口访问，不能继续用旧脚本直接写已被占用的 I²C 地址。

## 审查边界

- 0058 为完整驱动补丁，0059 为独立的触摸 GPIO 兼容补丁；均保留 `From`、`Date`、`Subject` 邮件头，供 `scripts/repos` 识别。
- LATCH 脉宽、帧内频率配置及 EN1 5 µs 支持直接维护在 0058 中；相册打印配置见 `sophcam/applications/dashcam/resource/album-print-head.conf`。
- 板级设备树、U-Boot 和 rootfs overlay 单独审查，不混入 SDK 驱动补丁；应用侧改动在 `sophcam` 仓库审查。
- 补丁验证与主机测试不能代替烧录后的逻辑分析仪、电压、温度和 USB/触摸联合验收。默认不自动开启 HV。

相册 OK 键打印流程和测试说明见相邻 `sophcam/docs/pt100_album_unidirectional_ltr.md`。
