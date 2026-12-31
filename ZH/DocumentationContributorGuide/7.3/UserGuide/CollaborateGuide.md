# 文档更新指引

更新文档前请先阅读[目录与章节](./DocDirectory.md)和[文档规范](./Rules.md)。

## 协作更新流程

由于文档由多位维护人员分工协作，为避免误操作影响整个仓库的正常维护，本文采用 `Fork + Pull Request` 方式提交修改。如对该流程不熟悉，请仔细阅读本文；如有疑问，请联系刘煜。

### 流程概览

![collaborate-workflow](../assets/collaborate-workflow.png)

### 准备工作

- 安装 Git，下载地址：[https://git-scm.com/downloads](https://git-scm.com/downloads)

- 申请 Git 仓库权限（仅企业及合作方需要申请；社区用户无需申请，直接 Fork 公开仓库即可）

    - 企业及合作方仓库地址：https://github.com/TencentBlueKing/support-docs

    - 审核人：张媛

- 编辑文档时，可以借助写作工具（如 VS Code、CodeBuddy、IntelliJ IDEA、Codex 等），也可以直接在本地编辑，然后推送到自己的仓库。各工具的下载地址与文档链接如下：

    - Visual Studio Code（VS Code），下载地址：[https://code.visualstudio.com/Download](https://code.visualstudio.com/Download)，使用文档：[https://code.visualstudio.com/docs](https://code.visualstudio.com/docs)

    - CodeBuddy（腾讯云代码助手），下载地址：[https://www.codebuddy.cn/](https://www.codebuddy.cn/)，使用文档：[https://www.codebuddy.cn/docs/](https://www.codebuddy.cn/docs/)

    - IntelliJ IDEA，下载地址：[https://www.jetbrains.com/zh-cn/idea/download/](https://www.jetbrains.com/zh-cn/idea/download/)，使用文档：[https://www.jetbrains.com/zh-cn/help/idea/](https://www.jetbrains.com/zh-cn/help/idea/)

### 操作步骤

- 第一步：进入文档中心项目首页：

  - 社区用户：https://github.com/TencentBlueKing/BKDocs

  - 企业及合作方：https://github.com/TencentBlueKing/support-docs

  点击 Fork，成功后该项目会出现在你的仓库列表中。

- 第二步：将 Fork 后的项目克隆到本地。

  <font color=red>注意：从本步骤开始，推荐使用编辑软件（如 VS Code、CodeBuddy、IntelliJ IDEA 等，详见[准备工作](#准备工作)）；如不熟悉命令行，也可安装 Git 可视化插件或客户端辅助操作。本步骤以命令行形式教学。</font>

  使用编辑软件打开文档目录项目，然后新建终端并选择 Git Bash 解释器：

  ![新建终端并选择 Git Bash 解释器](../assets/select-git-bash-terminal.png)

  ```bash
  # 从 GitHub 获取文档（仓库名按 fork 的源仓库而定）
  # 社区用户：
  git clone https://github.com/{你的github账号}/BKDocs.git
  # 企业及合作方：
  git clone https://github.com/{你的github账号}/support-docs.git
  # 首次下载需要输入 GitHub 的账号和 access token
  ```

  [GitHub 获取 access token 官方文档](https://docs.github.com/cn/authentication/keeping-your-account-and-data-secure/creating-a-personal-access-token)

- 第三步：为本地项目添加文档中心上游远程仓库，并拉取 master 分支以同步最新文档。

  ```bash
  # 添加远程仓库（按身份选择其一）
  # 社区用户：
  git remote add blueking https://github.com/TencentBlueKing/BKDocs.git
  # 企业及合作方：
  git remote add blueking https://github.com/TencentBlueKing/support-docs.git
  # 查看
  git remote -v
  ```

  其中 `blueking` 是上游远程仓库的别名，可自定义为便于识别的名称。

  <font color=red>注意：请在每次修改文档前执行 `git pull blueking master` 同步最新文档。</font>

- 第四步：修改/新增文档。

  在本地编辑或新增文档，完成后自检确认无误。

- 第五步：提交到自己的远程仓库。

  ```bash
  cd BKDocs  # 企业及合作方为 cd support-docs
  git add .
  git commit -m "更新 xx版本 XX产品 XX章节"
  git push -u origin master
  ```

- 第六步：登录自己的 GitHub 仓库，发起 Pull Request。

  在 Pull requests 页面点击「New pull request」：

  ![发起 Pull Request](../assets/new-pull-request.png)

  选择源分支（自己仓库的分支）与目标分支（TencentBlueKing/support-docs:master）进行比较，填写变更说明后发起合并请求。

- 第七步：为 Pull Request 打上标签，带【发起人】的标签按需选择。

  ![Pull Request 标签示例](../assets/pull-request-review-merge.png)

- 第八步：通知审核人员审核变更内容（或等待审核），审核通过后将按标签进行发布。

- 第九步：此后每次写作前，均先执行 `git pull blueking master` 从主库同步到本地。
