-- =====================================================
-- Genie 数据库完整初始化脚本
-- =====================================================

-- 设置字符集
SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS=0;

-- =====================================================
-- 1. 清空所有表（如果存在）
-- =====================================================
DROP TABLE IF EXISTS progress;
DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS lessons;
DROP TABLE IF EXISTS enrollments;
DROP TABLE IF EXISTS students;
DROP TABLE IF EXISTS courses;
DROP TABLE IF EXISTS instructors;
DROP TABLE IF EXISTS table_registry;
DROP TABLE IF EXISTS data_source_registry;

-- =====================================================
-- 2. 创建系统管理表
-- =====================================================

-- 数据源注册表
CREATE TABLE data_source_registry (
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
CREATE TABLE table_registry (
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

-- =====================================================
-- 3. 创建业务表（在线教育平台）
-- =====================================================

-- 讲师信息表
CREATE TABLE instructors (
    instructor_id INT PRIMARY KEY COMMENT '讲师ID',
    name VARCHAR(100) NOT NULL COMMENT '讲师姓名',
    email VARCHAR(120) NOT NULL COMMENT '讲师邮箱',
    city VARCHAR(100) NOT NULL COMMENT '所在城市',
    hire_date DATE NOT NULL COMMENT '入职日期'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='讲师信息表';

-- 课程信息表
CREATE TABLE courses (
    course_id INT PRIMARY KEY COMMENT '课程ID',
    title VARCHAR(200) NOT NULL COMMENT '课程标题',
    category VARCHAR(50) NOT NULL COMMENT '课程类别',
    level VARCHAR(20) NOT NULL COMMENT '难度级别',
    price DECIMAL(10,2) NOT NULL COMMENT '价格',
    instructor_id INT NOT NULL COMMENT '授课讲师ID',
    created_at DATE NOT NULL COMMENT '上线日期',
    CONSTRAINT fk_courses_instructor FOREIGN KEY (instructor_id) REFERENCES instructors(instructor_id),
    KEY idx_courses_category (category),
    KEY idx_courses_instructor (instructor_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='课程信息表';

-- 学员信息表
CREATE TABLE students (
    student_id INT PRIMARY KEY COMMENT '学员ID',
    name VARCHAR(100) NOT NULL COMMENT '学员姓名',
    email VARCHAR(120) NOT NULL COMMENT '学员邮箱',
    city VARCHAR(100) NOT NULL COMMENT '所在城市',
    signup_date DATE NOT NULL COMMENT '注册日期',
    KEY idx_students_city (city)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学员信息表';

-- 报名关系表
CREATE TABLE enrollments (
    enrollment_id INT PRIMARY KEY COMMENT '报名ID',
    student_id INT NOT NULL COMMENT '学员ID',
    course_id INT NOT NULL COMMENT '课程ID',
    enrolled_at DATE NOT NULL COMMENT '报名日期',
    status VARCHAR(20) NOT NULL COMMENT '报名状态',
    CONSTRAINT fk_enrollments_student FOREIGN KEY (student_id) REFERENCES students(student_id),
    CONSTRAINT fk_enrollments_course FOREIGN KEY (course_id) REFERENCES courses(course_id),
    KEY idx_enrollments_student (student_id),
    KEY idx_enrollments_course (course_id),
    KEY idx_enrollments_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='报名关系表';

-- 课时信息表
CREATE TABLE lessons (
    lesson_id INT PRIMARY KEY COMMENT '课时ID',
    course_id INT NOT NULL COMMENT '课程ID',
    seq_no INT NOT NULL COMMENT '课时序号',
    title VARCHAR(200) NOT NULL COMMENT '课时标题',
    duration_min INT NOT NULL COMMENT '时长',
    CONSTRAINT fk_lessons_course FOREIGN KEY (course_id) REFERENCES courses(course_id),
    KEY idx_lessons_course (course_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='课时信息表';

-- 学习进度表
CREATE TABLE progress (
    progress_id INT PRIMARY KEY COMMENT '进度ID',
    enrollment_id INT NOT NULL COMMENT '报名ID',
    lesson_id INT NOT NULL COMMENT '课时ID',
    completed BOOLEAN NOT NULL COMMENT '是否完成',
    completed_at DATE COMMENT '完成日期',
    CONSTRAINT fk_progress_enrollment FOREIGN KEY (enrollment_id) REFERENCES enrollments(enrollment_id),
    CONSTRAINT fk_progress_lesson FOREIGN KEY (lesson_id) REFERENCES lessons(lesson_id),
    KEY idx_progress_enrollment (enrollment_id),
    KEY idx_progress_lesson (lesson_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学习进度表';

-- 支付记录表
CREATE TABLE payments (
    payment_id INT PRIMARY KEY COMMENT '支付ID',
    enrollment_id INT NOT NULL COMMENT '报名ID',
    amount DECIMAL(10,2) NOT NULL COMMENT '金额',
    currency VARCHAR(10) NOT NULL COMMENT '币种',
    method VARCHAR(20) NOT NULL COMMENT '支付方式',
    status VARCHAR(20) NOT NULL COMMENT '支付状态',
    paid_at DATE COMMENT '支付时间',
    CONSTRAINT fk_payments_enrollment FOREIGN KEY (enrollment_id) REFERENCES enrollments(enrollment_id),
    KEY idx_payments_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='支付记录表';

-- =====================================================
-- 4. 插入系统配置数据
-- =====================================================

-- 插入默认数据源
INSERT INTO data_source_registry 
(source_name, source_alias, source_type, jdbc_url, username, password, driver_class_name, description, enabled, yn)
VALUES 
('Genie主数据库', 'main', 'mysql', 
 'jdbc:mysql://127.0.0.1:3306/genie?useUnicode=true&useSSL=false&serverTimezone=Asia/Shanghai&allowPublicKeyRetrieval=true', 
 'genie', 'genie', 'com.mysql.cj.jdbc.Driver', 
 'Genie系统主数据源，存储所有业务数据', 1, 1);

-- =====================================================
-- 5. 插入业务示例数据
-- =====================================================

-- 讲师数据
INSERT INTO instructors (instructor_id, name, email, city, hire_date) VALUES
(1, '王晓明', 'wang.xiaoming@genie.edu', '北京', '2024-01-15'),
(2, '李晓华', 'li.xiaohua@genie.edu', '上海', '2024-03-20'),
(3, '张伟', 'zhang.wei@genie.edu', '深圳', '2024-05-10'),
(4, '刘芳', 'liu.fang@genie.edu', '杭州', '2024-07-01'),
(5, '陈强', 'chen.qiang@genie.edu', '广州', '2024-09-15');

-- 课程数据
INSERT INTO courses (course_id, title, category, level, price, instructor_id, created_at) VALUES
(101, 'Python编程基础', 'Programming', 'beginner', 199.00, 1, '2024-06-01'),
(102, 'Java Web开发实战', 'Programming', 'intermediate', 399.00, 1, '2024-06-15'),
(103, '数据结构与算法', 'Computer Science', 'intermediate', 499.00, 2, '2024-07-01'),
(104, '机器学习入门', 'AI', 'intermediate', 599.00, 3, '2024-07-15'),
(105, '深度学习实践', 'AI', 'advanced', 899.00, 3, '2024-08-01'),
(106, '前端开发：React全栈', 'Web', 'intermediate', 459.00, 4, '2024-08-15'),
(107, '数据库设计与优化', 'Database', 'advanced', 699.00, 2, '2024-09-01'),
(108, '云计算架构设计', 'Cloud', 'advanced', 799.00, 5, '2024-09-15'),
(109, 'DevOps实践指南', 'DevOps', 'intermediate', 549.00, 5, '2024-10-01'),
(110, '微服务架构设计', 'Architecture', 'advanced', 899.00, 2, '2024-10-15');

-- 学员数据
INSERT INTO students (student_id, name, email, city, signup_date) VALUES
(1001, '赵敏', 'zhao.min@example.com', '北京', '2024-08-01'),
(1002, '周杰', 'zhou.jie@example.com', '上海', '2024-08-05'),
(1003, '吴磊', 'wu.lei@example.com', '深圳', '2024-08-10'),
(1004, '郑艳', 'zheng.yan@example.com', '杭州', '2024-08-15'),
(1005, '王阳', 'wang.yang@example.com', '广州', '2024-08-20'),
(1006, '李娜', 'li.na@example.com', '成都', '2024-08-25'),
(1007, '刘洋', 'liu.yang@example.com', '武汉', '2024-09-01'),
(1008, '陈敏', 'chen.min@example.com', '西安', '2024-09-05'),
(1009, '张强', 'zhang.qiang@example.com', '南京', '2024-09-10'),
(1010, '黄丽', 'huang.li@example.com', '重庆', '2024-09-15');

-- 报名数据
INSERT INTO enrollments (enrollment_id, student_id, course_id, enrolled_at, status) VALUES
(5001, 1001, 101, '2024-09-01', 'completed'),
(5002, 1001, 102, '2024-10-01', 'active'),
(5003, 1002, 101, '2024-09-05', 'active'),
(5004, 1003, 104, '2024-09-10', 'active'),
(5005, 1004, 103, '2024-09-15', 'active'),
(5006, 1005, 106, '2024-09-20', 'completed'),
(5007, 1006, 101, '2024-09-25', 'active'),
(5008, 1007, 105, '2024-10-01', 'active'),
(5009, 1008, 107, '2024-10-05', 'canceled'),
(5010, 1009, 108, '2024-10-10', 'active'),
(5011, 1010, 109, '2024-10-15', 'active'),
(5012, 1002, 104, '2024-10-20', 'active'),
(5013, 1003, 105, '2024-10-25', 'refunded'),
(5014, 1004, 106, '2024-11-01', 'active'),
(5015, 1005, 110, '2024-11-02', 'active');

-- 课时数据
INSERT INTO lessons (lesson_id, course_id, seq_no, title, duration_min) VALUES
-- Python编程基础
(9001, 101, 1, 'Python环境搭建', 30),
(9002, 101, 2, '变量与数据类型', 45),
(9003, 101, 3, '控制流程', 50),
(9004, 101, 4, '函数与模块', 60),
-- Java Web开发
(9005, 102, 1, 'Spring Boot入门', 40),
(9006, 102, 2, 'RESTful API设计', 55),
(9007, 102, 3, '数据库集成', 60),
-- 数据结构与算法
(9008, 103, 1, '数组与链表', 50),
(9009, 103, 2, '栈与队列', 45),
(9010, 103, 3, '树与图', 70),
-- 机器学习入门
(9011, 104, 1, '机器学习概述', 40),
(9012, 104, 2, '监督学习算法', 60),
(9013, 104, 3, '模型评估与调优', 55),
-- 深度学习实践
(9014, 105, 1, '神经网络基础', 50),
(9015, 105, 2, 'CNN卷积网络', 65),
(9016, 105, 3, 'RNN循环网络', 60);

-- 学习进度数据
INSERT INTO progress (progress_id, enrollment_id, lesson_id, completed, completed_at) VALUES
(7001, 5001, 9001, TRUE, '2024-09-02'),
(7002, 5001, 9002, TRUE, '2024-09-05'),
(7003, 5001, 9003, TRUE, '2024-09-08'),
(7004, 5001, 9004, TRUE, '2024-09-12'),
(7005, 5002, 9005, TRUE, '2024-10-02'),
(7006, 5002, 9006, FALSE, NULL),
(7007, 5003, 9001, TRUE, '2024-09-06'),
(7008, 5003, 9002, FALSE, NULL),
(7009, 5004, 9011, TRUE, '2024-09-11'),
(7010, 5004, 9012, FALSE, NULL),
(7011, 5005, 9008, TRUE, '2024-09-16'),
(7012, 5005, 9009, TRUE, '2024-09-20'),
(7013, 5006, 9001, TRUE, '2024-09-21'),
(7014, 5006, 9002, TRUE, '2024-09-25'),
(7015, 5006, 9003, TRUE, '2024-09-28');

-- 支付记录数据
INSERT INTO payments (payment_id, enrollment_id, amount, currency, method, status, paid_at) VALUES
(8001, 5001, 199.00, 'CNY', 'alipay', 'paid', '2024-09-01'),
(8002, 5002, 399.00, 'CNY', 'wechat', 'paid', '2024-10-01'),
(8003, 5003, 199.00, 'CNY', 'alipay', 'paid', '2024-09-05'),
(8004, 5004, 599.00, 'CNY', 'card', 'paid', '2024-09-10'),
(8005, 5005, 499.00, 'CNY', 'wechat', 'paid', '2024-09-15'),
(8006, 5006, 459.00, 'CNY', 'alipay', 'paid', '2024-09-20'),
(8007, 5007, 199.00, 'CNY', 'wechat', 'paid', '2024-09-25'),
(8008, 5008, 899.00, 'CNY', 'card', 'paid', '2024-10-01'),
(8009, 5009, 699.00, 'CNY', 'alipay', 'failed', NULL),
(8010, 5010, 799.00, 'CNY', 'wechat', 'paid', '2024-10-10'),
(8011, 5011, 549.00, 'CNY', 'alipay', 'paid', '2024-10-15'),
(8012, 5012, 599.00, 'CNY', 'card', 'paid', '2024-10-20'),
(8013, 5013, 899.00, 'CNY', 'wechat', 'refunded', '2024-10-25'),
(8014, 5014, 459.00, 'CNY', 'alipay', 'paid', '2024-11-01'),
(8015, 5015, 899.00, 'CNY', 'card', 'paid', '2024-11-02');

SET FOREIGN_KEY_CHECKS=1;

-- =====================================================
-- 初始化完成
-- =====================================================
SELECT 'Database initialization completed successfully!' AS message;
