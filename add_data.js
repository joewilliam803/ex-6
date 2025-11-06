const admin = require('firebase-admin');

// Path to your service account key
const serviceAccount = require('./serviceAccountKey.json');

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
  databaseURL: 'https://persistence-storage.firebaseio.com' // Replace with your database URL if different
});

const db = admin.firestore();

async function addSampleData() {
  try {
    await db.collection('formulas').add({
      name: 'Pythagorean Theorem',
      quantity: 10,
      price: 2.5,
    });
    await db.collection('formulas').add({
      name: 'Quadratic Formula',
      quantity: 3,
      price: 4.0,
    });
    await db.collection('formulas').add({
      name: 'Euler\'s Formula',
      quantity: 7,
      price: 5.5,
    });
    await db.collection('formulas').add({
      name: 'Binomial Theorem',
      quantity: 2,
      price: 3.2,
    });
    console.log('Sample formulas added to Firestore');
  } catch (error) {
    console.error('Error adding data:', error);
  } finally {
    admin.app().delete();
  }
}

addSampleData();
