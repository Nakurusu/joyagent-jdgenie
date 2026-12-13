# Docker 方式启动 MySQL 服务

本文档说明如何使用 Docker 启动 MySQL 并自动初始化 Genie 数据库。

---

## 🎯 方案一：docker-compose（推荐）

### 1. 创建 docker-compose.yml

在项目根目录创建 `docker-compose.yml`：

```yaml
version: '3.8'

services:
  mysql:
    image: mysql:8.0
    container_name: genie-mysql
    restart: unless-stopped
    environment:
      # MySQL root密码
      MYSQL_ROOT_PASSWORD: root123
      # 自动创建数据库
      MYSQL_DATABASE: genie
      # 自动创建用户
      MYSQL_USER: genie
      MYSQL_PASSWORD: genie
      # 时区设置
      TZ: Asia/Shanghai
    ports:
      # 映射到宿主机3306端口
      - "3306:3306"
    volumes:
      # 自动执行初始化脚本（首次启动时）
      - ./genie-backend/src/main/resources/db/init_all.sql:/docker-entrypoint-initdb.d/init.sql:ro
      # 持久化数据（重启不丢失）
      - mysql-data:/var/lib/mysql
      # MySQL配置文件（可选）
      - ./mysql.cnf:/etc/mysql/conf.d/mysql.cnf:ro
    command: 
      - --character-set-server=utf8mb4
      - --collation-server=utf8mb4_unicode_ci
      - --default-authentication-plugin=mysql_native_password
    healthcheck:
      test: ["CMD", "mysqladmin", "ping", "-h", "localhost", "-u", "genie", "-pgenie"]
      interval: 10s
      timeout: 5s
      retries: 5
      start_period: 30s
    networks:
      - genie-network

volumes:
  mysql-data:
    driver: local

networks:
  genie-network:
    driver: bridge
```

### 2. 创建 MySQL 配置文件（可选但推荐）

在项目根目录创建 `mysql.cnf`：

```ini
[mysqld]
# 字符集设置
character-set-server=utf8mb4
collation-server=utf8mb4_unicode_ci

# 连接设置
max_connections=200
max_connect_errors=10

# 性能优化
innodb_buffer_pool_size=256M
innodb_log_file_size=64M

# 时区
default-time-zone='+8:00'

# SQL模式
sql_mode=STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION

[client]
default-character-set=utf8mb4
```

### 3. 启动 MySQL 容器

```bash
# 启动MySQL容器（会自动执行init_all.sql）
docker-compose up -d mysql

# 查看启动日志
docker-compose logs -f mysql

# 等待MySQL完全启动（看到 "ready for connections" 消息）
```

### 4. 验证初始化

```bash
# 方式1：直接在容器内执行
docker exec -it genie-mysql mysql -u genie -pgenie -e "USE genie; SHOW TABLES;"

# 方式2：从宿主机连接
mysql -h 127.0.0.1 -P 3306 -u genie -pgenie -e "USE genie; SHOW TABLES;"

# 验证数据
docker exec -it genie-mysql mysql -u genie -pgenie -e "
USE genie; 
SELECT COUNT(*) as table_count FROM information_schema.tables WHERE table_schema='genie';
SELECT COUNT(*) as course_count FROM courses;
SELECT COUNT(*) as student_count FROM students;
"
```

### 5. 常用命令

```bash
# 停止容器
docker-compose stop mysql

# 启动容器
docker-compose start mysql

# 重启容器
docker-compose restart mysql

# 查看容器状态
docker-compose ps

# 查看日志
docker-compose logs -f mysql

# 进入容器
docker exec -it genie-mysql bash

# 完全删除（包括数据）
docker-compose down -v
```

---

## 🔧 方案二：docker run 命令

如果不使用 docker-compose，可以直接用 docker run：

### 1. 创建 Docker 网络（可选）

```bash
docker network create genie-network
```

### 2. 启动 MySQL 容器

```bash
docker run -d \
  --name genie-mysql \
  --network genie-network \
  -p 3306:3306 \
  -e MYSQL_ROOT_PASSWORD=root123 \
  -e MYSQL_DATABASE=genie \
  -e MYSQL_USER=genie \
  -e MYSQL_PASSWORD=genie \
  -e TZ=Asia/Shanghai \
  -v $(pwd)/genie-backend/src/main/resources/db/init_all.sql:/docker-entrypoint-initdb.d/init.sql:ro \
  -v genie-mysql-data:/var/lib/mysql \
  --restart unless-stopped \
  mysql:8.0 \
  --character-set-server=utf8mb4 \
  --collation-server=utf8mb4_unicode_ci \
  --default-authentication-plugin=mysql_native_password
```

### 3. 验证

```bash
# 等待30秒让MySQL完全启动
sleep 30

# 验证
docker exec -it genie-mysql mysql -u genie -pgenie -e "USE genie; SHOW TABLES;"
```

### 4. 常用命令

```bash
# 查看日志
docker logs -f genie-mysql

# 停止容器
docker stop genie-mysql

# 启动容器
docker start genie-mysql

# 重启容器
docker restart genie-mysql

# 删除容器（保留数据）
docker rm genie-mysql

# 删除容器和数据卷
docker rm genie-mysql
docker volume rm genie-mysql-data
```

---

## 🚀 方案三：完整的 docker-compose（包含所有服务）

如果您想一次性启动所有服务（MySQL + 后端 + 前端 + genie-tool）：

### 创建完整的 docker-compose.yml

```yaml
version: '3.8'

services:
  # MySQL数据库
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
      - --default-authentication-plugin=mysql_native_password
    healthcheck:
      test: ["CMD", "mysqladmin", "ping", "-h", "localhost"]
      interval: 10s
      timeout: 5s
      retries: 5
      start_period: 30s
    networks:
      - genie-network

  # Genie后端服务（需要Dockerfile）
  # backend:
  #   build: ./genie-backend
  #   container_name: genie-backend
  #   restart: unless-stopped
  #   ports:
  #     - "8080:8080"
  #   environment:
  #     - SPRING_DATASOURCE_URL=jdbc:mysql://mysql:3306/genie?useUnicode=true&useSSL=false&serverTimezone=Asia/Shanghai
  #     - SPRING_DATASOURCE_USERNAME=genie
  #     - SPRING_DATASOURCE_PASSWORD=genie
  #   depends_on:
  #     mysql:
  #       condition: service_healthy
  #   networks:
  #     - genie-network

volumes:
  mysql-data:
    driver: local

networks:
  genie-network:
    driver: bridge
```

### 使用方法

```bash
# 启动所有服务
docker-compose up -d

# 查看所有服务状态
docker-compose ps

# 查看MySQL日志
docker-compose logs -f mysql

# 停止所有服务
docker-compose down

# 停止并删除所有数据
docker-compose down -v
```

---

## 📝 自动初始化原理

Docker MySQL 镜像会自动执行以下流程：

1. **首次启动时**：
   - 检查 `/docker-entrypoint-initdb.d/` 目录
   - 按字母顺序执行 `.sql`, `.sql.gz`, `.sh` 文件
   - 我们挂载的 `init_all.sql` 会被自动执行

2. **后续启动时**：
   - 如果数据已存在，**不会**重新执行初始化脚本
   - 数据持久化在 volume 中

3. **重新初始化**：
   ```bash
   # 删除数据卷（会清空所有数据）
   docker-compose down -v
   # 重新启动（会重新执行初始化脚本）
   docker-compose up -d
   ```

---

## 🔍 验证脚本

创建 `verify_mysql.sh` 脚本：

```bash
#!/bin/bash

echo "=========================================="
echo "验证 Docker MySQL 初始化"
echo "=========================================="

# 等待MySQL启动
echo "等待MySQL启动..."
sleep 10

# 检查容器状态
echo -e "\n1. 检查容器状态..."
docker ps | grep genie-mysql

# 检查健康状态
echo -e "\n2. 检查健康状态..."
docker inspect --format='{{.State.Health.Status}}' genie-mysql

# 检查表
echo -e "\n3. 检查数据库表..."
docker exec -it genie-mysql mysql -u genie -pgenie -e "USE genie; SHOW TABLES;"

# 检查数据
echo -e "\n4. 检查数据..."
docker exec -it genie-mysql mysql -u genie -pgenie -e "
USE genie;
SELECT '系统表' as category, COUNT(*) as count FROM information_schema.tables 
WHERE table_schema='genie' AND table_name IN ('data_source_registry', 'table_registry');
SELECT '业务表' as category, COUNT(*) as count FROM information_schema.tables 
WHERE table_schema='genie' AND table_name IN ('courses', 'students', 'instructors');
SELECT '课程数据' as category, COUNT(*) as count FROM courses;
SELECT '学员数据' as category, COUNT(*) as count FROM students;
SELECT '讲师数据' as category, COUNT(*) as count FROM instructors;
"

echo -e "\n=========================================="
echo "✅ 验证完成！"
echo "=========================================="
```

使用：

```bash
chmod +x verify_mysql.sh
./verify_mysql.sh
```

---

## 🛠️ 常见问题

### Q1：容器启动失败？

```bash
# 查看详细日志
docker logs genie-mysql

# 常见原因：
# - 3306端口被占用
# - init_all.sql文件路径错误
# - 权限问题
```

### Q2：初始化脚本没有执行？

```bash
# 原因：数据卷已存在数据
# 解决方法：删除数据卷重新启动
docker-compose down -v
docker-compose up -d
```

### Q3：如何重置数据库？

```bash
# 方法1：删除容器和数据卷
docker-compose down -v
docker-compose up -d

# 方法2：进入容器手动执行
docker exec -it genie-mysql bash
mysql -u genie -pgenie genie < /docker-entrypoint-initdb.d/init.sql
```

### Q4：如何从宿主机连接？

```bash
# 确保映射了端口（-p 3306:3306）
mysql -h 127.0.0.1 -P 3306 -u genie -pgenie -e "USE genie; SHOW TABLES;"

# 或使用工具连接：
# Host: 127.0.0.1
# Port: 3306
# User: genie
# Password: genie
# Database: genie
```

### Q5：如何查看初始化是否成功？

```bash
# 查看容器日志，找到这些关键信息：
docker logs genie-mysql 2>&1 | grep -i "ready for connections"
docker logs genie-mysql 2>&1 | grep -i "init.sql"
docker logs genie-mysql 2>&1 | grep -i "initialization completed"
```

---

## 📊 性能调优（可选）

如果需要调整MySQL性能，修改 `mysql.cnf`：

```ini
[mysqld]
# 根据服务器内存调整（建议为物理内存的50-70%）
innodb_buffer_pool_size=1G

# 增加连接数
max_connections=500

# 查询缓存（MySQL 8.0已移除，可忽略）
# query_cache_size=32M

# 慢查询日志
slow_query_log=1
slow_query_log_file=/var/log/mysql/slow.log
long_query_time=2

# 日志
log_error=/var/log/mysql/error.log
```

---

## 🎯 快速启动脚本

创建 `start_mysql_docker.sh`：

```bash
#!/bin/bash

echo "=========================================="
echo "启动 Genie MySQL Docker 容器"
echo "=========================================="

# 检查docker-compose是否存在
if [ ! -f "docker-compose.yml" ]; then
    echo "❌ 找不到 docker-compose.yml"
    exit 1
fi

# 检查init_all.sql是否存在
if [ ! -f "genie-backend/src/main/resources/db/init_all.sql" ]; then
    echo "❌ 找不到 init_all.sql"
    exit 1
fi

# 启动容器
echo "启动MySQL容器..."
docker-compose up -d mysql

# 等待启动
echo "等待MySQL启动（30秒）..."
sleep 30

# 验证
echo "验证初始化..."
docker exec -it genie-mysql mysql -u genie -pgenie -e "
USE genie;
SELECT 'Tables:' as info, COUNT(*) as count FROM information_schema.tables WHERE table_schema='genie';
SELECT 'Courses:' as info, COUNT(*) as count FROM courses;
SELECT 'Students:' as info, COUNT(*) as count FROM students;
" || {
    echo "❌ 验证失败，查看日志："
    docker logs genie-mysql
    exit 1
}

echo "=========================================="
echo "✅ MySQL 启动成功！"
echo "=========================================="
echo "连接信息："
echo "  Host: 127.0.0.1"
echo "  Port: 3306"
echo "  User: genie"
echo "  Password: genie"
echo "  Database: genie"
echo "=========================================="
echo "常用命令："
echo "  查看日志: docker logs -f genie-mysql"
echo "  进入容器: docker exec -it genie-mysql bash"
echo "  连接数据库: mysql -h 127.0.0.1 -u genie -pgenie genie"
echo "=========================================="
```

使用：

```bash
chmod +x start_mysql_docker.sh
./start_mysql_docker.sh
```

---

## 📚 相关文档

- [MYSQL_INITIALIZATION_GUIDE.md](MYSQL_INITIALIZATION_GUIDE.md) - MySQL初始化指南
- [官方文档](https://hub.docker.com/_/mysql) - Docker MySQL镜像文档

---

**最后更新：** 2025-11-10
