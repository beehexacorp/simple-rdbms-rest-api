import './assets/main.scss'
import Antd from 'ant-design-vue';

import { createApp } from 'vue'
import { createPinia } from 'pinia'

import App from './App.vue'
import { installApiKeyFetch } from './utils/apiKey'
import router from './router'

installApiKeyFetch()

const app = createApp(App)

app.use(createPinia())
app.use(router)
app.use(Antd);

app.mount('#app')
