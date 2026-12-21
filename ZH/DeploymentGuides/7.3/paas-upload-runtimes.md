# 上传 PaaS 运行时到制品库

此步骤是部署基础 SaaS 前的**必做步骤**。请先完成基础后台部署，确认开发者中心和制品库可用，再下载并上传下文列出的全部运行时、构建依赖和开发框架模板。

## 下载全部运行时与开发框架模板

<!-- TODO(发布前): 将运行时下载命令切换为正式的 bkdl-7.3-stable.sh，并核对通道和索引参数。 -->

在中控机依次执行以下各节的命令，文件保存到 `$INSTALL_DIR/paas-runtimes/`。运行时使用 `ce7/paas-runtimes` 通道的专用索引 `paas3-1.6`，不要改成 `latest`。**下列各节都要执行**，不需要根据应用类型挑选资源或版本。

### 下载基础文件

```bash
bkdl-7-devel.sh -C ce7/paas-runtimes -ur paas3-1.6 common
```

### 下载开发框架模板

```bash
(
  set -e
  bkdl-7-devel.sh -C ce7/paas-runtimes -ur paas3-1.6 pysdk
  bkdl-7-devel.sh -C ce7/paas-runtimes -ur paas3-1.6 nodesdk
  bkdl-7-devel.sh -C ce7/paas-runtimes -ur paas3-1.6 gosdk
)
```

### 下载 Python 环境

下载 Python 运行时（含 Heroku-24 构建栈）及 pip、uv。

```bash
(
  set -e
  for v in 2.7.18 3.6.8 3.6.12 3.10.5 3.11.10; do
    bkdl-7-devel.sh -C ce7/paas-runtimes -r paas3-1.6 "python=$v"
  done
  for v in 3.11.14 3.11.17 3.12.12 3.12.15 3.13.11 3.13.17 3.14.2 3.14.9 3.15.1; do
    bkdl-7-devel.sh -C ce7/paas-runtimes -ur paas3-1.6 "python-heroku24=$v"
  done

  # pip：先下载兼容 Python 2 和 3 的版本，再下载仅支持 Python 3 的版本。
  for v in 9.0.2 19.1.1 20.0.2 20.1.1 20.2.3 20.2.4 20.3.4; do
    bkdl-7-devel.sh -C ce7/paas-runtimes -r paas3-1.6 "pip-whl-py23=$v"
  done
  for v in 21.3.1 22.0.4 22.1.2 22.2.2 22.3.1 23.0.1; do
    bkdl-7-devel.sh -C ce7/paas-runtimes -r paas3-1.6 "pip-whl=$v"
  done
  bkdl-7-devel.sh -C ce7/paas-runtimes -ur paas3-1.6 uv
)
```

### 下载 Node.js 环境

```bash
(
  set -e
  for v in 10.10.0 12.16.3 14.16.1 16.16.0 22.23.4 24.22.1 26.12.1; do
    bkdl-7-devel.sh -C ce7/paas-runtimes -r paas3-1.6 "node=$v"
  done
)
```

### 下载 Go 环境

```bash
(
  set -e
  for v in 1.12.17 1.17.10 1.18.6 1.19.1 1.20.14 1.22.3 1.22.12 1.23.8 1.23.12 1.24.2 1.24.10 1.24.13 1.25.4 1.25.14 1.26.10 1.27.3; do
    bkdl-7-devel.sh -C ce7/paas-runtimes -ur paas3-1.6 "go=$v"
  done
)
```

如果任一下载命令报错，先检查网络或运行时索引并补齐缺项，再上传文件。

## 上传到制品库

完成全部下载后，在**中控机**执行以下命令。命令从开发者中心的 Kubernetes Secret 读取制品库入口和上传凭据，按 `bkpaas` 项目的仓库和相对路径批量上传。不需要手动复制密码；请使用已获授权的部署账号执行。中控机须能访问制品库入口；使用 HTTPS 时保持证书校验开启。

```bash
(
  set +x
  set -euo pipefail
  cd "$INSTALL_DIR/paas-runtimes"

  secret=$(kubectl -n blueking get secret bkpaas3-apiserver-bkrepo-envs -o json)
  secret_value() {
    jq -er --arg key "$1" '.data[$key] | strings | @base64d | select(length > 0)' <<< "$secret"
  }
  endpoint=$(secret_value BLOBSTORE_BKREPO_ENDPOINT)
  repo_user=$(secret_value ADMIN_BKREPO_USERNAME)
  repo_password=$(secret_value ADMIN_BKREPO_PASSWORD)
  auth=$(printf '%s:%s' "$repo_user" "$repo_password" | base64 -w0)
  unset secret repo_user repo_password

  bkrepo_curl() {
    printf 'Authorization: Basic %s\n' "$auth" | curl -q -sS --header @- "$@"
  }

  find . -mindepth 2 -type f -print0 | (
    count=0
    while IFS= read -r -d '' file; do
      relative=${file#./}
      path=$(jq -nr --arg path "$relative" '$path | split("/") | map(@uri) | join("/")')
      url="${endpoint%/}/generic/bkpaas/$path"
      digest=$(sha256sum < "$file")
      digest=${digest%% *}

      response=$(bkrepo_curl --upload-file "$file" \
        --header "X-BKREPO-SHA256: $digest" \
        --header 'X-BKREPO-OVERWRITE: false' \
        --write-out '\n%{http_code}' "$url")
      http_code=${response##*$'\n'}
      code=$(jq -r '.code // empty' <<< "${response%$'\n'*}" 2>/dev/null) || code=

      if [[ "$http_code" == 2?? && "$code" == 0 ]]; then
        printf '已上传：%s\n' "$relative"
      elif [[ "$code" == 251012 ]]; then
        remote_digest=$(bkrepo_curl --fail --head "$url" |
          awk 'tolower($1) == "etag:" { gsub(/["\r]/, "", $2); print $2 }')
        if [[ "$remote_digest" != "$digest" ]]; then
          printf '同名文件的 SHA-256 不一致或无法确认，请核对：%s\n' "$relative" >&2
          exit 1
        fi
        printf '已存在且内容一致：%s\n' "$relative"
      else
        printf '上传失败：%s（HTTP %s，制品库错误码 %s）\n' "$relative" "$http_code" "${code:-未知}" >&2
        exit 1
      fi
      count=$((count + 1))
    done
    if (( count == 0 )); then
      printf '%s\n' '未找到运行时文件，请先完成下载。' >&2
      exit 1
    fi
    printf '已确认 %s 个文件。\n' "$count"
  )
)
```

例如，本地 `bkpaas3-platform-assets/common/buildpack-stdlib/v7/stdlib.sh` 会上传到 `bkpaas3-platform-assets` 仓库下的 `/common/buildpack-stdlib/v7/stdlib.sh`；`bkpaas3-apps-tmpls` 下的模板则进入同名仓库。命令不会覆盖同名文件；如中途失败，处理后重新执行即可，内容一致的文件会跳过。

## 检查上传结果

1. 在制品库的 `bkpaas` 项目中，按下载清单检查公共构建文件、各语言运行时、pip、uv 和三种开发框架模板是否已全部上传到对应仓库。如果提示文件已存在，先核对版本和内容，不要直接覆盖。
2. 可用一个需要构建的测试应用验证制品库取件，确认构建阶段能下载所需文件。
3. 构建日志出现下载 404 时，按失败时间核对制品库访问日志的仓库、路径及文件名，再补发对应语言或模板版本。制品存在但被拒绝访问时，检查项目权限和应用实际使用的仓库，而不是重复上传。诊断过程中不要输出上传凭据或带签名的下载地址。

下一步：[部署基础套餐 SaaS](manual-install-saas.md)。
