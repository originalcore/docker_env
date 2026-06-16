# Docker 完整教程：从基础到 rk3588-dev 实战

本文是一套完整的 Docker 入门到实战教程，目标是让你理解 Docker 的核心概念、常用命令、镜像构建、容器运行、网络、数据挂载、Docker Compose，以及如何结合当前 `/work/ubuntu22.04` 项目构建并使用 `rk3588-dev:1.1` 开发环境。

当前实战项目路径：

```bash
/work/ubuntu22.04
```

当前实战镜像：

```text
rk3588-dev:1.1
```

当前实战容器：

```text
rk3588-dev
```

当前实战网络：

```text
rk3588-dev_developer
```

## 1. Docker 是什么

Docker 是一种容器化技术。它可以把应用、运行环境、系统依赖、工具链打包到一个镜像里，然后在不同机器上用一致的方式运行。

传统部署方式通常依赖宿主机环境：

```text
应用程序 -> 宿主机系统 -> 宿主机依赖库 -> 宿主机配置
```

Docker 部署方式把环境封装进镜像：

```text
应用程序 + 依赖库 + 工具链 + 系统配置 -> Docker 镜像 -> Docker 容器
```

这样做的好处：

- 环境一致：开发机、服务器、CI 可以使用同一套环境。
- 易于复制：镜像可以保存、分发、重新构建。
- 隔离性好：不同项目可以使用不同系统依赖，互不污染。
- 启动快：容器比完整虚拟机更轻量。
- 易管理：可以用统一命令启动、停止、查看日志、进入环境。

## 2. Docker 核心概念

### 2.1 镜像 Image

镜像是一个只读模板，里面包含系统环境、软件包、工具链、配置文件等。

例如：

```text
ubuntu:22.04
rk3588-dev:1.1
nginx:latest
mysql:8
```

查看本机镜像：

```bash
docker images
```

### 2.2 容器 Container

容器是镜像运行后的实例。

镜像和容器的关系类似：

```text
镜像 = 类 / 模板
容器 = 实例 / 运行中的环境
```

一个镜像可以启动多个容器。

查看运行中的容器：

```bash
docker ps
```

查看所有容器，包括已停止的：

```bash
docker ps -a
```

### 2.3 Dockerfile

Dockerfile 是构建镜像的脚本文件，描述镜像从哪里来、安装哪些软件、设置哪些环境变量、启动什么服务。

本项目 Dockerfile：

```bash
/work/ubuntu22.04/build/Dockerfile
```

### 2.4 Docker Compose

Docker Compose 用 `docker-compose.yml` 管理一个或多个容器，包括构建镜像、端口映射、目录挂载、网络、环境变量、重启策略等。

本项目 Compose 文件：

```bash
/work/ubuntu22.04/docker-compose.yml
```

启动服务：

```bash
docker compose up -d
```

停止并删除服务：

```bash
docker compose down
```

## 3. Docker 安装检查

查看 Docker 是否可用：

```bash
docker version
```

查看 Docker 服务状态：

```bash
systemctl status docker
```

查看 Docker Compose 是否可用：

```bash
docker compose version
```

如果当前用户没有 Docker 权限，可能会看到：

```text
permission denied while trying to connect to the docker API
```

常见处理方式是把当前用户加入 `docker` 组：

```bash
sudo usermod -aG docker $USER
```

然后重新登录系统。

## 4. Docker 常用命令

### 4.1 镜像命令

查看镜像：

```bash
docker images
```

拉取镜像：

```bash
docker pull ubuntu:22.04
```

删除镜像：

```bash
docker rmi ubuntu:22.04
```

按名字过滤镜像：

```bash
docker images | grep rk3588-dev
```

查看镜像详细信息：

```bash
docker inspect rk3588-dev:1.1
```

### 4.2 容器命令

查看运行中的容器：

```bash
docker ps
```

查看全部容器：

```bash
docker ps -a
```

启动容器：

```bash
docker start rk3588-dev
```

停止容器：

```bash
docker stop rk3588-dev
```

重启容器：

```bash
docker restart rk3588-dev
```

删除容器：

```bash
docker rm rk3588-dev
```

查看容器日志：

```bash
docker logs rk3588-dev
```

持续查看日志：

```bash
docker logs -f rk3588-dev
```

进入容器：

```bash
docker exec -it rk3588-dev bash
```

在容器内执行命令：

```bash
docker exec rk3588-dev whoami
```

查看容器详细配置：

```bash
docker inspect rk3588-dev
```

## 5. Dockerfile 基础

一个简单 Dockerfile 示例：

```dockerfile
FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y \
    vim \
    git \
    curl

WORKDIR /workspace

CMD ["bash"]
```

常见指令说明：

| 指令 | 作用 |
| --- | --- |
| `FROM` | 指定基础镜像 |
| `RUN` | 构建镜像时执行命令 |
| `ARG` | 构建参数，只在 build 阶段使用 |
| `ENV` | 环境变量，容器运行时也存在 |
| `WORKDIR` | 设置工作目录 |
| `COPY` | 从宿主机构建上下文复制文件到镜像 |
| `ADD` | 类似 COPY，额外支持自动解压等能力 |
| `EXPOSE` | 声明容器内部端口 |
| `CMD` | 容器默认启动命令 |
| `ENTRYPOINT` | 容器入口命令 |

## 6. 构建镜像

### 6.1 使用 docker build 构建

进入项目目录：

```bash
cd /work/ubuntu22.04
```

使用 Dockerfile 构建镜像：

```bash
docker build -t rk3588-dev:1.1 ./build
```

带构建参数：

```bash
docker build \
  -t rk3588-dev:1.1 \
  --build-arg USERNAME=hilbert \
  --build-arg PASSWORD=1 \
  --build-arg TZ=Asia/Shanghai \
  ./build
```

参数说明：

- `-t rk3588-dev:1.1`：设置镜像名和版本。
- `--build-arg USERNAME=hilbert`：传入 Dockerfile 中的 `ARG USERNAME`。
- `--build-arg PASSWORD=1`：传入 Dockerfile 中的 `ARG PASSWORD`。
- `--build-arg TZ=Asia/Shanghai`：设置时区。
- `./build`：构建上下文，Dockerfile 位于该目录下。

### 6.2 使用 docker compose build 构建

本项目推荐使用 Compose 构建：

```bash
cd /work/ubuntu22.04
docker compose build rk3588-dev
```

因为 Compose 会自动读取 `.env` 和 `docker-compose.yml`。

## 7. 运行容器

### 7.1 使用 docker run 运行

简单运行：

```bash
docker run -it --name test-ubuntu ubuntu:22.04 bash
```

后台运行：

```bash
docker run -d --name test-ubuntu ubuntu:22.04 sleep infinity
```

端口映射：

```bash
docker run -d -p 8022:22 --name rk3588-dev rk3588-dev:1.1
```

目录挂载：

```bash
docker run -it \
  -v /work/ubuntu22.04/sdk:/workspace/sdk \
  -v /work/ubuntu22.04/user_home:/home/hilbert \
  rk3588-dev:1.1 \
  bash
```

### 7.2 使用 Docker Compose 运行

本项目推荐：

```bash
cd /work/ubuntu22.04
docker compose up -d rk3588-dev
```

查看状态：

```bash
docker compose ps
```

进入容器：

```bash
./hilbert-shell.sh
```

## 8. Docker 网络

Docker 常见网络类型：

| 网络类型 | 说明 |
| --- | --- |
| `bridge` | 默认网络模式，容器在 Docker 虚拟网桥中通信 |
| `host` | 容器直接使用宿主机网络 |
| `none` | 容器没有网络 |
| 自定义 bridge | 推荐用于项目，便于服务互通和隔离 |

查看网络：

```bash
docker network ls
```

查看网络详情：

```bash
docker network inspect bridge
```

创建自定义 bridge 网络：

```bash
docker network create developer
```

删除网络：

```bash
docker network rm developer
```

### 8.1 本项目网络

本项目 Compose 网络配置：

```yaml
networks:
  developer:
    driver: bridge
```

`.env` 中设置：

```env
COMPOSE_PROJECT_NAME=rk3588-dev
```

最终网络名：

```text
rk3588-dev_developer
```

当前网络详情：

```text
Driver: bridge
Subnet: 172.18.0.0/16
Gateway: 172.18.0.1
Container IP: 172.18.0.2/16
```

查看：

```bash
docker network inspect rk3588-dev_developer
```


## 9. Docker 网络配置详解

上一章介绍了 Docker 网络的基本类型，本章补充网络配置的完整实践，包括默认 bridge、自定义 bridge、指定子网、固定 IP、host 网络、none 网络、Compose 网络配置，以及常用排查命令。

### 9.1 查看当前 Docker 网络

查看所有 Docker 网络：

```bash
docker network ls
```

常见输出：

```text
NETWORK ID     NAME                   DRIVER    SCOPE
0525325692e2   bridge                 bridge    local
3e10a4f8a05d   host                   host      local
d4bb64d01086   none                   null      local
7d830af70a3f   rk3588-dev_developer   bridge    local
```

说明：

- `bridge`：Docker 默认 bridge 网络。
- `host`：容器直接使用宿主机网络。
- `none`：容器没有网络。
- `rk3588-dev_developer`：当前项目由 Docker Compose 创建的自定义 bridge 网络。

查看某个网络详情：

```bash
docker network inspect rk3588-dev_developer
```

重点关注字段：

```text
Driver: bridge
Subnet: 172.18.0.0/16
Gateway: 172.18.0.1
Container: rk3588-dev
IPv4Address: 172.18.0.2/16
```

### 9.2 默认 bridge 网络

如果 `docker run` 不指定网络，容器默认加入 Docker 的 `bridge` 网络。

示例：

```bash
docker run -d --name test-nginx nginx
```

查看容器 IP：

```bash
docker inspect test-nginx --format '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}'
```

默认 bridge 的特点：

- Docker 自动分配 IP。
- 容器可以通过 IP 通信。
- 默认 bridge 上容器之间不适合直接依赖容器名互相访问。
- 项目中更推荐使用自定义 bridge 网络。

### 9.3 自定义 bridge 网络

创建网络：

```bash
docker network create developer
```

启动容器并加入该网络：

```bash
docker run -d \
  --name app1 \
  --network developer \
  nginx
```

再启动一个容器：

```bash
docker run -it --rm \
  --name app2 \
  --network developer \
  ubuntu:22.04 bash
```

在 `app2` 容器内可以用容器名访问 `app1`：

```bash
ping app1
```

自定义 bridge 的优点：

- 容器之间可以通过容器名解析。
- 网络隔离更清晰。
- 适合一个项目一张网络。
- Compose 默认也是按项目创建自定义 bridge 网络。

### 9.4 创建指定子网的网络

如果希望固定 Docker 网络的网段，可以创建时指定 `--subnet` 和 `--gateway`。

示例：

```bash
docker network create \
  --driver bridge \
  --subnet 172.30.0.0/16 \
  --gateway 172.30.0.1 \
  rk3588-net
```

查看：

```bash
docker network inspect rk3588-net
```

启动容器加入该网络：

```bash
docker run -d \
  --name rk-test \
  --network rk3588-net \
  nginx
```

查看容器 IP：

```bash
docker inspect rk-test --format '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}'
```

注意：

- 子网不要和宿主机局域网冲突。
- 子网不要和其他 Docker 网络冲突。
- 例如宿主机在 `192.168.2.0/24`，Docker 网络就不要设置成同一网段。

### 9.5 给容器指定固定 IP

固定 IP 需要在自定义网络中使用，并且该网络必须有明确子网。

创建网络：

```bash
docker network create \
  --driver bridge \
  --subnet 172.30.0.0/16 \
  --gateway 172.30.0.1 \
  rk3588-net
```

启动容器时指定 IP：

```bash
docker run -d \
  --name rk-fixed \
  --network rk3588-net \
  --ip 172.30.0.10 \
  nginx
```

查看：

```bash
docker inspect rk-fixed --format '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}'
```

预期：

```text
172.30.0.10
```

固定 IP 适合：

- 老系统只能配置 IP，不能配置域名。
- 调试时需要稳定地址。
- 多容器之间需要固定网络拓扑。

一般项目内部通信更推荐使用容器名或服务名，而不是固定 IP。

### 9.6 Docker Compose 中配置网络

最简单的 Compose 自定义 bridge 网络：

```yaml
services:
  app:
    image: nginx
    networks:
      - developer

networks:
  developer:
    driver: bridge
```

如果 `.env` 中有：

```env
COMPOSE_PROJECT_NAME=rk3588-dev
```

最终网络名通常是：

```text
rk3588-dev_developer
```

这是 Compose 的命名规则：

```text
<project>_<network>
```

### 9.7 Compose 中指定子网和网关

如果希望 Compose 创建固定网段，可以这样写：

```yaml
services:
  rk3588-dev:
    image: rk3588-dev:1.1
    networks:
      developer:
        ipv4_address: 172.30.0.10

networks:
  developer:
    driver: bridge
    ipam:
      driver: default
      config:
        - subnet: 172.30.0.0/16
          gateway: 172.30.0.1
```

说明：

- `ipam` 用于配置 IP 地址管理。
- `subnet` 指定网络段。
- `gateway` 指定网关。
- `ipv4_address` 给服务指定固定 IP。

如果不需要固定 IP，可以省略 `ipv4_address`：

```yaml
services:
  rk3588-dev:
    image: rk3588-dev:1.1
    networks:
      - developer

networks:
  developer:
    driver: bridge
    ipam:
      driver: default
      config:
        - subnet: 172.30.0.0/16
          gateway: 172.30.0.1
```

### 9.8 当前项目的网络配置

当前项目使用的网络配置是：

```yaml
services:
  rk3588-dev:
    networks:
      - developer

networks:
  developer:
    driver: bridge
```

当前 `.env` 中：

```env
COMPOSE_PROJECT_NAME=rk3588-dev
```

所以实际 Docker 网络名是：

```text
rk3588-dev_developer
```

当前 Docker 自动分配的网络：

```text
Subnet: 172.18.0.0/16
Gateway: 172.18.0.1
Container IP: 172.18.0.2/16
```

如果希望当前项目固定为 `172.18.0.0/16`，可以把 `docker-compose.yml` 的网络部分改成：

```yaml
networks:
  developer:
    driver: bridge
    ipam:
      driver: default
      config:
        - subnet: 172.18.0.0/16
          gateway: 172.18.0.1
```

如果还希望容器固定 IP，可以把服务网络部分改成：

```yaml
services:
  rk3588-dev:
    networks:
      developer:
        ipv4_address: 172.18.0.2

networks:
  developer:
    driver: bridge
    ipam:
      driver: default
      config:
        - subnet: 172.18.0.0/16
          gateway: 172.18.0.1
```

应用修改：

```bash
cd /work/ubuntu22.04
docker compose down
docker compose up -d rk3588-dev
```

注意：`docker compose down` 会删除当前 compose 创建的网络，然后 `up -d` 会按新配置重新创建。

### 9.9 host 网络模式

host 网络模式表示容器直接使用宿主机网络栈。

示例：

```bash
docker run --rm -it --network host ubuntu:22.04 bash
```

特点：

- 容器没有独立 IP。
- 容器监听端口就是宿主机端口。
- 不需要 `-p` 端口映射。
- 网络隔离弱。
- Linux 上常用，Docker Desktop 上行为可能不同。

适合场景：

- 对网络性能敏感。
- 需要直接访问宿主机网络服务。
- 某些底层网络调试。

Compose 示例：

```yaml
services:
  app:
    image: nginx
    network_mode: host
```

使用 `network_mode: host` 后，不能再配置 `ports`，因为端口映射已经没有意义。

### 9.10 none 网络模式

none 网络模式表示容器没有网络设备，通常只有 loopback。

示例：

```bash
docker run --rm -it --network none ubuntu:22.04 bash
```

适合场景：

- 完全离线任务。
- 安全隔离实验。
- 不希望容器访问任何网络。

Compose 示例：

```yaml
services:
  app:
    image: ubuntu:22.04
    network_mode: none
```

### 9.11 容器访问宿主机

在 Linux Docker 中，容器访问宿主机通常可以通过 Docker bridge 网关地址。

例如当前项目：

```text
Gateway: 172.18.0.1
```

容器内访问宿主机服务可以尝试：

```bash
ping 172.18.0.1
```

如果宿主机服务监听在 `127.0.0.1`，容器通常访问不到，因为容器里的 `127.0.0.1` 是容器自己。宿主机服务需要监听：

```text
0.0.0.0
```

或者监听 Docker 网关对应的宿主机网卡地址。

有些 Docker 版本支持：

```text
host.docker.internal
```

Linux 上如果不可用，可以在 Compose 中添加：

```yaml
extra_hosts:
  - "host.docker.internal:host-gateway"
```

示例：

```yaml
services:
  rk3588-dev:
    extra_hosts:
      - "host.docker.internal:host-gateway"
```

然后容器内访问：

```bash
ping host.docker.internal
```

### 9.12 宿主机访问容器

宿主机访问容器通常通过端口映射。

当前项目：

```yaml
ports:
  - "8022:22"
```

宿主机访问容器 SSH：

```bash
ssh -p 8022 hilbert@127.0.0.1
```

也可以访问容器 IP：

```bash
ssh hilbert@172.18.0.2
```

但更推荐使用端口映射，因为容器 IP 可能在重建后变化。

### 9.13 容器之间互相访问

在同一个自定义 bridge 网络中，容器可以通过服务名或容器名互相访问。

Compose 示例：

```yaml
services:
  web:
    image: nginx
    networks:
      - developer

  app:
    image: ubuntu:22.04
    command: sleep infinity
    networks:
      - developer

networks:
  developer:
    driver: bridge
```

在 `app` 容器中访问 `web`：

```bash
ping web
curl http://web
```

这里的 `web` 是 Compose 服务名，Docker 内置 DNS 会自动解析。

### 9.14 常用网络排查命令

查看 Docker 网络：

```bash
docker network ls
```

查看网络详情：

```bash
docker network inspect rk3588-dev_developer
```

查看容器 IP：

```bash
docker inspect rk3588-dev --format '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}'
```

查看容器加入了哪些网络：

```bash
docker inspect rk3588-dev --format '{{json .NetworkSettings.Networks}}'
```

查看端口映射：

```bash
docker port rk3588-dev
```

查看容器内网卡：

```bash
docker exec -it rk3588-dev ip addr
```

查看容器内路由：

```bash
docker exec -it rk3588-dev ip route
```

测试 DNS：

```bash
docker exec -it rk3588-dev getent hosts rk3588-dev
```

测试外网：

```bash
docker exec -it rk3588-dev ping -c 3 8.8.8.8
```

测试域名解析：

```bash
docker exec -it rk3588-dev ping -c 3 ubuntu.com
```

### 9.15 常见网络问题

#### 端口能在容器里访问，宿主机访问不了

检查是否配置端口映射：

```bash
docker port rk3588-dev
```

检查 Compose：

```yaml
ports:
  - "8022:22"
```

检查容器是否真的监听端口：

```bash
docker exec -it rk3588-dev ss -lntp
```

#### 容器无法访问宿主机 127.0.0.1

容器里的 `127.0.0.1` 是容器自己，不是宿主机。

解决方式：

- 使用 Docker 网关地址，例如 `172.18.0.1`。
- 使用 `host.docker.internal`。
- 让宿主机服务监听 `0.0.0.0`。

#### 容器无法解析域名

检查 DNS：

```bash
docker exec -it rk3588-dev cat /etc/resolv.conf
```

测试：

```bash
docker exec -it rk3588-dev getent hosts ubuntu.com
```

如果 DNS 有问题，可以在 Compose 中指定：

```yaml
services:
  rk3588-dev:
    dns:
      - 8.8.8.8
      - 114.114.114.114
```

#### Docker 子网和局域网冲突

如果 Docker 网络和宿主机局域网冲突，可能导致访问异常。

例如宿主机局域网是：

```text
192.168.2.0/24
```

就不要把 Docker 网络配置成同一个网段。

建议使用：

```text
172.18.0.0/16
172.30.0.0/16
10.10.0.0/16
```

修改 Compose 网络后重建：

```bash
docker compose down
docker compose up -d rk3588-dev
```

## 10. 端口映射

容器内服务默认只能在容器内部访问。要从宿主机访问，需要端口映射。

格式：

```text
宿主机端口:容器端口
```

例如：

```yaml
ports:
  - "8022:22"
```

表示：

```text
宿主机 8022 -> 容器 22
```

SSH 连接：

```bash
ssh -p 8022 hilbert@127.0.0.1
```

本项目中端口由 `.env` 控制：

```env
MY_PORT=8022
```

Compose 中引用：

```yaml
ports:
  - "${MY_PORT:-8022}:22"
```

## 11. 数据卷和目录挂载

容器内部文件默认随容器生命周期变化。删除容器后，容器内部新增的数据可能丢失。

因此重要数据需要挂载到宿主机。

### 10.1 bind mount

格式：

```text
宿主机路径:容器路径
```

示例：

```yaml
volumes:
  - ./sdk:/workspace/sdk
  - ./user_home:/home/hilbert
```

表示：

```text
/work/ubuntu22.04/sdk       -> /workspace/sdk
/work/ubuntu22.04/user_home -> /home/hilbert
```

### 10.2 本项目挂载

当前挂载：

```yaml
volumes:
  - ./sdk:/workspace/sdk
  - ./user_home:/home/hilbert
  - /dev:/dev
  - /sys:/sys
  - /run/udev:/run/udev
  - /etc/localtime:/etc/localtime:ro
```

说明：

- `./sdk:/workspace/sdk`：SDK 代码和工具目录。
- `./user_home:/home/hilbert`：容器用户 home 持久化。
- `/dev:/dev`：访问宿主机设备节点。
- `/sys:/sys`：访问宿主机系统设备信息。
- `/run/udev:/run/udev`：访问 udev 设备事件和信息。
- `/etc/localtime:/etc/localtime:ro`：同步宿主机时间配置，只读挂载。

## 12. 环境变量和 .env

Docker Compose 会自动读取当前目录下的 `.env` 文件。

本项目 `.env`：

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

Compose 中引用变量：

```yaml
image: rk3588-dev:${MY_IMAGE_VERSION:-1.1}
ports:
  - "${MY_PORT:-8022}:22"
```

`${VAR:-default}` 含义：

```text
如果 VAR 存在，使用 VAR 的值；否则使用 default。
```

例如：

```yaml
${MY_PORT:-8022}
```

如果 `.env` 里有 `MY_PORT=8023`，就使用 `8023`；否则使用 `8022`。

## 13. Docker Compose 完整说明

本项目 `docker-compose.yml`：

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

字段说明：

| 字段 | 说明 |
| --- | --- |
| `services` | 定义服务，一个服务通常对应一个容器 |
| `rk3588-dev` | 服务名 |
| `build.context` | Dockerfile 构建上下文 |
| `build.args` | 传递给 Dockerfile 的构建参数 |
| `image` | 构建或运行使用的镜像名 |
| `container_name` | 固定容器名 |
| `privileged` | 开启特权模式 |
| `restart` | 容器重启策略 |
| `ports` | 端口映射 |
| `volumes` | 目录挂载 |
| `environment` | 容器环境变量 |
| `tty` | 分配伪终端 |
| `stdin_open` | 保持标准输入打开 |
| `networks` | 加入指定网络 |

## 14. restart 重启策略

常见策略：

| 策略 | 含义 |
| --- | --- |
| `no` | 不自动重启 |
| `always` | 总是自动重启 |
| `on-failure` | 失败退出时重启 |
| `unless-stopped` | 自动重启，除非被手动停止 |

本项目使用：

```yaml
restart: unless-stopped
```

含义：

- 宿主机重启后，Docker 服务启动时会尝试恢复容器。
- 如果执行过 `docker stop rk3588-dev`，Docker 会记住手动停止状态。
- 如果执行过 `docker compose down`，容器已删除，不会自动恢复。

检查策略：

```bash
docker inspect rk3588-dev --format '{{.HostConfig.RestartPolicy.Name}}'
```

预期：

```text
unless-stopped
```

## 15. SSH 进入容器

本项目镜像内启动 `sshd`：

```dockerfile
CMD ["/usr/sbin/sshd", "-D", "-e"]
```

容器内部 SSH 端口是 `22`，宿主机映射端口是 `8022`。

手动 SSH：

```bash
ssh -p 8022 hilbert@127.0.0.1
```

密码：

```text
1
```

项目提供脚本：

```bash
./hilbert-shell.sh
```

执行命令：

```bash
./hilbert-shell.sh 'hostname && pwd && whoami'
```

已验证输出：

```text
e5b59bc3d42a
/home/hilbert
hilbert
```

## 16. hilbert-shell.sh 说明

脚本用途：

- 自动读取 `.env`。
- 检查 SSH 端口是否可达。
- 使用 SSH 登录容器。
- 支持传入命令在容器内执行。
- 如果宿主机安装了 `sshpass`，可自动输入密码。
- 如果没有 `sshpass`，退回普通 SSH，手动输入密码。

使用方式：

```bash
./hilbert-shell.sh
```

执行单条命令：

```bash
./hilbert-shell.sh 'pwd && whoami'
```

脚本核心逻辑：

```bash
USER=${MY_NAME:-hilbert}
HOST=${MY_HOST:-127.0.0.1}
PORT=${MY_PORT:-8022}

nc -z ${HOST} ${PORT} >/dev/null 2>&1

if command -v sshpass >/dev/null 2>&1; then
    sshpass -p "${MY_PWD:-1}" ssh -X -o StrictHostKeyChecking=accept-new -p ${PORT} ${USER}@${HOST} "$@"
else
    ssh -X -o StrictHostKeyChecking=accept-new -p ${PORT} ${USER}@${HOST} "$@"
fi
```

## 17. 本项目完整实战流程

### 16.1 进入目录

```bash
cd /work/ubuntu22.04
```

### 16.2 检查配置

```bash
docker compose config
```

重点检查：

```text
name: rk3588-dev
image: rk3588-dev:1.1
container_name: rk3588-dev
published: "8022"
network: rk3588-dev_developer
```

### 16.3 构建镜像

```bash
docker compose build rk3588-dev
```

成功标志：

```text
Image rk3588-dev:1.1 Built
```

### 16.4 启动容器

```bash
docker compose up -d rk3588-dev
```

### 16.5 查看容器

```bash
docker compose ps
```

预期：

```text
rk3588-dev   rk3588-dev:1.1   Up   0.0.0.0:8022->22/tcp
```

### 16.6 查看网络

```bash
docker network ls
docker network inspect rk3588-dev_developer
```

预期：

```text
Subnet: 172.18.0.0/16
Gateway: 172.18.0.1
Container IP: 172.18.0.2/16
```

### 16.7 测试进入容器

```bash
./hilbert-shell.sh 'hostname && pwd && whoami'
```

预期：

```text
/home/hilbert
hilbert
```

### 16.8 交互进入容器

```bash
./hilbert-shell.sh
```

如果提示密码：

```text
1
```

## 18. 常见问题

### 17.1 docker compose config 提示 DISPLAY 未设置

可能看到：

```text
WARN The "DISPLAY" variable is not set. Defaulting to a blank string.
```

这不是致命错误。表示宿主机当前没有设置图形界面显示变量。如果不使用 X11 图形程序，可以忽略。

如果需要 X11，可以在宿主机设置：

```bash
export DISPLAY=:0
```

具体值取决于宿主机图形环境。

### 17.2 SSH 连接失败

检查容器：

```bash
docker compose ps
```

检查端口：

```bash
nc -z 127.0.0.1 8022
```

检查日志：

```bash
docker logs rk3588-dev
```

重启容器：

```bash
docker restart rk3588-dev
```

### 17.3 端口被占用

修改 `.env`：

```env
MY_PORT=8023
```

重新创建容器：

```bash
docker compose down
docker compose up -d rk3588-dev
```

连接：

```bash
./hilbert-shell.sh
```

### 17.4 修改密码不生效

密码是在构建镜像时写入的。修改 `.env` 的 `MY_PWD` 后，需要重新构建并重建容器：

```bash
docker compose build rk3588-dev
docker compose up -d --force-recreate rk3588-dev
```

### 17.5 容器重启后文件丢失

确认文件是否写在挂载目录下：

```text
/workspace/sdk
/home/hilbert
```

这两个目录分别挂载到宿主机：

```text
/work/ubuntu22.04/sdk
/work/ubuntu22.04/user_home
```

如果文件写在未挂载目录，删除容器后可能丢失。

### 17.6 docker compose down 后容器没有自动恢复

`docker compose down` 会删除容器和网络。需要重新启动：

```bash
cd /work/ubuntu22.04
docker compose up -d rk3588-dev
```

## 19. 清理 Docker 资源

查看磁盘占用：

```bash
docker system df
```

删除已停止容器：

```bash
docker container prune
```

删除未使用镜像：

```bash
docker image prune
```

删除未使用网络：

```bash
docker network prune
```

删除全部未使用资源：

```bash
docker system prune
```

谨慎使用带 `-a` 的清理命令：

```bash
docker system prune -a
```

它会删除所有未被容器使用的镜像，可能导致后续需要重新下载或重新构建。

## 20. 推荐工作流

日常开发推荐流程：

```bash
cd /work/ubuntu22.04

docker compose up -d rk3588-dev
./hilbert-shell.sh
```

修改 Dockerfile 后：

```bash
docker compose build rk3588-dev
docker compose up -d --force-recreate rk3588-dev
```

修改 `.env` 中端口、镜像版本、密码后：

```bash
docker compose config
docker compose build rk3588-dev
docker compose up -d --force-recreate rk3588-dev
```

查看当前状态：

```bash
docker compose ps
docker network inspect rk3588-dev_developer
docker images | grep rk3588-dev
```

## 21. 当前项目最终状态

当前已经完成并验证的状态：

```text
项目目录: /work/ubuntu22.04
Dockerfile: /work/ubuntu22.04/build/Dockerfile
Compose 文件: /work/ubuntu22.04/docker-compose.yml
环境变量文件: /work/ubuntu22.04/.env
登录脚本: /work/ubuntu22.04/hilbert-shell.sh
镜像: rk3588-dev:1.1
容器: rk3588-dev
SSH 端口: 127.0.0.1:8022 -> container:22
Docker 网络: rk3588-dev_developer
网络类型: bridge
子网: 172.18.0.0/16
网关: 172.18.0.1
容器 IP: 172.18.0.2/16
登录用户: hilbert
登录密码: 1
重启策略: unless-stopped
```

最短使用命令：

```bash
cd /work/ubuntu22.04
docker compose up -d rk3588-dev
./hilbert-shell.sh
```

## 22. 操作记录：挂载 /work/workspace 到 /work/project

本次操作目标：

```text
宿主机目录 /work/workspace 映射到 Docker 容器目录 /work/project
```

### 22.1 确认宿主机目录

执行：

```bash
ls -ld /work/workspace
```

结果：

```text
drwxrwxr-x 2 hilbert hilbert 4096 Jun 13 19:27 /work/workspace
```

说明宿主机目录已经存在。

### 22.2 修改 docker-compose.yml

在 `services.rk3588-dev.volumes` 中加入：

```yaml
- /work/workspace:/work/project
```

当前相关配置为：

```yaml
volumes:
  - ./user_home:/home/hilbert
  - /work/workspace:/work/project

  - /dev:/dev
  - /sys:/sys
  - /run/udev:/run/udev

  - /etc/localtime:/etc/localtime:ro
```

含义：

```text
/work/workspace  ->  /work/project
```

宿主机 `/work/workspace` 中的文件，会在容器内 `/work/project` 中看到。容器内写入 `/work/project` 的文件，也会落到宿主机 `/work/workspace`。

### 22.3 检查 Compose 配置

执行：

```bash
docker compose config | sed -n '/volumes:/,/environment:/p'
```

确认输出中包含：

```text
source: /work/workspace
target: /work/project
```

### 22.4 重建容器使挂载生效

修改 bind mount 后，需要重建容器：

```bash
docker compose up -d --force-recreate rk3588-dev
```

本次结果：

```text
Container rk3588-dev Started
```

### 22.5 查看容器状态

执行：

```bash
docker compose ps
```

结果：

```text
NAME         IMAGE            COMMAND                  SERVICE      STATUS   PORTS
rk3588-dev   rk3588-dev:1.1   "/usr/sbin/sshd -D -e"   rk3588-dev   Up       0.0.0.0:8022->22/tcp, [::]:8022->22/tcp
```

### 22.6 验证容器内挂载

执行：

```bash
docker exec rk3588-dev sh -lc 'ls -ld /work /work/project && mount | grep /work/project || true'
```

结果：

```text
drwxr-xr-x 3 root    root    4096 Jun 13 20:43 /work
drwxrwxr-x 2 hilbert hilbert 4096 Jun 13 19:27 /work/project
/dev/sdb1 on /work/project type ext4 (rw,relatime)
```

说明挂载已经生效。

### 22.7 使用方式

进入容器：

```bash
cd /work/ubuntu22.04
./hilbert-shell.sh
```

在容器内进入项目目录：

```bash
cd /work/project
```

或直接在容器中执行：

```bash
docker exec -it rk3588-dev bash
cd /work/project
```

## 23. 操作记录：修复 SSH 登录 xauth 超时

### 23.1 问题现象

通过脚本登录容器：

```bash
cd /work/ubuntu22.04
./hilbert-shell.sh
```

出现提示：

```text
/usr/bin/xauth:  timeout in locking authority file /home/hilbert/.Xauthority
```

同时可以看到 Ubuntu 登录欢迎信息：

```text
Welcome to Ubuntu 22.04.5 LTS
```

这说明 SSH 登录已经成功，报错来自 X11 转发阶段。

### 23.2 问题原因

原来的 `hilbert-shell.sh` 默认使用：

```bash
ssh -X
```

`-X` 表示启用 X11 forwarding。启用后，SSH 会调用 `xauth` 修改容器用户 home 下的文件：

```text
/home/hilbert/.Xauthority
```

当 `/home/hilbert` 权限不正确，或者 `.Xauthority` 锁文件异常，就会出现：

```text
xauth: timeout in locking authority file
```

本次检查命令：

```bash
docker exec rk3588-dev sh -lc 'id hilbert; ls -la /home/hilbert | sed -n "1,80p"; ls -la /home/hilbert/.Xauthority* 2>/dev/null || true'
```

发现 `/home/hilbert` 最初属于 `root:root`：

```text
drwxr-xr-x 2 root root 4096 Jun 13 14:21 /home/hilbert
```

### 23.3 修复 home 目录权限

从容器内使用 root 修复挂载目录属主：

```bash
docker exec rk3588-dev sh -lc 'chown -R hilbert:hilbert /home/hilbert && ls -ld /home/hilbert'
```

修复后：

```text
drwxr-xr-x 2 hilbert hilbert 4096 Jun 13 14:21 /home/hilbert
```

宿主机侧也确认：

```bash
ls -ld user_home
```

结果：

```text
drwxr-xr-x 2 hilbert hilbert 4096 Jun 13 14:21 user_home
```

### 23.4 修改 hilbert-shell.sh：默认关闭 X11

为了避免普通 shell 登录时触发 `.Xauthority`，脚本改为默认不启用 `ssh -X`。

新增配置：

```bash
SSH_X11=${MY_SSH_X11:-0}

SSH_OPTS=(-o StrictHostKeyChecking=accept-new -p ${PORT})
if [ "${SSH_X11}" = "1" ]; then
    SSH_OPTS=(-X "${SSH_OPTS[@]}")
fi
```

SSH 连接逻辑改为：

```bash
if command -v sshpass >/dev/null 2>&1; then
    sshpass -p "${MY_PWD:-1}" ssh "${SSH_OPTS[@]}" ${USER}@${HOST} "$@"
else
    ssh "${SSH_OPTS[@]}" ${USER}@${HOST} "$@"
fi
```

现在默认登录：

```bash
./hilbert-shell.sh
```

不再启用 X11。

需要 X11 图形转发时，显式开启：

```bash
MY_SSH_X11=1 ./hilbert-shell.sh
```

### 23.5 验证结果

执行：

```bash
./hilbert-shell.sh 'echo LOGIN_OK && whoami && pwd'
```

输入容器密码：

```text
1
```

输出：

```text
LOGIN_OK
hilbert
/home/hilbert
```

没有再出现：

```text
/usr/bin/xauth: timeout in locking authority file /home/hilbert/.Xauthority
```

说明修复完成。

## 12. 实战：重做 rk3588-dev:1.1 并加入 SDK 常用兼容工具

本节记录一次完整的镜像维护流程：修改 `build/Dockerfile`、清理旧容器和旧镜像、重新构建 `rk3588-dev:1.1`、启动容器并验证工具。

### 12.1 需要加入镜像的工具

目标工具列表：

```text
python2
python-is-python3
libgmp-dev
libmpc-dev
gettext
expect
expect-dev
bsdmainutils
```

Ubuntu 22.04 中没有 `expect-dev` 包，可以用 `tcl-expect-dev` 替代。它是 Expect/Tcl 集成相关的开发包。

### 12.2 修改 build/Dockerfile

在 `build/Dockerfile` 中靠近基础编译工具安装的位置加入：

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

这样这些工具会被打进镜像，而不是只安装在当前运行中的容器里。以后容器删除再重建，工具仍然存在。

### 12.3 清理旧容器、旧网络和旧镜像

进入工程目录：

```bash
cd /work/ubuntu22.04
```

停止并删除旧容器、Compose 网络：

```bash
docker compose down --remove-orphans
```

删除旧镜像：

```bash
docker rmi rk3588-dev:1.1 || true
```

查看镜像是否已清理：

```bash
docker images | grep -E '^(rk3588-dev|REPOSITORY)' || true
```

### 12.4 重新构建镜像

无缓存构建：

```bash
docker compose build --no-cache rk3588-dev
```

成功后会看到类似输出：

```text
Image rk3588-dev:1.1 Built
```

无缓存构建会重新下载所有 apt 和 pip 依赖。遇到 `libllvm`、`valgrind`、多媒体库、OpenJDK 这类大包时可能会很慢，只要进程还在刷新且没有报错，继续等待即可。

### 12.5 启动新容器

```bash
docker compose up -d rk3588-dev
```

查看容器状态：

```bash
docker compose ps
```

正常状态示例：

```text
NAME         IMAGE            COMMAND                  SERVICE      STATUS   PORTS
rk3588-dev   rk3588-dev:1.1   "/usr/sbin/sshd -D -e"   rk3588-dev   Up       0.0.0.0:8022->22/tcp
```

### 12.6 验证工具是否在新镜像中

进入运行中的容器检查：

```bash
docker exec rk3588-dev sh -lc 'python2 --version && python --version && expect -v && dpkg -s libgmp-dev libmpc-dev gettext expect tcl-expect-dev bsdmainutils python-is-python3 >/dev/null && echo EXTRA_TOOLS_OK'
```

通过时输出：

```text
Python 2.7.18
Python 3.10.12
expect version 5.45.4
EXTRA_TOOLS_OK
```

`python-is-python3` 的作用是让 `python` 命令指向 Python 3，所以验证中 `python --version` 显示 `Python 3.10.12` 是正常结果。
