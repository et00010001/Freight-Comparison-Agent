<template>
  <div class="plan-list">
    <div class="list-header">
      <div>
        <span class="list-label">{{ isTransfer ? '转运方案' : '其他可选方案' }}</span>
        <span class="list-count">{{ displayPlans.length }} 个方案</span>
      </div>
      <el-tag v-if="sortBasis" :type="sortBasis.type" size="small" effect="plain">
        {{ sortBasis.text }}
      </el-tag>
    </div>

    <!-- 直达方案表格 -->
    <div v-if="!isTransfer && displayPlans.length > 0" class="table-wrap">
      <table class="plan-table">
        <thead>
          <tr>
            <th>排名</th>
            <th>承运商</th>
            <th>方式</th>
            <th>服务</th>
            <th>评级</th>
            <th>时效</th>
            <th>成本</th>
            <th>评分</th>
            <th>操作</th>
          </tr>
        </thead>
        <tbody>
          <tr
            v-for="(plan, index) in displayPlans"
            :key="plan.carrier + plan.mode + plan.service_level"
            :class="{ recommended: isRecommended(plan) }"
          >
            <td>
              <span class="rank" :class="{ top: index === 0 }">{{ index + 1 }}</span>
            </td>
            <td><strong>{{ plan.carrier }}</strong></td>
            <td>
              <el-tag :type="plan.mode === 'AIR' ? 'primary' : 'success'" size="small" effect="plain">
                {{ plan.mode === 'AIR' ? '空运' : '陆运' }}
              </el-tag>
            </td>
            <td>{{ plan.service_level === 'DTD' ? '门到门' : '门到港' }}</td>
            <td>
              <el-tag :type="getRatingType(plan.service_rating)" size="small" effect="plain">
                {{ plan.service_rating || '-' }}
              </el-tag>
            </td>
            <td>{{ plan.transport_days }}天</td>
            <td class="cost-cell">${{ plan.total_cost.toFixed(2) }}</td>
            <td>
              <el-tag v-if="typeof plan.score === 'number'" :type="getScoreType(plan.score)" size="small" effect="plain">
                {{ plan.score.toFixed(3) }}
              </el-tag>
              <span v-else>-</span>
            </td>
            <td>
              <el-button size="small" text type="primary" @click="$emit('view-detail', plan)">
                详情
              </el-button>
            </td>
          </tr>
        </tbody>
      </table>
    </div>

    <!-- 转运方案卡片 -->
    <div v-if="isTransfer" class="transfer-list">
      <div v-for="(tr, i) in displayPlans" :key="'tr-' + i" class="transfer-card">
        <div class="transfer-path">
          <span v-for="(p, j) in tr.path" :key="j" class="path-node">
            <el-tag size="small" :type="j === 0 ? '' : j === tr.path.length - 1 ? 'success' : 'warning'">
              {{ getPortName(p) }}
            </el-tag>
            <span v-if="j < tr.path.length - 1" class="path-arrow">→</span>
          </span>
          <span class="transfer-badge">经{{ tr.hop_count }}次转运</span>
        </div>
        <div class="transfer-meta">
          <span>总成本 <strong>${{ tr.total_cost.toFixed(2) }}</strong></span>
          <span>总耗时 <strong>{{ tr.total_estimated_days }}天</strong></span>
          <span v-if="typeof tr.score === 'number'">
            评分 <el-tag :type="getScoreType(tr.score)" size="small">{{ tr.score.toFixed(3) }}</el-tag>
          </span>
        </div>
        <el-button size="small" text type="primary" @click="$emit('view-detail', tr)">
          查看详情
        </el-button>
      </div>
    </div>
  </div>
</template>

<script setup>
import { computed } from 'vue'
import { getPortName } from '../utils/portUtils.js'

const props = defineProps({
  result: { type: Object, required: true },
  isTransfer: { type: Boolean, default: false },
})

defineEmits(['view-detail'])

const displayPlans = computed(() => {
  if (props.isTransfer) {
    return props.result.transfer_routes || []
  }

  const plans = props.result.available_plans || []
  const priority = props.result.order_info?.priority

  return [...plans].sort((a, b) => {
    if (priority === 'cost') return a.total_cost - b.total_cost
    if (priority === 'time') return a.transport_days - b.transport_days
    return (b.score || 0) - (a.score || 0)
  })
})

const sortBasis = computed(() => {
  if (props.isTransfer) return null
  const priority = props.result.order_info?.priority
  if (priority === 'cost') return { text: '按成本排序', type: 'success' }
  if (priority === 'time') return { text: '按时效排序', type: 'danger' }
  return { text: '按综合评分排序', type: 'primary' }
})

const isRecommended = (plan) => {
  const rec = props.result.recommended_plan?.plan
  return rec && plan.carrier === rec.carrier && plan.mode === rec.mode
}

const getRatingType = (rating) => {
  const types = { A: 'success', B: 'success', C: 'warning', D: 'danger', E: 'danger' }
  return types[rating] || 'info'
}

const getScoreType = (score) => {
  if (score >= 0.8) return 'success'
  if (score >= 0.6) return 'warning'
  return 'danger'
}
</script>

<style scoped>
.plan-list {
  background: var(--color-bg-white, #fff);
  border: 1px solid var(--color-border, #e2e8f0);
  border-radius: var(--radius-lg, 8px);
  padding: 20px;
}

.list-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 16px;
}

.list-label {
  font-size: 15px;
  font-weight: 600;
  color: var(--color-text, #1f2937);
  margin-right: 10px;
}

.list-count {
  font-size: 12px;
  color: var(--color-text-secondary, #94a3b8);
}

/* Table */
.table-wrap {
  overflow-x: auto;
}

.plan-table {
  border-collapse: collapse;
  width: 100%;
  min-width: 700px;
}

.plan-table th,
.plan-table td {
  padding: 10px 12px;
  text-align: left;
  border-bottom: 1px solid var(--color-border, #e2e8f0);
}

.plan-table th {
  background: var(--color-bg, #f8fafc);
  font-size: 12px;
  font-weight: 600;
  color: var(--color-text-secondary, #64748b);
}

.plan-table td {
  font-size: 13px;
  color: var(--color-text, #334155);
}

.plan-table tr:hover {
  background: var(--color-bg, #f8fafc);
}

.plan-table tr.recommended {
  background: var(--color-success-light, #f0fdfa);
  box-shadow: inset 3px 0 0 #0f766e;
}

.rank {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 24px;
  height: 24px;
  border-radius: 50%;
  background: var(--color-border, #e2e8f0);
  font-size: 12px;
  font-weight: 700;
  color: var(--color-text-secondary, #475569);
}

.rank.top {
  background: #ccfbf1;
  color: #0f766e;
}

.cost-cell {
  font-weight: 600;
  color: #0f766e;
}

/* Transfer cards */
.transfer-list {
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.transfer-card {
  border: 1px solid var(--color-border, #e2e8f0);
  border-radius: var(--radius, 6px);
  padding: 14px;
  background: var(--color-bg, #f8fafc);
}

.transfer-path {
  display: flex;
  align-items: center;
  gap: 4px;
  flex-wrap: wrap;
  margin-bottom: 10px;
}

.path-arrow {
  color: #94a3b8;
  font-weight: 700;
  margin: 0 2px;
}

.transfer-badge {
  color: var(--color-warning, #d97706);
  font-size: 12px;
  margin-left: 8px;
  font-weight: 500;
}

.transfer-meta {
  display: flex;
  gap: 16px;
  flex-wrap: wrap;
  font-size: 13px;
  color: var(--color-text-secondary, #64748b);
  margin-bottom: 8px;
}

.transfer-meta strong {
  color: #0f766e;
}
</style>
