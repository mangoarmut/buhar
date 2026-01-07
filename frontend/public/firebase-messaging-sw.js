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

messaging.onBackgroundMessage(function (payload) {
    console.log('[firebase-messaging-sw.js] Received background message ', payload);
    // Customize notification here
    const notificationTitle = payload.notification.title;
    const notificationOptions = {
        body: payload.notification.body,
        icon: '/icon-192x192.png' // Make sure this icon exists or change it
    };

    self.registration.showNotification(notificationTitle, notificationOptions);
});
