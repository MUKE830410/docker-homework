\# docker-homework

\# Docker 课程作业

## 任务三：编写 Dockerfile，把页面跑起来
> 问题回答
1. **Dockerfile 指令说明**
   - `FROM`：指定基础镜像（这里用 nginx:1.27-alpine）
   - `COPY`：把本地的 index.html 复制到容器内 nginx 网页目录
   - `EXPOSE`：声明容器计划开放的端口（仅文档说明，不实际发布端口）
   - `CMD`：容器启动命令；本项目使用官方 nginx 镜像自带的启动命令，因此 Dockerfile 中没有重复编写。


2. **为什么选 nginx 作为基础镜像？页面放到哪个目录？**
   Nginx 是成熟的 Web 服务器，适合托管静态 html 页面，配置简单、性能好。
   静态页面放到容器 `/usr/share/nginx/html/`。

3. **EXPOSE 和运行时端口映射区别**
   - `EXPOSE`：只是标注这个容器打算使用哪个端口，属于文档说明，不会对外暴露端口。
   - 端口映射（`-p` 或者 compose 的 ports）：真正建立宿主机和容器端口转发，外部才能访问。

4. **修改页面为什么要重新构建镜像？只重启容器行不行？**
   如果页面是打包进镜像内部，修改本地 html 不会自动进镜像；重启容器还是旧镜像内容，所以要重新 build。
   补充：本作业通过 Dockerfile 的 `COPY` 把页面打入镜像；后续如果修改页面，需要重新构建镜像。


5. **ENV 是什么？怎么指定环境变量？什么时候用？**
   `ENV` 用来设置容器内环境变量。格式：`ENV 变量名=值`。
   适合把配置、地址、开关写进环境，方便在不修改代码/配置文件的情况下调整程序行为。

## 任务四：选择镜像仓库、命名空间和版本
1. **`nginx:1.27-alpine` 和 `nginx:latest` 区别；标签后缀含义**
   - `latest`：最新版标签，不固定版本，每次拉取可能拿到不一样的 nginx，不可复现。
   - `1.27-alpine`：固定 nginx 主版本 1.27，底层是 alpine 轻量 Linux，体积小。
   - `alpine`：基于 Alpine Linux，极小镜像；`slim`：Debian 精简版；`bookworm`：Debian 12 完整基础版本，体积更大、工具更多。

2. **`library/nginx` 和 `bitnami/nginx` 的区别**
   - `library/nginx`：Docker Hub 官方维护的官方 nginx 镜像，标准、通用。
   - `bitnami/nginx`：第三方厂商维护，预置更多配套工具、运行时配置，定制化更强，不是官方原版。
   本项目选用 `library/nginx:1.27-alpine`，官方稳定、体积小。

## 任务五：Compose 启动两个容器（web + proxy）
1. **docker compose 是什么？对比手动启动容器的好处**
   Compose 是用来定义和运行多容器 Docker 应用的工具，使用 yaml 文件描述多个服务。
   好处：一次性编排多个容器、统一管理启动停止、保存配置，不用写很长一串 `docker run` 命令，方便迁移复现环境。

2. **Compose 如何定义两个服务？哪个服务发布端口？**
   在 `services` 下分别写 `web`、`proxy` 两段配置。
   只有 `proxy`（反向代理）需要 `ports` 发布端口对外提供访问；web 作为后端内部服务不对外暴露。

3. **proxy 使用服务名访问 web，web 为什么不需要发布端口？**
   Compose 默认的桥接网络内，Docker 内置 DNS 可以把服务名 `web` 解析成容器 IP。
   web 和 proxy 在同一个内部网络，proxy 可以直接访问 web 的容器端口，不需要映射到宿主机。

4. **两个容器默认在哪个网络？服务名怎么解析成 IP？**
   默认加入项目自动创建的 bridge 桥接网络。Docker 自带 DNS 服务，在该网络内将服务名称解析为对应容器 IP。

5. **depends_on 能不能保证 web 已经准备好接收请求？**
   单纯 `depends_on` 只能保证容器启动顺序，不能保证程序就绪（比如 nginx 还没启动完成）。
   所以搭配 `condition: service_healthy` 健康检查，等待 web 健康通过之后，再启动 proxy。
