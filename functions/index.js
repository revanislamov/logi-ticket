const { initializeApp } = require("firebase-admin/app");
const { setGlobalOptions } = require("firebase-functions/v2");

initializeApp();
// Firestore ilə eyni region. maxInstances gözlənilməz xərcin qarşısını alır.
setGlobalOptions({ region: "europe-west3", maxInstances: 5 });

Object.assign(exports, require("./src/users"));
