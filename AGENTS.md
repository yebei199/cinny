# yebei199/cinny

上游 `cinnyapp/cinny` 的 fork，给自建 Matrix 服务器 `matrix.cryptorust.uk`（tuwunel）用。
只有这个文件是 fork 独有的说明；其余文档是上游的。

**现状（2026-12-10）：fork 处于备用状态。** 唯一改运行时行为的补丁 `fix(sync)` 已被上游 v5.0.2 的 #3209
取代，`src/` 与上游一致。https://cinny.cryptorust.uk 已停用（为了少一个对外服务）；配置留在 infra 仓库，
恢复上线时直接用上游镜像 `ghcr.io/cinnyapp/cinny`，不从这里构建。只有上游再出等不及的问题，才在 `dev`
上打补丁、恢复自建镜像。

## 维护方式（2026-12-08 定）

- `dev` = 上游 `dev` + 少量补丁。每个补丁一个提交，提交说明写清楚为什么改、怎么验证的。
- 不完全独立维护：v5 是 941 个文件的整体重写，后续几个月的回归修复都要跟上游。
- 合并上游：`git fetch upstream && git merge upstream/dev`。上游自己修了的问题，删掉我们对应的补丁。
- 补丁不往上游提：上游 `CONTRIBUTING.md` 禁止 AI 生成的代码。
- 部署配置（默认服务器等 `config.json`）放在 infra 仓库 `apps/communication/k8s/cinny/`，
  不进 fork。改依赖、锁文件、上游已有文件都会增加合并冲突，先想清楚值不值得。

## 当前补丁

只服务于自建镜像，上游镜像用不到它们。

| 提交 | 内容 |
| --- | --- |
| `build(docker)` | 构建阶段跑在构建机架构，目标阶段零 `RUN`，在 amd64 上构建 arm64 不需要 QEMU |
| `build(docker)` | Bun 装依赖、Node 跑 vite：vanilla-extract 经 `require-like` 调用 Bun 没实现的 `Module._load`（oven-sh/bun#9860） |

## 本地开发

- 用 Bun，不用 npm：`bun install`、`bun run dev`、`bun run build`、`bunx tsc --noEmit`。
- `bun.lock` 不提交（本地已写进 `.git/info/exclude`）。Bun 读上游的 `package-lock.json` 锁定版本，
  这样合并上游的依赖升级不用处理第二份锁文件。
- `bun run build` 由 Bun 启动 vite，vite 本身跑在 Node 上。`bun --bun run build` 会失败，原因见上表。
- 类型检查有 17 个错误是上游原有的（改动前后数量相同即可），没有测试框架。
- `package.json` 里的 `lint` 脚本内部调用 `npm run`，要跑就分别执行 `bunx eslint`、`bunx prettier --check`。

## 构建与发版

- 恢复上线（上游镜像）在 infra 仓库：`fnox exec -- just k3s-apply apps/communication/k8s/cinny` 用已钉版本，
  `fnox exec -- just release cinny [<上游 tag>]` 换版本一起上线。细节见 infra 的 `apps/communication/k8s/README.md`。
- 恢复自建：infra 的 `apps/communication/release.sh` 已去掉 cinny 的构建分支，从 infra 提交 `abb4ad6` 的父提交
  取回；镜像推 `ghcr.io/yebei199/cinny`，需要带 `write:packages` 的 gh token 和 docker 登录，目前只有 pc1 有。
- GitHub Actions 已关闭（托管 runner 不可用），不走上游的工作流。
