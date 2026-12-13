package com.jd.genie.config;

import com.jd.genie.config.data.DataAgentConfig;
import com.jd.genie.config.data.DataAgentConstants;
import com.jd.genie.config.data.DataAgentModelConfig;
import com.jd.genie.config.data.EsConfig;
import com.jd.genie.config.data.QdrantConfig;
import com.jd.genie.entity.TableRegistry;
import com.jd.genie.service.ChatModelInfoService;
import com.jd.genie.service.ColumnValueSyncService;
import com.jd.genie.service.QdrantService;
import com.jd.genie.service.TableRegistryService;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;

import java.util.ArrayList;
import java.util.List;

@Slf4j
@Component
public class DataAgentInitRunner implements CommandLineRunner {

    @Autowired
    private DataAgentConfig dataAgentConfig;
    @Autowired
    private QdrantService qdrantService;
    @Autowired
    private ChatModelInfoService chatModelInfoService;
    @Autowired
    private ColumnValueSyncService columnValueSyncService;
    @Autowired
    private TableRegistryService tableRegistryService;


    @Override
    public void run(String... args) throws Exception {
        // 自动从table_registry生成model配置
        autoGenerateModelConfigs();
        
        log.info("dataAgent config:{}", dataAgentConfig);
        QdrantConfig qdrantConfig = dataAgentConfig.getQdrantConfig();
        if (qdrantConfig.getEnable()) {
            qdrantService.createCosineCollection(DataAgentConstants.SCHEMA_COLLECTION_NAME, 1024);
            log.info("qdrant collection init success");
        }
        EsConfig esConfig = dataAgentConfig.getEsConfig();
        if (esConfig.getEnable()) {
            columnValueSyncService.initColumnValueIndex();
            log.info("column value es index init success");
        }
        chatModelInfoService.initModelInfo(dataAgentConfig);
    }
    
    /**
     * 自动从table_registry生成model配置
     */
    private void autoGenerateModelConfigs() {
        try {
            // 获取所有已注册的表（排除系统表）
            List<TableRegistry> tables = tableRegistryService.findAllActiveTables();
            List<String> systemTables = List.of("chat_model_info", "chat_model_schema", 
                                                "data_source_registry", "table_registry");
            
            List<DataAgentModelConfig> existingModels = dataAgentConfig.getModelList();
            if (existingModels == null) {
                existingModels = new ArrayList<>();
            }
            
            // 创建一个Map来存储已配置的表
            List<String> configuredTables = new ArrayList<>();
            for (DataAgentModelConfig model : existingModels) {
                configuredTables.add(model.getContent());
            }
            
            // 自动生成未配置的业务表的模型配置
            int autoConfigCount = 0;
            for (TableRegistry table : tables) {
                String tableName = table.getTableName();
                
                // 跳过系统表和已配置的表
                if (systemTables.contains(tableName) || configuredTables.contains(tableName)) {
                    continue;
                }
                
                // 生成默认配置
                DataAgentModelConfig autoConfig = new DataAgentModelConfig();
                autoConfig.setName(table.getTableAlias() != null ? table.getTableAlias() : tableName);
                autoConfig.setId("t_" + tableName + "_auto");
                autoConfig.setType("table");
                autoConfig.setContent(tableName);
                autoConfig.setRemark("自动生成的数据表: " + tableName);
                autoConfig.setBusinessPrompt("");
                autoConfig.setIgnoreFields("");
                autoConfig.setDefaultRecallFields("");
                autoConfig.setAnalyzeSuggestFields("");
                autoConfig.setAnalyzeForbidFields("");
                autoConfig.setSyncValueFields("");
                autoConfig.setColumnAliasMap("{}");
                
                existingModels.add(autoConfig);
                autoConfigCount++;
                log.info("自动生成表配置: {} ({})", tableName, table.getTableAlias());
            }
            
            dataAgentConfig.setModelList(existingModels);
            log.info("自动配置完成: 从application.yml预设 {} 个表，自动生成 {} 个表配置", 
                    existingModels.size() - autoConfigCount, autoConfigCount);
            
        } catch (Exception e) {
            log.warn("自动生成model配置失败: {}", e.getMessage(), e);
        }
    }
}
