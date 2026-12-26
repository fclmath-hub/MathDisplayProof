# 给 Antigravity 的任务

请先读取 README.md、project.yml、Info.plist、Sources/App.swift、Resources/lesson.html、.github/workflows/build.yml。

你正在协助一名 Windows 用户验证 iPad Air M2 的课堂 AirPlay 独立外屏。不要从零重写教学系统，不要实现笔记库、云同步、PDF、PencilKit 或收费功能。本工程只是两道题的低成本验证版。

1. 首先询问/确认真机 iPadOS 版本。核实最新 Apple UIKit 外屏文档，特别是 iPadOS 27 的 scene accessory 与旧版 noninteractive external display scene 的差异。检查真实 SDK 版本、配置、Swift 语法及生命周期，修正编译错误。
2. 如能安全克隆 https://github.com/nay9s/owlnote.git，先查看 LICENSE、外屏相关的 scene delegate、presenter 状态同步代码；记录具体文件路径和 commit。只复用真正有益、经过许可的部分，保留 MIT 声明；不要合并大而复杂的笔记功能。若访问或编译失败，报告原因，沿用当前 Apple 原生最小工程，不关闭 TLS 验证。
3. 核对 WKWebView 本地 loadFileURL、JavaScript 的页码及参数同步、每个 UIWindowScene 的独立窗口，保留教师原生控制条与学生端干净页面。确保没有 HTTP 请求、代理或网络服务器。
4. 用 GitHub Actions 构建实际设备 arm64 的未签名 IPA，不要生成模拟器 APP 当真机 IPA。根据 runner 支持的 SDK 选择 Xcode，保留工作流产物及构建日志。绝不上传 Apple ID、学生资料、签名私钥；发布公开仓库之前请用户决定是否公开。
5. 提供用户在 Windows 上通过 Sideloadly 签名安装的步骤。仅在拿到用户实际教室设备的独立外屏验收结果后再推进第二阶段。编译成功或模拟器通过不能写成真机通过。
6. 禁止对正式的 grade10-dec-review.html 进行大规模修改；本阶段只用两题样板。

验收基准：教师端出现控制条，学生端无工具条；两个屏幕实时同步页码和图像参数，断连恢复；本地离线。其余功能延后。
