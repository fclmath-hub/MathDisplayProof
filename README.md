# 数学双屏验证 · 0.1

本工程只验证一个目标：iPad 本地 HTML 和真正的 AirPlay 独立外屏。
它不是正式教学软件，也不是已经编译好的 IPA。尚未通过 Xcode 构建或 iPad 真机测试。
没有接入 PencilKit 或笔迹同步，暂不替换 Artifact Viewer。

## 当前实现
- 两题的离线 HTML/CSS/JS 数学图形（无网络请求、无 CDN）。
- iPad 教师端带第 1/2 题按钮和参数滑块。
- 原生 noninteractive external display scene 使用另一个 WKWebView，仅加载学生内容。
- 同一原生 LessonState 同步页码及参数，收到外屏 scene 才显示已连接。
- 外屏断开后本机仍独立工作。
- iPadOS 17–26 外屏 scene delegate 路径；iPadOS 27 SDK 可用时编译 scene accessory 路径（未编译验证）。
- GitHub Actions macOS 真机架构构建，产出未签名 IPA。

## Windows + Antigravity 执行顺序
1. 解压，使用 Antigravity 打开本文件所在目录。确认能够看到隐藏的 .github/workflows/build.yml。
2. 把 ANTIGRAVITY.md 交给 Antigravity。首先审计源码、核对 iPadOS 实际版本和项目配置；可用时检查 OwlNote 的外屏代码及许可，切勿把它整个复制进本工程。
3. 在 GitHub 新建一个个人仓库（可用公开仓库以尝试免费的标准 macOS runner；公开内容人人可见，只上传本验证工程，不上传个人学生数据、账户信息、正式试卷或其他私人材料。若使用私有仓库，先确认免费用量及费用设置）。不要提交 Apple ID / 密码 / 私钥。
4. 使用 Antigravity 或 Git 命令将工程推到该仓库；确保 .github/workflows/build.yml 是仓库根目录下的工作流文件。也可通过网页上传保留目录结构。
5. 在 GitHub 仓库的 Actions → Build unsigned iPad IPA → Run workflow。若失败，把失败的日志交给 Antigravity 修复并重跑。工作流依赖 GitHub 托管 macOS / Xcode / Homebrew / XcodeGen。若 runner 或 Xcode SDK 不匹配，先修改 runner 或选择正确的 Xcode，再构建。
6. 构建成功后下载 MathDisplayProof-unsigned Artifact 并解压取得 IPA。注意这还没有签名，不能直接点击安装。
7. Windows 从 https://sideloadly.io/ 官方站点下载 Sideloadly，按官网安装所需 Apple 驱动/组件。USB 连接 iPad、信任电脑。用自己的 Apple ID 签名、安装自己刚构建的 IPA。免费账户通常签名 7 天；如系统提示，依屏幕说明启用开发者模式并信任开发者。不得把密码或验证码交给 AI、GitHub 或陌生人。若签名失败先排查驱动、设备信任、签名及 iPadOS 版本。
8. 保留现有 Artifact Viewer 课件作为上课备份。正式课件本次未放入工程。

## 真机验收（教室或有条件的同款 AirPlay 设备）
- [ ] 不连接投影，打开 APP，显示教师工具栏和第 1 题。
- [ ] 在不依赖互联网的环境下（保持 AirPlay 所需的 Wi-Fi 连接），第 1 与第 2 题、参数滑块均可使用。
- [ ] 在系统控制中心连接教室 AirPlay 屏幕镜像，回到 APP。
- [ ] 教师端状态变成“已收到独立外屏场景”。大屏只显示题目和图像，不显示教师端工具栏。
- [ ] 点击第 2 题，两屏同步；拖动滑块，两屏图像对应改变。
- [ ] 断开投影，教师端继续工作；重连能恢复当时页码与图形。
- [ ] 连续操作 10 分钟，不黑屏、不崩溃、不出现整界面镜像或页码失步。

即使状态显示“已收到独立外屏场景”，仍需肉眼确认实际投影。若只有镜像或黑屏，不得进入下一阶段。记录 iPadOS 版本、投影设备、应用截图、状态文字和构建日志。

## 技术与来源
现有代码是本次独立实现的薄验证容器，使用 Apple UIKit/WebKit 官方 API 思路，没有声称复制 OwlNote 源码。访问 OwlNote 源码时环境报证书错误；未关闭证书校验。
- OwlNote: https://github.com/nay9s/owlnote （MIT，待 Antigravity 检查相关模块）
- WKWebView 本地资源示例: https://github.com/tech4242/wkwebview-local-resources （MIT）
- Apple 外屏: https://developer.apple.com/documentation/uikit/presenting-content-on-a-connected-display
- Apple PencilKit: https://developer.apple.com/documentation/pencilkit/drawing-with-pencilkit
- GitHub Actions: https://docs.github.com/en/actions/reference/runners/github-hosted-runners
- Sideloadly: https://sideloadly.io/

后续仅在验收通过后接入现有数学课件，再接 PencilKit；优先使用已有框架与有许可的开源实现。若复用 MIT 源码，保留相应许可及版权声明。
