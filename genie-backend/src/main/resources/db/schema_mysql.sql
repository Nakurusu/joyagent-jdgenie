-- 数据源注册表
CREATE TABLE IF NOT EXISTS data_source_registry (
    id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    source_name VARCHAR(100) NOT NULL COMMENT '数据源名称',
    source_alias VARCHAR(50) NOT NULL COMMENT '数据源别名',
    source_type VARCHAR(20) NOT NULL COMMENT '数据源类型',
    jdbc_url VARCHAR(500) NOT NULL COMMENT 'JDBC连接URL',
    username VARCHAR(100) COMMENT '用户名',
    password VARCHAR(255) COMMENT '密码',
    driver_class_name VARCHAR(200) NOT NULL COMMENT '驱动类名',
    description VARCHAR(500) COMMENT '描述',
    enabled TINYINT(1) DEFAULT 1 COMMENT '是否启用',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    yn INT DEFAULT 1 COMMENT '逻辑删除标志',
    PRIMARY KEY (id),
    UNIQUE KEY uk_source_alias (source_alias),
    KEY idx_source_type (source_type),
    KEY idx_enabled (enabled)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='数据源注册表';

-- 数据表注册表
CREATE TABLE IF NOT EXISTS table_registry (
    id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    table_name VARCHAR(100) NOT NULL COMMENT '表名称',
    table_alias VARCHAR(100) COMMENT '表别名',
    data_source_id BIGINT COMMENT '数据源ID',
    data_source_alias VARCHAR(50) COMMENT '数据源别名',
    table_type VARCHAR(20) DEFAULT 'table' COMMENT '表类型',
    sql_content TEXT COMMENT 'SQL内容',
    remark VARCHAR(500) COMMENT '表描述',
    business_prompt TEXT COMMENT '业务提示',
    column_alias_map TEXT COMMENT '字段别名映射JSON',
    ignore_fields VARCHAR(500) COMMENT '忽略字段',
    default_recall_fields VARCHAR(500) COMMENT '默认召回字段',
    analyze_suggest_fields VARCHAR(500) COMMENT '分析建议字段',
    analyze_forbid_fields VARCHAR(500) COMMENT '分析禁止字段',
    sync_value_fields VARCHAR(500) COMMENT '同步值字段',
    enabled TINYINT(1) DEFAULT 1 COMMENT '是否启用',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    yn INT DEFAULT 1 COMMENT '逻辑删除标志',
    PRIMARY KEY (id),
    UNIQUE KEY uk_table_name (table_name),
    KEY idx_table_alias (table_alias),
    KEY idx_data_source_id (data_source_id),
    KEY idx_data_source_alias (data_source_alias),
    KEY idx_enabled (enabled)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='数据表注册表';

-- 聊天模型信息表
CREATE TABLE IF NOT EXISTS chat_model_info (
    id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    code VARCHAR(100) NOT NULL COMMENT '模型代码',
    type VARCHAR(50) COMMENT '模型类型',
    content TEXT COMMENT '模型内容',
    name VARCHAR(200) COMMENT '模型名称',
    use_prompt TEXT COMMENT '使用提示',
    business_prompt TEXT COMMENT '业务提示',
    yn INT DEFAULT 1 COMMENT '逻辑删除标志',
    PRIMARY KEY (id),
    UNIQUE KEY uk_code (code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='聊天模型信息表';

-- 聊天模型字段Schema表
CREATE TABLE IF NOT EXISTS chat_model_schema (
    id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    model_code VARCHAR(100) NOT NULL COMMENT '模型代码',
    column_id VARCHAR(100) COMMENT '字段ID',
    column_name VARCHAR(200) COMMENT '字段名称',
    column_comment VARCHAR(500) COMMENT '字段注释',
    few_shot TEXT COMMENT '示例数据',
    data_type VARCHAR(50) COMMENT '数据类型',
    synonyms TEXT COMMENT '同义词',
    vector_uuid VARCHAR(500) COMMENT '向量UUID',
    default_recall INT DEFAULT 0 COMMENT '默认召回',
    analyze_suggest INT DEFAULT 0 COMMENT '分析建议',
    yn INT DEFAULT 1 COMMENT '逻辑删除标志',
    PRIMARY KEY (id),
    KEY idx_model_code (model_code),
    KEY idx_column_name (column_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='聊天模型字段Schema表';
