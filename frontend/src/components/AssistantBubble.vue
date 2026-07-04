<template>
  <div class="assistant-bubble" :class="{ open: isOpen }">
    <!-- Toggle -->
    <div class="bubble-toggle" @click="isOpen = !isOpen">
      <el-icon :size="22"><ChatDotRound /></el-icon>
      <span v-if="!isOpen" class="toggle-label">物流助手</span>
    </div>

    <!-- Chat window -->
    <div v-show="isOpen" class="chat-window">
      <div class="chat-header">
        <span>物流助手</span>
        <div class="header-right">
          <el-tag v-if="useAgentic" type="success" size="small" effect="plain">Agent</el-tag>
          <el-tag v-else type="info" size="small">普通</el-tag>
          <el-icon class="close-btn" @click="isOpen = false"><Close /></el-icon>
        </div>
      </div>

      <div class="chat-messages" ref="messagesRef">
        <div class="message welcome">
          <div class="message-content">
            <p>您好，我是物流助手，可以帮您：</p>
            <ul>
              <li>查询运费和比价</li>
              <li>获取港口信息</li>
              <li>解释运费计算规则</li>
              <li>分析运输方案差异</li>
            </ul>
            <el-switch
              v-model="useAgentic"
              size="small"
              active-text="Agent"
              inactive-text="普通"
              style="margin-top: 8px"
            />
          </div>
        </div>
        <div
          v-for="(msg, i) in messages"
          :key="i"
          class="message"
          :class="msg.role"
        >
          <div class="message-content">
            <div v-if="msg.content">{{ msg.content }}</div>
            <div v-if="msg.tool_results?.length > 0" class="tool-results">
              <div v-for="(tr, idx) in msg.tool_results" :key="idx" class="tool-result">
                <div v-if="tr.success && tr.result">
                  <div v-if="tr.tool === 'compare_freight'">
                    <p><strong>找到 {{ tr.result.total_plans }} 个方案</strong></p>
                    <div v-if="tr.result.recommendation" class="tool-rec">
                      <p>推荐：{{ tr.result.recommendation.carrier }} · {{ tr.result.recommendation.transport_days }}天 · ${{ tr.result.recommendation.total_cost?.toFixed(2) }}</p>
                    </div>
                  </div>
                  <div v-else-if="tr.tool === 'get_ports'">
                    <p>起运港：{{ tr.result.orig_ports?.join(', ') }}</p>
                    <p>目的港：{{ tr.result.dest_ports?.join(', ') }}</p>
                  </div>
                  <div v-else-if="tr.tool === 'get_statistics'">
                    <p>记录：{{ tr.result.total_records }} · 承运商：{{ tr.result.total_carriers }}</p>
                  </div>
                  <div v-else-if="tr.tool === 'explain_cost'">
                    <p>{{ tr.result.explanation }}</p>
                  </div>
                  <pre v-else>{{ JSON.stringify(tr.result, null, 2) }}</pre>
                </div>
                <el-alert v-if="!tr.success" :title="tr.error" type="error" show-icon :closable="false" />
              </div>
            </div>
          </div>
        </div>
        <div v-if="sending" class="message assistant">
          <div class="message-content loading">
            <el-icon class="is-loading"><Loading /></el-icon>
            <span>思考中...</span>
          </div>
        </div>
      </div>

      <div class="chat-input">
        <el-input
          v-model="inputMsg"
          :placeholder="useAgentic ? '输入查询，如：从大连运100kg到厦门' : '输入消息...'"
          @keyup.enter="handleSend"
          :disabled="sending"
        />
        <el-button type="primary" @click="handleSend" :loading="sending">
          发送
        </el-button>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, nextTick, watch } from 'vue'
import axios from 'axios'
import { ChatDotRound, Close, Loading } from '@element-plus/icons-vue'

const props = defineProps({
  authHeaders: { type: Object, default: () => ({}) },
})

const isOpen = ref(false)
const inputMsg = ref('')
const messages = ref([])
const sending = ref(false)
const messagesRef = ref(null)
const useAgentic = ref(true)

const scrollToBottom = () => {
  nextTick(() => {
    if (messagesRef.value) messagesRef.value.scrollTop = messagesRef.value.scrollHeight
  })
}

watch(messages, scrollToBottom, { deep: true })

const handleSend = async () => {
  if (!inputMsg.value.trim() || sending.value) return
  const userMsg = inputMsg.value.trim()
  messages.value.push({ role: 'user', content: userMsg })
  inputMsg.value = ''
  sending.value = true

  try {
    const endpoint = useAgentic.value ? '/api/agentic_chat' : '/api/chat'
    const { data } = await axios.post(endpoint, { message: userMsg }, { headers: props.authHeaders })
    messages.value.push({
      role: 'assistant',
      content: data.response || '暂时无法回答',
      tool_calls: data.tool_calls || [],
      tool_results: data.tool_results || []
    })
  } catch (err) {
    messages.value.push({
      role: 'assistant',
      content: '请求失败：' + (err.response?.data?.detail || err.message),
      tool_calls: [],
      tool_results: []
    })
  } finally {
    sending.value = false
  }
}
</script>

<style scoped>
.assistant-bubble {
  position: fixed;
  bottom: 20px;
  right: 20px;
  z-index: 1000;
}

.bubble-toggle {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  width: 56px;
  height: 56px;
  border-radius: 50%;
  background: var(--color-text, #1f2937);
  color: #fff;
  cursor: pointer;
  box-shadow: 0 4px 12px rgba(0,0,0,0.15);
  transition: transform 0.2s;
  margin-left: auto;
}

.bubble-toggle:hover {
  transform: scale(1.05);
}

.toggle-label {
  font-size: 9px;
  margin-top: 1px;
}

.chat-window {
  position: absolute;
  bottom: 66px;
  right: 0;
  width: 380px;
  height: 500px;
  background: var(--color-bg-white, #fff);
  border: 1px solid var(--color-border, #e2e8f0);
  border-radius: 12px;
  box-shadow: 0 12px 40px rgba(0,0,0,0.12);
  display: flex;
  flex-direction: column;
  overflow: hidden;
}

.chat-header {
  padding: 14px 16px;
  background: var(--color-bg, #f8fafc);
  border-bottom: 1px solid var(--color-border, #e2e8f0);
  font-weight: 600;
  font-size: 14px;
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.header-right {
  display: flex;
  align-items: center;
  gap: 8px;
}

.close-btn {
  cursor: pointer;
  color: var(--color-text-secondary, #94a3b8);
}

.chat-messages {
  flex: 1;
  overflow-y: auto;
  padding: 14px;
}

.message {
  margin-bottom: 10px;
  display: flex;
}

.message.user {
  justify-content: flex-end;
}

.message.user .message-content {
  background: var(--color-primary, #2563eb);
  color: #fff;
  border-radius: 12px 12px 2px 12px;
}

.message.assistant .message-content {
  background: var(--color-bg, #f8fafc);
  color: var(--color-text, #334155);
  border-radius: 12px 12px 12px 2px;
}

.message-content {
  max-width: 85%;
  padding: 10px 14px;
  font-size: 13px;
  line-height: 1.5;
}

.message-content.loading {
  display: flex;
  align-items: center;
  gap: 6px;
  color: var(--color-text-secondary, #909399);
}

.message.welcome .message-content {
  background: var(--color-success-light, #f0fdfa);
  color: #0f766e;
  border-radius: 12px;
  max-width: 100%;
}

.message.welcome ul {
  margin: 6px 0;
  padding-left: 18px;
}

.message.welcome li {
  margin: 3px 0;
  font-size: 12px;
}

.chat-input {
  padding: 10px;
  border-top: 1px solid var(--color-border, #e2e8f0);
  display: flex;
  gap: 8px;
}

/* Tool results */
.tool-results {
  margin-top: 8px;
}

.tool-result {
  margin: 6px 0;
  padding: 8px;
  background: var(--color-bg-white, #fff);
  border-radius: 6px;
  border: 1px solid var(--color-border, #e2e8f0);
  font-size: 12px;
}

.tool-result p {
  margin: 3px 0;
}

.tool-rec {
  background: var(--color-success-light, #f0fdfa);
  padding: 6px;
  border-radius: 4px;
  margin-top: 4px;
}

pre {
  font-size: 11px;
  overflow-x: auto;
  white-space: pre-wrap;
}

@media (max-width: 480px) {
  .chat-window {
    width: calc(100vw - 40px);
    right: -10px;
    height: 400px;
  }
}
</style>
