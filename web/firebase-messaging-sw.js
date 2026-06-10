importScripts('https://www.gstatic.com/firebasejs/10.8.0/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/10.8.0/firebase-messaging-compat.js');

// 🔥 Inicialize o Firebase dentro do Worker sô!
// Substitua pelas chaves REAIS do seu projeto Firebase (as mesmas do seu main.dart)
firebase.initializeApp({
    apiKey: "AIzaSyCL0gXy8iuQUqiU87MOWez17sHAtIoMOys",
    authDomain: "aliuai.firebaseapp.com",
    projectId: "aliuai",
    storageBucket: "aliuai.firebasestorage.app",
    messagingSenderId: "548234965981",
    appId: "1:548234965981:web:6c0d947e75377bfdda7c34"
});

const messaging = firebase.messaging();

// Configuração opcional para receber notificações em segundo plano na Web
messaging.onBackgroundMessage((payload) => {
    console.log('[firebase-messaging-sw.js] Notificação em segundo plano recebida:', payload);

    const notificationTitle = payload.notification.title;
    const notificationOptions = {
        body: payload.notification.body,
        icon: '/icons/Icon-192.png' // Certifique-se de que este ícone existe na sua pasta web/icons/
    };

    return self.registration.showNotification(notificationTitle, notificationOptions);
});