# 需求确认与研发流程

本仓库的所有需求都必须遵循以下流程。

1. **明确目标**。收到需求后，先说明要解决的问题和预期结果。
2. **制定计划**。列出具体实施步骤、影响范围和验证方式。
3. **等待人工确认**。将目标和计划一并提交给用户，等待用户明确确认两者。未回复或仅确认其中一项，均不视为确认完成。
4. **确认前不得开始研发**。在目标和计划均获确认前，只进行需求澄清和方案讨论，禁止修改代码、文件或执行其他研发操作。
5. **按确认的计划实施**。确认后方可开始研发。若目标或计划发生重大变化，暂停实施，说明变化并提交更新后的目标和计划，待用户重新明确确认后再继续。
6. **验证并汇报**。完成后对照目标验证结果，向用户汇报实际改动、验证结果和未完成或未验证的事项。

## GitHub 协作

使用 [AkiTeng/VPN](https://github.com/AkiTeng/VPN) 管理代码与需求。仓库公开，提交前检查暂存内容，避免上传凭据、签名文件、个人设置或含敏感数据的日志。

1. 用户确认目标和计划后，先查询已有 Issues。复用匹配的 Issue，或新建 Issue，写明目标、范围、实施计划和验收标准。
2. 将 Issue 加入 GitHub Projects 看板，按实际进展更新 Status。一个需求对应一张卡片，统计进度时按卡片计数。共享工程留在开发目录，无需随单个需求移动。
3. 从最新的 main 创建任务分支。研发和测试后提交相关文件，提交信息引用 Issue 编号。推送分支并发起 Pull Request，说明修改、验证结果和遗留问题，用 Refs #编号 关联 Issue。
4. 等待人工验收。验收通过且变更合并后，关闭 Issue 并将卡片移至 Archived。未通过时记录反馈并回到相应阶段。目标或计划发生重大变化时遵循上面的重新确认流程。

| Status | 本地目录 | 用途 |
| --- | --- | --- |
| Planning | 01_Planning/ | 需求和方案 |
| Design | 02_Design/ | 设计稿和交互说明 |
| In Development | 03_InDevelopment/ | Xcode 工程和源码 |
| Testing | 04_Testing/ | 测试用例和验证记录 |
| Archived | 05_Archived/ | 已验收的历史资料 |

在仓库根目录验证 iOS 模拟器构建。

```sh
xcodebuild -project 03_InDevelopment/VPN.xcodeproj -scheme VPN \
  -configuration Debug -destination 'generic/platform=iOS Simulator' \
  CODE_SIGNING_ALLOWED=NO build
```

现有应用模拟 VPN、网状网络和会员交互。分别记录构建结果与实际交互验证结果，保留模拟提示。
