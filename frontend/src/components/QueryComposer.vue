<template>
  <div class="query-composer">
    <!-- 输入区 -->
    <div class="composer-input">
      <div class="composer-tabs">
        <button
          class="tab-btn"
          :class="{ active: activeTab === 'structured' }"
          @click="activeTab = 'structured'"
        >结构化填写</button>
        <button
          class="tab-btn"
          :class="{ active: activeTab === 'natural' }"
          @click="activeTab = 'natural'"
        >自然语言描述</button>
      </div>

      <!-- 结构化表单 -->
      <div v-if="activeTab === 'structured'" class="tab-panel">
        <div class="form-grid">
          <div class="form-item">
            <label>起运港 <span class="required">*</span></label>
            <el-select
              :model-value="form.orig_port"
              @update:model-value="updateField('orig_port', $event)"
              placeholder="请选择起运港"
              filterable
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
          <div class="form-item">
            <label>目的港 <span class="required">*</span></label>
            <el-select
              :model-value="form.dest_port"
              @update:model-value="updateField('dest_port', $event)"
              placeholder="请选择目的港"
              filterable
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
          <div class="form-item">
            <label>货物重量 (kg) <span class="required">*</span></label>
            <el-input-number
              :model-value="form.weight"
              @update:model-value="updateField('weight', $event)"
              :min="0.01"
              :precision="2"
              placeholder="请输入重量"
              style="width: 100%"
            />
          </div>
          <div class="form-item">
            <label>最大运输天数</label>
            <el-input-number
              :model-value="form.max_days"
              @update:model-value="updateField('max_days', $event)"
              :min="0"
              :max="365"
              placeholder="不限"
              style="width: 100%"
            />
          </div>
        </div>

        <div class="priority-row">
          <label class="priority-label">推荐偏好</label>
          <div class="priority-options">
            <button
              class="priority-btn"
              :class="{ active: !form.priority }"
              @click="updateField('priority', null)"
            >综合推荐</button>
            <button
              class="priority-btn"
              :class="{ active: form.priority === 'cost' }"
              @click="updateField('priority', 'cost')"
            >成本优先</button>
            <button
              class="priority-btn"
              :class="{ active: form.priority === 'time' }"
              @click="updateField('priority', 'time')"
            >时效优先</button>
          </div>
        </div>

        <el-button
          type="primary"
          size="large"
          class="submit-btn"
          :loading="pageState === 'comparing'"
          @click="$emit('compare')"
        >
          生成方案
        </el-button>
      </div>

      <!-- 自然语言输入 -->
      <div v-if="activeTab === 'natural'" class="tab-panel">
        <el-input
          v-model="nlText"
          type="textarea"
          :rows="4"
          placeholder="例如：从上海运 500kg 到洛杉矶，20 天内到达，尽量省钱"
          :disabled="pageState === 'parsing'"
        />
        <div class="nl-examples">
          <span class="examples-label">示例：</span>
          <button type="button" @click="nlText = '从上海运500kg到洛杉矶，越快越好'">时效优先</button>
          <button type="button" @click="nlText = '从大连运100kg到厦门，最便宜的方案'">成本优先</button>
          <button type="button" @click="nlText = '运2吨货物从深圳到釜山'">大重量</button>
        </div>
        <el-button
          type="primary"
          size="large"
          class="submit-btn"
          :loading="pageState === 'parsing'"
          @click="handleNLParse"
        >
          {{ pageState === 'parsing' ? '解析中...' : '解析需求' }}
        </el-button>
      </div>
    </div>

    <!-- 解析确认区 -->
    <ParsedOrderReview
      v-if="pageState === 'confirming' && parsedOrder"
      :order="parsedOrder"
      :message="agentMessage"
      :missing-fields="missingFields"
      :ports="ports"
      @confirm="$emit('confirm-order')"
      @edit="$emit('edit-order')"
      @update:order="handleOrderUpdate"
    />

    <!-- 追问补充 -->
    <div v-if="pageState === 'confirming' && missingFields?.length > 0 && sessionId" class="supplement-area">
      <p class="supplement-hint">请在上方自然语言输入中补充缺失信息，或切换到结构化填写。</p>
    </div>
  </div>
</template>

<script setup>
import { ref } from 'vue'
import { ElMessage } from 'element-plus'
import axios from 'axios'
import ParsedOrderReview from './ParsedOrderReview.vue'
import { getPortName } from '../utils/portUtils.js'

const props = defineProps({
  form: { type: Object, required: true },
  ports: { type: Object, default: () => ({ orig_ports: [], dest_ports: [] }) },
  connectionStatus: { type: Object, default: () => ({ online: true, llm: false }) },
  authHeaders: { type: Object, default: () => ({}) },
  pageState: { type: String, default: 'empty' },
  parsedOrder: { type: Object, default: null },
  agentMessage: { type: String, default: '' },
  missingFields: { type: Array, default: () => [] },
  sessionId: { type: String, default: null },
})

const emit = defineEmits([
  'update:form', 'nl-parsed', 'nl-agent-update', 'nl-processing',
  'confirm-order', 'edit-order', 'compare'
])

const activeTab = ref('structured')
const nlText = ref('')

const updateField = (field, value) => {
  emit('update:form', { ...props.form, [field]: value })
}

const handleOrderUpdate = (updatedOrder) => {
  emit('update:form', { ...props.form, ...updatedOrder })
}

// ---- 离线解析 ----
const parseOffline = (text) => {
  const result = { weight: null, orig_port: null, dest_port: null, max_days: null, priority: null }

  const weightMatch = text.match(/(\d+(?:\.\d+)?)\s*(?:kg|公斤|千克)/i)
  if (weightMatch) result.weight = parseFloat(weightMatch[1])

  const tonMatch = text.match(/(\d+(?:\.\d+)?)\s*(?:吨|tons?)/i)
  if (tonMatch) result.weight = parseFloat(tonMatch[1]) * 1000

  const portMap = {
    '上海': 'PORT02', '深圳': 'PORT03', '广州': 'PORT04',
    '宁波': 'PORT05', '青岛': 'PORT06', '天津': 'PORT07',
    '大连': 'PORT08', '厦门': 'PORT09', '香港': 'PORT10',
    '釜山': 'PORT11'
  }

  const portCodes = text.match(/PORT\s*(\d{1,2})/gi)
  if (portCodes && portCodes.length >= 2) {
    result.orig_port = portCodes[0].toUpperCase().replace(/\s/g, '')
    result.dest_port = portCodes[1].toUpperCase().replace(/\s/g, '')
  } else if (portCodes && portCodes.length === 1) {
    if (/到|运到|发到/.test(text)) {
      result.dest_port = portCodes[0].toUpperCase().replace(/\s/g, '')
    } else {
      result.orig_port = portCodes[0].toUpperCase().replace(/\s/g, '')
    }
  }

  if (!result.orig_port || !result.dest_port) {
    const routeMatch = text.match(/从\s*(\S+)\s*(?:.*?到)\s*(\S+)/)
    if (routeMatch) {
      for (const [name, code] of Object.entries(portMap)) {
        if (routeMatch[1].includes(name) && !result.orig_port) result.orig_port = code
        if (routeMatch[2].includes(name) && !result.dest_port) result.dest_port = code
      }
    }
    if (!result.dest_port) {
      const destMatch = text.match(/(?:运|发|送|寄)?到\s*(\S{2,})/)
      if (destMatch) {
        for (const [name, code] of Object.entries(portMap)) {
          if (destMatch[1].includes(name)) { result.dest_port = code; break }
        }
      }
    }
    if (!result.orig_port) {
      const origMatch = text.match(/从\s*(\S{2,})\s*(?:出发|发货|起运)?/)
      if (origMatch) {
        for (const [name, code] of Object.entries(portMap)) {
          if (origMatch[1].includes(name)) { result.orig_port = code; break }
        }
      }
    }
  }

  const daysMatch = text.match(/(\d+)\s*(?:天|日)/)
  if (daysMatch) result.max_days = parseInt(daysMatch[1])

  if (/尽快|越快越好|加急|紧急|最快/.test(text)) result.priority = 'time'
  else if (/最省钱|越便宜越好|成本优先|最便宜|省钱/.test(text)) result.priority = 'cost'

  return result
}

// ---- NL 解析 ----
const handleNLParse = async () => {
  if (!nlText.value.trim()) {
    ElMessage.warning('请输入运输需求描述')
    return
  }

  const userMsg = nlText.value.trim()
  emit('nl-processing', true)
  emit('nl-agent-update', {
    reply_type: 'processing',
    intent: 'detecting',
    missing_fields: [],
    order: null,
    message: '正在解析...',
    _userText: userMsg,
  })

  // 无 LLM 时用离线解析
  if (!props.connectionStatus.online || !props.connectionStatus.llm) {
    await new Promise(r => setTimeout(r, 300))
    const offline = parseOffline(userMsg)
    const missing = []
    if (!offline.weight) missing.push('weight')
    if (!offline.orig_port) missing.push('orig_port')
    if (!offline.dest_port) missing.push('dest_port')

    emit('nl-parsed', offline)
    emit('nl-agent-update', {
      reply_type: missing.length > 0 ? 'clarification' : 'recommendation',
      intent: 'compare_freight',
      missing_fields: missing,
      order: offline,
      message: missing.length > 0
        ? `已识别部分信息，还需要补充：${missing.map(f => ({ weight: '货物重量', orig_port: '起运港', dest_port: '目的港' }[f] || f)).join('、')}`
        : `已识别：${offline.weight}kg，${getPortName(offline.orig_port)} → ${getPortName(offline.dest_port)}`,
      parse_source: 'offline_regex',
      feedback_source: null,
    })
    emit('nl-processing', false)
    nlText.value = ''
    return
  }

  // 在线模式
  try {
    const { data } = await axios.post('/api/agentic_chat', {
      message: userMsg,
      session_id: props.sessionId || null
    }, { headers: props.authHeaders })

    emit('nl-agent-update', { ...data, _userText: userMsg })

    if (data.reply_type === 'error') {
      ElMessage.error(data.message || '请求失败')
    } else if (data.reply_type === 'clarification') {
      emit('nl-parsed', data.order || {})
      ElMessage.info('信息不完整，请补充')
    } else if (data.reply_type === 'recommendation') {
      emit('nl-parsed', data.order || {})
      ElMessage.success('解析完成')
    } else if (data.reply_type === 'no_result') {
      emit('nl-parsed', data.order || {})
      ElMessage.warning('未找到可用方案')
    }
  } catch (e) {
    ElMessage.error('解析失败: ' + (e.response?.data?.detail || e.message))
    emit('nl-agent-update', { reply_type: 'error', message: e.message })
  } finally {
    emit('nl-processing', false)
    nlText.value = ''
  }
}
</script>

<style scoped>
.query-composer {
  background: var(--color-bg-white, #fff);
  border: 1px solid var(--color-border, #e2e8f0);
  border-radius: var(--radius-lg, 8px);
  overflow: hidden;
}

.composer-tabs {
  display: flex;
  border-bottom: 1px solid var(--color-border, #e2e8f0);
}

.tab-btn {
  flex: 1;
  padding: 14px 20px;
  border: none;
  background: none;
  font-size: 14px;
  font-weight: 500;
  color: var(--color-text-secondary, #64748b);
  cursor: pointer;
  transition: all 0.15s;
  border-bottom: 2px solid transparent;
}

.tab-btn:hover {
  color: var(--color-text, #1f2937);
  background: var(--color-bg, #f8fafc);
}

.tab-btn.active {
  color: var(--color-primary, #2563eb);
  border-bottom-color: var(--color-primary, #2563eb);
}

.tab-panel {
  padding: 24px;
}

/* 结构化表单 */
.form-grid {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 16px;
}

.form-item label {
  display: block;
  font-size: 13px;
  font-weight: 500;
  color: var(--color-text, #1f2937);
  margin-bottom: 6px;
}

.required {
  color: var(--color-danger, #dc2626);
}

.priority-row {
  margin-top: 16px;
}

.priority-label {
  display: block;
  font-size: 13px;
  font-weight: 500;
  color: var(--color-text, #1f2937);
  margin-bottom: 8px;
}

.priority-options {
  display: flex;
  gap: 8px;
}

.priority-btn {
  padding: 8px 16px;
  border: 1px solid var(--color-border, #e2e8f0);
  border-radius: var(--radius, 6px);
  background: var(--color-bg, #f8fafc);
  font-size: 13px;
  color: var(--color-text-secondary, #64748b);
  cursor: pointer;
  transition: all 0.15s;
}

.priority-btn:hover {
  border-color: var(--color-primary, #2563eb);
  color: var(--color-primary, #2563eb);
}

.priority-btn.active {
  background: var(--color-primary-light, #eff6ff);
  border-color: var(--color-primary, #2563eb);
  color: var(--color-primary, #2563eb);
  font-weight: 500;
}

.submit-btn {
  width: 100%;
  margin-top: 20px;
  height: 44px;
  font-size: 15px;
}

/* 自然语言 */
.nl-examples {
  display: flex;
  align-items: center;
  gap: 8px;
  margin-top: 10px;
  flex-wrap: wrap;
}

.examples-label {
  font-size: 12px;
  color: var(--color-text-secondary, #94a3b8);
}

.nl-examples button {
  border: 1px solid var(--color-border, #e2e8f0);
  background: var(--color-bg, #f8fafc);
  color: var(--color-text-secondary, #64748b);
  border-radius: 999px;
  padding: 4px 12px;
  font-size: 12px;
  cursor: pointer;
  transition: all 0.15s;
}

.nl-examples button:hover {
  border-color: var(--color-primary, #2563eb);
  color: var(--color-primary, #2563eb);
}

/* 补充提示 */
.supplement-area {
  padding: 0 24px 24px;
}

.supplement-hint {
  font-size: 13px;
  color: var(--color-warning, #d97706);
  background: var(--color-warning-light, #fffbeb);
  padding: 10px 14px;
  border-radius: var(--radius, 6px);
}

@media (max-width: 640px) {
  .form-grid {
    grid-template-columns: 1fr;
  }

  .priority-options {
    flex-direction: column;
  }

  .tab-panel {
    padding: 16px;
  }
}
</style>
