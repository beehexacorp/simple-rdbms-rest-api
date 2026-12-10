import * as signalR from '@microsoft/signalr'
import { apiKey } from './utils/apiKey'

const notificationHubUrl =
  import.meta.env.DEV && import.meta.env.VITE_NOTIFICATION_HUB_URL
    ? `${import.meta.env.VITE_NOTIFICATION_HUB_URL}/notification-hub`
    : '/notification-hub'

const connection = new signalR.HubConnectionBuilder()
  // Browsers cannot set headers on WebSockets, so the key goes in access_token (accepted for the hub only)
  .withUrl(notificationHubUrl, { accessTokenFactory: () => apiKey.value ?? '' })
  .withAutomaticReconnect()
  .configureLogging(signalR.LogLevel.Information)
  .build()

export async function startConnection() {
  try {
    await connection.start()
    console.log('SignalR Connected')
  } catch (err) {
    console.error(`Start SignalR Connection Error: `, err)
    setTimeout(startConnection, 5000) // Retry after 5 seconds
  }
}

export async function stopConnection() {
  try {
    await connection.stop()
    console.log('SignalR Disconnected')
  } catch (err) {
    console.error(`Stop SignalR Connection Error: `, err)
  }
}

export function onReceiveLog(callback: any) {
  connection.on('ReceiveLog', callback)
}
export default connection
