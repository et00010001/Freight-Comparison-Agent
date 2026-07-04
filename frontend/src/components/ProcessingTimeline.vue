<template>
  <div class="processing-timeline">
    <div class="timeline-title">正在处理</div>
    <div class="timeline-steps">
      <div
        v-for="(stage, i) in stages"
        :key="i"
        class="timeline-step"
        :class="stage.status"
      >
        <div class="step-indicator">
          <el-icon v-if="stage.status === 'finish'" :size="14"><Check /></el-icon>
          <el-icon v-else-if="stage.status === 'process'" :size="14" class="is-loading"><Loading /></el-icon>
          <span v-else class="step-num">{{ i + 1 }}</span>
        </div>
        <span class="step-label">{{ stage.label }}</span>
      </div>
    </div>
  </div>
</template>

<script setup>
import { Check, Loading } from '@element-plus/icons-vue'

defineProps({
  stages: { type: Array, default: () => [] }
})
</script>

<style scoped>
.processing-timeline {
  background: var(--color-bg-white, #fff);
  border: 1px solid var(--color-border, #e2e8f0);
  border-radius: var(--radius-lg, 8px);
  padding: 24px;
}

.timeline-title {
  font-size: 15px;
  font-weight: 600;
  color: var(--color-text, #1f2937);
  margin-bottom: 20px;
}

.timeline-steps {
  display: flex;
  flex-direction: column;
  gap: 0;
}

.timeline-step {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 10px 0;
  position: relative;
}

.timeline-step:not(:last-child)::after {
  content: '';
  position: absolute;
  left: 13px;
  top: 34px;
  bottom: -10px;
  width: 1px;
  background: var(--color-border, #e2e8f0);
}

.timeline-step.finish:not(:last-child)::after {
  background: #0f766e;
}

.step-indicator {
  width: 28px;
  height: 28px;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
  border: 2px solid var(--color-border, #e2e8f0);
  background: var(--color-bg-white, #fff);
  color: var(--color-text-secondary, #94a3b8);
  font-size: 12px;
}

.timeline-step.finish .step-indicator {
  background: #0f766e;
  border-color: #0f766e;
  color: #fff;
}

.timeline-step.process .step-indicator {
  border-color: var(--color-primary, #2563eb);
  color: var(--color-primary, #2563eb);
}

.step-label {
  font-size: 14px;
  color: var(--color-text-secondary, #64748b);
}

.timeline-step.finish .step-label {
  color: #0f766e;
}

.timeline-step.process .step-label {
  color: var(--color-text, #1f2937);
  font-weight: 500;
}

.step-num {
  font-size: 11px;
  font-weight: 600;
}
</style>
