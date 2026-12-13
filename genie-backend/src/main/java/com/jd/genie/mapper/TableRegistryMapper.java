package com.jd.genie.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.jd.genie.entity.TableRegistry;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.util.List;

/**
 * 数据表注册Mapper
 */
@Mapper
public interface TableRegistryMapper extends BaseMapper<TableRegistry> {
    
    /**
     * 根据表名查询
     */
    @Select("SELECT * FROM table_registry WHERE table_name = #{tableName} AND enabled = 1 AND yn = 1")
    TableRegistry findByTableName(@Param("tableName") String tableName);
    
    /**
     * 根据别名查询表
     */
    @Select("SELECT * FROM table_registry WHERE table_alias = #{alias} AND enabled = 1 AND yn = 1")
    TableRegistry findByAlias(@Param("alias") String alias);
    
    /**
     * 根据数据源ID查询所有表
     */
    @Select("SELECT * FROM table_registry WHERE data_source_id = #{dataSourceId} AND enabled = 1 AND yn = 1")
    List<TableRegistry> findByDataSourceId(@Param("dataSourceId") Long dataSourceId);
    
    /**
     * 根据数据源别名查询所有表
     */
    @Select("SELECT * FROM table_registry WHERE data_source_alias = #{dataSourceAlias} AND enabled = 1 AND yn = 1")
    List<TableRegistry> findByDataSourceAlias(@Param("dataSourceAlias") String dataSourceAlias);
    
    /**
     * 查询所有启用的表
     */
    @Select("SELECT * FROM table_registry WHERE enabled = 1 AND yn = 1 ORDER BY id")
    List<TableRegistry> findAllEnabled();
    
    /**
     * 根据表类型查询
     */
    @Select("SELECT * FROM table_registry WHERE table_type = #{tableType} AND enabled = 1 AND yn = 1")
    List<TableRegistry> findByTableType(@Param("tableType") String tableType);
}
