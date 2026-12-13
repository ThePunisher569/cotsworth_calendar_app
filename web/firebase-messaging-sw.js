/* eslint-disable no-undef */
importScripts(
  "https://www.gstatic.com/firebasejs/10.14.1/firebase-app-compat.js"
);
importScripts(
  "https://www.gstatic.com/firebasejs/10.14.1/firebase-messaging-compat.js"
);

const swUrl = new URL(self.location.href);
const apiKey = swUrl.searchParams.get("apiKey");
const projectId = swUrl.searchParams.get("projectId");
const messagingSenderId = swUrl.searchParams.get("messagingSenderId");
const appId = swUrl.searchParams.get("appId");

if (apiKey && projectId && messagingSenderId && appId) {
  firebase.initializeApp({
    apiKey,
    authDomain: `${projectId}.firebaseapp.com`,
    projectId,
    messagingSenderId,
    appId,
  });

  const messaging = firebase.messaging();
  messaging.onBackgroundMessage((payload) => {
    const title = payload?.notification?.title || "13-Months Calendar";
    const body =
      payload?.notification?.body || "New Moonrise, Tracker, or Year Day alert.";
    self.registration.showNotification(title, {
      body,
      icon: "/icons/Icon-192.png",
      badge: "/icons/Icon-192.png",
    });
  });
}

self.addEventListener("push", (event) => {
  if (!event.data) return;
  let data = {};
  try {
    data = event.data.json();
  } catch (_) {
    data = { notification: { title: "13-Months Calendar", body: event.data.text() } };
  }
  const title = data?.notification?.title || "13-Months Calendar";
  const body = data?.notification?.body || "Calendar alert";
  event.waitUntil(
    self.registration.showNotification(title, {
      body,
      icon: "/icons/Icon-192.png",
      badge: "/icons/Icon-192.png",
    })
  );
});
