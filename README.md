# SwiftUIPocket · 微光

一个可从 Windows 编辑的 SwiftUI 计数器，目标为 iOS 16 及以上的 iPhone。点按“记下一件”点亮一格，十二格一轮。支持撤销、清空确认和本地持久化，无需网络或账号。

## 构建

1. 编辑 [SwiftUIPocketApp.swift](App/SwiftUIPocketApp.swift)，提交并推送至 main。也可从 [Actions](../../actions/workflows/ios.yml) 手动运行 Unsigned iPhone build。
2. 在运行摘要中查看 Xcode、Swift、SDK 和 SHA256。在 Artifacts 中下载 `SwiftUIPocket.ipa`。构建产物保留三天，仓库是公开的。
3. 在 Windows 上用 `python ci/verify.py 文件路径` 检查下载文件。比对摘要中的 SHA256。未签名 IPA 需要在本地使用自己的有效签名和描述文件才能装到 iPhone。

工作流仅在公开仓库使用标准 xcode-27 运行器，依赖 GitHub 官方 checkout 和 upload-artifact。它不需要 Apple ID、证书或 GitHub 仓库密钥。请勿提交个人资料、签名凭据或付费服务令牌。

## 验证范围

[构建脚本](ci/build.sh) 调用 xcodebuild 生成 Release 真机包。[校验器](ci/verify.py) 检查本项目特定的包结构、可执行权限、薄 arm64 Mach-O、iOS 平台及签名状态。它不能证明任意 IPA 安全或可安装。

[模拟器测试](ci/simulator.sh) 单独构建 Debug 版，在 iPhone 模拟器中启动并检查进程。真机首次运行时可测试加一、撤销、清空，以及关闭并重新打开后计数是否保留。
