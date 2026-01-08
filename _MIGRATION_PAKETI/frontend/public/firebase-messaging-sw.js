importScripts("https://www.gstatic.com/firebasejs/8.10.0/firebase-app.js");
importScripts("https://www.gstatic.com/firebasejs/8.10.0/firebase-messaging.js");

// TODO: Replace with your actual Firebase Project configuration
firebase.initializeApp({
    apiKey: "AIzaSyCrqZ8--99vnX6dIqsI0eXDx8hCpnuCgn4",
    authDomain: "admin-59b98.firebaseapp.com",
    projectId: "admin-59b98",
    storageBucket: "admin-59b98.firebasestorage.app",
    messagingSenderId: "897012104868",
    appId: "1:897012104868:web:b44a964ef642d3d18fb031",
    measurementId: "G-P04WQYEDM7"
});

const messaging = firebase.messaging();

// Custom Background Message Handling
// We disable default handling by not passing arguments to onBackgroundMessage (just logging), 
// OR we let Firebase handle the display but we handle the CLICK.
// However, Firebase SDK often takes over click handling if we let it show the notification.
// Be safer: Handle display AND click manually.

messaging.onBackgroundMessage(function (payload) {
    console.log('[firebase-messaging-sw.js] Received background message ', payload);

    const notificationTitle = payload.notification?.title || 'Yeni Bildirim';
    const notificationOptions = {
        body: payload.notification?.body,
        icon: '/icon-192x192.png',
        data: payload.data // Pass data (order_id, type) to the notification
    };

    return self.registration.showNotification(notificationTitle, notificationOptions);
});

self.addEventListener('notificationclick', function (event) {
    console.log('[firebase-messaging-sw.js] Notification click Received.', event.notification.data);

    event.notification.close(); // Close the notification

    // Data from payload
    const data = event.notification.data;
    let urlToOpen = '/'; // Default to homepage

    // Determine URL based on data
    if (data && data.order_id) {
        urlToOpen = `/hesabim/siparislerim/${data.order_id}`;
    } else if (data && data.type === 'support') {
        urlToOpen = '/hesabim/mesajlarim';
    }

    // Open URL
    event.waitUntil(
        clients.matchAll({ type: 'window', includeUncontrolled: true }).then(windowClients => {
            // Check if there is already a window/tab open with the target URL
            for (var i = 0; i < windowClients.length; i++) {
                var client = windowClients[i];
                if (client.url.includes(urlToOpen) && 'focus' in client) {
                    return client.focus();
                }
            }
            // If not, open a new window
            if (clients.openWindow) {
                return clients.openWindow(urlToOpen);
            }
        })
    );
});
