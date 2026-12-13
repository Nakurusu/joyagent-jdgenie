package com.jd.genie.entity;

import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import com.baomidou.mybatisplus.annotation.IdType;
import lombok.Data;
import java.util.Date;

/**
 * 数据表注册实体
 * 用于管理系统中的数据表对象
 */
@Data
@TableName("table_registry")
public class TableRegistry {
    
    @TableId(type = IdType.AUTO)
    private Long id;
    
    /**
     * 表名称
     */
    private String tableName;
    
    /**
     * 表别名（用于查询和显示）
     */
    private String tableAlias;
    
    /**
     * 数据源ID（关联data_source_registry）
     */
    private Long dataSourceId;
    
    /**
     * 数据源别名（冗余字段，便于查询）
     */
    private String dataSourceAlias;
    
    /**
     * 表类型：table-物理表, sql-SQL视图, view-数据库视图
     */
    private String tableType;
    
    /**
     * SQL内容（当tableType为sql时使用）
     */
    private String sqlContent;
    
    /**
     * 表描述/备注
     */
    private String remark;
    
    /**
     * 业务提示（用于NL2SQL等场景）
     */
    private String businessPrompt;
    
    /**
     * 字段别名映射（JSON格式）
     */
    private String columnAliasMap;
    
    /**
     * 忽略字段列表（逗号分隔）
     */
    private String ignoreFields;
    
    /**
     * 默认召回字段（逗号分隔）
     */
    private String defaultRecallFields;
    
    /**
     * 分析建议字段（逗号分隔）
     */
    private String analyzeSuggestFields;
    
    /**
     * 分析禁止字段（逗号分隔）
     */
    private String analyzeForbidFields;
    
    /**
     * 同步值字段（逗号分隔）
     */
    private String syncValueFields;
    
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
