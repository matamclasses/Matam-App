const adminEmail = 'admin@matamclass.com';
const db = firebase.firestore();

db.collection('admin_emails').add({ email: adminEmail })
  .then(() => console.log('Admin email added successfully!'))
  .catch(err => console.error('Error adding admin email:', err));
