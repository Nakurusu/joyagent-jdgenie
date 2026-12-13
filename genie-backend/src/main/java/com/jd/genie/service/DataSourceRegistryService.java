package com.jd.genie.service;

import com.jd.genie.entity.DataSourceRegistry;
import com.jd.genie.mapper.DataSourceRegistryMapper;
import com.zaxxer.hikari.HikariConfig;
import com.zaxxer.hikari.HikariDataSource;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import javax.sql.DataSource;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

/**
 * 数据源注册服务
 */
@Slf4j
@Service
public class DataSourceRegistryService {
    
    @Autowired
    private DataSourceRegistryMapper dataSourceRegistryMapper;
    
    /**
     * 动态数据源缓存
     */
    private final Map<String, DataSource> dataSourceCache = new ConcurrentHashMap<>();
    
    /**
     * 根据别名获取数据源
     */
    public DataSourceRegistry getByAlias(String alias) {
        return dataSourceRegistryMapper.findByAlias(alias);
    }
    
    /**
     * 获取所有启用的数据源
     */
    public List<DataSourceRegistry> getAllEnabled() {
        return dataSourceRegistryMapper.findAllEnabled();
    }
    
    /**
     * 根据类型获取数据源列表
     */
    public List<DataSourceRegistry> getByType(String type) {
        return dataSourceRegistryMapper.findByType(type);
    }
    
    /**
     * 创建或更新数据源
     */
    public void saveOrUpdate(DataSourceRegistry registry) {
        if (registry.getId() == null) {
            dataSourceRegistryMapper.insert(registry);
        } else {
            dataSourceRegistryMapper.updateById(registry);
        }
        // 清除缓存
        if (registry.getSourceAlias() != null) {
            dataSourceCache.remove(registry.getSourceAlias());
        }
    }
    
    /**
     * 根据别名获取数据源连接
     */
    public DataSource getDataSource(String alias) {
        return dataSourceCache.computeIfAbsent(alias, key -> {
            DataSourceRegistry registry = getByAlias(key);
            if (registry == null || !registry.getEnabled()) {
                log.warn("数据源不存在或未启用: {}", key);
                return null;
            }
            return createDataSource(registry);
        });
    }
    
    /**
     * 创建HikariCP数据源
     */
    private DataSource createDataSource(DataSourceRegistry registry) {
        HikariConfig config = new HikariConfig();
        config.setJdbcUrl(registry.getJdbcUrl());
        config.setUsername(registry.getUsername());
        config.setPassword(registry.getPassword());
        config.setDriverClassName(registry.getDriverClassName());
        
        // 连接池配置
        config.setMaximumPoolSize(10);
        config.setMinimumIdle(2);
        config.setConnectionTimeout(30000);
        config.setIdleTimeout(600000);
        config.setMaxLifetime(1800000);
        
        log.info("创建数据源: {} ({})", registry.getSourceAlias(), registry.getSourceName());
        return new HikariDataSource(config);
    }
    
    /**
     * 删除数据源（逻辑删除）
     */
    public void delete(Long id) {
        DataSourceRegistry registry = dataSourceRegistryMapper.selectById(id);
        if (registry != null) {
            registry.setYn(0);
            dataSourceRegistryMapper.updateById(registry);
            // 清除缓存
            if (registry.getSourceAlias() != null) {
                DataSource ds = dataSourceCache.remove(registry.getSourceAlias());
                if (ds instanceof HikariDataSource) {
                    ((HikariDataSource) ds).close();
                }
            }
        }
    }
    
    /**
     * 测试数据源连接
     */
    public boolean testConnection(String alias) {
        try {
            DataSource ds = getDataSource(alias);
            if (ds != null) {
                ds.getConnection().close();
                return true;
            }
        } catch (Exception e) {
            log.error("测试数据源连接失败: {}", alias, e);
        }
        return false;
    }
}
