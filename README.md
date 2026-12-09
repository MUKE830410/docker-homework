\# docker-homework

\## 项目说明

本项目为 Docker 课程作业，包含静态网页 index.html，使用 Nginx 作为基础镜像，通过 Docker 容器部署网页服务。实现将本地网页打包进 Docker 镜像，启动容器后在浏览器访问查看页面。



\## 环境要求

1\. 安装 Docker Desktop，Docker 服务正常启动

2\. 项目文件：index.html、Dockerfile、README.md



\## 运行方式

1\. 打开终端，切换到项目所在文件夹

2\. 构建 Docker 镜像


#任务三

1. Dockerfile 需要哪些指令？每行作用
• FROM：指定基础镜像，相当于搭建底层运行环境，所有构建以此镜像为起点。​
• COPY：将宿主机本地的网页文件/目录复制到容器内部，把我们的页面放进镜像。​
• EXPOSE：声明容器内程序监听的端口，只是文档说明，不会自动完成端口发布。​
• ENV：设置环境变量，构建阶段和运行容器内都可读取，用来配置参数。​
• CMD：容器启动时执行的主命令，这里前台运行 nginx，保证容器不退出。
（也可使用  ADD 、 WORKDIR  等，不是必须）
2. 为什么选 nginx 做基础镜像？页面放哪？
• 原因：nginx 是高性能 web 服务器，可直接提供静态网页访问；镜像成熟、部署简单，不用自己搭建复杂 web 环境。​
• 存放目录： /usr/share/nginx/html （nginx 默认静态资源目录），把页面放这里才能被 nginx 对外提供访问。
3. EXPOSE 声明端口 和运行端口映射区别

- EXPOSE：只是文档说明，告诉大家容器内程序要监听哪个端口；不会真正把端口发布到宿主机，不自动对外打开端口；写在 Dockerfile 里； -P  可以自动把所有  EXPOSE  端口映射到宿主机高位端口 。
​
- 运行时端口映射（-p）：真正建立宿主机端口 ↔ 容器内端口的绑定，让外部能访问；在  docker run  指定；是实际发布端口的操作 。

一句话： EXPOSE  只是“写个备注”，端口映射才是真正打通网络。

4. 修改页面为啥要重建镜像？只重启容器行吗？

镜像本质是构建时的只读快照。

- 重启容器只是把已有的镜像再跑起来，不会自动把宿主机新改的页面文件塞进去；除非用了数据卷挂载。
​
- 如果代码/页面是在  COPY / ADD  进镜像里的，修改源码后必须重新  build  生成新镜像，再启动新容器才生效。
​
- 直接进容器内改文件不推荐：容器销毁重建改动就丢了，不利于版本管理分发。

5. Dockerfile 的 ENV

- 是什么：设置环境变量；构建阶段后面指令、运行出来的容器里都能拿到，持久保存在镜像中 。
​
- 指定方式：

 
​

- 什么时候需要：配置应用运行参数、默认端口、模式（开发/生产）、路径、时区等；给程序读取配置用。

#任务四

- nginx:1.27-alpine  vs  nginx:latest 
​
- latest ：不锁定版本，默认拉最新，版本会变，生产不稳定；
​
- 1.27-alpine ：锁定 nginx 版本 1.27，基于 Alpine，体积更小。
​
- 后缀含义
​
- alpine ：基于 Alpine Linux，精简、包小；
​
- slim ：基于 Debian，砍掉很多冗余组件，比完整版小，但一般比 alpine 大；
​
- bookworm ：Debian 代号（书虫），代表基于 Debian bookworm 发行版 。
​
- library/nginx  vs  bitnami/nginx 
​
- library/nginx ：官方镜像（docker-library），标准；
​
- bitnami/nginx ：第三方打包，预装一些模块、配置，更偏向开箱即用，由 Bitnami 维护。

任务五（简述思路）

## 1. docker-compose 是什么？比手动起容器好在哪

Compose 是 Docker 官方的多容器编排工具：用一个 YAML 文件声明所有服务、网络、卷、环境变量，然后用 `docker compose up -d` 一次性把整套环境建起来，`docker compose down` 一次性拆掉。

相比手敲一堆 `docker run -p ... -v ... -e ... --network ...`：

- **一条命令起整套**，不用背参数、不用记住启动顺序和 IP，换台机器 `git clone` 后直接 `up` 就能复现
- **配置即代码**，YAML 进版本库，改动可追溯，团队协作不会 “你那边能跑我这边不能”
- **自动建专用网络**，服务名即域名，容器间可以直接用名字互访，不用 `--link` 或手查 IP
- **统一生命周期**，`up / down / stop / start / logs / ps / exec` 都以 “项目” 为单位操作，不会漏删
- 能声明 `depends_on` 控顺序、`volumes` 持久化、`env_file` 注入配置、`healthcheck` 探活

手动起单容器没有 “项目” 这个概念，多容器之间的网络、顺序、端口、清理全靠人肉维护，容器一重建 IP 变了配置就得跟着改，很容易漂移。

## 2. 怎么定义两个服务？哪个要发布端口

`services:` 下面平级写 `web` 和 `proxy` 即可。**只有 proxy 需要 `ports`**，因为它是唯一对外的入口。

```
services:
  web:
    image: nginx:1.27-alpine
    volumes:
      - ./html:/usr/share/nginx/html:ro

  proxy:
    image: nginx:1.27-alpine
    ports:
      - "12345:80"
    volumes:
      - ./proxy.conf:/etc/nginx/conf.d/default.conf:ro
    depends_on:
      web:
        condition: service_healthy
```

这里 proxy 的 `12345:80` 表示宿主机 12345 → proxy 容器 80，浏览器访问 `http://localhost:12345`。

## 3. proxy 怎么用服务名访问 web？web 为什么不用发布端口

在 proxy 的 nginx 配置里写：

```
server {
    listen 80;
    location / {
        proxy_pass http://web:80;
    }
}
```

`web` 是 Compose 里的**服务名**，Docker 会把它解析成 web 容器的 IP，`:80` 是 nginx 在容器内监听的端口。完整链路是：

浏览器 → 宿主机 `localhost:12345` → proxy 容器 `80` → proxy 自己再发起一次 HTTP 请求到 `web:80` → web 返回 index.html → 原路返回。

**web 不需要发布端口**，因为 `ports` 的作用是把容器端口映射到**宿主机**端口，是给 “宿主机外部” 用的。而 proxy 访问 web 属于同一网络内的容器间通信，直接走容器 IP + 容器端口，不经过宿主机网络栈。web 不发布端口既少开一个对外入口（减小攻击面），也符合 “内部服务不对外暴露” 的最小暴露原则。

## 4. 默认在什么网络？服务名怎么解析成 IP

默认在 Compose 自动创建的**项目专属 bridge 网络**里，名字形如 `<项目名>_default`，项目名默认取 compose 文件所在目录名（可用 `-p` 参数或顶层 `name:` 指定）。`docker network ls` 能看到它，`docker network inspect xxx_default` 能看到两个容器都挂在上面。

解析靠 Docker 内置的 DNS：容器内 `/etc/resolv.conf` 指向 `127.0.0.11`，Docker daemon 会为每个服务名、容器名、网络别名注册 A 记录。所以容器里 `getent hosts web` 或 `nslookup web` 就能拿到 IP。

注意这是 Docker 自己实现的 DNS，不走宿主机 `/etc/hosts`，所以宿主机上 `ping web` 是不通的 —— 只在同一个自定义网络内部的容器之间有效。也正因为是 DNS 而不是写死 IP，web 容器重建后 IP 变了也不用改任何配置。

## 5. depends_on 能保证 web 准备好了吗

**不能。** 默认的 `depends_on` 只保证**启动顺序**：proxy 在 web 容器进入 started 状态之后才启动。但 “容器进程启动” 和 “服务真的能接收请求” 是两回事 ——nginx 主进程还要加载配置、绑定端口，这段窗口里连过去会被拒绝连接。

实际现象通常是：Docker 在容器加入网络时就注册了 DNS 记录，所以 proxy 里 `proxy_pass http://web` 一般能解析成功（不会报 host not found），但 web 还没监听 80，于是浏览器拿到 **502 Bad Gateway**。

想真正等到 “可用”，要给 web 加健康检查，再用长语法的 `condition`：

```
  web:
    image: nginx:1.27-alpine
    volumes:
      - ./html:/usr/share/nginx/html:ro
    healthcheck:
      test: ["CMD-SHELL", "wget -qO- http://localhost/ >/dev/null || exit 1"]
      interval: 5s
      timeout: 3s
      retries: 5
      start_period: 3s
```

`condition: service_healthy` 会让 Compose 等 web 的 healthcheck 变 healthy 之后才创建 proxy，这样第一个请求就不会 502。另外 nginx 作为代理本身有容错，配置里也可以加：

```
proxy_next_upstream error timeout http_502;
proxy_connect_timeout 3s;
```

不过这些只是兜底，**顺序问题应该用 healthcheck 解决，而不是靠重试掩盖**。

