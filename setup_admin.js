import { initializeApp } from 'firebase/app';
import { getAuth, createUserWithEmailAndPassword } from 'firebase/auth';
import { getFirestore, collection, addDoc } from 'firebase/firestore';

const firebaseConfig = {
  apiKey: "AIzaSyBcwm8KEQCxnt2g6JlwrO5t75EBE8pbMbM",
  authDomain: "matam-app.firebaseapp.com",
  projectId: "matam-app",
  storageBucket: "matam-app.firebasestorage.app",
  messagingSenderId: "657450837125",
  appId: "1:657450837125:web:1b18cd382dcbff381875ec",
  measurementId: "G-DCH6S2FRJ4"
};

const app = initializeApp(firebaseConfig);
const auth = getAuth(app);
const db = getFirestore(app);

async function setupAdmin() {
  const email = 'admin@matamlearn.com';
  const password = 'Admin@123';
  
  try {
    console.log('Creating auth user...');
    await createUserWithEmailAndPassword(auth, email, password);
    console.log('User created successfully in Authentication.');
    
    console.log('Adding to admin_emails collection...');
    await addDoc(collection(db, 'admin_emails'), { email: email });
    console.log('Email added to admin_emails successfully.');
    
    console.log('Done!');
    process.exit(0);
  } catch (error) {
    if (error.code === 'auth/email-already-in-use') {
      console.log('User already exists in Authentication. Proceeding to add to admin_emails...');
      try {
        await addDoc(collection(db, 'admin_emails'), { email: email });
        console.log('Email added to admin_emails successfully.');
      } catch (dbError) {
        console.error('Error adding to database:', dbError.message);
      }
      process.exit(0);
    } else {
      console.error('Error:', error.message);
      process.exit(1);
    }
  }
}

setupAdmin();
