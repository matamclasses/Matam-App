const { initializeApp } = require('firebase/app');
const { getFirestore, doc, getDoc, collection, getDocs } = require('firebase/firestore');
require('firebase/auth');

const firebaseConfig = {
  apiKey: "AIzaSyBcwm8KEQCxnt2g6JlwrO5t75EBE8pbMbM",
  authDomain: "matam-app.firebaseapp.com",
  projectId: "matam-app",
  storageBucket: "matam-app.firebasestorage.app",
  appId: "1:657450837125:web:1b18cd382dcbff381875ec"
};

const app = initializeApp(firebaseConfig);
const db = getFirestore(app);

async function checkData() {
  try {
    const heroRef = doc(db, 'settings', 'hero_video');
    const heroSnap = await getDoc(heroRef);
    console.log("Hero Video:", heroSnap.exists() ? heroSnap.data() : "Not found");

    const chaptersRef = collection(db, 'chapters');
    const chaptersSnap = await getDocs(chaptersRef);
    console.log(`\nFound ${chaptersSnap.size} chapters:`);
    chaptersSnap.forEach(doc => {
      const data = doc.data();
      console.log(`- ${data.title} (Class: ${data.class_level}, Subject: ${data.subject})`);
      console.log(`  Basics Videos: ${data.basics_videos ? data.basics_videos.length : 0}`);
      if (data.basics_videos && data.basics_videos.length > 0) {
        console.log(`    [0] URL: '${data.basics_videos[0].url}'`);
      }
      console.log(`  Exercise Videos: ${data.exercise_videos ? data.exercise_videos.length : 0}`);
      if (data.exercise_videos && data.exercise_videos.length > 0) {
        console.log(`    [0] URL: '${data.exercise_videos[0].url}'`);
      }
    });
    process.exit(0);
  } catch (err) {
    console.error("Error:", err);
    process.exit(1);
  }
}

checkData();
