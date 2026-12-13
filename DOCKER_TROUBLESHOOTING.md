# Docker MySQL 连接问题排查指南

## 问题：前端连接不到数据库

### 根本原因
**后端服务没有启动**，前端无法通过后端访问MySQL。

---

## 🔍 问题诊断

### 检查清单

#### 1. MySQL容器状态
```bash
docker ps | grep mysql
```
✅ **正常**：应显示容器运行中且状态为 `Up` 和 `healthy`

#### 2. 后端服务状态
```bash
ps aux | grep java | grep genie
```
❌ **问题**：没有后端进程运行

#### 3. 端口监听
```bash
lsof -i :8080  # 后端端口
lsof -i :3306  # MySQL端口
```

---

## ✅ 解决方案

### 方案1：本地运行后端（推荐）

#### 步骤1：启动MySQL（Docker）
```bash
# 如果还没启动，执行：
docker-compose up -d mysql

# 验证MySQL
docker exec -it genie-mysql mysql -u genie -pgenie -e "USE genie; SHOW TABLES;"
```

#### 步骤2：启动后端（本地）
```bash
cd genie-backend

# 启动后端
mvn spring-boot:run

# 或者后台运行
nohup mvn spring-boot:run > genie-backend.log 2>&1 &
```

#### 步骤3：验证连接
```bash
# 等待30秒后端启动
sleep 30

# 检查后端状态
curl http://localhost:8080/actuator/health || curl http://localhost:8080

# 检查进程
ps aux | grep java | grep genie
```

#### 步骤4：启动前端
```bash
cd ui
npm run dev
# 或
pnpm dev
```

---

### 方案2：全部使用Docker运行

#### 修改后端配置

如果后端也要在Docker中运行，需要修改数据库连接地址：

**修改 `application.yml`：**
```yaml
spring:
  datasource:
    # 从 127.0.0.1 改为 mysql（Docker容器名）
    jdbc-url: jdbc:mysql://mysql:3306/genie?useUnicode=true&useSSL=false&serverTimezone=Asia/Shanghai&allowPublicKeyRetrieval=true
```

**完整的 docker-compose.yml：**
```yaml
version: '3.8'

services:
  mysql:
    image: mysql:8.0
    container_name: genie-mysql
    restart: unless-stopped
    environment:
      MYSQL_ROOT_PASSWORD: root123
      MYSQL_DATABASE: genie
      MYSQL_USER: genie
      MYSQL_PASSWORD: genie
      TZ: Asia/Shanghai
    ports:
      - "3306:3306"
    volumes:
      - ./genie-backend/src/main/resources/db/init_all.sql:/docker-entrypoint-initdb.d/init.sql:ro
      - mysql-data:/var/lib/mysql
    command: 
      - --character-set-server=utf8mb4
      - --collation-server=utf8mb4_unicode_ci
    healthcheck:
      test: ["CMD", "mysqladmin", "ping", "-h", "localhost"]
      interval: 10s
      timeout: 5s
      retries: 5
      start_period: 30s
    networks:
      - genie-network

  # 后端服务（需要先构建Docker镜像）
  backend:
    build: 
      context: ./genie-backend
      dockerfile: Dockerfile
    container_name: genie-backend
    restart: unless-stopped
    ports:
      - "8080:8080"
    environment:
      # 使用容器名访问MySQL
      - SPRING_DATASOURCE_URL=jdbc:mysql://mysql:3306/genie?useUnicode=true&useSSL=false&serverTimezone=Asia/Shanghai
      - SPRING_DATASOURCE_USERNAME=genie
      - SPRING_DATASOURCE_PASSWORD=genie
    depends_on:
      mysql:
        condition: service_healthy
    networks:
      - genie-network

volumes:
  mysql-data:

networks:
  genie-network:
    driver: bridge
```

---

## 🎯 当前推荐配置（混合模式）

### 架构说明
- **MySQL**：Docker容器中运行
- **后端**：本地运行（方便开发调试）
- **前端**：本地运行

### 连接配置

#### application.yml（保持不变）
```yaml
spring:
  datasource:
    jdbc-url: jdbc:mysql://127.0.0.1:3306/genie?...
    username: genie
    password: genie
```

这个配置是正确的，因为：
- Docker MySQL映射到了宿主机的 `127.0.0.1:3306`
- 本地运行的后端可以通过 `127.0.0.1:3306` 访问

---

## 📝 完整启动流程

### 1. 启动MySQL（Docker）
```bash
# 在项目根目录
docker-compose up -d mysql

# 查看日志
docker-compose logs -f mysql

# 等待看到 "ready for connections" 消息
```

### 2. 验证MySQL
```bash
# 验证容器运行
docker ps | grep mysql

# 验证数据初始化
docker exec -it genie-mysql mysql -u genie -pgenie -e "
USE genie;
SELECT COUNT(*) FROM courses;
SELECT COUNT(*) FROM students;
"
```

### 3. 启动后端（本地）
```bash
cd genie-backend

# 方式1：前台运行（开发模式）
mvn spring-boot:run

# 方式2：后台运行（生产模式）
nohup mvn spring-boot:run > genie-backend.log 2>&1 &

# 查看日志
tail -f genie-backend.log
```

### 4. 验证后端
```bash
# 等待后端启动（约30秒）
sleep 30

# 检查端口
lsof -i :8080

# 测试接口
curl http://localhost:8080/actuator/health
```

### 5. 启动genie-tool（可选但推荐）
```bash
cd genie-tool

# 启动
nohup python server.py > genie-tool.log 2>&1 &

# 验证
lsof -i :1601
```

### 6. 启动前端
```bash
cd ui

# 安装依赖（首次）
pnpm install

# 启动开发服务器
pnpm dev

# 前端将在 http://localhost:3000 运行
```

### 7. 访问系统
```bash
# 浏览器打开
open http://localhost:3000

# 或
http://localhost:3000
```

---

## 🔧 快速启动脚本

创建 `start_all.sh`：

```bash
#!/bin/bash

echo "=========================================="
echo "启动 Genie 完整系统"
echo "=========================================="

# 1. 启动MySQL
echo "1. 启动MySQL容器..."
docker-compose up -d mysql
sleep 20

# 2. 验证MySQL
echo "2. 验证MySQL..."
docker exec -it genie-mysql mysql -u genie -pgenie -e "USE genie; SELECT COUNT(*) FROM courses;" || {
    echo "❌ MySQL验证失败"
    exit 1
}

# 3. 启动后端
echo "3. 启动后端服务..."
cd genie-backend
nohup mvn spring-boot:run > genie-backend.log 2>&1 &
BACKEND_PID=$!
echo "后端PID: $BACKEND_PID"
cd ..

# 4. 等待后端启动
echo "4. 等待后端启动（30秒）..."
sleep 30

# 5. 验证后端
echo "5. 验证后端..."
curl -s http://localhost:8080/actuator/health > /dev/null || {
    echo "⚠️  后端可能还在启动中，请稍后访问"
}

# 6. 启动genie-tool
echo "6. 启动genie-tool..."
cd genie-tool
nohup python server.py > genie-tool.log 2>&1 &
TOOL_PID=$!
echo "genie-tool PID: $TOOL_PID"
cd ..

# 7. 提示启动前端
echo "=========================================="
echo "✅ 后端服务启动完成！"
echo "=========================================="
echo "服务状态："
echo "  MySQL:      http://127.0.0.1:3306 ✅"
echo "  后端:       http://localhost:8080 ✅"
echo "  genie-tool: http://localhost:1601 ✅"
echo "=========================================="
echo "接下来请手动启动前端："
echo "  cd ui"
echo "  pnpm dev"
echo "=========================================="
echo "然后访问: http://localhost:3000"
echo "=========================================="
```

使用：
```bash
chmod +x start_all.sh
./start_all.sh
```

---

## 🛑 停止所有服务

创建 `stop_all.sh`：

```bash
#!/bin/bash

echo "停止所有Genie服务..."

# 停止后端
pkill -9 -f "java.*genie"

# 停止genie-tool
pkill -9 -f "python.*server.py"

# 停止MySQL容器
docker-compose stop mysql

# 检查
echo "剩余进程："
ps aux | grep -E "java.*genie|python.*server" | grep -v grep

echo "✅ 所有服务已停止"
```

---

## ❓ 常见问题

### Q1：后端启动失败
```bash
# 查看详细错误
cd genie-backend
tail -100 genie-backend.log

# 常见原因：
# - MySQL未启动
# - 端口8080被占用
# - 依赖未安装
```

### Q2：端口被占用
```bash
# 查看8080端口占用
lsof -i :8080

# 杀死占用进程
kill -9 <PID>
```

### Q3：前端无法访问后端API
```bash
# 检查后端是否运行
lsof -i :8080

# 检查前端配置
cat ui/.env

# 应该包含：
# VITE_API_BASE_URL=http://localhost:8080
```

### Q4：MySQL容器端口冲突
```bash
# 如果3306端口被占用，修改docker-compose.yml：
ports:
  - "3307:3306"  # 映射到宿主机3307

# 同时修改application.yml：
jdbc-url: jdbc:mysql://127.0.0.1:3307/genie?...
```

---

## 📊 服务架构图

```
┌─────────────────────────────────────────┐
│         用户浏览器                       │
│      http://localhost:3000              │
└──────────────┬──────────────────────────┘
               │
               ▼
┌─────────────────────────────────────────┐
│      前端 (本地)                         │
│      React + Vite                       │
│      端口: 3000                          │
└──────────────┬──────────────────────────┘
               │ HTTP请求
               ▼
┌─────────────────────────────────────────┐
│      后端 (本地)                         │
│      Spring Boot                        │
│      端口: 8080                          │
└──────────────┬──────────────────────────┘
               │ JDBC
               ▼
┌─────────────────────────────────────────┐
│      MySQL (Docker)                     │
│      端口: 3306 (映射到宿主机)           │
│      数据持久化到 Volume                 │
└─────────────────────────────────────────┘
```

---

## ✅ 验证清单

运行系统前，确认以下项目：

- [ ] Docker已安装并运行
- [ ] Java 17+已安装
- [ ] Maven已安装
- [ ] Node.js和pnpm已安装
- [ ] MySQL容器运行正常
- [ ] 后端在8080端口运行
- [ ] genie-tool在1601端口运行（可选）
- [ ] 前端在3000端口运行
- [ ] 浏览器可以访问 http://localhost:3000

---

**最后更新：** 2025-11-10
