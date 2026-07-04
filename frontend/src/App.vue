<template>
  <div class="app">
    <!-- 初始化向导 -->
    <SetupWizard
      v-if="pageState === 'setup'"
      :credentials="userCredentials"
      :statistics="statistics"
      :auth-headers="authHeaders"
      @save-credentials="handleSaveCredentials"
      @data-uploaded="handleDataUploaded"
      @complete="handleSetupComplete"
    />

    <!-- 正式工作台 -->
    <template v-if="pageState !== 'setup'">
      <TopBar
        :statistics="statistics"
        :connection-status="connectionStatus"
        :credentials="userCredentials"
        :has-custom-agent="hasCustomAgent"
        :history-count="historyItems.length"
        @open-settings="settingsVisible = true"
        @open-data="dataDialogVisible = true"
        @open-history="historyVisible = true"
      />

      <main class="main-content">
        <!-- 查询输入区 -->
        <QueryComposer
          v-if="pageState === 'empty' || pageState === 'parsing' || pageState === 'confirming'"
          :form="form"
          :ports="ports"
          :connection-status="connectionStatus"
          :auth-headers="authHeaders"
          :page-state="pageState"
          :parsed-order="parsedOrder"
          :agent-message="agentMessage"
          :missing-fields="missingFields"
          :session-id="sessionId"
          @update:form="form = $event"
          @nl-parsed="handleNLParsed"
          @nl-agent-update="handleAgentUpdate"
          @nl-processing="handleProcessingChange"
          @confirm-order="handleConfirmOrder"
          @edit-order="handleEditOrder"
          @compare="handleCompare"
        />

        <!-- 处理中 -->
        <ProcessingTimeline v-if="pageState === 'comparing'" :stages="processingStages" />

        <!-- 结果区 -->
        <template v-if="pageState === 'result' || pageState === 'no_result'">
          <!-- 继续查询入口 -->
          <div class="new-query-bar">
            <el-button text type="primary" @click="resetToEmpty">
              <el-icon><ArrowLeft /></el-icon>
              新查询
            </el-button>
            <span class="query-summary" v-if="result?.order_info">
              {{ getPortName(result.order_info.orig_port) }} → {{ getPortName(result.order_info.dest_port) }}
              · {{ result.order_info.weight }}kg
              <template v-if="result.order_info.max_days"> · {{ result.order_info.max_days }}天内</template>
              <template v-if="result.order_info.priority === 'time'"> · 时效优先</template>
              <template v-else-if="result.order_info.priority === 'cost'"> · 成本优先</template>
            </span>
          </div>

          <!-- 最佳推荐 -->
          <RecommendationSummary
            v-if="result?.recommended_plan"
            :plan="result.recommended_plan"
            :order-info="result.order_info"
          />

          <!-- 无推荐时的状态提示 -->
          <div v-if="pageState === 'no_result'" class="no-result-card">
            <div class="no-result-icon">
              <el-icon :size="32"><WarningFilled /></el-icon>
            </div>
            <h3>未找到可用方案</h3>
            <p v-if="result?.transfer_routes?.length > 0">
              未找到直达路线，但已找到 {{ result.transfer_routes.length }} 条转运方案。
            </p>
            <p v-else>
              当前查询条件未匹配到可用方案。
            </p>
            <div class="no-result-suggestions">
              <p>可尝试：</p>
              <ul>
                <li>放宽最大运输天数限制</li>
                <li>调整货物重量</li>
                <li>更换起运港或目的港</li>
                <li>查看下方转运方案</li>
              </ul>
            </div>
          </div>

          <!-- 其他方案列表 -->
          <PlanList
            v-if="result?.available_plans?.length > 0"
            :result="result"
            @view-detail="openPlanDetail"
          />

          <!-- 转运方案 -->
          <PlanList
            v-if="result?.transfer_routes?.length > 0"
            :result="{ available_plans: [], transfer_routes: result.transfer_routes, order_info: result.order_info }"
            :is-transfer="true"
            @view-detail="openPlanDetail"
          />

          <!-- Fallback 方案 -->
          <div v-if="result?.fallback_transfer && (!result.transfer_routes || result.transfer_routes.length === 0)" class="fallback-card">
            <div class="fallback-header">
              <el-tag type="warning" size="small" effect="dark">次优推荐</el-tag>
              <span>{{ result.fallback_reason || '当前条件下无可用方案，以下为最接近的选项' }}</span>
            </div>
            <div class="fallback-path">
              <span v-for="(p, j) in result.fallback_transfer.path" :key="j">
                <el-tag size="small">{{ getPortName(p) }}</el-tag>
                <span v-if="j < result.fallback_transfer.path.length - 1" class="path-arrow">→</span>
              </span>
            </div>
            <div class="fallback-meta">
              <span>总成本 <strong>${{ result.fallback_transfer.total_cost?.toFixed(2) }}</strong></span>
              <span>总耗时 <strong>{{ result.fallback_transfer.total_estimated_days }}天</strong></span>
            </div>
          </div>

          <!-- 导出 -->
          <div class="export-bar">
            <el-button type="primary" plain :loading="exporting" @click="handleExport">
              导出报告
            </el-button>
            <el-button v-if="report" type="success" plain :loading="downloadingWord" @click="handleDownloadWord">
              导出 Word
            </el-button>
            <el-button v-if="report" text @click="reportVisible = !reportVisible">
              {{ reportVisible ? '收起报告' : '查看报告' }}
            </el-button>
          </div>
          <div v-if="reportVisible && report" class="report-content">
            <pre>{{ report }}</pre>
          </div>
        </template>

        <!-- 错误状态 -->
        <div v-if="pageState === 'error'" class="error-state">
          <el-icon :size="40" color="#f56c6c"><CircleCloseFilled /></el-icon>
          <h3>请求失败</h3>
          <p>{{ errorMsg }}</p>
          <el-button type="primary" @click="resetToEmpty">重新查询</el-button>
        </div>
      </main>

      <!-- 详情抽屉 -->
      <PlanDetailDrawer
        v-model="detailVisible"
        :plan="selectedPlan"
        :order-info="result?.order_info"
      />

      <!-- 历史记录抽屉 -->
      <HistoryDrawer
        v-model="historyVisible"
        :items="historyItems"
        @clear="handleClearHistory"
        @reload="handleReloadHistory"
        @export-history="handleExportHistory"
      />

      <!-- 数据管理弹窗 -->
      <DataManagerDialog
        v-model="dataDialogVisible"
        :statistics="statistics"
        @data-uploaded="handleDataUploaded"
      />

      <!-- API 设置弹窗 -->
      <AgentSettingsDialog
        v-model="settingsVisible"
        :credentials="userCredentials"
        @save="handleSaveCredentials"
        @disconnect="handleDisconnectAgent"
      />

      <!-- 悬浮 AI 助手 -->
      <AssistantBubble :auth-headers="authHeaders" />
    </template>
  </div>
</template>

<script setup>
import { computed, onMounted, ref, watch } from 'vue'
import { ElMessage } from 'element-plus'
import { ArrowLeft, WarningFilled, CircleCloseFilled } from '@element-plus/icons-vue'
import axios from 'axios'

import SetupWizard from './components/SetupWizard.vue'
import TopBar from './components/TopBar.vue'
import QueryComposer from './components/QueryComposer.vue'
import ProcessingTimeline from './components/ProcessingTimeline.vue'
import RecommendationSummary from './components/RecommendationSummary.vue'
import PlanList from './components/PlanList.vue'
import PlanDetailDrawer from './components/PlanDetailDrawer.vue'
import HistoryDrawer from './components/HistoryDrawer.vue'
import DataManagerDialog from './components/DataManagerDialog.vue'
import AgentSettingsDialog from './components/AgentSettingsDialog.vue'
import AssistantBubble from './components/AssistantBubble.vue'
import { getPortName } from './utils/portUtils.js'

// ==================== 凭证管理 ====================
const AGENT_CREDENTIALS_KEY = 'agent_credentials'
const SETUP_COMPLETED_KEY = 'freight_setup_completed'

const loadCredentials = () => {
  try {
    const raw = localStorage.getItem(AGENT_CREDENTIALS_KEY)
    if (raw) return JSON.parse(raw)
  } catch { /* ignore */ }
  return { api_key: '', base_url: '', model: '', label: '', subtitle: '' }
}

const userCredentials = ref(loadCredentials())
const hasCustomAgent = computed(() => !!(userCredentials.value.api_key && userCredentials.value.base_url))

const authHeaders = computed(() => {
  if (!hasCustomAgent.value) return {}
  return {
    'X-API-Key': userCredentials.value.api_key,
    'X-Base-URL': userCredentials.value.base_url,
    'X-Model': userCredentials.value.model || '',
  }
})

const handleSaveCredentials = (creds) => {
  userCredentials.value = creds
  localStorage.setItem(AGENT_CREDENTIALS_KEY, JSON.stringify(creds))
}

const handleDisconnectAgent = () => {
  userCredentials.value = { api_key: '', base_url: '', model: '', label: '', subtitle: '' }
  localStorage.removeItem(AGENT_CREDENTIALS_KEY)
}

// ==================== 连接状态 ====================
const connectionStatus = ref({
  online: navigator.onLine,
  llm: false,
  error: ''
})

const isProcessing = ref(false)

const handleProcessingChange = (val) => {
  isProcessing.value = val
}

// ==================== 页面状态 ====================
const pageState = ref('setup') // setup | empty | parsing | confirming | comparing | result | no_result | error

const isSetupDone = () => {
  try {
    return localStorage.getItem(SETUP_COMPLETED_KEY) === 'true'
  } catch { return false }
}

// ==================== 数据 ====================
const ports = ref({ orig_ports: [], dest_ports: [] })
const statistics = ref({})

const loadData = async () => {
  try {
    const [portsRes, statsRes] = await Promise.all([
      axios.get('/api/ports'),
      axios.get('/api/statistics')
    ])
    ports.value = portsRes.data
    statistics.value = statsRes.data
  } catch (e) {
    console.error('加载数据失败:', e)
  }
}

const handleDataUploaded = () => {
  loadData()
  result.value = null
  report.value = ''
}

// ==================== 初始化 ====================
const handleSetupComplete = () => {
  localStorage.setItem(SETUP_COMPLETED_KEY, 'true')
  pageState.value = 'empty'
  loadData()
}

onMounted(async () => {
  await loadData()
  if (isSetupDone() && hasCustomAgent.value) {
    pageState.value = 'empty'
  } else if (isSetupDone()) {
    // 有初始化标记但无凭证，也进入工作台
    pageState.value = 'empty'
  } else {
    pageState.value = 'setup'
  }
})

// ==================== 表单 ====================
const form = ref({
  weight: 100,
  orig_port: '',
  dest_port: '',
  max_days: null,
  priority: null
})

// ==================== 查询相关 ====================
const parsedOrder = ref(null)
const agentMessage = ref('')
const missingFields = ref([])
const sessionId = ref(null)
const agentSnapshot = ref(null)
const lastUserInput = ref('')

const result = ref(null)
const report = ref('')
const loading = ref(false)
const exporting = ref(false)
const downloadingWord = ref(false)
const errorMsg = ref('')

// ==================== 处理阶段 ====================
const processingStages = ref([
  { label: '理解运输需求', status: 'wait' },
  { label: '校验必要字段', status: 'wait' },
  { label: '匹配承运商报价', status: 'wait' },
  { label: '计算费用和时效', status: 'wait' },
  { label: '生成推荐理由', status: 'wait' },
])

const startProcessingStages = () => {
  processingStages.value.forEach(s => s.status = 'wait')
  let i = 0
  const advance = () => {
    if (i < processingStages.value.length) {
      processingStages.value[i].status = 'process'
      if (i > 0) processingStages.value[i - 1].status = 'finish'
      i++
      setTimeout(advance, 800)
    }
  }
  advance()
}

// ==================== Agent 处理 ====================
const handleAgentUpdate = (data) => {
  if (!data) return
  if (data._userText) lastUserInput.value = data._userText

  if (data.reply_type === 'processing') {
    pageState.value = 'parsing'
  }

  if (data.reply_type === 'no_result') {
    result.value = null
    report.value = ''
  }

  agentSnapshot.value = data

  if (data.reply_type === 'clarification') {
    parsedOrder.value = data.order || {}
    missingFields.value = data.missing_fields || []
    agentMessage.value = data.message || ''
    sessionId.value = data.session_id || null
    pageState.value = 'confirming'
  }

  if (data.reply_type && data.reply_type !== 'processing') {
    addHistoryItem({
      userInput: lastUserInput.value,
      replyType: data.reply_type,
      message: data.message,
      order: data.order,
      result: data.reply_type === 'recommendation'
        ? `${data.recommendation?.carrier || ''} $${data.recommendation?.total_cost?.toFixed(2) || ''}`
        : ''
    })
  }
}

const handleNLParsed = (data) => {
  if (!data) return

  parsedOrder.value = data
  agentMessage.value = ''
  missingFields.value = []

  // 更新表单
  if (data.weight) form.value.weight = data.weight
  if (data.orig_port) form.value.orig_port = data.orig_port
  if (data.dest_port) form.value.dest_port = data.dest_port
  if (data.max_days) form.value.max_days = data.max_days
  if (data.priority) form.value.priority = data.priority

  // 检查是否完整
  if (data.weight && data.orig_port && data.dest_port && data.orig_port !== data.dest_port) {
    pageState.value = 'confirming'
  } else {
    pageState.value = 'confirming'
  }
}

const handleConfirmOrder = () => {
  // 用户确认解析结果，开始比价
  handleCompare()
}

const handleEditOrder = () => {
  // 用户要修改字段，回到空状态但保留表单数据
  pageState.value = 'empty'
  parsedOrder.value = null
  agentMessage.value = ''
}

// ==================== 比价 ====================
const handleCompare = async () => {
  if (!form.value.weight || !form.value.orig_port || !form.value.dest_port) {
    ElMessage.warning('请填写必填项：重量、起运港、目的港')
    return
  }
  if (form.value.orig_port === form.value.dest_port) {
    ElMessage.warning('起运港和目的港不能相同')
    return
  }

  pageState.value = 'comparing'
  startProcessingStages()

  loading.value = true
  result.value = null
  report.value = ''

  try {
    const requestData = {
      weight: form.value.weight,
      orig_port: form.value.orig_port,
      dest_port: form.value.dest_port,
      max_days: form.value.max_days || null,
      priority: form.value.priority || null
    }
    const res = await axios.post('/api/compare', requestData)
    result.value = res.data

    // 如果 LLM 可用且有推荐方案，调用 LLM 生成推荐理由
    if (connectionStatus.value.llm && result.value.recommended_plan) {
      try {
        const nlMessage = `从${getPortName(form.value.orig_port)}运${form.value.weight}kg到${getPortName(form.value.dest_port)}${form.value.max_days ? '，' + form.value.max_days + '天内' : ''}${form.value.priority === 'time' ? '，时效优先' : form.value.priority === 'cost' ? '，成本优先' : ''}`
        const llmRes = await axios.post('/api/agentic_chat', {
          message: nlMessage,
          session_id: null
        }, { headers: authHeaders.value, timeout: 30000 })

        if (llmRes.data.message && llmRes.data.feedback_source === 'llm') {
          // 用 LLM 生成的推荐理由替换模板理由
          if (result.value.recommended_plan) {
            result.value.recommended_plan.reason = llmRes.data.message
          }
          agentSnapshot.value = llmRes.data
        }
      } catch (e) {
        // LLM 反馈失败不影响已有结果，保留模板理由
        console.warn('LLM 推荐理由生成失败，使用模板理由:', e.message)
      }
    }

    // 完成所有阶段
    processingStages.value.forEach(s => s.status = 'finish')

    const hasRecommendation = !!result.value.recommended_plan
    const hasTransfer = result.value.transfer_routes?.length > 0

    if (hasRecommendation || hasTransfer) {
      pageState.value = 'result'
    } else {
      pageState.value = 'no_result'
    }

    // 自动添加历史
    addHistoryItem({
      userInput: lastUserInput.value || `${form.value.weight}kg ${getPortName(form.value.orig_port)}→${getPortName(form.value.dest_port)}`,
      replyType: hasRecommendation ? 'recommendation' : 'no_result',
      message: hasRecommendation ? `推荐 ${result.value.recommended_plan.plan.carrier}` : '未找到方案',
      order: form.value,
      result: hasRecommendation ? `${result.value.recommended_plan.plan.carrier} $${result.value.recommended_plan.plan.total_cost.toFixed(2)}` : '无方案'
    })
  } catch (e) {
    pageState.value = 'error'
    errorMsg.value = e.response?.data?.detail || e.message || '请求失败'
  } finally {
    loading.value = false
  }
}

// ==================== 导出 ====================
const handleExport = async () => {
  exporting.value = true
  try {
    const useAI = connectionStatus.value.online &&
                  connectionStatus.value.llm &&
                  agentSnapshot.value?.parse_source !== 'offline_regex'
    const res = await axios.post('/api/export', {
      weight: form.value.weight,
      orig_port: form.value.orig_port,
      dest_port: form.value.dest_port,
      max_days: form.value.max_days || null,
      priority: form.value.priority || null,
      feedback: useAI ? (agentSnapshot.value?.message || null) : null,
      use_ai: useAI
    })
    report.value = res.data.report
    ElMessage.success('报告生成成功')
  } catch {
    ElMessage.error('导出失败')
  } finally {
    exporting.value = false
  }
}

const handleDownloadWord = async () => {
  downloadingWord.value = true
  try {
    const useAI = connectionStatus.value.online &&
                  connectionStatus.value.llm &&
                  agentSnapshot.value?.parse_source !== 'offline_regex'
    const res = await axios.post('/api/export_docx', {
      weight: form.value.weight,
      orig_port: form.value.orig_port,
      dest_port: form.value.dest_port,
      max_days: form.value.max_days || null,
      priority: form.value.priority || null,
      feedback: useAI ? (agentSnapshot.value?.message || null) : null,
      use_ai: useAI
    }, { responseType: 'blob' })

    const url = window.URL.createObjectURL(new Blob([res.data]))
    const a = document.createElement('a')
    a.href = url
    a.download = `比价报告_${form.value.orig_port}_${form.value.dest_port}_${form.value.weight}kg.docx`
    document.body.appendChild(a)
    a.click()
    document.body.removeChild(a)
    window.URL.revokeObjectURL(url)
    ElMessage.success('Word文档已下载')
  } catch {
    ElMessage.error('Word文档生成失败')
  } finally {
    downloadingWord.value = false
  }
}

const reportVisible = ref(false)

// ==================== 历史记录 ====================
const HISTORY_STORAGE_KEY = 'freight_history_items'
const MAX_HISTORY = 50

const loadHistoryFromStorage = () => {
  try {
    const raw = localStorage.getItem(HISTORY_STORAGE_KEY)
    if (raw) {
      const parsed = JSON.parse(raw)
      if (Array.isArray(parsed)) return parsed
    }
  } catch { /* ignore */ }
  return []
}

const historyItems = ref(loadHistoryFromStorage())

const saveHistoryToStorage = () => {
  try {
    localStorage.setItem(HISTORY_STORAGE_KEY, JSON.stringify(historyItems.value))
  } catch { /* ignore */ }
}

const addHistoryItem = ({ userInput, replyType, message, order, result }) => {
  const item = {
    id: Date.now() + Math.random().toString(36).slice(2, 6),
    timestamp: Date.now(),
    userInput: userInput || '',
    replyType: replyType || 'general',
    message: message || '',
    order: order || null,
    result: result || '',
    summary: ''
  }

  if (order?.weight && order?.orig_port && order?.dest_port) {
    const parts = [`${order.weight}kg`, getPortName(order.orig_port), `→ ${getPortName(order.dest_port)}`]
    if (order.max_days) parts.push(`${order.max_days}天内`)
    item.summary = parts.join(' ')
  } else if (userInput) {
    item.summary = userInput.length > 40 ? userInput.slice(0, 40) + '...' : userInput
  } else {
    item.summary = message?.slice(0, 40) || '查询'
  }

  historyItems.value.unshift(item)
  if (historyItems.value.length > MAX_HISTORY) {
    historyItems.value = historyItems.value.slice(0, MAX_HISTORY)
  }
  saveHistoryToStorage()
}

const handleClearHistory = () => {
  historyItems.value = []
  saveHistoryToStorage()
}

const handleReloadHistory = (item) => {
  if (item.order) {
    form.value = { ...form.value, ...item.order }
  }
  pageState.value = 'empty'
  historyVisible.value = false
  ElMessage.success('已载入查询条件')
}

const handleExportHistory = async () => {
  if (historyItems.value.length === 0) {
    ElMessage.warning('暂无历史记录')
    return
  }
  try {
    const res = await axios.post('/api/export_history_docx', {
      items: historyItems.value
    }, { responseType: 'blob' })
    const url = window.URL.createObjectURL(new Blob([res.data]))
    const a = document.createElement('a')
    a.href = url
    a.download = '历史查询记录.docx'
    document.body.appendChild(a)
    a.click()
    document.body.removeChild(a)
    window.URL.revokeObjectURL(url)
    ElMessage.success('历史记录已导出')
  } catch {
    ElMessage.error('历史记录导出失败')
  }
}

// ==================== 抽屉/弹窗 ====================
const settingsVisible = ref(false)
const dataDialogVisible = ref(false)
const historyVisible = ref(false)
const detailVisible = ref(false)
const selectedPlan = ref(null)

const openPlanDetail = (plan) => {
  selectedPlan.value = plan
  detailVisible.value = true
}

// ==================== 重置 ====================
const resetToEmpty = () => {
  pageState.value = 'empty'
  result.value = null
  report.value = ''
  parsedOrder.value = null
  agentMessage.value = ''
  missingFields.value = []
  sessionId.value = null
  errorMsg.value = ''
  form.value = {
    weight: 100,
    orig_port: '',
    dest_port: '',
    max_days: null,
    priority: null
  }
}

// ==================== 连接状态轮询 ====================
let statusTimer = null

const checkStatus = async () => {
  try {
    const headers = hasCustomAgent.value ? { ...authHeaders.value } : {}
    const res = await axios.get('/api/status', { timeout: 10000, headers })
    // 使用 llm_connected（真实连接测试结果）而非 llm_configured（仅检查 API Key 是否存在）
    const data = res.data
    connectionStatus.value = {
      online: navigator.onLine,
      llm: !!data.llm_connected,
      configured: !!data.llm_configured,
      error: data.llm_error || '',
      model: data.llm_model || '',
      status: data.llm_status || (data.llm_connected ? 'connected' : 'not_configured')
    }
  } catch {
    connectionStatus.value = {
      ...connectionStatus.value,
      llm: false,
      error: '无法连接服务'
    }
  }
}

onMounted(() => {
  checkStatus()
  statusTimer = setInterval(checkStatus, 30000)
  window.addEventListener('online', () => { connectionStatus.value.online = true })
  window.addEventListener('offline', () => { connectionStatus.value.online = false })
})

// 凭证变更后重新检查状态
watch(userCredentials, () => {
  checkStatus()
}, { deep: true })
</script>

<style>
:root {
  --color-text: #1f2937;
  --color-text-secondary: #64748b;
  --color-bg: #f8fafc;
  --color-bg-white: #ffffff;
  --color-border: #e2e8f0;
  --color-border-light: #f1f5f9;
  --color-primary: #2563eb;
  --color-primary-light: #eff6ff;
  --color-success: #0f766e;
  --color-success-light: #f0fdfa;
  --color-warning: #d97706;
  --color-warning-light: #fffbeb;
  --color-danger: #dc2626;
  --radius: 6px;
  --radius-lg: 8px;
  --shadow-sm: 0 1px 2px rgba(0,0,0,0.04);
  --shadow: 0 1px 3px rgba(0,0,0,0.06), 0 1px 2px rgba(0,0,0,0.04);
}

* {
  box-sizing: border-box;
  margin: 0;
  padding: 0;
}

body {
  min-width: 320px;
  background: var(--color-bg);
  color: var(--color-text);
  font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", "Microsoft YaHei", "PingFang SC", sans-serif;
  -webkit-font-smoothing: antialiased;
}

.app {
  min-height: 100vh;
}

.main-content {
  max-width: 960px;
  margin: 0 auto;
  padding: 24px 24px 80px;
  display: flex;
  flex-direction: column;
  gap: 20px;
}

/* 新查询入口 */
.new-query-bar {
  display: flex;
  align-items: center;
  gap: 12px;
}

.query-summary {
  color: var(--color-text-secondary);
  font-size: 14px;
}

/* 无结果状态 */
.no-result-card {
  background: var(--color-bg-white);
  border: 1px solid var(--color-border);
  border-radius: var(--radius-lg);
  padding: 32px;
  text-align: center;
}

.no-result-icon {
  color: var(--color-warning);
  margin-bottom: 12px;
}

.no-result-card h3 {
  font-size: 18px;
  margin-bottom: 8px;
  color: var(--color-text);
}

.no-result-card > p {
  color: var(--color-text-secondary);
  font-size: 14px;
  margin-bottom: 16px;
}

.no-result-suggestions {
  text-align: left;
  background: var(--color-warning-light);
  border-radius: var(--radius);
  padding: 16px;
  max-width: 400px;
  margin: 0 auto;
}

.no-result-suggestions p {
  font-weight: 600;
  font-size: 13px;
  color: var(--color-warning);
  margin-bottom: 8px;
}

.no-result-suggestions li {
  font-size: 13px;
  color: var(--color-text-secondary);
  margin-left: 16px;
  margin-bottom: 4px;
}

/* Fallback */
.fallback-card {
  background: var(--color-bg-white);
  border: 1px solid var(--color-border);
  border-radius: var(--radius-lg);
  padding: 20px;
  border-left: 3px solid var(--color-warning);
}

.fallback-header {
  display: flex;
  align-items: center;
  gap: 10px;
  margin-bottom: 12px;
  font-size: 13px;
  color: var(--color-text-secondary);
}

.fallback-path {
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

.fallback-meta {
  display: flex;
  gap: 20px;
  font-size: 13px;
  color: var(--color-text-secondary);
}

.fallback-meta strong {
  color: var(--color-success);
}

/* 导出 */
.export-bar {
  display: flex;
  gap: 10px;
  align-items: center;
}

.report-content {
  background: var(--color-bg);
  border: 1px solid var(--color-border);
  border-radius: var(--radius);
  padding: 20px;
}

.report-content pre {
  white-space: pre-wrap;
  font-size: 13px;
  color: var(--color-text);
  font-family: inherit;
}

/* 错误状态 */
.error-state {
  text-align: center;
  padding: 60px 20px;
}

.error-state h3 {
  font-size: 18px;
  margin: 16px 0 8px;
}

.error-state p {
  color: var(--color-text-secondary);
  font-size: 14px;
  margin-bottom: 20px;
}

/* 响应式 */
@media (max-width: 768px) {
  .main-content {
    padding: 16px 16px 80px;
  }
}
</style>
