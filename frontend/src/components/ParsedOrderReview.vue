<template>
  <div class="parsed-review">
    <div class="review-header">
      <span class="review-title">AI 已理解的需求</span>
      <el-tag v-if="message" type="info" size="small" effect="plain">可修改</el-tag>
    </div>

    <!-- 摘要展示 -->
    <div class="review-summary" v-if="!editing">
      <span class="summary-text">
        <strong>{{ getPortName(order.orig_port) || '待定' }}</strong>
        <span class="arrow">→</span>
        <strong>{{ getPortName(order.dest_port) || '待定' }}</strong>
        <span class="sep">·</span>
        <span>{{ order.weight ? order.weight + 'kg' : '重量待定' }}</span>
        <template v-if="order.max_days">
          <span class="sep">·</span>
          <span>{{ order.max_days }}天内</span>
        </template>
        <span class="sep">·</span>
        <span v-if="order.priority === 'time'" class="tag-text priority-time">时效优先</span>
        <span v-else-if="order.priority === 'cost'" class="tag-text priority-cost">成本优先</span>
        <span v-else class="tag-text">综合推荐</span>
      </span>
    </div>

    <!-- 编辑模式 -->
    <div v-if="editing" class="edit-form">
      <div class="edit-grid">
        <div class="edit-item">
          <label>起运港</label>
          <el-select
            :model-value="localOrder.orig_port"
            @update:model-value="updateLocal('orig_port', $event)"
            filterable
            placeholder="选择起运港"
            style="width: 100%"
          >
            <el-option
              v-for="port in ports.orig_ports"
              :key="port.code"
              :label="port.name + ' (' + port.code + ')'"
              :value="port.code"
            />
          </el-select>
        </div>
        <div class="edit-item">
          <label>目的港</label>
          <el-select
            :model-value="localOrder.dest_port"
            @update:model-value="updateLocal('dest_port', $event)"
            filterable
            placeholder="选择目的港"
            style="width: 100%"
          >
            <el-option
              v-for="port in ports.dest_ports"
              :key="port.code"
              :label="port.name + ' (' + port.code + ')'"
              :value="port.code"
            />
          </el-select>
        </div>
        <div class="edit-item">
          <label>重量 (kg)</label>
          <el-input-number
            :model-value="localOrder.weight"
            @update:model-value="updateLocal('weight', $event)"
            :min="0.01"
            :precision="2"
            style="width: 100%"
          />
        </div>
        <div class="edit-item">
          <label>最大天数</label>
          <el-input-number
            :model-value="localOrder.max_days"
            @update:model-value="updateLocal('max_days', $event)"
            :min="0"
            :max="365"
            style="width: 100%"
          />
        </div>
      </div>
    </div>

    <!-- 缺失字段提示 -->
    <div v-if="missingFields?.length > 0" class="missing-hint">
      <el-icon><WarningFilled /></el-icon>
      <span>还需要补充：{{ missingLabels }}</span>
    </div>

    <!-- 操作 -->
    <div class="review-actions">
      <el-button v-if="!editing" @click="editing = true">修改字段</el-button>
      <el-button v-if="editing" @click="handleSaveEdit">保存修改</el-button>
      <el-button
        type="primary"
        @click="$emit('confirm')"
        :disabled="!canConfirm"
      >
        确认生成方案
      </el-button>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, reactive, watch } from 'vue'
import { WarningFilled } from '@element-plus/icons-vue'
import { getPortName } from '../utils/portUtils.js'

const props = defineProps({
  order: { type: Object, required: true },
  message: { type: String, default: '' },
  missingFields: { type: Array, default: () => [] },
  ports: { type: Object, default: () => ({ orig_ports: [], dest_ports: [] }) },
})

const emit = defineEmits(['confirm', 'edit', 'update:order'])

const editing = ref(false)
const localOrder = reactive({ ...props.order })

watch(() => props.order, (val) => {
  Object.assign(localOrder, val)
}, { deep: true })

const updateLocal = (field, value) => {
  localOrder[field] = value
}

const handleSaveEdit = () => {
  emit('update:order', { ...localOrder })
  editing.value = false
}

const canConfirm = computed(() => {
  return props.order.weight && props.order.orig_port && props.order.dest_port &&
    props.order.orig_port !== props.order.dest_port
})

const missingLabels = computed(() => {
  const map = { weight: '货物重量', orig_port: '起运港', dest_port: '目的港', max_days: '最大天数' }
  return props.missingFields.map(f => map[f] || f).join('、')
})
</script>

<style scoped>
.parsed-review {
  background: var(--color-primary-light, #eff6ff);
  border: 1px solid #bfdbfe;
  border-radius: var(--radius-lg, 8px);
  padding: 20px 24px;
}

.review-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 12px;
}

.review-title {
  font-size: 14px;
  font-weight: 600;
  color: var(--color-primary, #2563eb);
}

.review-summary {
  margin-bottom: 16px;
}

.summary-text {
  font-size: 16px;
  color: var(--color-text, #1f2937);
  line-height: 1.6;
}

.summary-text strong {
  font-weight: 600;
}

.arrow {
  margin: 0 6px;
  color: var(--color-text-secondary, #94a3b8);
}

.sep {
  margin: 0 6px;
  color: var(--color-border, #e2e8f0);
}

.tag-text {
  font-size: 13px;
  color: var(--color-text-secondary, #64748b);
}

.priority-time { color: var(--color-danger, #dc2626); font-weight: 500; }
.priority-cost { color: var(--color-success, #0f766e); font-weight: 500; }

/* Edit form */
.edit-form {
  margin-bottom: 16px;
}

.edit-grid {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 12px;
}

.edit-item label {
  display: block;
  font-size: 12px;
  font-weight: 500;
  color: var(--color-text-secondary, #64748b);
  margin-bottom: 4px;
}

/* Missing hint */
.missing-hint {
  display: flex;
  align-items: center;
  gap: 6px;
  font-size: 13px;
  color: var(--color-warning, #d97706);
  background: var(--color-warning-light, #fffbeb);
  padding: 8px 12px;
  border-radius: var(--radius, 6px);
  margin-bottom: 12px;
}

/* Actions */
.review-actions {
  display: flex;
  gap: 10px;
}

@media (max-width: 640px) {
  .edit-grid {
    grid-template-columns: 1fr;
  }

  .summary-text {
    font-size: 14px;
  }
}
</style>
