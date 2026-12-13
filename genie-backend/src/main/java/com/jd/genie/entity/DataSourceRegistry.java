package com.jd.genie.entity;

import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import com.baomidou.mybatisplus.annotation.IdType;
import lombok.Data;
import java.util.Date;

/**
 * 数据源注册表实体
 * 用于管理多个数据源的连接信息
 */
@Data
@TableName("data_source_registry")
public class DataSourceRegistry {
    
    @TableId(type = IdType.AUTO)
    private Long id;
    
    /**
     * 数据源名称
     */
    private String sourceName;
    
    /**
     * 数据源别名（用于查询）
     */
    private String sourceAlias;
    
    /**
     * 数据源类型（mysql, clickhouse等）
     */
    private String sourceType;
    
    /**
     * JDBC连接URL
     */
    private String jdbcUrl;
    
    /**
     * 用户名
     */
    private String username;
    
    /**
     * 密码（加密存储）
     */
    private String password;
    
    /**
     * 驱动类名
     */
    private String driverClassName;
    
    /**
     * 数据源描述
     */
    private String description;
    
    /**
     * 是否启用
     */
    private Boolean enabled;
    
    /**
     * 创建时间
     */
    private Date createTime;
    
    /**
     * 更新时间
     */
    private Date updateTime;
    
    /**
     * 逻辑删除标志
     */
    private Integer yn;
}
