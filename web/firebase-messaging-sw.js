// firebase-messaging-sw.js

importScripts(
  "https://www.gstatic.com/firebasejs/9.6.11/firebase-app-compat.js"
);
importScripts(
  "https://www.gstatic.com/firebasejs/9.6.11/firebase-messaging-compat.js"
);

firebase.initializeApp({
      apiKey: "AIzaSyA2TwbXwKTvAX95_argKWCMxu-jGdj3NZ0",
      authDomain: "aflaosi.firebaseapp.com",
      projectId: "aflaosi",
      storageBucket: "aflaosi.firebasestorage.app",
      messagingSenderId: "455809497036",
      appId: "1:455809497036:web:755949a019fd0ad9678f69",
      measurementId: "G-032Y0LJRG4"
});

// Get messaging instance
const messaging = firebase.messaging();

// Background messages
messaging.onBackgroundMessage((payload) => {
  console.log("Received background message ", payload);

  self.registration.showNotification(payload.notification.title, {
    body: payload.notification.body,
    icon: "/icons/Icon-192.png", // optional
  });
});
