package com.jd.genie.service;

import com.jd.genie.entity.TableRegistry;
import com.jd.genie.mapper.TableRegistryMapper;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.Date;
import java.util.List;

/**
 * 数据表注册服务
 */
@Slf4j
@Service
public class TableRegistryService {
    
    @Autowired
    private TableRegistryMapper tableRegistryMapper;
    
    /**
     * 根据表名获取表信息
     */
    public TableRegistry getByTableName(String tableName) {
        return tableRegistryMapper.findByTableName(tableName);
    }
    
    /**
     * 根据别名获取表信息
     */
    public TableRegistry getByAlias(String alias) {
        return tableRegistryMapper.findByAlias(alias);
    }
    
    /**
     * 根据数据源ID获取所有表
     */
    public List<TableRegistry> getByDataSourceId(Long dataSourceId) {
        return tableRegistryMapper.findByDataSourceId(dataSourceId);
    }
    
    /**
     * 根据数据源别名获取所有表
     */
    public List<TableRegistry> getByDataSourceAlias(String dataSourceAlias) {
        return tableRegistryMapper.findByDataSourceAlias(dataSourceAlias);
    }
    
    /**
     * 获取所有启用的表
     */
    public List<TableRegistry> getAllEnabled() {
        return tableRegistryMapper.findAllEnabled();
    }
    
    /**
     * 获取所有有效的表（用于自动配置）
     */
    public List<TableRegistry> findAllActiveTables() {
        return tableRegistryMapper.findAllEnabled();
    }
    
    /**
     * 根据表类型获取表列表
     */
    public List<TableRegistry> getByTableType(String tableType) {
        return tableRegistryMapper.findByTableType(tableType);
    }
    
    /**
     * 创建或更新表注册信息
     */
    public void saveOrUpdate(TableRegistry registry) {
        Date now = new Date();
        if (registry.getId() == null) {
            registry.setCreateTime(now);
            registry.setUpdateTime(now);
            registry.setYn(1);
            if (registry.getEnabled() == null) {
                registry.setEnabled(true);
            }
            tableRegistryMapper.insert(registry);
            log.info("注册新表: {} (别名: {})", registry.getTableName(), registry.getTableAlias());
        } else {
            registry.setUpdateTime(now);
            tableRegistryMapper.updateById(registry);
            log.info("更新表注册: {} (别名: {})", registry.getTableName(), registry.getTableAlias());
        }
    }
    
    /**
     * 自动注册表（如果不存在则创建）
     */
    public TableRegistry autoRegister(TableRegistry registry) {
        TableRegistry existing = getByTableName(registry.getTableName());
        if (existing != null) {
            log.debug("表已存在: {}", registry.getTableName());
            return existing;
        }
        
        saveOrUpdate(registry);
        return registry;
    }
    
    /**
     * 批量自动注册表
     */
    public void batchAutoRegister(List<TableRegistry> registries) {
        for (TableRegistry registry : registries) {
            autoRegister(registry);
        }
    }
    
    /**
     * 删除表注册（逻辑删除）
     */
    public void delete(Long id) {
        TableRegistry registry = tableRegistryMapper.selectById(id);
        if (registry != null) {
            registry.setYn(0);
            registry.setUpdateTime(new Date());
            tableRegistryMapper.updateById(registry);
            log.info("删除表注册: {}", registry.getTableName());
        }
    }
    
    /**
     * 启用/禁用表
     */
    public void setEnabled(Long id, boolean enabled) {
        TableRegistry registry = tableRegistryMapper.selectById(id);
        if (registry != null) {
            registry.setEnabled(enabled);
            registry.setUpdateTime(new Date());
            tableRegistryMapper.updateById(registry);
            log.info("设置表{}状态: {}", registry.getTableName(), enabled ? "启用" : "禁用");
        }
    }
}
