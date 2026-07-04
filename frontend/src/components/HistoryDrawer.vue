<template>
  <el-drawer
    :model-value="modelValue"
    @update:model-value="$emit('update:modelValue', $event)"
    title="历史记录"
    direction="rtl"
    size="380px"
  >
    <template #header>
      <div class="drawer-header">
        <span class="drawer-title">历史记录</span>
        <div class="header-actions" v-if="items.length > 0">
          <el-button size="small" text type="primary" @click="$emit('export-history')">
            导出
          </el-button>
          <el-button size="small" text type="danger" @click="handleClear">
            清空
          </el-button>
        </div>
      </div>
    </template>

    <div v-if="items.length === 0" class="empty-state">
      <el-icon :size="40" color="#cbd5e1"><Clock /></el-icon>
      <p>暂无查询记录</p>
      <span>输入运输需求后，历史将显示在这里</span>
    </div>

    <div v-else class="history-list">
      <div
        v-for="item in items"
        :key="item.id"
        class="history-item"
        @click="handleClick(item)"
      >
        <div class="item-top">
          <el-tag :type="tagType(item.replyType)" size="small" effect="plain">
            {{ tagLabel(item.replyType) }}
          </el-tag>
          <span class="item-time">{{ formatTime(item.timestamp) }}</span>
        </div>
        <p class="item-summary">{{ item.summary }}</p>
        <div v-if="item.result" class="item-result">
          <span>{{ item.result }}</span>
        </div>
      </div>
    </div>

    <!-- 详情弹窗 -->
    <el-dialog
      v-model="detailVisible"
      title="查询详情"
      width="400px"
      append-to-body
    >
      <div v-if="selectedItem" class="detail-content">
        <div class="detail-row">
          <span class="detail-label">查询时间</span>
          <span>{{ formatTimeFull(selectedItem.timestamp) }}</span>
        </div>
        <div class="detail-row">
          <span class="detail-label">用户输入</span>
          <span>{{ selectedItem.userInput || '-' }}</span>
        </div>
        <div class="detail-row">
          <span class="detail-label">系统回复</span>
          <span>{{ selectedItem.message || '-' }}</span>
        </div>
        <div v-if="selectedItem.order" class="detail-row">
          <span class="detail-label">订单信息</span>
          <span>{{ formatOrder(selectedItem.order) }}</span>
        </div>
        <div v-if="selectedItem.result" class="detail-row">
          <span class="detail-label">查询结果</span>
          <span>{{ selectedItem.result }}</span>
        </div>
      </div>
      <template #footer>
        <el-button @click="handleReload" type="primary" plain>
          载入此查询
        </el-button>
        <el-button @click="detailVisible = false">关闭</el-button>
      </template>
    </el-dialog>
  </el-drawer>
</template>

<script setup>
import { ref } from 'vue'
import { Clock } from '@element-plus/icons-vue'
import { ElMessageBox } from 'element-plus'
import { getPortName } from '../utils/portUtils.js'

const props = defineProps({
  modelValue: { type: Boolean, default: false },
  items: { type: Array, default: () => [] },
})

const emit = defineEmits(['update:modelValue', 'clear', 'reload', 'export-history'])

const detailVisible = ref(false)
const selectedItem = ref(null)

const tagType = (replyType) => {
  if (replyType === 'recommendation') return 'success'
  if (replyType === 'clarification') return 'warning'
  if (replyType === 'no_result') return 'danger'
  return 'info'
}

const tagLabel = (replyType) => {
  if (replyType === 'recommendation') return '已推荐'
  if (replyType === 'clarification') return '待补充'
  if (replyType === 'no_result') return '无结果'
  return '查询'
}

const formatTime = (ts) => {
  if (!ts) return ''
  const d = new Date(ts)
  return `${String(d.getHours()).padStart(2, '0')}:${String(d.getMinutes()).padStart(2, '0')}`
}

const formatTimeFull = (ts) => {
  if (!ts) return ''
  const d = new Date(ts)
  const m = String(d.getMonth() + 1).padStart(2, '0')
  const day = String(d.getDate()).padStart(2, '0')
  const h = String(d.getHours()).padStart(2, '0')
  const min = String(d.getMinutes()).padStart(2, '0')
  const s = String(d.getSeconds()).padStart(2, '0')
  return `${m}-${day} ${h}:${min}:${s}`
}

const formatOrder = (order) => {
  if (!order) return '-'
  const parts = []
  if (order.weight) parts.push(`${order.weight}kg`)
  if (order.orig_port) parts.push(getPortName(order.orig_port))
  if (order.dest_port) parts.push(`→ ${getPortName(order.dest_port)}`)
  if (order.max_days) parts.push(`${order.max_days}天内`)
  return parts.join('，') || '-'
}

const handleClick = (item) => {
  selectedItem.value = item
  detailVisible.value = true
}

const handleReload = () => {
  if (selectedItem.value) {
    emit('reload', selectedItem.value)
    detailVisible.value = false
  }
}

const handleClear = async () => {
  try {
    await ElMessageBox.confirm('确定清空所有历史记录？', '提示', {
      confirmButtonText: '确定',
      cancelButtonText: '取消',
      type: 'warning'
    })
    emit('clear')
  } catch { /* cancelled */ }
}
</script>

<style scoped>
.drawer-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  width: 100%;
}

.drawer-title {
  font-size: 16px;
  font-weight: 600;
}

.header-actions {
  display: flex;
  gap: 4px;
}

.empty-state {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  padding: 60px 20px;
  text-align: center;
}

.empty-state p {
  color: var(--color-text-secondary, #94a3b8);
  font-size: 14px;
  margin-top: 12px;
}

.empty-state span {
  color: #cbd5e1;
  font-size: 12px;
  margin-top: 4px;
}

.history-list {
  display: flex;
  flex-direction: column;
  gap: 4px;
}

.history-item {
  padding: 12px;
  border-radius: var(--radius, 6px);
  cursor: pointer;
  transition: background 0.15s;
  border: 1px solid transparent;
}

.history-item:hover {
  background: var(--color-bg, #f8fafc);
  border-color: var(--color-border, #e2e8f0);
}

.item-top {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 6px;
}

.item-time {
  color: #94a3b8;
  font-size: 11px;
  font-variant-numeric: tabular-nums;
}

.item-summary {
  font-size: 13px;
  color: var(--color-text, #334155);
  line-height: 1.5;
  margin: 0;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.item-result {
  margin-top: 4px;
  padding-top: 4px;
  border-top: 1px dashed var(--color-border, #e2e8f0);
}

.item-result span {
  font-size: 12px;
  color: var(--color-text-secondary, #64748b);
}

/* Detail */
.detail-content {
  display: flex;
  flex-direction: column;
  gap: 14px;
}

.detail-row {
  display: flex;
  flex-direction: column;
  gap: 4px;
}

.detail-label {
  font-size: 12px;
  font-weight: 600;
  color: var(--color-text-secondary, #64748b);
}

.detail-row > span:last-child {
  font-size: 14px;
  color: var(--color-text, #1e293b);
  line-height: 1.6;
}
</style>
