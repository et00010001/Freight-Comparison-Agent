<template>
  <el-dialog
    :model-value="modelValue"
    @update:model-value="$emit('update:modelValue', $event)"
    title="数据管理"
    width="680px"
    top="8vh"
  >
    <div class="data-manager">
      <!-- 统计信息 -->
      <div class="stats-row">
        <div class="stat-item">
          <span class="stat-number">{{ statistics.total_records || 0 }}</span>
          <span class="stat-label">报价记录</span>
        </div>
        <div class="stat-item">
          <span class="stat-number">{{ statistics.carriers?.length || 0 }}</span>
          <span class="stat-label">承运商</span>
        </div>
        <div class="stat-item">
          <span class="stat-number">{{ statistics.orig_ports?.length || 0 }}</span>
          <span class="stat-label">起运港</span>
        </div>
        <div class="stat-item">
          <span class="stat-number">{{ statistics.transport_modes?.length || 0 }}</span>
          <span class="stat-label">运输方式</span>
        </div>
      </div>

      <!-- 上传区 -->
      <div class="upload-section">
        <h4>上传新数据</h4>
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
            <el-icon :size="24" class="is-loading"><Loading /></el-icon>
            <p>正在上传...</p>
          </div>
          <div v-else-if="uploadResult?.success" class="upload-content">
            <el-icon :size="24" color="#0f766e"><CircleCheckFilled /></el-icon>
            <p>已导入 {{ uploadResult.total_records }} 条记录</p>
            <span>点击可重新上传</span>
          </div>
          <div v-else class="upload-content">
            <p>拖拽文件到此处，或点击选择</p>
            <span>支持 CSV、XLSX、XLS 格式</span>
          </div>
        </div>
      </div>

      <!-- 数据预览 -->
      <div class="preview-section">
        <div class="preview-header">
          <h4>数据预览</h4>
          <el-button size="small" text type="primary" @click="loadPreview(1)">
            刷新
          </el-button>
        </div>
        <el-table
          :data="previewRows"
          border
          stripe
          size="small"
          max-height="300"
          style="width: 100%"
          v-loading="previewLoading"
        >
          <el-table-column prop="carrier" label="承运商" width="90" fixed />
          <el-table-column prop="orig_port" label="起运港" width="80">
            <template #default="{ row }">{{ getPortName(row.orig_port) }}</template>
          </el-table-column>
          <el-table-column prop="dest_port" label="目的港" width="80">
            <template #default="{ row }">{{ getPortName(row.dest_port) }}</template>
          </el-table-column>
          <el-table-column prop="min_weight" label="最小重量" width="80" />
          <el-table-column prop="max_weight" label="最大重量" width="80" />
          <el-table-column prop="service_level" label="服务级别" width="80" />
          <el-table-column prop="min_cost" label="最低费用" width="80">
            <template #default="{ row }">${{ row.min_cost?.toFixed(2) }}</template>
          </el-table-column>
          <el-table-column prop="mode" label="方式" width="70" />
          <el-table-column prop="transport_days" label="天数" width="60" />
          <el-table-column prop="service_rating" label="评级" width="60">
            <template #default="{ row }">
              <el-tag :type="ratingTagType(row.service_rating)" size="small">
                {{ row.service_rating || '-' }}
              </el-tag>
            </template>
          </el-table-column>
        </el-table>
        <div class="preview-pagination" v-if="previewTotal > 0">
          <el-pagination
            v-model:current-page="previewPage"
            v-model:page-size="previewPageSize"
            :total="previewTotal"
            :page-sizes="[20, 50, 100]"
            layout="sizes, prev, pager, next"
            @current-change="loadPreview"
            @size-change="handleSizeChange"
          />
        </div>
      </div>
    </div>
  </el-dialog>
</template>

<script setup>
import { ref, watch, computed } from 'vue'
import { ElMessage } from 'element-plus'
import { Loading, CircleCheckFilled } from '@element-plus/icons-vue'
import axios from 'axios'
import { getPortName } from '../utils/portUtils.js'

const props = defineProps({
  modelValue: { type: Boolean, default: false },
  statistics: { type: Object, default: () => ({}) },
})

const emit = defineEmits(['update:modelValue', 'data-uploaded'])

// Upload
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
    loadPreview(1)
  } catch (e) {
    ElMessage.error('上传失败: ' + (e.response?.data?.detail || e.message))
  } finally {
    uploading.value = false
  }
}

// Preview
const previewRows = ref([])
const previewTotal = ref(0)
const previewPage = ref(1)
const previewPageSize = ref(20)
const previewLoading = ref(false)

const loadPreview = async (page) => {
  previewLoading.value = true
  try {
    const { data } = await axios.get(`/api/data_preview?page=${page || 1}&page_size=${previewPageSize.value}`)
    previewRows.value = data.rows || []
    previewTotal.value = data.total || 0
    previewPage.value = data.page || 1
  } catch {
    previewRows.value = []
  } finally {
    previewLoading.value = false
  }
}

const handleSizeChange = () => {
  previewPage.value = 1
  loadPreview(1)
}

const ratingTagType = (rating) => {
  if (rating === 'A') return 'success'
  if (rating === 'B') return 'primary'
  if (rating === 'C') return 'info'
  if (rating === 'D') return 'warning'
  if (rating === 'E') return 'danger'
  return 'info'
}

watch(() => props.modelValue, (val) => {
  if (val) loadPreview(1)
})
</script>

<style scoped>
.data-manager {
  display: flex;
  flex-direction: column;
  gap: 20px;
}

.stats-row {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 10px;
}

.stat-item {
  background: var(--color-bg, #f8fafc);
  border: 1px solid var(--color-border, #e2e8f0);
  border-radius: var(--radius, 6px);
  padding: 12px;
  text-align: center;
}

.stat-number {
  display: block;
  font-size: 22px;
  font-weight: 700;
  color: #0f766e;
}

.stat-label {
  font-size: 12px;
  color: var(--color-text-secondary, #64748b);
  margin-top: 4px;
}

.upload-section h4,
.preview-section h4 {
  font-size: 14px;
  font-weight: 600;
  margin-bottom: 10px;
  color: var(--color-text, #1f2937);
}

.upload-zone {
  border: 2px dashed var(--color-border, #e2e8f0);
  border-radius: 8px;
  padding: 24px;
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
  gap: 6px;
}

.upload-content p {
  font-size: 13px;
  font-weight: 500;
  color: var(--color-text, #1f2937);
}

.upload-content span {
  font-size: 11px;
  color: var(--color-text-secondary, #94a3b8);
}

.preview-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 10px;
}

.preview-pagination {
  margin-top: 12px;
  display: flex;
  justify-content: center;
}
</style>
