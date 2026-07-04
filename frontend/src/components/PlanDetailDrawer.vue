<template>
  <el-drawer
    :model-value="modelValue"
    @update:model-value="$emit('update:modelValue', $event)"
    title="方案详情"
    direction="rtl"
    size="420px"
  >
    <template v-if="plan">
      <!-- 基本信息 -->
      <div class="detail-section">
        <h4 class="section-title">基本信息</h4>
        <div class="info-grid">
          <div class="info-item">
            <span class="info-label">承运商</span>
            <span class="info-value">{{ plan.carrier || plan.plan?.carrier }}</span>
          </div>
          <div class="info-item">
            <span class="info-label">运输方式</span>
            <span class="info-value">{{ modeText }}</span>
          </div>
          <div class="info-item">
            <span class="info-label">服务级别</span>
            <span class="info-value">{{ serviceText }}</span>
          </div>
          <div class="info-item">
            <span class="info-label">运输天数</span>
            <span class="info-value">{{ plan.transport_days || plan.plan?.transport_days }} 天</span>
          </div>
          <div class="info-item">
            <span class="info-label">总费用</span>
            <span class="info-value cost">${{ totalCost.toFixed(2) }}</span>
          </div>
          <div class="info-item" v-if="plan.service_rating || plan.plan?.service_rating">
            <span class="info-label">服务评级</span>
            <span class="info-value">
              <el-tag :type="ratingType" size="small">{{ plan.service_rating || plan.plan?.service_rating }}</el-tag>
            </span>
          </div>
        </div>
      </div>

      <!-- 评分明细 -->
      <div class="detail-section" v-if="scoreDetails">
        <h4 class="section-title">费用拆解</h4>
        <div class="score-grid">
          <div class="score-item">
            <span class="score-label">成本得分</span>
            <span class="score-value">{{ scoreDetails.cost_score?.toFixed(3) || '-' }}</span>
          </div>
          <div class="score-item">
            <span class="score-label">时效得分</span>
            <span class="score-value">{{ scoreDetails.time_score?.toFixed(3) || '-' }}</span>
          </div>
          <div class="score-item">
            <span class="score-label">服务得分</span>
            <span class="score-value">{{ scoreDetails.service_score?.toFixed(3) || '-' }}</span>
          </div>
        </div>
      </div>

      <!-- 权重配置 -->
      <div class="detail-section" v-if="scoreDetails?.weights">
        <h4 class="section-title">权重说明</h4>
        <div class="weight-list">
          <div class="weight-item">
            <span>成本权重</span>
            <span>{{ (scoreDetails.weights.cost * 100).toFixed(0) }}%</span>
          </div>
          <div class="weight-item">
            <span>时效权重</span>
            <span>{{ (scoreDetails.weights.time * 100).toFixed(0) }}%</span>
          </div>
          <div class="weight-item">
            <span>服务权重</span>
            <span>{{ (scoreDetails.weights.service * 100).toFixed(0) }}%</span>
          </div>
        </div>
      </div>

      <!-- 转运路径 -->
      <div class="detail-section" v-if="plan.path">
        <h4 class="section-title">运输路径</h4>
        <div class="path-display">
          <span v-for="(p, j) in plan.path" :key="j">
            <el-tag size="small">{{ getPortName(p) }}</el-tag>
            <span v-if="j < plan.path.length - 1" class="path-arrow">→</span>
          </span>
        </div>
      </div>

      <!-- 转运分段 -->
      <div class="detail-section" v-if="plan.legs?.length > 0">
        <h4 class="section-title">转运分段</h4>
        <div v-for="(leg, k) in plan.legs" :key="k" class="leg-card">
          <div class="leg-header">
            <span class="leg-label">第{{ k + 1 }}段</span>
            <span>{{ leg.carrier }}</span>
          </div>
          <div class="leg-info">
            <span>{{ getPortName(leg.from_port) }} → {{ getPortName(leg.to_port) }}</span>
            <span>{{ leg.mode === 'AIR' ? '空运' : '陆运' }} · {{ leg.service_level === 'DTD' ? '门到门' : '门到港' }}</span>
            <span>${{ leg.total_cost?.toFixed(2) }} · {{ leg.transport_days }}天</span>
          </div>
        </div>
      </div>
    </template>
  </el-drawer>
</template>

<script setup>
import { computed } from 'vue'
import { getPortName } from '../utils/portUtils.js'

const props = defineProps({
  modelValue: { type: Boolean, default: false },
  plan: { type: Object, default: null },
  orderInfo: { type: Object, default: null },
})

defineEmits(['update:modelValue'])

const modeText = computed(() => {
  const mode = props.plan?.mode || props.plan?.plan?.mode
  return mode === 'AIR' ? '空运' : '陆运'
})

const serviceText = computed(() => {
  const level = props.plan?.service_level || props.plan?.plan?.service_level
  return level === 'DTD' ? '门到门' : '门到港'
})

const totalCost = computed(() => {
  return props.plan?.total_cost || props.plan?.plan?.total_cost || 0
})

const scoreDetails = computed(() => {
  return props.plan?.score_details || props.plan?.plan?.score_details || null
})

const ratingType = computed(() => {
  const r = props.plan?.service_rating || props.plan?.plan?.service_rating
  if (r === 'A' || r === 'B') return 'success'
  if (r === 'C') return 'warning'
  if (r === 'D' || r === 'E') return 'danger'
  return 'info'
})
</script>

<style scoped>
.detail-section {
  margin-bottom: 24px;
}

.section-title {
  font-size: 14px;
  font-weight: 600;
  color: var(--color-text, #1f2937);
  margin-bottom: 12px;
  padding-bottom: 8px;
  border-bottom: 1px solid var(--color-border, #e2e8f0);
}

.info-grid {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 10px;
}

.info-item {
  background: var(--color-bg, #f8fafc);
  border-radius: var(--radius, 6px);
  padding: 10px;
}

.info-label {
  display: block;
  font-size: 12px;
  color: var(--color-text-secondary, #64748b);
  margin-bottom: 4px;
}

.info-value {
  font-size: 15px;
  font-weight: 600;
  color: var(--color-text, #1f2937);
}

.info-value.cost {
  color: #0f766e;
}

/* Score */
.score-grid {
  display: grid;
  grid-template-columns: 1fr 1fr 1fr;
  gap: 8px;
}

.score-item {
  text-align: center;
  background: var(--color-bg, #f8fafc);
  border-radius: var(--radius, 6px);
  padding: 10px 8px;
}

.score-label {
  display: block;
  font-size: 11px;
  color: var(--color-text-secondary, #94a3b8);
  margin-bottom: 4px;
}

.score-value {
  font-size: 16px;
  font-weight: 700;
  color: var(--color-text, #1f2937);
}

/* Weights */
.weight-list {
  display: flex;
  flex-direction: column;
  gap: 8px;
}

.weight-item {
  display: flex;
  justify-content: space-between;
  font-size: 13px;
  color: var(--color-text-secondary, #64748b);
}

/* Path */
.path-display {
  display: flex;
  align-items: center;
  gap: 4px;
  flex-wrap: wrap;
}

.path-arrow {
  color: #94a3b8;
  font-weight: 700;
  margin: 0 2px;
}

/* Legs */
.leg-card {
  border: 1px solid var(--color-border, #e2e8f0);
  border-radius: var(--radius, 6px);
  padding: 10px;
  margin-bottom: 8px;
}

.leg-header {
  display: flex;
  align-items: center;
  gap: 8px;
  margin-bottom: 6px;
  font-size: 13px;
  font-weight: 600;
  color: var(--color-text, #1f2937);
}

.leg-label {
  background: var(--color-warning-light, #fef3c7);
  color: #92400e;
  padding: 2px 8px;
  border-radius: 4px;
  font-size: 11px;
  font-weight: 700;
}

.leg-info {
  display: flex;
  flex-direction: column;
  gap: 2px;
  font-size: 12px;
  color: var(--color-text-secondary, #64748b);
}
</style>
