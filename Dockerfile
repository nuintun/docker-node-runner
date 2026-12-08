# NODE_VERSION，默认值为 alpine
ARG NODE_VERSION=alpine

# 使用指定的 Node 镜像版本进行构建
FROM node:${NODE_VERSION}

# HOST_TIMEZONE 默认值为 Asia/Shanghai
ARG HOST_TIMEZONE=Asia/Shanghai

# 配置环境变量
ENV TZ=${HOST_TIMEZONE} \
  NODE_ENV=production \
  PORT=8080

# 配置工作目录
WORKDIR /wwwroot

# 复制工作目录
COPY packages/wwwroot/ .

# 配置时区、安装 pnpm 并统一清理
RUN apk add --no-cache bash tzdata \
  && cp /usr/share/zoneinfo/${TZ} /etc/localtime \
  && echo "${TZ}" > /etc/timezone \
  && echo "Node: $(node -v)" \
  && npm install -g pnpm --allow-scripts=pnpm \
  && echo "pnpm: $(pnpm -v)" \
  && pnpm config set --global verify-deps-before-run false \
  && pnpm config set --global store-dir /wwwroot/.pnpm-store \
  && npm cache clean --force \
  && pnpm store prune \
  && rm -rf \
    /tmp/* \
    /var/tmp/* \
    /root/.cache \
    /root/.bash_history

# 配置默认端口
EXPOSE ${PORT}

# 配置运行命令
CMD ["pnpm", "start"]
