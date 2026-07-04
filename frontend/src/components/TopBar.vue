<template>
  <header class="top-bar">
    <div class="top-bar-inner">
      <div class="top-bar-left">
        <h1 class="product-name">运输方案比价智能体</h1>
        <span class="data-status" v-if="statistics?.total_records">
          已导入 {{ statistics.total_records }} 条报价
          <template v-if="statistics.carriers?.length"> / {{ statistics.carriers.length }} 家承运商</template>
          <template v-if="statistics.dest_ports?.length"> / {{ statistics.dest_ports.length }} 个目的港</template>
        </span>
      </div>

      <div class="top-bar-right">
        <div class="llm-status" :class="{ connected: connectionStatus.llm, error: connectionStatus.configured && !connectionStatus.llm }">
          <span class="status-dot"></span>
          <span class="status-text">
            {{ connectionStatus.llm ? 'LLM 已连接' : (connectionStatus.configured ? 'LLM 连接异常' : 'LLM 未配置') }}
          </span>
          <span v-if="connectionStatus.model" class="model-name">{{ connectionStatus.model }}</span>
          <el-tooltip v-if="connectionStatus.error" :content="connectionStatus.error" placement="bottom">
            <el-icon class="status-error-icon" :size="13"><WarningFilled /></el-icon>
          </el-tooltip>
        </div>

        <div class="top-bar-actions">
          <el-button text size="small" @click="$emit('open-data')">
            <el-icon><FolderOpened /></el-icon>
            <span>数据管理</span>
          </el-button>
          <el-button text size="small" @click="$emit('open-settings')">
            <el-icon><Setting /></el-icon>
            <span>API 设置</span>
          </el-button>
          <el-button text size="small" @click="$emit('open-history')">
            <el-icon><Clock /></el-icon>
            <span>历史</span>
            <el-badge v-if="historyCount > 0" :value="historyCount" :max="99" class="history-badge" />
          </el-button>
        </div>
      </div>
    </div>
  </header>
</template>

<script setup>
import { FolderOpened, Setting, Clock, WarningFilled } from '@element-plus/icons-vue'

defineProps({
  statistics: { type: Object, default: () => ({}) },
  connectionStatus: { type: Object, default: () => ({ online: true, llm: false }) },
  credentials: { type: Object, default: () => ({}) },
  hasCustomAgent: { type: Boolean, default: false },
  historyCount: { type: Number, default: 0 },
})

defineEmits(['open-settings', 'open-data', 'open-history'])
</script>

<style scoped>
.top-bar {
  background: var(--color-bg-white, #fff);
  border-bottom: 1px solid var(--color-border, #e2e8f0);
  position: sticky;
  top: 0;
  z-index: 100;
}

.top-bar-inner {
  max-width: 960px;
  margin: 0 auto;
  padding: 12px 24px;
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 16px;
}

.top-bar-left {
  display: flex;
  align-items: baseline;
  gap: 16px;
  min-width: 0;
}

.product-name {
  font-size: 16px;
  font-weight: 700;
  color: var(--color-text, #1f2937);
  white-space: nowrap;
}

.data-status {
  font-size: 12px;
  color: var(--color-text-secondary, #64748b);
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.top-bar-right {
  display: flex;
  align-items: center;
  gap: 16px;
  flex-shrink: 0;
}

.llm-status {
  display: flex;
  align-items: center;
  gap: 6px;
  font-size: 12px;
  color: var(--color-text-secondary, #64748b);
}

.status-dot {
  width: 7px;
  height: 7px;
  border-radius: 50%;
  background: #ef4444;
}

.llm-status.connected .status-dot {
  background: #22c55e;
}

.llm-status.error .status-dot {
  background: #f59e0b;
}

.status-text {
  white-space: nowrap;
}

.status-error-icon {
  color: #f59e0b;
  flex-shrink: 0;
}

.model-name {
  color: var(--color-text-secondary, #94a3b8);
  font-size: 11px;
}

.top-bar-actions {
  display: flex;
  align-items: center;
  gap: 4px;
}

.top-bar-actions .el-button {
  display: flex;
  align-items: center;
  gap: 4px;
  font-size: 13px;
  color: var(--color-text-secondary, #64748b);
}

.history-badge {
  margin-left: 6px;
}

@media (max-width: 768px) {
  .top-bar-inner {
    padding: 10px 16px;
    flex-wrap: wrap;
  }

  .top-bar-left {
    flex-direction: column;
    align-items: flex-start;
    gap: 2px;
  }

  .top-bar-actions span {
    display: none;
  }

  .llm-status .status-text,
  .llm-status .model-name {
    display: none;
  }
}
</style>
