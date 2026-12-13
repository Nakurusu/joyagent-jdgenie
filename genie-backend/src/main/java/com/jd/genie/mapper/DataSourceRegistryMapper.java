package com.jd.genie.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.jd.genie.entity.DataSourceRegistry;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.util.List;

/**
 * 数据源注册Mapper
 */
@Mapper
public interface DataSourceRegistryMapper extends BaseMapper<DataSourceRegistry> {
    
    /**
     * 根据别名查询数据源
     */
    @Select("SELECT * FROM data_source_registry WHERE source_alias = #{alias} AND enabled = 1 AND yn = 1")
    DataSourceRegistry findByAlias(@Param("alias") String alias);
    
    /**
     * 查询所有启用的数据源
     */
    @Select("SELECT * FROM data_source_registry WHERE enabled = 1 AND yn = 1 ORDER BY id")
    List<DataSourceRegistry> findAllEnabled();
    
    /**
     * 根据类型查询数据源
     */
    @Select("SELECT * FROM data_source_registry WHERE source_type = #{type} AND enabled = 1 AND yn = 1")
    List<DataSourceRegistry> findByType(@Param("type") String type);
}
