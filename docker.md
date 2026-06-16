# rk3588-dev Docker 镜像构建与使用教程

本文档记录 `/work/ubuntu22.04` 目录下 `rk3588-dev:1.1` 镜像的构建、Docker 网络配置、`.env` 配置、`docker-compose.yml` 配置，以及通过 `hilbert-shell.sh` 进入容器的方法。

## 1. 目录结构

当前工程目录：

```bash
cd /work/ubuntu22.04
```

关键文件：

```text
/work/ubuntu22.04
├── .env
├── docker-compose.yml
├── hilbert-shell.sh
├── build/
│   └── Dockerfile
├── sdk/
└── user_home/
```

说明：

- `build/Dockerfile`：用于制作 Ubuntu 22.04 RK3588 开发镜像。
- `docker-compose.yml`：用于构建、启动、端口映射、卷挂载和网络配置。
- `.env`：统一管理用户名、密码、端口、镜像版本、compose 项目名等变量。
- `hilbert-shell.sh`：通过 SSH 进入容器，或在容器内执行命令。
- `sdk/`：挂载到容器 `/workspace/sdk`。
- `user_home/`：挂载到容器 `/home/hilbert`。

## 2. .env 配置

当前 `.env` 内容：

```env
MY_NAME=hilbert
MY_PWD=1
MY_HOST=127.0.0.1
MY_PORT=8022
MY_IMAGE_VERSION=1.1
COMPOSE_PROJECT_NAME=rk3588-dev
MY_CONTAINER=rk3588-dev
MY_NETWORK=developer
```

变量说明：

| 变量 | 作用 |
| --- | --- |
| `MY_NAME` | 容器内登录用户名，同时作为 Dockerfile build arg `USERNAME` |
| `MY_PWD` | 容器内用户密码，同时作为 Dockerfile build arg `PASSWORD` |
| `MY_HOST` | `hilbert-shell.sh` 连接的主机地址，本机连接容器端口时使用 `127.0.0.1` |
| `MY_PORT` | 宿主机 SSH 映射端口，当前为 `8022` |
| `MY_IMAGE_VERSION` | Docker 镜像版本，当前生成 `rk3588-dev:1.1` |
| `COMPOSE_PROJECT_NAME` | Compose 项目名，影响网络名，当前会生成 `rk3588-dev_developer` |
| `MY_CONTAINER` | 容器名，当前为 `rk3588-dev` |
| `MY_NETWORK` | 逻辑网络名，当前为 `developer` |

## 3. docker-compose.yml 配置

当前核心配置如下：

```yaml
services:
  rk3588-dev:
    build:
      context: ./build
      args:
        USERNAME: ${MY_NAME:-hilbert}
        PASSWORD: ${MY_PWD:-1}
        TZ: Asia/Shanghai

    image: rk3588-dev:${MY_IMAGE_VERSION:-1.1}

    container_name: rk3588-dev

    privileged: true

    restart: unless-stopped

    ports:
      - "${MY_PORT:-8022}:22"

    volumes:
      - ./sdk:/workspace/sdk
      - ./user_home:/home/hilbert

      - /dev:/dev
      - /sys:/sys
      - /run/udev:/run/udev

      - /etc/localtime:/etc/localtime:ro

    environment:
      - DISPLAY=${DISPLAY}

    tty: true
    stdin_open: true

    networks:
      - developer

networks:
  developer:
    driver: bridge
```

关键点说明：

- `build.context: ./build`：使用 `build/Dockerfile` 构建镜像。
- `args.USERNAME/PASSWORD/TZ`：必须和 Dockerfile 中的 `ARG USERNAME`、`ARG PASSWORD`、`ARG TZ` 对应。
- `image: rk3588-dev:${MY_IMAGE_VERSION:-1.1}`：最终镜像名为 `rk3588-dev:1.1`。
- `container_name: rk3588-dev`：固定容器名，便于管理。
- `privileged: true`：允许容器访问更多宿主机设备能力，适合 SDK、设备调试、板卡相关开发场景。
- `restart: unless-stopped`：宿主机重启后自动拉起容器，除非容器是被手动 stop 的。
- `ports: ${MY_PORT:-8022}:22`：宿主机 `8022` 端口映射到容器 SSH `22` 端口。
- `./sdk:/workspace/sdk`：SDK 目录挂载进容器。
- `./user_home:/home/hilbert`：用户 home 目录持久化到宿主机。
- `/dev`、`/sys`、`/run/udev`：用于设备访问和调试。
- `networks.developer.driver: bridge`：创建 bridge 类型 Docker 网络。

## 4. Docker 网络配置

当前 Compose 配置会创建网络：

```text
rk3588-dev_developer
```

这是因为：

```env
COMPOSE_PROJECT_NAME=rk3588-dev
```

加上 compose 内部网络名：

```yaml
networks:
  developer:
    driver: bridge
```

Compose 最终生成的 Docker 网络名格式为：

```text
<COMPOSE_PROJECT_NAME>_<network_name>
```

所以最终为：

```text
rk3588-dev_developer
```

实际验证结果：

```text
NETWORK ID     NAME                   DRIVER    SCOPE
0525325692e2   bridge                 bridge    local
3e10a4f8a05d   host                   host      local
d4bb64d01086   none                   null      local
7d830af70a3f   rk3588-dev_developer   bridge    local
```

网络详情：

```text
Name: rk3588-dev_developer
Driver: bridge
Subnet: 172.18.0.0/16
Gateway: 172.18.0.1
Container: rk3588-dev
Container IP: 172.18.0.2/16
```

查看网络：

```bash
docker network ls
docker network inspect rk3588-dev_developer
```

## 5. 构建镜像

进入工程目录：

```bash
cd /work/ubuntu22.04
```

建议先检查 Compose 渲染后的最终配置：

```bash
docker compose config
```

确认镜像名、build args、端口和网络是否正确。当前应能看到类似内容：

```text
name: rk3588-dev
image: rk3588-dev:1.1
container_name: rk3588-dev
published: "8022"
networks:
  developer:
    name: rk3588-dev_developer
    driver: bridge
```

构建镜像：

```bash
docker compose build rk3588-dev
```

或直接使用 Dockerfile 构建：

```bash
docker build \
  -t rk3588-dev:1.1 \
  --build-arg USERNAME=hilbert \
  --build-arg PASSWORD=1 \
  --build-arg TZ=Asia/Shanghai \
  ./build
```

本次构建成功输出：

```text
Image rk3588-dev:1.1 Built
```

查看镜像：

```bash
docker images | grep rk3588-dev
```

## 6. 启动容器

启动容器：

```bash
cd /work/ubuntu22.04
docker compose up -d rk3588-dev
```

查看容器状态：

```bash
docker compose ps
```

本次启动后的状态：

```text
NAME         IMAGE            COMMAND                  SERVICE      STATUS   PORTS
rk3588-dev   rk3588-dev:1.1   "/usr/sbin/sshd -D -e"   rk3588-dev   Up       0.0.0.0:8022->22/tcp, [::]:8022->22/tcp
```

也可以使用 Docker 命令查看：

```bash
docker ps --filter name=rk3588-dev
```

## 7. 通过 hilbert-shell.sh 进入容器

脚本位置：

```bash
/work/ubuntu22.04/hilbert-shell.sh
```

脚本会读取 `.env`：

```bash
source .env
```

然后使用：

```text
MY_HOST=127.0.0.1
MY_PORT=8022
MY_NAME=hilbert
MY_PWD=1
```

连接到容器 SSH 服务。

进入交互 shell：

```bash
cd /work/ubuntu22.04
./hilbert-shell.sh
```

如果宿主机未安装 `sshpass`，脚本会自动退回普通 SSH，需要手动输入密码：

```text
password: 1
```

在容器内执行一条命令：

```bash
./hilbert-shell.sh 'hostname && pwd && whoami'
```

本次验证输出：

```text
e5b59bc3d42a
/home/hilbert
hilbert
```

说明已经成功进入 `rk3588-dev:1.1` 镜像启动的容器。

## 8. hilbert-shell.sh 当前内容

```bash
#!/bin/bash

set -e

# 加载环境变量
if [ -f .env ]; then
    source .env
else
    echo "❌ .env not found"
    exit 1
fi

USER=${MY_NAME:-hilbert}
HOST=${MY_HOST:-127.0.0.1}
PORT=${MY_PORT:-8022}

# 参数判断
if [ $# -eq 0 ]; then
    echo "🚀 login to rk3588-dev shell"
    echo "   user: $USER"
    echo "   host: $HOST:$PORT"
    echo ""
else
    echo "⚙ executing command in rk3588-dev:"
    echo "   $@"
    echo ""
fi

# 连接前检查 ssh 是否可达
nc -z ${HOST} ${PORT} >/dev/null 2>&1
if [ $? -ne 0 ]; then
    echo "❌ SSH port not reachable: ${HOST}:${PORT}"
    exit 2
fi

# SSH连接
if command -v sshpass >/dev/null 2>&1; then
    sshpass -p "${MY_PWD:-1}" ssh -X -o StrictHostKeyChecking=accept-new -p ${PORT} ${USER}@${HOST} "$@"
else
    ssh -X -o StrictHostKeyChecking=accept-new -p ${PORT} ${USER}@${HOST} "$@"
fi
```

注意：

- `nc -z` 用于检查 SSH 端口是否可达。
- 如果宿主机安装了 `sshpass`，脚本会自动使用 `.env` 中的密码登录。
- 如果宿主机没有 `sshpass`，脚本仍然可用，只是需要手动输入密码。
- `ssh -X` 用于支持 X11 转发。

## 9. 常用命令

构建镜像：

```bash
docker compose build rk3588-dev
```

启动容器：

```bash
docker compose up -d rk3588-dev
```

查看容器：

```bash
docker compose ps
docker ps --filter name=rk3588-dev
```

进入容器：

```bash
./hilbert-shell.sh
```

在容器执行命令：

```bash
./hilbert-shell.sh 'pwd && whoami'
```

查看日志：

```bash
docker logs rk3588-dev
```

重启容器：

```bash
docker restart rk3588-dev
```

停止容器：

```bash
docker stop rk3588-dev
```

重新按 compose 启动：

```bash
docker compose up -d rk3588-dev
```

删除容器和网络：

```bash
docker compose down
```

注意：`docker compose down` 会删除容器和 compose 创建的网络，但不会删除镜像 `rk3588-dev:1.1`。

## 10. 开机自启动说明

当前 Compose 配置中有：

```yaml
restart: unless-stopped
```

含义：

- Docker daemon 启动后，会自动恢复该容器。
- 如果宿主机重启，容器通常会自动启动。
- 如果手动执行过 `docker stop rk3588-dev`，Docker 会记住这是手动停止，重启宿主机后通常不会自动启动。
- 如果执行过 `docker compose down`，容器已被删除，宿主机重启不会自动恢复，需要重新执行 `docker compose up -d rk3588-dev`。

确认重启策略：

```bash
docker inspect rk3588-dev --format '{{.HostConfig.RestartPolicy.Name}}'
```

预期输出：

```text
unless-stopped
```

## 11. 故障排查

### 11.1 SSH 端口不可达

现象：

```text
SSH port not reachable: 127.0.0.1:8022
```

检查容器是否启动：

```bash
docker compose ps
```

检查端口映射：

```bash
docker ps --filter name=rk3588-dev
```

确认应看到：

```text
0.0.0.0:8022->22/tcp
```

如果容器没启动：

```bash
docker compose up -d rk3588-dev
```

### 11.2 端口 8022 被占用

修改 `.env`：

```env
MY_PORT=8023
```

重新启动：

```bash
docker compose up -d rk3588-dev
```

如果已有旧容器占用端口，先重建：

```bash
docker compose down
docker compose up -d rk3588-dev
```

### 11.3 修改密码后不生效

`.env` 中的 `MY_PWD` 会作为 Dockerfile build arg 写入镜像内用户密码。如果修改了密码，需要重新构建镜像并重建容器：

```bash
docker compose build rk3588-dev
docker compose up -d --force-recreate rk3588-dev
```

### 11.4 修改镜像版本

修改 `.env`：

```env
MY_IMAGE_VERSION=1.2
```

重新构建：

```bash
docker compose build rk3588-dev
```

查看镜像：

```bash
docker images | grep rk3588-dev
```

### 11.5 查看 Docker 网络 IP

```bash
docker network inspect rk3588-dev_developer
```

或查看容器 IP：

```bash
docker inspect rk3588-dev --format '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}'
```

## 12. 完整复现流程

从零开始复现当前状态：

```bash
cd /work/ubuntu22.04

# 1. 检查配置
docker compose config

# 2. 构建镜像 rk3588-dev:1.1
docker compose build rk3588-dev

# 3. 启动容器
docker compose up -d rk3588-dev

# 4. 查看容器状态
docker compose ps

# 5. 查看网络
docker network ls
docker network inspect rk3588-dev_developer

# 6. 测试进入容器
./hilbert-shell.sh 'hostname && pwd && whoami'

# 7. 交互进入容器
./hilbert-shell.sh
```

当前验证过的结果：

```text
镜像: rk3588-dev:1.1
容器: rk3588-dev
端口: 127.0.0.1:8022 -> container:22
网络: rk3588-dev_developer
子网: 172.18.0.0/16
网关: 172.18.0.1
容器 IP: 172.18.0.2/16
登录用户: hilbert
登录密码: 1
```

## 13. 新增宿主机 workspace 挂载到容器 project

本次新增需求：

```text
宿主机: /work/workspace
容器内: /work/project
```

确认宿主机目录存在：

```bash
ls -ld /work/workspace
```

当前确认结果：

```text
drwxrwxr-x 2 hilbert hilbert 4096 Jun 13 19:27 /work/workspace
```

在 `docker-compose.yml` 的 `volumes` 中增加：

```yaml
volumes:
  - ./user_home:/home/hilbert
  - /work/workspace:/work/project

  - /dev:/dev
  - /sys:/sys
  - /run/udev:/run/udev

  - /etc/localtime:/etc/localtime:ro
```

检查 Compose 渲染后的挂载配置：

```bash
docker compose config | sed -n '/volumes:/,/environment:/p'
```

确认包含：

```text
source: /work/workspace
target: /work/project
```

由于 Docker bind mount 修改需要重建容器才能生效，执行：

```bash
docker compose up -d --force-recreate rk3588-dev
```

查看容器状态：

```bash
docker compose ps
```

验证容器内挂载：

```bash
docker exec rk3588-dev sh -lc 'ls -ld /work /work/project && mount | grep /work/project || true'
```

本次验证输出：

```text
drwxr-xr-x 3 root    root    4096 Jun 13 20:43 /work
drwxrwxr-x 2 hilbert hilbert 4096 Jun 13 19:27 /work/project
/dev/sdb1 on /work/project type ext4 (rw,relatime)
```

说明 `/work/workspace` 已成功映射到容器内 `/work/project`。

进入容器后使用：

```bash
cd /work/project
```

## 14. 修复 hilbert-shell.sh 登录时 xauth 超时问题

### 14.1 问题现象

执行：

```bash
./hilbert-shell.sh
```

登录后出现：

```text
/usr/bin/xauth:  timeout in locking authority file /home/hilbert/.Xauthority
```

同时会看到 Ubuntu 登录欢迎信息：

```text
Welcome to Ubuntu 22.04.5 LTS
```

说明 SSH 实际已经登录成功，问题集中在 X11 转发的 `.Xauthority` 文件处理上。

### 14.2 原因

原脚本默认使用：

```bash
ssh -X
```

`ssh -X` 会开启 X11 转发。SSH 登录时会调用 `xauth` 写入：

```text
/home/hilbert/.Xauthority
```

如果 home 目录权限不正确，或 `.Xauthority` 锁文件异常，就可能出现：

```text
xauth: timeout in locking authority file
```

本次检查发现容器内 `/home/hilbert` 最初归属为 `root:root`：

```text
drwxr-xr-x 2 root root 4096 Jun 13 14:21 /home/hilbert
```

### 14.3 修复权限

在容器内修复 `/home/hilbert` 权限：

```bash
docker exec rk3588-dev sh -lc 'chown -R hilbert:hilbert /home/hilbert && ls -ld /home/hilbert'
```

修复后：

```text
drwxr-xr-x 2 hilbert hilbert 4096 Jun 13 14:21 /home/hilbert
```

宿主机挂载目录也确认正常：

```bash
ls -ld user_home
```

结果：

```text
drwxr-xr-x 2 hilbert hilbert 4096 Jun 13 14:21 user_home
```

### 14.4 修改 hilbert-shell.sh

为避免普通登录时触发 X11 转发，脚本改成默认不启用 `-X`。

新增变量：

```bash
SSH_X11=${MY_SSH_X11:-0}

SSH_OPTS=(-o StrictHostKeyChecking=accept-new -p ${PORT})
if [ "${SSH_X11}" = "1" ]; then
    SSH_OPTS=(-X "${SSH_OPTS[@]}")
fi
```

SSH 连接改为：

```bash
if command -v sshpass >/dev/null 2>&1; then
    sshpass -p "${MY_PWD:-1}" ssh "${SSH_OPTS[@]}" ${USER}@${HOST} "$@"
else
    ssh "${SSH_OPTS[@]}" ${USER}@${HOST} "$@"
fi
```

这样默认执行：

```bash
./hilbert-shell.sh
```

不会再开启 X11 转发，也不会触发 `.Xauthority` 写入。

如果确实需要 X11 图形转发，可以临时执行：

```bash
MY_SSH_X11=1 ./hilbert-shell.sh
```

### 14.5 验证

执行：

```bash
./hilbert-shell.sh 'echo LOGIN_OK && whoami && pwd'
```

输入密码 `1` 后，结果：

```text
LOGIN_OK
hilbert
/home/hilbert
```

没有再出现：

```text
/usr/bin/xauth: timeout in locking authority file /home/hilbert/.Xauthority
```

说明修复生效。

## 15. 2026-06-14 重新制作 rk3588-dev:1.1 并加入 SDK 兼容工具

### 15.1 修改 Dockerfile

本次在 `build/Dockerfile` 的 Build Essentials 后增加 SDK 兼容工具安装层：

```dockerfile
# =============================
# SDK Extra Compatibility Tools
# =============================
# Ubuntu 22.04 does not provide expect-dev; tcl-expect-dev is the available
# development package for Expect/Tcl integration.
RUN apt-get install -y \
    python2 \
    python-is-python3 \
    libgmp-dev \
    libmpc-dev \
    gettext \
    expect \
    tcl-expect-dev \
    bsdmainutils
```

说明：Ubuntu 22.04 软件源中没有 `expect-dev` 包，检查后使用可用的 `tcl-expect-dev` 作为 Expect/Tcl 开发包替代。

### 15.2 清理旧容器、网络和旧镜像

先停止并删除旧容器、Compose 网络：

```bash
cd /work/ubuntu22.04
docker compose down --remove-orphans
```

再删除旧镜像：

```bash
docker rmi rk3588-dev:1.1 || true
```

确认旧镜像已经清理：

```bash
docker images | grep -E '^(rk3588-dev|REPOSITORY)' || true
```

### 15.3 无缓存重新构建镜像

执行：

```bash
docker compose build --no-cache rk3588-dev
```

构建结果：

```text
Image rk3588-dev:1.1 Built
```

本次完整无缓存构建耗时较长，主要慢在 Ubuntu 源下载大型依赖包，例如 `libllvm14`、`valgrind`、多媒体库和 OpenJDK 相关包。

### 15.4 启动新容器

构建完成后启动：

```bash
docker compose up -d rk3588-dev
```

检查状态：

```bash
docker compose ps
```

结果：

```text
NAME         IMAGE            COMMAND                  SERVICE      STATUS          PORTS
rk3588-dev   rk3588-dev:1.1   "/usr/sbin/sshd -D -e"   rk3588-dev   Up              0.0.0.0:8022->22/tcp
```

### 15.5 验证新增工具

执行：

```bash
docker exec rk3588-dev sh -lc 'python2 --version && python --version && expect -v && dpkg -s libgmp-dev libmpc-dev gettext expect tcl-expect-dev bsdmainutils python-is-python3 >/dev/null && echo EXTRA_TOOLS_OK'
```

验证结果：

```text
Python 2.7.18
Python 3.10.12
expect version 5.45.4
EXTRA_TOOLS_OK
```

说明新镜像 `rk3588-dev:1.1` 已包含：`python2`、`python-is-python3`、`libgmp-dev`、`libmpc-dev`、`gettext`、`expect`、`tcl-expect-dev`、`bsdmainutils`。

### 15.6 重新建容器后的 SSH host key 处理和脚本登录验证

重新构建并重建容器后，容器 SSH host key 会变化。如果执行 `./hilbert-shell.sh` 出现：

```text
WARNING: REMOTE HOST IDENTIFICATION HAS CHANGED!
Host key for [127.0.0.1]:8022 has changed
```

删除宿主机旧记录：

```bash
ssh-keygen -f '/home/hilbert/.ssh/known_hosts' -R '[127.0.0.1]:8022'
```

然后重新执行脚本：

```bash
./hilbert-shell.sh 'echo LOGIN_OK && whoami && pwd && test -d /work/project && echo PROJECT_MOUNT_OK'
```

第一次连接会自动写入新的 host key，并提示输入密码 `1`。验证结果：

```text
LOGIN_OK
hilbert
/home/hilbert
PROJECT_MOUNT_OK
```

说明 `hilbert-shell.sh` 可以进入新容器，且宿主机 `/work/workspace` 到容器 `/work/project` 的挂载存在。
