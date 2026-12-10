<script setup lang="ts">
import { RouterView } from 'vue-router'
import ApiKeyLogin from '@/components/ApiKeyLogin.vue'
import { apiKey } from '@/utils/apiKey'

import 'ant-design-vue/dist/reset.css';
</script>

<template>
  <RouterView v-if="apiKey" />
  <ApiKeyLogin v-else />
</template>

<style scoped></style>
