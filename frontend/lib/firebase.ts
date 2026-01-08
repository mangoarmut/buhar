// lib/firebase.ts
import { initializeApp, getApps, getApp } from "firebase/app";
import { getMessaging, getToken, isSupported } from "firebase/messaging";
import { getAuth } from "firebase/auth";

// TODO: Replace with your actual Firebase Project configuration
// from Firebase Console -> Project Settings -> General -> Your Apps -> Web App
const firebaseConfig = {
  apiKey: "AIzaSyCrqZ8--99vnX6dIqsI0eXDx8hCpnuCgn4",
  authDomain: "admin-59b98.firebaseapp.com",
  projectId: "admin-59b98",
  storageBucket: "admin-59b98.firebasestorage.app",
  messagingSenderId: "897012104868",
  appId: "1:897012104868:web:b44a964ef642d3d18fb031",
  measurementId: "G-P04WQYEDM7"
};

// Initialize Firebase only once
const app = getApps().length === 0 ? initializeApp(firebaseConfig) : getApp();
export const auth = getAuth(app);

export const requestForToken = async () => {
  try {
    const hasMessaging = await isSupported();
    if (!hasMessaging) {
      console.log("Firebase Messaging not supported in this browser.");
      return null;
    }

    const messaging = getMessaging(app);
    const currentToken = await getToken(messaging, { 
      vapidKey: "0_uQuTJN2wEvjRiOR1Ds21IswP4Y0IbXglWK5zIOb5I" // Get from Project Settings -> Cloud Messaging -> Web Config
    });

    if (currentToken) {
      console.log('current token for client: ', currentToken);
      // TODO: Send the token to your server and update the UI if necessary
      return currentToken;
    } else {
      console.log('No registration token available. Request permission to generate one.');
      return null;
    }
  } catch (err) {
    console.log('An error occurred while retrieving token. ', err);
    return null;
  }
};

export const onMessageListener = () =>
  new Promise((resolve) => {
    isSupported().then((supported) => {
        if(supported) {
            const messaging = getMessaging(app);
            // This is for foreground messages
            // Import dynamically or check doc, onMessage needs import
            // actually onMessage is an export from firebase/messaging
             import("firebase/messaging").then(({ onMessage }) => {
                onMessage(messaging, (payload) => {
                    resolve(payload);
                });
             });
        }
    });
  });
