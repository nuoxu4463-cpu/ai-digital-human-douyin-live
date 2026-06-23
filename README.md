# AI 数字人抖音直播本地部署

本项目用于沉淀 AI 数字人抖音直播的本地部署方案、技术选型、部署骨架和后续实施记录。

当前推荐路线：

```text
第一阶段：
LiveTalking + Wav2Lip/MuseTalk + OBS + 抖音直播伴侣

第二阶段：
Fay + 商品知识库 + 风控规则 + TTS + LiveTalking

第三阶段：
评论自动识别 + AI 回复审核 + 人工接管 + 直播复盘
```

## 项目目标

- 在本地工作站跑通数字人直播链路。
- 数字人画面可进入 OBS 和抖音直播伴侣。
- 首期使用示例 Avatar 和测试 TTS 完成最小可行验证。
- 后续接入 Fay、商品知识库、风控审核和正式授权音色。

## 文档

- [AI 数字人抖音直播本地部署落地文档](docs/ai-digital-human-douyin-local-deployment.md)
- [AI 数字人技术选型与本地部署技术包](docs/ai-digital-human-tech-stack-and-deployment.md)
- [Fay 与 LiveTalking 数字人直播技术选型对比](docs/fay-vs-livetalking-digital-human-selection.md)

## 当前推荐组件

| 模块 | 推荐 |
| --- | --- |
| 数字人直播底座 | LiveTalking |
| 口型同步 | MuseTalk，POC 可先用 Wav2Lip |
| 数字人大脑 | Fay，第二阶段接入 |
| TTS | POC 测试音色，正式阶段 CosyVoice/GPT-SoVITS/商业授权 TTS |
| 直播合成 | OBS Studio |
| 抖音开播 | 抖音直播伴侣 |

## 本机部署前检查

先执行：

```powershell
.\scripts\check-env.ps1
```

重点确认：

- Windows 版本。
- 内存。
- Git。
- Python。
- FFmpeg。
- NVIDIA 驱动和 `nvidia-smi`。

实时写实数字人建议 NVIDIA GPU，正式 POC 推荐 16GB 以上显存。

## 目录结构

```text
.
├── assets/       # 数字人素材、背景、测试音频等，不提交大文件
├── configs/      # OBS、LiveTalking、TTS 等配置记录
├── docs/         # 方案文档和选型文档
├── logs/         # 本地测试日志，不提交
├── scripts/      # 环境检查和部署辅助脚本
└── README.md
```

## 第一阶段验收

| 验收项 | 标准 |
| --- | --- |
| 数字人启动 | 本地页面或窗口能看到数字人 |
| 文本驱动 | 输入一句话，数字人能播报 |
| 口型同步 | 嘴型与语音大体一致 |
| OBS 接入 | OBS 能捕获数字人画面 |
| 直播伴侣接入 | 抖音直播伴侣能识别 OBS Virtual Camera |
| 稳定性 | 连续运行 15 分钟不卡死 |

## 备注

本仓库不提交模型权重、授权音色、真人素材、直播录像、平台账号信息和任何密钥。
