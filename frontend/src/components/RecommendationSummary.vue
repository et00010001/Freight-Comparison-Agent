<template>
  <div class="recommend-summary">
    <div class="summary-header">
      <div>
        <span class="summary-label">最佳推荐</span>
        <h2 class="carrier-name">{{ plan.plan.carrier }}</h2>
      </div>
      <el-tag type="success" effect="dark" size="small">推荐方案</el-tag>
    </div>

    <div class="summary-grid">
      <div class="summary-item">
        <span class="item-label">总费用</span>
        <span class="item-value cost">${{ plan.plan.total_cost.toFixed(2) }}</span>
      </div>
      <div class="summary-item">
        <span class="item-label">预计时效</span>
        <span class="item-value">{{ plan.plan.transport_days }} 天</span>
      </div>
      <div class="summary-item">
        <span class="item-label">运输方式</span>
        <span class="item-value">{{ plan.plan.mode === 'AIR' ? '空运' : '陆运' }}</span>
      </div>
      <div class="summary-item">
        <span class="item-label">服务级别</span>
        <span class="item-value">{{ plan.plan.service_level === 'DTD' ? '门到门' : '门到港' }}</span>
      </div>
      <div class="summary-item" v-if="plan.plan.service_rating">
        <span class="item-label">服务评级</span>
        <span class="item-value">
          <el-tag :type="ratingType" size="small" effect="plain">{{ plan.plan.service_rating }}</el-tag>
        </span>
      </div>
      <div class="summary-item" v-if="typeof plan.plan.score === 'number'">
        <span class="item-label">综合评分</span>
        <span class="item-value">{{ plan.plan.score.toFixed(3) }}</span>
      </div>
    </div>

    <div class="reason-box" v-if="plan.reason">
      <span class="reason-label">推荐理由</span>
      <p class="reason-text">{{ plan.reason }}</p>
    </div>
  </div>
</template>

<script setup>
import { computed } from 'vue'

const props = defineProps({
  plan: { type: Object, required: true },
  orderInfo: { type: Object, default: null },
})

const ratingType = computed(() => {
  const r = props.plan.plan?.service_rating
  if (r === 'A' || r === 'B') return 'success'
  if (r === 'C') return 'warning'
  if (r === 'D' || r === 'E') return 'danger'
  return 'info'
})
</script>

<style scoped>
.recommend-summary {
  background: var(--color-bg-white, #fff);
  border: 1px solid var(--color-border, #e2e8f0);
  border-radius: var(--radius-lg, 8px);
  padding: 24px;
  border-left: 3px solid #0f766e;
}

.summary-header {
  display: flex;
  justify-content: space-between;
  align-items: flex-start;
  margin-bottom: 20px;
}

.summary-label {
  font-size: 12px;
  font-weight: 600;
  color: #0f766e;
  text-transform: uppercase;
  letter-spacing: 0.05em;
}

.carrier-name {
  font-size: 22px;
  font-weight: 700;
  color: var(--color-text, #1f2937);
  margin-top: 4px;
}

.summary-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(140px, 1fr));
  gap: 12px;
  margin-bottom: 20px;
}

.summary-item {
  background: var(--color-bg, #f8fafc);
  border: 1px solid var(--color-border, #e2e8f0);
  border-radius: var(--radius, 6px);
  padding: 12px;
}

.item-label {
  display: block;
  font-size: 12px;
  color: var(--color-text-secondary, #64748b);
  margin-bottom: 4px;
}

.item-value {
  font-size: 18px;
  font-weight: 700;
  color: var(--color-text, #1f2937);
}

.item-value.cost {
  color: #0f766e;
}

.reason-box {
  background: var(--color-bg, #f8fafc);
  border-left: 3px solid #0f766e;
  padding: 14px 16px;
  border-radius: var(--radius, 6px);
}

.reason-label {
  display: block;
  font-size: 12px;
  font-weight: 600;
  color: var(--color-text-secondary, #64748b);
  margin-bottom: 6px;
}

.reason-text {
  font-size: 14px;
  line-height: 1.6;
  color: var(--color-text, #334155);
  margin: 0;
}

@media (max-width: 640px) {
  .summary-grid {
    grid-template-columns: 1fr 1fr;
  }

  .carrier-name {
    font-size: 18px;
  }
}
</style>
