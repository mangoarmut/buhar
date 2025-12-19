self.addEventListener('push', function (event) {
    if (event.data) {
        console.log('[SW] Push Received:', event.data.text())
        const data = event.data.json()
        const options = {
            body: data.body,
            icon: data.icon || '/android-chrome-192x192.png',
            badge: '/android-chrome-192x192.png', // Use branding icon for badge
            vibrate: [100, 50, 100, 50, 100],
            requireInteraction: true, // Wait for user interaction
            tag: 'order-update', // Group similar notifications
            renotify: true, // Vibrate/Sound even if replacing old notification
            data: {
                dateOfArrival: Date.now(),
                primaryKey: '2',
                url: data.url || '/'
            },
        }
        event.waitUntil(self.registration.showNotification(data.title, options))
    }
})

self.addEventListener('notificationclick', function (event) {
    console.log('Notification click received.')
    event.notification.close()
    event.waitUntil(
        clients.openWindow(event.notification.data.url)
    )
})
