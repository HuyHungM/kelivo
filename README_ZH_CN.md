<div align="center">

<img src="assets/app_icon.png" alt="Kelivo" width="112" />

# Kelivo

**开源的 Android LLM 客户端。**

一个应用接入所有主流模型，给模型一个能真正做事的工作区，数据始终留在你自己的设备上。

<p>
  <a href="https://github.com/Chevey339/kelivo/releases/latest"><img src="https://img.shields.io/github/v/release/Chevey339/kelivo?style=flat-square&amp;label=release" alt="Latest release" /></a>
  <a href="https://github.com/Chevey339/kelivo/releases"><img src="https://img.shields.io/github/downloads/Chevey339/kelivo/total?style=flat-square" alt="Downloads" /></a>
  <a href="https://github.com/Chevey339/kelivo/stargazers"><img src="https://img.shields.io/github/stars/Chevey339/kelivo?style=flat-square" alt="Stars" /></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/Chevey339/kelivo?style=flat-square" alt="License" /></a>
  <a href="https://flutter.dev"><img src="https://img.shields.io/badge/built%20with-Flutter-02569B?style=flat-square&amp;logo=flutter&amp;logoColor=white" alt="Built with Flutter" /></a>
</p>

<p>
  <a href="https://discord.gg/Tb8DyvvV5T"><img src="https://img.shields.io/badge/Discord-5865F2?style=for-the-badge&amp;logo=discord&amp;logoColor=white" alt="Discord" /></a>
  <a href="https://qm.qq.com/q/OQaXetKssC"><img src="https://img.shields.io/badge/QQ%20%E7%BE%A4-0366CC?style=for-the-badge&amp;logo=qq&amp;logoColor=white" alt="QQ 群" /></a>
</p>

<a href="https://trendshift.io/repositories/15452?utm_source=repository-badge&amp;utm_medium=badge&amp;utm_campaign=badge-repository-15452" target="_blank" rel="noopener noreferrer"><img src="https://trendshift.io/api/badge/repositories/15452" alt="Chevey339%2Fkelivo | Trendshift" width="250" height="55"/></a>

[官网](https://kelivo.psycheas.top) · [使用手册](https://kelivo.psycheas.top/guide) · [下载](#-下载) · [反馈问题](https://github.com/Chevey339/kelivo/issues)

[English](README.md) · **简体中文**

</div>

## 💡 简介

Kelivo 是基于 Flutter 构建的 Android LLM 客户端。你可以填入自己的 API Key，也可以直接登录已支持的订阅账号，在同一个应用里使用 OpenAI、Gemini、Claude、DeepSeek、OpenRouter 以及任何 OpenAI 兼容服务。

Kelivo 不只是聊天。模型可以联网搜索、调用 MCP 服务器、按技能完成任务，并记住对你重要的信息。为对话绑定**工作区**后，模型还能读写文件、执行命令，运行在手机内置的 Ubuntu 环境中。

对话、设置和文件都保存在本地。Kelivo 没有自己的账号体系，需要时可以备份到 WebDAV 或 S3 兼容存储。

## 💖 赞助

<table>
<tr>
<td width="180" align="center" valign="middle">
  <a href="https://sta1n.ai/"><img src="docs/sponsors/sta1n.png" alt="STA1N API" width="150"></a><br />
  <b><a href="https://sta1n.ai/">STA1N API🍪</a></b>
</td>
<td valign="middle">感谢<a href="https://sta1n.ai/">STA1N API🍪</a>对 Kelivo 的赞助与支持！专注角色扮演（RP）的 API 服务，为角色聊天提供更多选择。</td>
</tr>
<tr>
<td width="180" align="center" valign="middle">
  <a href="https://api.10dianai.com"><img src="docs/sponsors/10dian.png" alt="10dian-API" width="150"></a><br />
  <b><a href="https://api.10dianai.com">10dian-API</a></b>
</td>
<td valign="middle">感谢<a href="https://api.10dianai.com">10dian-API</a>对本项目的赞助！10dian-API 为广大开发者和玩家提供安全·快速·稳定的 API 服务，资费透明·价格低廉·体验至上，承诺 100% 不掺水。用一把钥匙，召唤全世界的 AI～</td>
</tr>
<tr>
<td width="180" align="center" valign="middle">
  <a href="https://go.toter.me/?from=kelivo"><img src="docs/sponsors/sean-ai.png" alt="Sean AI" width="150"></a><br />
  <b><a href="https://go.toter.me/?from=kelivo">Sean AI</a></b>
</td>
<td valign="middle">感谢 <a href="https://go.toter.me/?from=kelivo">Sean AI</a> 对 Kelivo 的赞助！无需注册或填写密钥，打开 Kelivo 即可免费试聊 20 次。提供入梦、DeepSeek、Gemini、Claude 等热门模型，陪伴创作、日常畅聊都拿手。注册、每日签到可领免费额度，<a href="https://go.toter.me/buy?from=kelivo">官网包月</a>不限次数畅聊。</td>
</tr>
<tr>
<td width="180" align="center" valign="middle">
  <a href="https://layso.ai">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="docs/sponsors/layso-ai-dark.png">
      <img src="docs/sponsors/layso-ai.png" alt="LAYSO AI" width="150">
    </picture>
  </a><br />
  <b><a href="https://layso.ai">LAYSO AI</a></b>
</td>
<td valign="middle">感谢 <a href="https://layso.ai">LAYSO AI</a> 对 Kelivo 的赞助！一个 API Key 畅享 Claude、GPT、Gemini、DeepSeek、Grok、Codex 等主流 AI 模型，完全兼容 OpenAI 接口。精选模型低至官方价格 1 折以下，按量计费，无需订阅，智能路由，轻松接入 Kelivo 等主流 AI 客户端。<a href="https://layso.ai">点击注册</a>即送 1🍪，邀请好友注册，双方各得 1🍪，好友每次充值均可享受推广返佣，让 AI 使用更省钱，邀请好友持续赚收益！</td>
</tr>
<tr>
<td width="180" align="center" valign="middle">
  <a href="https://console.x6.ai/register?code=gEu7fmAi"><img src="docs/sponsors/x6-ai.png" alt="x6.ai" width="150"></a><br />
  <b><a href="https://console.x6.ai/register?code=gEu7fmAi">x6.ai</a></b>
</td>
<td valign="middle">感谢 <a href="https://console.x6.ai/register?code=gEu7fmAi">x6.ai</a> 对 Kelivo 的赞助！一个 Key 畅用 Claude、GPT、Gemini、DeepSeek、Grok 等主流模型，完全兼容 OpenAI 接口。订阅套餐超划算，低至每月 5 美元，折合人民币每天 1 块钱。提供 Windows、Mac、安卓、iPhone、鸿蒙全平台客户端，免配置、开箱即用，新手也能轻松上手。<a href="https://console.x6.ai/register?code=gEu7fmAi">点击注册</a>，首充立减 20%。</td>
</tr>
<tr>
<td width="180" align="center" valign="middle">
  <a href="https://sui-xiang.com"><img src="docs/sponsors/suixiang.jpg" alt="随想AI中转" width="150"></a><br />
  <b><a href="https://sui-xiang.com">随想AI中转</a></b>
</td>
<td valign="middle">感谢<a href="https://sui-xiang.com">随想AI中转</a>对本项目的赞助！随想AI中转 是一家可靠高效的 API 中继服务提供商，提供 Claude、Codex、Gemini 等的中继服务。注重隐私的中转站·无数据倒卖·无模型掺水，隐私，透明，极速售后。新账户注册每日签到就送 0.5 元测试额度，充值额度 1:1，无需订阅，按量付费。多线路冗余、跨区域容灾、自动故障切换，长链路 SSE 不中断。99.9% 可用性，关键调用从不掉队。</td>
</tr>
<tr>
<td width="180" align="center" valign="middle">
  <a href="https://api.mutoken.top"><img src="docs/sponsors/mumu-api.png" alt="Mumu API" width="150"></a><br />
  <b><a href="https://api.mutoken.top">Mumu API</a></b>
</td>
<td valign="middle">感谢 <a href="https://api.mutoken.top">Mumu API</a> 对 Kelivo 的赞助！Mumu API ——稳定直连、不掺水、不存对话的 1:1 透明汇率中转站，覆盖 GPT、Claude、Gemini 等主流模型。<br />输入 <code>kelivo</code> 即可领取专属限时额度！</td>
</tr>
<tr>
<td width="180" align="center" valign="middle">
  <a href="https://api.muteki.site/register?aff=kelivo&promo=kelivo"><img src="docs/sponsors/marucode.jpg" alt="MaruCode" width="150"></a>
</td>
<td valign="middle"><b><a href="https://api.muteki.site/register?aff=kelivo&promo=kelivo">MaruCode</a></b> 是一家偶尔做做慈善的小破站 API，自营号池，已运营半年有余。本站不搞充值营销套路，主要提供 Codex（GPT 6.2 Astra Sol 等）、Claude Code（Claude Fable 5.2、Opus 5.5 等）、GPT Image 2.6 等主流模型，独家支持 WebSocket 协议，Cache Hit 90%+，明码标价（Codex 0.3x，CC 1.7x）。站内 3K 人，欢迎学校、企业、工作室和个人对接。<a href="https://images-2.muteki.site">生图工作台🖼️</a></td>
</tr>
</table>

如果 Kelivo 对你有帮助，也欢迎通过[微信赞赏](docx/sponsor.jpg)支持项目。

## 📸 截图

<p align="center">
  <img src="docx/screenshot_1.png" alt="Markdown、表格与公式渲染" width="200" />
  <img src="docx/screenshot_2.png" alt="工作区中的智能体" width="200" />
  <img src="docx/screenshot_3.png" alt="Ubuntu 工作区终端" width="200" />
  <img src="docx/screenshot_4.png" alt="联网搜索与引用" width="200" />
</p>

## 🚀 下载

| 平台 | 获取方式 | 安装包 | 系统要求 |
| --- | --- | --- | --- |
| Android | [GitHub Releases](https://github.com/Chevey339/kelivo/releases/latest) | APK（`arm64-v8a`、`armeabi-v7a`、`x86_64`） | Android 7.0 及以上 |
| HarmonyOS | [kelivo-ohos](https://github.com/Chevey339/kelivo-ohos) | 在独立仓库中维护 | — |

官网的[下载页](https://kelivo.psycheas.top/downloads)提供同样的安装包。

## 🧭 快速上手

1. **添加模型供应商。** 打开 **设置 → 供应商**，为预置供应商填入 API Key 或添加自定义接口，然后拉取模型列表。如果使用 ChatGPT、Grok 或 Kimi Code 账号，也可以在 **添加供应商** 的 **账号登录** 页直接登录。
2. **开始对话。** 在输入栏选择模型；联网搜索、MCP 服务器、工具和思维链强度也在输入栏中按对话开启。
3. **让模型处理文件（可选）。** 打开 **设置 → 工作区与环境** 安装 Ubuntu 环境，再新建工作区并在对话中绑定。环境通过 PRoot 在手机上运行。

[使用手册](https://kelivo.psycheas.top/guide)详细介绍了添加模型、记忆、世界书等功能的用法。

## ✨ 功能特性

### 🧠 模型与供应商

- **原生协议**：支持 OpenAI Chat Completions 与 Responses API、Google Gemini 与 Vertex AI、Anthropic Claude，并兼容任何 OpenAI 兼容接口，包括自部署的模型。
- **内置预设**：OpenAI、Gemini、Claude、DeepSeek、OpenRouter、硅基流动、阿里云千问、智谱、xAI、火山引擎等。
- **账号登录**：直接使用 ChatGPT（Codex）、Grok 或 Kimi Code 账号，自动同步可用模型并显示用量额度。
- **模型能力**：按模型设置输入输出模态、工具调用和推理能力；思维链强度可从关闭调到最高，也可以自定义 token 预算。
- **供应商内置工具**（视供应商支持情况）：原生联网搜索、URL 上下文、代码执行、代码解释器和图像生成。
- **多 Key 管理**：同一供应商可配置多个 API Key，支持轮询、优先级、最少使用和随机四种负载均衡策略，并自动标记异常的 Key。
- **请求控制**：在供应商、模型或助手级别自定义请求头和请求体；为每个供应商单独设置 HTTP、HTTPS 或 SOCKS5 代理；支持 Claude 提示词缓存、余额查询，以及按指数退避自动重试。
- **分组与分享**：为供应商分组，并通过二维码或文本分享、导入供应商配置。

### 🤖 智能体与工作区

- **工作区**：为对话绑定工作区后，模型可以使用 `shell`、`read_file`、`view_image`、`write_file`、`edit_file`、`list_dir`、`glob` 和 `grep` 八个工具。命令输出实时显示，文件修改以 diff 呈现；默认询问授权区域外的文件访问，也可为当前对话启用“完全访问”，免除需要授权的工具的常规审批。
- **内置 Ubuntu 环境**：通过 PRoot 在手机上运行 Ubuntu Linux，也可以导入自己的 rootfs 镜像，另提供 Debian 和 Alpine。可在应用内安装 Python、Node.js、Git、SSH 等常用工具，并通过测速为 apt/apk、pip 和 npm 选择最快的镜像源。
- **文件与终端**：内置文件浏览器，可预览 Markdown、HTML、CSV、图片和文本，并提供应用内终端。还可以把最多 10 个外部文件夹以只读或读写方式挂载到环境中。
- **环境变量**：所有工作区共享，并可防止变量值出现在命令输出中。
- **技能**：技能是包含 `SKILL.md` 的文件夹，可以通过粘贴 Markdown、导入 `.md` 或 `.zip` 文件、填写 GitHub 链接添加，并按助手或按对话启用。内置的 *skill-creator* 技能可以帮助模型编写新技能。
- **MCP**：通过 Streamable HTTP、SSE 或 STDIO 连接 Model Context Protocol 服务器，支持 OAuth 登录、JSON 导入和按工具审批，并内置 fetch 服务器。STDIO 服务器运行在内置的 Ubuntu 环境中。
- **向用户提问**：模型可以暂停下来，用选择题或开放式问题向你确认，再根据回答继续。
- **设备工具**：时间、剪贴板、计算器、文本转语音、日历和定位，以及 Android 的屏幕使用时间。
- **定时任务**：按计划让指定助手执行提示词，例如每天早上的简报，结果保存为对话。

### 🧩 助手、记忆与上下文

- **助手**：每个助手都可以单独配置模型、支持模板变量的系统提示词、预设消息、采样参数、上下文消息数量、自定义请求、工具、MCP 服务器、技能、默认工作区、快捷短语、正则替换规则、头像和聊天背景，并可以用标签分类管理。
- **长期记忆**：开启自动整理后，每次对话结束时，后台流程会判断哪些信息值得记住，再提取、去重、合并为身份、工作流、语气、指令四类记忆。记忆可以是全局的，也可以只属于某个助手。所有记忆都可以浏览、编辑和归档；你还可以维护结构化的用户画像，并逐步查看每次后台整理的过程。注入的记忆保持稳定，不影响提示词缓存命中。
- **世界书**：由关键词或正则表达式触发的设定条目，可配置注入位置、角色和深度。
- **指令注入**：可复用的提示词卡片（例如内置的学习模式），在发送消息前应用。
- **对话工具**：压缩上下文并开启新对话、创建分支、保留多个回复版本、不留记录的临时对话、聊天建议，以及按对话单独设置模型和系统提示词。内置工具的描述也可以自行修改。

### 🔍 搜索、语音与视觉

- **联网搜索**：支持 24 种搜索服务，包括 Bing、DuckDuckGo、SearXNG、Brave、Exa、Tavily、Jina、Perplexity、Serper、Firecrawl、You.com、LinkUp、Parallel、Querit、TinyFish、AnySearch、Grok、Ollama、博查、秘塔、智谱、豆包、阶跃星辰和 Kelivo。多个 API Key 自动轮换，回答附带引用来源。
- **文本转语音**：系统 TTS，或 OpenAI、Gemini、Azure、ElevenLabs、MiniMax、通义千问、Groq、xAI、MiMo、阶跃星辰和 Fish Audio。
- **语音识别**：系统识别、离线本地模型，或 OpenAI Realtime、阿里云 DashScope、火山引擎、MiMo、阶跃星辰等云端服务。
- **多模态输入**：图片、PDF 和 Word 文档、文本与代码文件，以及模型支持时的音频；可以指定视觉模型进行 OCR，图片上传压缩质量可调。
- **图像生成**：支持图像输出模型和供应商的生图工具，输入栏提供绘图模式。
- **翻译**：直接翻译单条消息，或使用独立的翻译页面。

### 📝 阅读与管理

- **渲染**：Markdown、代码高亮、LaTeX 公式、表格、Mermaid 图表（可导出 PNG）和 HTML 预览。
- **导出**：将单条或选中的多条消息导出为 Markdown、纯文本或图片。
- **导航**：长对话迷你地图、全局搜索所有对话、置顶，以及在助手之间移动对话。
- **统计**：聊天热力图、token 用量（输入、输出和缓存），以及按模型和助手的使用排行。

### 🎨 外观

- 浅色与深色模式、Android 12+ 动态取色、内置调色板，以及可通过 JSON 分享的自定义主题。
- 聊天壁纸和渐变背景。消息气泡可选默认、毛玻璃或纯色样式，颜色、边框、圆角和模糊程度均可调整。
- 可使用系统字体、导入本地字体，或按需下载 Google Fonts，界面字体与代码字体分别设置。
- 界面支持简体中文、繁体中文和英文。

### 🔒 数据与隐私

- **本地存储**：对话、设置和附件都保存在你的设备上。
- **备份与恢复**：支持 WebDAV、S3 兼容存储和本地文件，恢复时可选择完全覆盖或合并。
- **本地副本**：自动在设备上保存数据快照，并额外保留上周和上个月各一份；每次恢复前也会先保存一份。
- **导入**：支持从 Cherry Studio 和 Chatbox 导入。
- **诊断**：请求日志、上下文日志（记录实际发送给模型的完整内容），以及存储空间占用明细。

### 🔗 系统集成

- **手机端**：生成可在后台持续进行，并在完成时通知；Android 支持实时通知和任务悬浮窗。可以从其他应用分享文本和文件到 Kelivo，还能通过文本选择菜单直接发送选中的文字。

## 🔧 从源码构建

**环境要求**

- Flutter 3.47.6（Dart 3.13，与 CI 保持一致）
- Android SDK
- `python3`、`curl` 和 `tar`。Gradle 构建时会自动下载 PRoot 二进制文件。

```bash
git clone https://github.com/Chevey339/kelivo.git
cd kelivo
flutter pub get
flutter run -d android
```

部分依赖以源码形式放在 [`dependencies/`](dependencies) 目录并通过路径引用，无需额外配置。项目结构与代码规范见 [AGENTS.md](AGENTS.md)。

## 🤝 参与贡献

欢迎提交 Issue 和 Pull Request。提交 PR 前，请先在本地运行与 CI 相同的检查：

```bash
dart format lib test
dart analyze --fatal-infos lib test
flutter test
```

- **问题反馈与功能建议**：请使用 [Issue 模板](https://github.com/Chevey339/kelivo/issues/new/choose)。
- **界面改动**：遵循 [AGENTS.md](AGENTS.md) 中的 UI 规范。
- **本地化**：文案位于 [`lib/l10n`](lib/l10n)，以 `app_en.arb` 为模板。修改后运行 `flutter gen-l10n`，并一同提交生成的文件。
- **交流讨论**：欢迎加入 [Discord](https://discord.gg/Tb8DyvvV5T) 或 [QQ 群](https://qm.qq.com/q/OQaXetKssC)。

## 🙏 致谢

- [RikkaHub](https://github.com/re-ovo/rikkahub)：Kelivo 的界面设计深受其优美而实用的设计启发。
- [Minis](https://github.com/OpenMinis/OpenMinis)：工作区的许多设计参考了 Minis。
- [PRoot](https://github.com/termux/proot) 与 [Termux](https://termux.dev)：内置 Ubuntu 环境的基础。
- [sherpa-onnx](https://github.com/k2-fsa/sherpa-onnx)：提供离线语音识别。
- Kelivo 依赖的所有开源软件包，详见 [`pubspec.yaml`](pubspec.yaml)。

沙盒组件的完整第三方声明见 [`android/app/src/main/jniLibs/NOTICE`](android/app/src/main/jniLibs/NOTICE)。

## ⭐ Star History

[![Star History Chart](https://api.star-history.com/svg?repos=Chevey339/kelivo&type=Date)](https://star-history.com/#Chevey339/kelivo&Date)

## 📄 许可证

Kelivo 基于 [GNU Affero General Public License v3.0](LICENSE) 开源。
