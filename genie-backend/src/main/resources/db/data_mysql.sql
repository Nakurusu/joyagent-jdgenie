-- 初始化默认数据源（主MySQL数据源）
INSERT INTO data_source_registry (source_name, source_alias, source_type, jdbc_url, username, password, driver_class_name, description, enabled, yn)
VALUES 
('主数据源', 'main', 'mysql', 'jdbc:mysql://127.0.0.1:3306/genie?useUnicode=true&useSSL=false&serverTimezone=Asia/Shanghai&allowPublicKeyRetrieval=true', 'genie', 'genie', 'com.mysql.cj.jdbc.Driver', 'Genie主数据源', 1, 1);

-- 示例：添加其他数据源（ClickHouse示例，需要时取消注释）
-- INSERT INTO data_source_registry (source_name, source_alias, source_type, jdbc_url, username, password, driver_class_name, description, enabled, yn)
-- VALUES 
-- ('ClickHouse数据仓库', 'clickhouse', 'clickhouse', 'jdbc:clickhouse://127.0.0.1:8123/default', 'default', '', 'com.clickhouse.jdbc.ClickHouseDriver', 'ClickHouse大数据分析', 1, 1);

-- 示例：添加其他MySQL数据源
-- INSERT INTO data_source_registry (source_name, source_alias, source_type, jdbc_url, username, password, driver_class_name, description, enabled, yn)
-- VALUES 
-- ('业务数据库', 'business', 'mysql', 'jdbc:mysql://127.0.0.1:3306/business?useUnicode=true&useSSL=false&serverTimezone=Asia/Shanghai', 'root', 'password', 'com.mysql.cj.jdbc.Driver', '业务系统数据库', 1, 1);
