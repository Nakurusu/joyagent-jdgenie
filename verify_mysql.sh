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