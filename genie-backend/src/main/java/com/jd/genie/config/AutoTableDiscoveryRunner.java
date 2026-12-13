package com.jd.genie.config;

import com.jd.genie.entity.DataSourceRegistry;
import com.jd.genie.entity.TableRegistry;
import com.jd.genie.service.DataSourceRegistryService;
import com.jd.genie.service.TableRegistryService;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.core.annotation.Order;
import org.springframework.stereotype.Component;

import javax.sql.DataSource;
import java.sql.Connection;
import java.sql.DatabaseMetaData;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

/**
 * 自动发现并注册数据表
 * 从配置的数据源中自动发现表并注册到table_registry
 */
@Slf4j
@Component
@Order(10) // 在其他初始化完成后执行
public class AutoTableDiscoveryRunner implements ApplicationRunner {
    
    @Autowired
    private DataSourceRegistryService dataSourceRegistryService;
    
    @Autowired
    private TableRegistryService tableRegistryService;
    
    @Override
    public void run(ApplicationArguments args) throws Exception {
        log.info("开始自动发现和注册数据表...");
        
        // 获取所有启用的数据源
        List<DataSourceRegistry> dataSources = dataSourceRegistryService.getAllEnabled();
        if (dataSources == null || dataSources.isEmpty()) {
            log.warn("没有找到启用的数据源，跳过自动表发现");
            return;
        }
        
        int totalDiscovered = 0;
        int totalRegistered = 0;
        
        for (DataSourceRegistry dsRegistry : dataSources) {
            try {
                log.info("扫描数据源: {} ({})", dsRegistry.getSourceAlias(), dsRegistry.getSourceName());
                
                DataSource ds = dataSourceRegistryService.getDataSource(dsRegistry.getSourceAlias());
                if (ds == null) {
                    log.warn("无法获取数据源连接: {}", dsRegistry.getSourceAlias());
                    continue;
                }
                
                List<TableRegistry> tables = discoverTables(ds, dsRegistry);
                totalDiscovered += tables.size();
                
                log.info("在数据源 {} 中发现 {} 个表", dsRegistry.getSourceAlias(), tables.size());
                
                // 注册发现的表
                for (TableRegistry table : tables) {
                    TableRegistry existing = tableRegistryService.getByTableName(table.getTableName());
                    if (existing == null) {
                        tableRegistryService.saveOrUpdate(table);
                        totalRegistered++;
                    } else {
                        log.debug("表已注册，跳过: {}", table.getTableName());
                    }
                }
                
            } catch (Exception e) {
                log.error("扫描数据源失败: {}", dsRegistry.getSourceAlias(), e);
            }
        }
        
        log.info("自动表发现完成: 发现 {} 个表，新注册 {} 个表", totalDiscovered, totalRegistered);
    }
    
    /**
     * 从数据源中发现所有表
     */
    private List<TableRegistry> discoverTables(DataSource ds, DataSourceRegistry dsRegistry) throws Exception {
        List<TableRegistry> tables = new ArrayList<>();
        
        try (Connection conn = ds.getConnection()) {
            DatabaseMetaData metaData = conn.getMetaData();
            String catalog = conn.getCatalog();
            String schema = conn.getSchema();
            
            log.debug("扫描catalog: {}, schema: {}", catalog, schema);
            
            // 获取所有表
            try (ResultSet rs = metaData.getTables(catalog, schema, "%", new String[]{"TABLE"})) {
                while (rs.next()) {
                    String tableName = rs.getString("TABLE_NAME");
                    String tableType = rs.getString("TABLE_TYPE");
                    String remarks = rs.getString("REMARKS");
                    
                    // 跳过系统表
                    if (isSystemTable(tableName)) {
                        continue;
                    }
                    
                    TableRegistry table = new TableRegistry();
                    table.setTableName(tableName);
                    table.setTableAlias(tableName); // 默认别名与表名相同
                    table.setDataSourceId(dsRegistry.getId());
                    table.setDataSourceAlias(dsRegistry.getSourceAlias());
                    table.setTableType("table");
                    table.setRemark(remarks != null && !remarks.isEmpty() ? remarks : "自动发现的表");
                    table.setEnabled(true);
                    table.setCreateTime(new Date());
                    table.setUpdateTime(new Date());
                    table.setYn(1);
                    
                    // 生成SQL内容
                    List<String> columns = getTableColumns(metaData, catalog, schema, tableName);
                    if (!columns.isEmpty()) {
                        String sqlContent = generateSelectSql(tableName, columns);
                        table.setSqlContent(sqlContent);
                    }
                    
                    tables.add(table);
                }
            }
        }
        
        return tables;
    }
    
    /**
     * 获取表的所有列
     */
    private List<String> getTableColumns(DatabaseMetaData metaData, String catalog, String schema, String tableName) throws Exception {
        List<String> columns = new ArrayList<>();
        
        try (ResultSet rs = metaData.getColumns(catalog, schema, tableName, "%")) {
            while (rs.next()) {
                String columnName = rs.getString("COLUMN_NAME");
                columns.add(columnName);
            }
        }
        
        return columns;
    }
    
    /**
     * 生成SELECT SQL语句
     */
    private String generateSelectSql(String tableName, List<String> columns) {
        StringBuilder sql = new StringBuilder("SELECT ");
        
        for (int i = 0; i < columns.size(); i++) {
            if (i > 0) {
                sql.append(", ");
            }
            sql.append("`").append(columns.get(i)).append("`");
        }
        
        sql.append(" FROM `").append(tableName).append("`");
        
        return sql.toString();
    }
    
    /**
     * 判断是否为系统表
     */
    private boolean isSystemTable(String tableName) {
        if (tableName == null) {
            return true;
        }
        
        String lower = tableName.toLowerCase();
        
        // MySQL系统表
        if (lower.startsWith("mysql.") || lower.startsWith("information_schema.") || 
            lower.startsWith("performance_schema.") || lower.startsWith("sys.")) {
            return true;
        }
        
        // 内部表
        if (lower.startsWith("_") || lower.startsWith("tmp_") || lower.startsWith("temp_")) {
            return true;
        }
        
        return false;
    }
}
