# Nothing Phone 4a 4K HDR Fix & Peak Unlock

[![Build and Release Module](https://github.com/MangTianYa/NothingPhone4a-4KHDR-Fix/actions/workflows/release.yml/badge.svg)](https://github.com/MangTianYa/NothingPhone4a-4KHDR-Fix/actions/workflows/release.yml)

适用于 **Nothing Phone 4a (`A069` / `Frogger`，骁龙 `SM7635` / Adreno 810，Android 17 / Nothing OS)** 的 KernelSU / Magisk / APatch 模块，用于修复横屏全屏播放 4K HDR 视频时的规律性卡顿，并解锁全应用满血 HDR 峰值亮度。

> A KernelSU / Magisk / APatch module for **Nothing Phone 4a (`A069` / `Frogger`)** that fixes periodic 300ms stuttering during fullscreen 4K HDR video playback and unlocks full 2000 nits HDR peak brightness across all apps.

---

## 问题根因分析（Root Cause）

通过 `atrace`、`SurfaceFlinger TimeStats` 与 `Composer3 (SDM)` 抓包定位，全屏播放 YouTube 4K HDR 视频出现“一顿一顿”的精确因果链如下：

1. **隐藏小白条仍在每 300ms 进行亮度采样**：全屏播放时 `VRI-Taskbar` 虽已隐藏，但 `com.nothing.launcher` (`TouchInteractionService`) 中的 `RegionSamplingHelper` 未停止监听，仍按 `debug.sf.region_sampling_period_ns = 300000000`（每 300ms）截取底部的 `144×12` 区域。
2. **`RegionSampling` 触发了 4K 全分辨率 `MouriMap` 局部色调映射**：因系统开启了 `local_tonemap_screenshots: true`，当采样区与全屏 4K 10-bit HDR (`3840×2160`, `BT2020_ITU_HLG`) 视频层重叠时，`RenderEngine` 每 300ms 对整帧 4K 画面执行多 Pass `MouriMap`，单次阻塞 Adreno 810 GPU 长达 **27~70 ms**。
3. **4K HDR 视频走 `CLIENT`（GPU）合成被直接卡死**：`SurfaceView` 在 HWC/SDM 回退至 `GPU_TARGET`，与 `RegionSampling` 共用同一条 `RenderEngine` 队列，导致每 300ms 连续丢帧 5~6 帧（约 15.3% 掉帧率）。

---

## 修复内容（What This Module Does）

1. **修复全屏 4K HDR 300ms 规律卡顿**
   - 在 `system.prop` 与 `post-fs-data.sh` 设置 `debug.sf.local_tonemap_screenshots=false`，关闭截屏 / `RegionSampling` 路径上的重度 `MouriMap`（回退至 <1ms 轻量全局色调映射）。
   - 不影响屏幕实际 HDR 播放画质（屏幕正常 HDR 合成不走 `MouriMap`），不影响小白条黑白反色。
2. **解除 HDR 2000 nits 白名单限制（全应用满血）**
   - Nothing OS 的 `NtDisplayBrightnessController` 仅对白名单内 3 个应用（`YouTube`、`Google Photos`、`Nothing Gallery`）开放 `1.0`（2000 nits），其余应用取 `ro.vendor.display.array.hbm.backlight` 末项 `4079/4095 = 0.99609`（1600 nits）。
   - 本模块通过 `ro.vendor.display.array.hbm.backlight=3515,3579,3754,4095` 让所有应用自动解锁至 `4095/4095 = 1.0`（2000 nits），**无需修改 `nt-services.jar`**，零卡米风险且兼容系统升级。
3. **降低 DisplayConfig 小窗 HDR 面积阈值**
   - 挂载覆盖 `/vendor/etc/displayconfig/display_id_4630947107087237506.xml`，将 `<minimumHdrPercentOfScreen>` 从 `0.2`（20%）降至 `0.05`（5%）。
4. **开机自动校验**
   - `service.sh` 开机后自动检测 3 项状态，并更新到 KernelSU 管理器模块描述中（日志写入模块目录 `status.log`）。

---

## 实测对比（YouTube 4K HDR 横屏全屏，5 秒采样）

| 指标 | 修复前（原厂系统） | 修复后（本模块） |
|---|---|---|
| `local_tonemap_screenshots` | `true` | **`false`** |
| 视频呈现 / 掉帧 | 127 帧 / **掉 23 帧（15.3%）** | **150 帧 / 掉 0 帧（0%）** |
| 视频实际平均帧率 | `25.50 fps` | **`30.24 fps`（满帧）** |
| 视频帧间隔 (`present2present`) | 频繁跳至 `50~134 ms` | **`33ms = 147`**（无 ≥50ms 停顿） |
| RenderEngine GPU 耗时 | 频繁飙至 **`40~74 ms`** | 99.5% 在 **`2~6 ms`** |
| SF 全局丢帧 (`missedFrames`) | **115 帧 / 5s** | **0~4 帧 / 5s**（`sfLongGpuJankyFrames = 0`） |

---

## 安装与验证

1. 前往 [Releases](https://github.com/MangTianYa/NothingPhone4a-4KHDR-Fix/releases) 页面下载最新 CI 自动构建的 `.zip` 模块包。
2. 打开 **KernelSU / Magisk / APatch 管理器 → 模块 → 安装**，刷入后重启手机。
3. 重启后回到模块列表，确认模块描述已更新为：
   `[已自检] 卡顿修复:OK | 全应用2000nit:OK | 小窗阈值:5%(OK)`

---

## 说明与限制

- **杜比视界（Dolby Vision）**：设备屏幕及系统硬件不支持杜比视界（`dv=false`），仅支持 **HDR10 / HLG / HDR10+**，本模块无法凭空增加杜比视界硬件解码；第三方播放器需自身输出 10-bit HDR Surface 才能触发硬件 HDR。
- **兼容性**：`display_id_4630947107087237506.xml` 针对 Nothing Phone 4a (`A069` / `Frogger`) 内置屏幕 ID；其他机型若仅需卡顿修复，可移除 `system/vendor/etc/displayconfig/` 目录后重新打包。

---

## License

[MIT](LICENSE)