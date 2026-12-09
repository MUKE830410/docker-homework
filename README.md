\# docker-homework

\## 项目说明

本项目为 Docker 课程作业，包含静态网页 index.html，使用 Nginx 作为基础镜像，通过 Docker 容器部署网页服务。实现将本地网页打包进 Docker 镜像，启动容器后在浏览器访问查看页面。



\## 环境要求

1\. 安装 Docker Desktop，Docker 服务正常启动

2\. 项目文件：index.html、Dockerfile、README.md



\## 运行方式

1\. 打开终端，切换到项目所在文件夹

2\. 构建 Docker 镜像

```bash

docker build -t my-web .



