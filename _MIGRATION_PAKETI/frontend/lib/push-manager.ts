const VAPID_PUBLIC_KEY = process.env.NEXT_PUBLIC_VAPID_PUBLIC_KEY as string

export async function registerServiceWorker() {
    if (!('serviceWorker' in navigator)) {
        console.log('Service workers are not supported.')
        return
    }

    try {
        const registration = await navigator.serviceWorker.register('/sw.js')
        console.log('Service worker registered:', registration)
        return registration
    } catch (error) {
        console.error('Service worker registration failed:', error)
    }
}

export async function subscribeUserToPush() {
    if (!('serviceWorker' in navigator)) return

    const registration = await navigator.serviceWorker.ready

    try {
        let subscription = await registration.pushManager.getSubscription()

        if (!subscription) {
            subscription = await registration.pushManager.subscribe({
                userVisibleOnly: true,
                applicationServerKey: urlBase64ToUint8Array(VAPID_PUBLIC_KEY),
            })
        }

        // Send subscription to backend
        await fetch('/api/push/subscribe', {
            method: 'POST',
            body: JSON.stringify(subscription),
            headers: {
                'Content-Type': 'application/json',
            },
        })

        console.log('Push Subscription saved:', subscription)
        return subscription
    } catch (error) {
        if (Notification.permission === 'denied') {
            console.error('Permission for notifications was denied')
        } else {
            console.error('Unable to subscribe to push', error)
        }
        return null
    }
}

export async function unsubscribeUserFromPush() {
    if (!('serviceWorker' in navigator)) return

    const registration = await navigator.serviceWorker.ready
    const subscription = await registration.pushManager.getSubscription()

    if (subscription) {
        await subscription.unsubscribe()
        // Notify backend
        await fetch('/api/push/unsubscribe', {
            method: 'POST',
            body: JSON.stringify({ endpoint: subscription.endpoint }),
            headers: {
                'Content-Type': 'application/json',
            },
        })
        console.log('Unsubscribed from push')
    }
}

function urlBase64ToUint8Array(base64String: string) {
    const padding = '='.repeat((4 - (base64String.length % 4)) % 4)
    const base64 = (base64String + padding)
        .replace(/-/g, '+')
        .replace(/_/g, '/')

    const rawData = window.atob(base64)
    const outputArray = new Uint8Array(rawData.length)

    for (let i = 0; i < rawData.length; ++i) {
        outputArray[i] = rawData.charCodeAt(i)
    }
    return outputArray
}
