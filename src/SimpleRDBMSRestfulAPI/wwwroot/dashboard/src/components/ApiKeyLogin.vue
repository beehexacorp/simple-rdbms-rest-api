<template>
  <div class="api-key-login">
    <a-card title="Simple RDBMS RESTful API" style="width: 420px">
      <p>Enter the API key to open the dashboard.</p>
      <p class="hint">
        It is the <code>RDBMS_API_KEY</code> setting, or the key generated in
        <code>api-key.txt</code> in the application's data folder on the server.
      </p>
      <a-form layout="vertical" @submit.prevent="submit">
        <a-form-item :validate-status="error ? 'error' : ''" :help="error">
          <a-input-password v-model:value="key" placeholder="API key" autocomplete="current-password" />
        </a-form-item>
        <a-button type="primary" html-type="submit" :loading="loading" :disabled="!key" block>Sign in</a-button>
      </a-form>
    </a-card>
  </div>
</template>

<script lang="ts" setup>
import { ref } from 'vue'
import { setApiKey } from '@/utils/apiKey'
import { useServiceEndpoint } from '@/utils/serviceEndpoint'

const key = ref('')
const error = ref('')
const loading = ref(false)

async function submit() {
  loading.value = true
  error.value = ''
  try {
    const response = await fetch(useServiceEndpoint().normalize('api/connection/db-type'), {
      headers: { 'X-API-Key': key.value.trim() },
    })
    if (response.ok) {
      setApiKey(key.value.trim())
    } else if (response.status === 401) {
      error.value = 'This API key is not valid.'
    } else {
      error.value = `The server answered ${response.status}.`
    }
  } catch {
    error.value = 'Cannot reach the server.'
  } finally {
    loading.value = false
  }
}
</script>

<style scoped>
.api-key-login {
  min-height: 100vh;
  display: flex;
  align-items: center;
  justify-content: center;
}
.hint {
  color: rgba(0, 0, 0, 0.45);
  font-size: 13px;
}
</style>
