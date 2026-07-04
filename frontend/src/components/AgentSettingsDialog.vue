<template>
  <el-dialog
    :model-value="modelValue"
    @update:model-value="$emit('update:modelValue', $event)"
    title="API 设置"
    width="480px"
  >
    <div class="settings-content">
      <div class="connection-status">
        <span class="status-dot" :class="{ connected: isConnected }"></span>
        <span>{{ isConnected ? '已连接' : '未连接' }}</span>
      </div>

      <el-form label-position="top" class="settings-form">
        <el-form-item label="API Base URL" required>
          <el-input v-model="localForm.base_url" placeholder="https://api.example.com/v1" />
        </el-form-item>
        <el-form-item label="API Key" required>
          <el-input v-model="localForm.api_key" type="password" show-password placeholder="sk-..." />
        </el-form-item>
        <el-form-item label="模型名称">
          <el-input v-model="localForm.model" placeholder="mimo-v2.5-pro" />
        </el-form-item>
      </el-form>

      <div class="test-result" v-if="testStatus">
        <el-tag :type="testStatus === 'success' ? 'success' : 'danger'" effect="plain">
          {{ testStatus === 'success' ? '连接成功' : '连接失败' }}
        </el-tag>
        <span v-if="testMessage" class="test-message">{{ testMessage }}</span>
      </div>
    </div>

    <template #footer>
      <div class="dialog-footer">
        <div class="footer-left">
          <el-button type="danger" text @click="handleDisconnect" v-if="hasCredentials">
            断开连接
          </el-button>
        </div>
        <div class="footer-right">
          <el-button @click="$emit('update:modelValue', false)">取消</el-button>
          <el-button :loading="testing" @click="handleTest" :disabled="!localForm.api_key || !localForm.base_url">
            测试连接
          </el-button>
          <el-button type="primary" @click="handleSave" :disabled="!localForm.api_key || !localForm.base_url">
            保存
          </el-button>
        </div>
      </div>
    </template>
  </el-dialog>
</template>

<script setup>
import { ref, reactive, watch, computed } from 'vue'
import { ElMessage } from 'element-plus'
import axios from 'axios'

const props = defineProps({
  modelValue: { type: Boolean, default: false },
  credentials: { type: Object, default: () => ({}) },
})

const emit = defineEmits(['update:modelValue', 'save', 'disconnect'])

const localForm = reactive({
  base_url: '',
  api_key: '',
  model: '',
})

const testing = ref(false)
const testStatus = ref('')
const testMessage = ref('')

const hasCredentials = computed(() => !!(props.credentials.api_key && props.credentials.base_url))
const isConnected = computed(() => hasCredentials.value)

watch(() => props.modelValue, (val) => {
  if (val) {
    localForm.base_url = props.credentials.base_url || ''
    localForm.api_key = props.credentials.api_key || ''
    localForm.model = props.credentials.model || ''
    testStatus.value = ''
    testMessage.value = ''
  }
})

const handleTest = async () => {
  testing.value = true
  testStatus.value = ''
  testMessage.value = ''
  try {
    const res = await axios.post('/api/test_llm', {
      api_key: localForm.api_key,
      base_url: localForm.base_url,
      model: localForm.model || undefined,
    })
    if (res.data.success) {
      testStatus.value = 'success'
      testMessage.value = res.data.message || ''
    } else {
      testStatus.value = 'fail'
      testMessage.value = res.data.message || '连接失败'
    }
  } catch (e) {
    testStatus.value = 'fail'
    testMessage.value = e.response?.data?.detail || e.message
  } finally {
    testing.value = false
  }
}

const handleSave = () => {
  emit('save', {
    base_url: localForm.base_url.trim(),
    api_key: localForm.api_key.trim(),
    model: localForm.model.trim(),
    label: '',
    subtitle: '',
  })
  emit('update:modelValue', false)
  ElMessage.success('配置已保存')
}

const handleDisconnect = () => {
  emit('disconnect')
  emit('update:modelValue', false)
  ElMessage.success('已断开连接')
}
</script>

<style scoped>
.settings-content {
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.connection-status {
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 13px;
  color: var(--color-text-secondary, #64748b);
}

.status-dot {
  width: 8px;
  height: 8px;
  border-radius: 50%;
  background: #ef4444;
}

.status-dot.connected {
  background: #22c55e;
}

.settings-form {
  margin-top: 8px;
}

.test-result {
  display: flex;
  align-items: center;
  gap: 8px;
}

.test-message {
  font-size: 12px;
  color: var(--color-text-secondary, #64748b);
}

.dialog-footer {
  display: flex;
  justify-content: space-between;
  width: 100%;
}

.footer-right {
  display: flex;
  gap: 8px;
}
</style>
