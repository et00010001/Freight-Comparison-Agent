<template>
  <div class="setup-wizard">
    <div class="setup-container">
      <div class="setup-header">
        <h1>运输方案比价智能体</h1>
        <p>首次使用前，请完成以下配置</p>
      </div>

      <el-steps :active="currentStep" finish-status="success" class="setup-steps">
        <el-step title="配置智能体" />
        <el-step title="导入报价数据" />
        <el-step title="确认并进入" />
      </el-steps>

      <!-- 步骤 1：API 配置 -->
      <div v-if="currentStep === 0" class="setup-step">
        <h3>配置 LLM 连接</h3>
        <p class="step-desc">配置大语言模型接口，用于智能解析运输需求和生成推荐理由。</p>

        <el-form label-position="top" class="setup-form">
          <el-form-item label="API Base URL" required>
            <el-input
              v-model="localCreds.base_url"
              placeholder="https://api.example.com/v1"
            />
          </el-form-item>
          <el-form-item label="API Key" required>
            <el-input
              v-model="localCreds.api_key"
              type="password"
              show-password
              placeholder="sk-..."
            />
          </el-form-item>
          <el-form-item label="模型名称">
            <el-input
              v-model="localCreds.model"
              placeholder="mimo-v2.5-pro"
            />
          </el-form-item>
        </el-form>

        <div class="step-actions">
          <el-button
            type="primary"
            :loading="testing"
            @click="handleTest"
            :disabled="!localCreds.api_key || !localCreds.base_url"
          >
            测试连接
          </el-button>
          <el-tag v-if="testResult === 'success'" type="success" effect="plain">连接成功</el-tag>
          <el-tag v-if="testResult === 'fail'" type="danger" effect="plain">连接失败</el-tag>
        </div>

        <div class="step-actions" style="margin-top: 20px;">
          <el-button
            type="primary"
            @click="handleSaveAndNext"
            :disabled="!localCreds.api_key || !localCreds.base_url"
          >
            保存并继续
          </el-button>
          <el-button text @click="skipStep1">
            跳过，稍后配置
          </el-button>
        </div>
      </div>

      <!-- 步骤 2：数据上传 -->
      <div v-if="currentStep === 1" class="setup-step">
        <h3>导入报价数据</h3>
        <p class="step-desc">上传承运商运价数据（CSV 或 Excel 格式）。</p>

        <div
          class="upload-zone"
          :class="{ dragover: isDragover, success: uploadResult?.success }"
          @dragover.prevent="isDragover = true"
          @dragleave.prevent="isDragover = false"
          @drop.prevent="handleDrop"
          @click="triggerFileInput"
        >
          <input
            ref="fileInput"
            type="file"
            accept=".csv,.xlsx,.xls"
            style="display:none"
            @change="handleFileSelect"
          />
          <div v-if="uploading" class="upload-content">
            <el-icon :size="32" class="is-loading"><Loading /></el-icon>
            <p>正在上传...</p>
          </div>
          <div v-else-if="uploadResult?.success" class="upload-content">
            <el-icon :size="32" color="#0f766e"><CircleCheckFilled /></el-icon>
            <p>已导入 {{ uploadResult.total_records }} 条记录</p>
            <span>点击可重新上传</span>
          </div>
          <div v-else class="upload-content">
            <el-icon :size="32" color="#94a3b8"><UploadFilled /></el-icon>
            <p>拖拽文件到此处，或点击选择</p>
            <span>支持 CSV、XLSX、XLS 格式</span>
          </div>
        </div>

        <div class="step-actions" style="margin-top: 20px;">
          <el-button type="primary" @click="currentStep = 2" :disabled="!uploadResult?.success">
            继续
          </el-button>
          <el-button text @click="currentStep = 2" v-if="!uploadResult?.success">
            跳过，稍后上传
          </el-button>
        </div>
      </div>

      <!-- 步骤 3：确认 -->
      <div v-if="currentStep === 2" class="setup-step">
        <h3>确认配置</h3>

        <div class="confirm-list">
          <div class="confirm-item">
            <span class="confirm-label">LLM 连接</span>
            <el-tag v-if="localCreds.api_key && localCreds.base_url" type="success" size="small">已配置</el-tag>
            <el-tag v-else type="info" size="small">未配置</el-tag>
          </div>
          <div class="confirm-item" v-if="localCreds.model">
            <span class="confirm-label">模型</span>
            <span class="confirm-value">{{ localCreds.model }}</span>
          </div>
          <div class="confirm-item">
            <span class="confirm-label">报价数据</span>
            <el-tag v-if="uploadResult?.success" type="success" size="small">{{ uploadResult.total_records }} 条</el-tag>
            <el-tag v-else-if="statistics?.total_records > 0" type="success" size="small">{{ statistics.total_records }} 条</el-tag>
            <el-tag v-else type="warning" size="small">未导入</el-tag>
          </div>
          <div class="confirm-item" v-if="statistics?.carriers?.length">
            <span class="confirm-label">承运商</span>
            <span class="confirm-value">{{ statistics.carriers.length }} 家</span>
          </div>
        </div>

        <div class="step-actions" style="margin-top: 24px;">
          <el-button type="primary" size="large" @click="$emit('complete')">
            进入工作台
          </el-button>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, reactive } from 'vue'
import { ElMessage } from 'element-plus'
import { Loading, CircleCheckFilled, UploadFilled } from '@element-plus/icons-vue'
import axios from 'axios'

const props = defineProps({
  credentials: { type: Object, default: () => ({}) },
  statistics: { type: Object, default: () => ({}) },
  authHeaders: { type: Object, default: () => ({}) },
})

const emit = defineEmits(['save-credentials', 'data-uploaded', 'complete'])

const currentStep = ref(0)

// ---- Step 1: API Config ----
const localCreds = reactive({
  base_url: props.credentials.base_url || '',
  api_key: props.credentials.api_key || '',
  model: props.credentials.model || '',
})

const testing = ref(false)
const testResult = ref('')

const handleTest = async () => {
  testing.value = true
  testResult.value = ''
  try {
    const res = await axios.post('/api/test_llm', {
      api_key: localCreds.api_key,
      base_url: localCreds.base_url,
      model: localCreds.model || undefined,
    })
    if (res.data.success) {
      testResult.value = 'success'
      ElMessage.success('连接成功')
    } else {
      testResult.value = 'fail'
      ElMessage.error(res.data.message || '连接失败')
    }
  } catch (e) {
    testResult.value = 'fail'
    ElMessage.error(e.response?.data?.detail || '连接失败')
  } finally {
    testing.value = false
  }
}

const handleSaveAndNext = () => {
  emit('save-credentials', {
    base_url: localCreds.base_url.trim(),
    api_key: localCreds.api_key.trim(),
    model: localCreds.model.trim(),
    label: '',
    subtitle: '',
  })
  currentStep.value = 1
}

const skipStep1 = () => {
  currentStep.value = 1
}

// ---- Step 2: Data Upload ----
const fileInput = ref(null)
const isDragover = ref(false)
const uploading = ref(false)
const uploadResult = ref(null)

const triggerFileInput = () => fileInput.value?.click()

const handleDrop = (e) => {
  isDragover.value = false
  const file = e.dataTransfer?.files?.[0]
  if (file) uploadFile(file)
}

const handleFileSelect = (e) => {
  const file = e.target.files?.[0]
  if (file) uploadFile(file)
  e.target.value = ''
}

const uploadFile = async (file) => {
  const name = file.name.toLowerCase()
  if (!name.endsWith('.csv') && !name.endsWith('.xlsx') && !name.endsWith('.xls')) {
    ElMessage.error('仅支持 CSV 和 Excel 文件')
    return
  }

  uploading.value = true
  uploadResult.value = null

  try {
    const formData = new FormData()
    formData.append('file', file)
    const { data } = await axios.post('/api/upload_data', formData)
    uploadResult.value = data
    ElMessage.success(data.message || '上传成功')
    emit('data-uploaded', data)
  } catch (e) {
    ElMessage.error('上传失败: ' + (e.response?.data?.detail || e.message))
  } finally {
    uploading.value = false
  }
}
</script>

<style scoped>
.setup-wizard {
  min-height: 100vh;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 40px 20px;
  background: var(--color-bg, #f8fafc);
}

.setup-container {
  width: 100%;
  max-width: 560px;
  background: var(--color-bg-white, #fff);
  border: 1px solid var(--color-border, #e2e8f0);
  border-radius: 12px;
  padding: 40px;
}

.setup-header {
  text-align: center;
  margin-bottom: 32px;
}

.setup-header h1 {
  font-size: 22px;
  font-weight: 700;
  color: var(--color-text, #1f2937);
  margin-bottom: 8px;
}

.setup-header p {
  color: var(--color-text-secondary, #64748b);
  font-size: 14px;
}

.setup-steps {
  margin-bottom: 32px;
}

.setup-step h3 {
  font-size: 18px;
  font-weight: 600;
  margin-bottom: 8px;
  color: var(--color-text, #1f2937);
}

.step-desc {
  color: var(--color-text-secondary, #64748b);
  font-size: 14px;
  margin-bottom: 20px;
  line-height: 1.6;
}

.setup-form {
  margin-bottom: 20px;
}

.step-actions {
  display: flex;
  align-items: center;
  gap: 12px;
}

/* Upload zone */
.upload-zone {
  border: 2px dashed var(--color-border, #e2e8f0);
  border-radius: 12px;
  padding: 40px;
  text-align: center;
  cursor: pointer;
  transition: all 0.2s;
}

.upload-zone:hover,
.upload-zone.dragover {
  border-color: var(--color-primary, #2563eb);
  background: var(--color-primary-light, #eff6ff);
}

.upload-zone.success {
  border-color: #0f766e;
  background: var(--color-success-light, #f0fdfa);
}

.upload-content {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 8px;
}

.upload-content p {
  font-size: 14px;
  font-weight: 500;
  color: var(--color-text, #1f2937);
}

.upload-content span {
  font-size: 12px;
  color: var(--color-text-secondary, #64748b);
}

/* Confirm */
.confirm-list {
  background: var(--color-bg, #f8fafc);
  border: 1px solid var(--color-border, #e2e8f0);
  border-radius: 8px;
  padding: 16px;
}

.confirm-item {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 10px 0;
}

.confirm-item:not(:last-child) {
  border-bottom: 1px solid var(--color-border, #e2e8f0);
}

.confirm-label {
  font-size: 14px;
  color: var(--color-text-secondary, #64748b);
}

.confirm-value {
  font-size: 14px;
  font-weight: 500;
  color: var(--color-text, #1f2937);
}

@media (max-width: 640px) {
  .setup-container {
    padding: 24px 20px;
  }

  .upload-zone {
    padding: 24px;
  }
}
</style>
