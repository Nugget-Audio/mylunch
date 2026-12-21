# MyLunch (Innioasis Y1 原生风格音乐播放器)

基于 `liby1` 开发的 Innioasis Y1（Nugget OS）原生风格音乐播放器，完整复刻出厂 UI 布局与主题引擎（支持自定义主题、歌词显示、A-B 循环、Cover Flow、FM 收音机、录音机、蓝牙音频等）。

> Music app for the Innioasis Y1 (Nugget OS), built on `liby1`, replicating the stock Innioasis launcher UI and theme system.

---

## 编译环境要求 / Requirements

- ARM 交叉编译工具链：`arm-linux-gnueabihf-gcc`
  - Ubuntu / Debian 安装命令：`sudo apt install gcc-arm-linux-gnueabihf`
- [Nugget](https://github.com/) 源码目录（提供 `liby1` 和 `video`，默认路径为 `../!nugget/main`）
- 静态编译的 ARM FFmpeg 库，放置在 `third_party/ffmpeg_arm_static`（包含 `include/` 与 `lib/`，不包含在 Git 仓库中）

## 快速编译 / Quick Build

推荐使用一键脚本（自动检测 `NUGGET_DIR` 与工具链）：

```bash
./build.sh
```

或直接使用 `make`：

```bash
make                                   # 编译输出 -> build/mylunch
make NUGGET_DIR=/path/to/nugget/main   # 指定 liby1 / video 所在目录
make FFMPEG_DIR=/path/to/ffmpeg        # 指定 FFmpeg 静态库目录
make stage                             # 复制可执行文件与资源到 SD 卡目录
make clean                             # 清理编译产物
```

支持通过环境变量或参数覆盖 `VERSION`、`CROSS_COMPILE`、`STAGE_DIR`。头文件修改会自动触发增量重编译。

## 目录结构 / Project Structure

- `src/main.c` — 主界面、导航、主题渲染、Cover Flow、设置、FM 收音机与录音机
- `src/ui_gfx.c` — 帧缓冲图形渲染、字体、图标与过渡动画
- `src/inni_theme.c` — Innioasis 主题包解析与资源加载
- `src/audio_player.c` — 音频解码与播放引擎（含蓝牙与 A-B 循环）
- `src/ipod_db.c` — iPod 数据库与本地文件系统标签解析（支持 MP3/M4A/FLAC/OGG/Opus）
- `src/lyrics.c` — LRC 歌词解析与同步
- `src/photos.c` / `src/video_player.c` — 图片浏览与视频播放
- `assets/` — 内置字体、图标与应用清单
