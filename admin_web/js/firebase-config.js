// Firebase configuration – matam-class-d80bd project
// Same project used by the Flutter user app (firebase_options.dart)
const firebaseConfig = {
    apiKey: "AIzaSyBcwm8KEQCxnt2g6JlwrO5t75EBE8pbMbM",
    authDomain: "matam-app.firebaseapp.com",
    projectId: "matam-app",
    storageBucket: "matam-app.firebasestorage.app",
    messagingSenderId: "657450837125",
    appId: "1:657450837125:web:1b18cd382dcbff381875ec",
    measurementId: "G-DCH6S2FRJ4"
};

firebase.initializeApp(firebaseConfig);
const auth = firebase.auth();
const db = firebase.firestore();
