# AI 数字人技术选型与本地部署技术包

版本：v1.0  
日期：2026-06-23  
目标：明确 AI 数字人抖音直播的第一阶段技术选型、组件包、部署顺序和验收标准。

## 1. 结论

第一步应该先做数字人技术选型，再部署最小可行版本。

当前建议路线：

| 层级 | 首选方案 | 备选方案 | 说明 |
| --- | --- | --- | --- |
| 数字人集成底座 | LiveTalking | 自研 Flask/FastAPI 编排 | LiveTalking 已集成多种数字人模型、TTS、WebRTC、RTMP、虚拟摄像头输出，更适合直播场景快速落地 |
| 口型模型 | MuseTalk | Wav2Lip | MuseTalk 画质和实时性更适合正式直播，Wav2Lip 适合低成本验证 |
| TTS | CosyVoice / GPT-SoVITS | EdgeTTS / 商业 TTS | 首期可先用轻量 TTS 跑通链路，正式直播再换授权音色 |
| LLM | 本地 Qwen / DeepSeek / Ollama | 云端大模型 API | 首期话术可固定脚本，评论互动再接 LLM |
| 输出 | OBS 虚拟摄像头 | RTMP / WebRTC / NDI | 抖音直播伴侣优先接 OBS 虚拟摄像头 |

推荐 MVP：

```text
LiveTalking + Wav2Lip/MuseTalk + TTS + OBS Virtual Camera + 抖音直播伴侣
```

先跑通“文本输入 -> TTS -> 数字人口型 -> OBS 画面 -> 直播伴侣识别”，再接商品知识库、评论互动和风控。

## 2. 本机前置判断

已检测到：

| 项目 | 当前结果 |
| --- | --- |
| 系统 | Windows 10 Pro |
| 架构 | 64 位 |
| 内存 | 约 32 GB |
| NVIDIA 检测 | 当前 `nvidia-smi` 不可用 |

这意味着当前还不能确认本机是否已经具备 GPU 推理环境。数字人实时口型模型强依赖 NVIDIA GPU 和 CUDA，下一步必须先确认：

1. 是否有 NVIDIA 显卡。
2. 显存大小是多少。
3. NVIDIA 驱动是否已安装。
4. CUDA 版本是否与模型要求匹配。

如果没有可用 NVIDIA GPU：

- 可以先用 Wav2Lip 做离线视频验证。
- 可以先用轻量 2D 数字人/Live2D 跑通直播链路。
- 不建议直接做实时写实数字人直播。

如果有 12GB 以上显存：

- 可以做 Wav2Lip 实时或准实时测试。
- 可以尝试 MuseTalk。

如果有 16GB-24GB 显存：

- 推荐 LiveTalking + MuseTalk 做正式 POC。

## 3. 技术包清单

### 3.1 必装基础包

| 包 | 用途 | 状态 |
| --- | --- | --- |
| Python 3.10/3.12 | 运行数字人和 TTS | 待确认 |
| Conda / Miniconda | 管理模型环境 | 待安装 |
| Git | 拉取开源项目 | 待确认 |
| FFmpeg | 音视频切分、合成、转码 | 必装 |
| OBS Studio | 画面合成、虚拟摄像头 | 必装 |
| 抖音直播伴侣 | 抖音端开播 | 必装 |
| VB-CABLE / Voicemeeter | TTS 音频路由 | 建议安装 |
| NVIDIA Driver | GPU 推理 | 待确认 |
| CUDA / PyTorch | 模型推理 | 依显卡和模型确定 |

### 3.2 数字人核心包

| 项目 | 地址 | 角色 | 推荐级别 |
| --- | --- | --- | --- |
| LiveTalking | https://github.com/lipku/LiveTalking | 实时交互数字人引擎，支持 Wav2Lip、MuseTalk、RTMP、WebRTC、虚拟摄像头 | 首选 |
| MuseTalk | https://github.com/TMElyralab/MuseTalk | 高质量实时口型同步模型 | 首选口型模型 |
| Wav2Lip | https://github.com/Rudrabha/Wav2Lip | 经典口型同步模型，部署简单但画质偏旧 | POC 备选 |
| CosyVoice | https://github.com/FunAudioLLM/CosyVoice | 本地多语种 TTS，支持零样本音色能力 | 正式 TTS 候选 |
| GPT-SoVITS | https://github.com/RVC-Boss/GPT-SoVITS | 少样本音色克隆与 TTS | 音色克隆候选 |

## 4. 为什么首选 LiveTalking

单独部署 MuseTalk 或 Wav2Lip 只能解决“口型生成”问题，但直播还需要：

- 文本或音频驱动入口。
- TTS 接入。
- 数字人形象管理。
- Web/API 调用。
- 实时输出。
- RTMP、WebRTC 或虚拟摄像头。
- 说话打断、动作编排、空闲视频。

LiveTalking 已经把这些直播需要的外围能力做成引擎。其官方说明中包含：

- 支持 ernerf、musetalk、wav2lip、Ultralight-Digital-Human 等模型。
- 支持声音克隆。
- 支持 WebRTC、RTMP、虚拟摄像头输出。
- 支持动作编排和自定义数字人形象。
- 支持 API 接口对接。

所以第一阶段不建议从零拼装。先用 LiveTalking 作为底座，把抖音直播需要的链路跑通。

## 5. 口型模型选型

### 5.1 MuseTalk

适合正式 POC 和商业化试播。

优点：

- 面向实时高质量口型同步。
- 支持中文、英文、日文等音频。
- 官方说明支持 30fps+ 实时推理。
- MuseTalk 1.5 已更新训练和推理能力。

缺点：

- 环境较重，依赖 PyTorch、MMLab、FFmpeg、模型权重。
- 对 NVIDIA GPU 和显存有要求。
- Windows 部署可行，但 Linux/Ubuntu 通常更顺。

推荐用途：

- 正式数字人直播 POC。
- 对画质要求较高的店播。
- 后续需要升级真人感效果的场景。

### 5.2 Wav2Lip

适合快速验证。

优点：

- 经典方案，资料多。
- 部署和理解成本相对低。
- 对测试素材友好。

缺点：

- 开源版本较老。
- 画质、脸部细节和稳定性不如新模型。
- 长时间实时直播需要额外工程优化。

推荐用途：

- 快速验证数字人口型链路。
- 在 GPU 条件一般时做 POC。
- 作为 MuseTalk 部署失败时的备用方案。

## 6. TTS 选型

### 6.1 POC 阶段

目标是跑通链路，不追求最终音色。

可选：

- EdgeTTS：接入快，但依赖外部服务，不适合最终本地化要求。
- 系统 TTS：质量一般，但可快速验证。
- 商业 TTS API：效果稳定，但不是纯本地。

### 6.2 正式阶段

目标是直播可用和授权清晰。

推荐：

- CosyVoice：本地部署能力较完整，支持多语种和低延迟流式能力。
- GPT-SoVITS：适合少样本音色克隆，但必须有声音授权。
- 商业本地 TTS SDK：如果项目预算允许，正式直播稳定性更好。

注意：

真人声音克隆必须取得人声授权。没有授权时，优先使用明确可商用的合成音色或商业授权音色。

## 7. 第一阶段部署路径

### 路线 A：有 NVIDIA GPU，推荐

```text
1. 安装 NVIDIA Driver
2. 安装 Conda / Python
3. 安装 FFmpeg
4. 部署 LiveTalking
5. 先用 Wav2Lip 示例 Avatar 跑通
6. 接入 OBS 虚拟摄像头
7. 抖音直播伴侣识别 OBS 画面
8. 替换 MuseTalk 模型
9. 替换正式 TTS
10. 接商品脚本和知识库
```

### 路线 B：GPU 条件不明，稳妥

```text
1. 先确认显卡和驱动
2. 如果 nvidia-smi 不可用，先修驱动或确认硬件
3. 用 Wav2Lip 离线生成一段数字人视频
4. 用 OBS + 直播伴侣测试画面和音频
5. 再决定是否升级实时 MuseTalk
```

### 路线 C：没有 NVIDIA GPU

```text
1. 采用 2D 数字人或预渲染视频
2. TTS 播放固定脚本
3. OBS 合成直播间画面
4. 评论由人工回复或半自动回复
5. 后续采购 GPU 工作站再升级实时口型
```

## 8. 推荐目录结构

```text
digital-human-stack/
  LiveTalking/
  MuseTalk/
  Wav2Lip/
  CosyVoice/
  assets/
    avatars/
    backgrounds/
    idle_videos/
  configs/
    obs/
    livetalking/
    tts/
  outputs/
    test_videos/
    live_recordings/
  docs/
    install-log.md
    test-report.md
```

## 9. POC 验收任务

第一阶段不要直接开正式直播，先完成下面 6 个验收项：

| 验收项 | 标准 |
| --- | --- |
| 数字人启动 | 本地页面或窗口能看到数字人 |
| 文本驱动 | 输入一句话，数字人能播报 |
| 口型同步 | 嘴型与语音大体一致 |
| OBS 接入 | OBS 能捕获数字人画面 |
| 直播伴侣接入 | 抖音直播伴侣能识别 OBS Virtual Camera |
| 稳定性 | 连续运行 15 分钟不卡死 |

验收视频建议：

- 30 秒欢迎词。
- 60 秒商品介绍。
- 30 秒 FAQ 回答。
- 10 秒静默待机。

## 10. 部署前需要你确认的事项

为了进入真实部署，需要确认下面信息：

1. 这台机器是否有 NVIDIA 显卡，型号是什么。
2. 是否允许我下载并部署开源项目和模型权重。
3. 是否优先用 Windows 本机部署，还是可以用 WSL2/Ubuntu。
4. 数字人形象来源：现成素材、真人拍摄、还是先用示例 Avatar。
5. 声音方案：先用测试音色，还是已有授权音色。

如果目标是最快跑通，我建议：

```text
先用 LiveTalking 示例 Avatar + Wav2Lip + 测试 TTS 跑通链路；
再升级 MuseTalk；
最后接正式授权音色和商品知识库。
```

## 11. 下一步执行清单

### 第 1 天

- 确认 GPU 和驱动。
- 安装 Conda、Git、FFmpeg。
- 安装 OBS 和抖音直播伴侣。
- 拉取 LiveTalking。

### 第 2 天

- 下载示例模型和 Avatar。
- 启动 LiveTalking Web 页面。
- 完成文本驱动数字人说话。

### 第 3 天

- 接 OBS 虚拟摄像头。
- 接抖音直播伴侣。
- 录制 15 分钟测试视频。

### 第 4-5 天

- 替换 MuseTalk。
- 接入更好的 TTS。
- 加入 AI 标识、字幕和直播背景。

## 12. 参考来源

- LiveTalking：https://github.com/lipku/LiveTalking
- MuseTalk：https://github.com/TMElyralab/MuseTalk
- Wav2Lip：https://github.com/Rudrabha/Wav2Lip
- CosyVoice：https://github.com/FunAudioLLM/CosyVoice
- GPT-SoVITS：https://github.com/RVC-Boss/GPT-SoVITS

## 13. 当前推荐动作

当前最合理的下一步不是直接开播，而是先完成环境确认和技术包部署：

1. 先修通 NVIDIA 驱动检测，让 `nvidia-smi` 可用。
2. 创建 `digital-human-stack` 工作目录。
3. 部署 LiveTalking。
4. 用示例 Avatar 跑通 Wav2Lip。
5. 接 OBS 虚拟摄像头和抖音直播伴侣。

只要这条链路通了，后面换 MuseTalk、换正式音色、接商品知识库，都是迭代升级。
