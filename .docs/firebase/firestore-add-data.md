Source: https://firebase.google.com/docs/firestore/manage-data/add-data

Learn how Firestore can scale to power your enterprise applications, now with MongoDB compatibility. Learn more in Google Cloud.
Firebase
Documentation
Firestore
Products – Build your app
Send feedback
# Add data to Cloud Firestore
Stay organized with collections
Save and categorize content based on your preferences.
This document explains how to set, add, or update individual documents in
Cloud Firestore. To write data in bulk, see
Transactions and batched writes.
## Overview
You can write data to Cloud Firestore in one of the following ways:
Set the data of a document within a collection, explicitly specifying a
document identifier.
Add a new document to a collection. In this case, Cloud Firestore
automatically generates the document identifier.
Create an empty document with an automatically generated identifier,
and assign data to it later.
Note: While the code samples cover multiple languages, the text explaining the
samples refers to the Web method names.
### offline_bolt AI prompt for AI assistance
For AI assistance, copy the prompt below into your
AI coding agent
(like Gemini in Android Studio, Antigravity, Claude Code, Codex, and Cursor).
You can customize the prompt and iterate with your agent. Visit
Firebase agent skills
for detailed installation info.
Help me use Firebase in my app.1. Make sure that **Firebase agent skills** are installed and updated. For Claude Code, Codex, or Cursor agents, help me install the Firebase plugin. For other agents, run `npx skills add firebase/agent-skills`. Always try to use **Firebase agent skills** for Firebase-related tasks.2. Help me set, add, and update documents in Cloud Firestore in my app.
## Before you begin
Before you can initialize Cloud Firestore to set, add, or update data,
you must complete the following steps:
Create a Cloud Firestore database. For more information, see Get started with Cloud Firestore
If you use the web or mobile client libraries, authenticate with security rules. For more information, see Getting started with security rules.
If you use the server client libraries or REST API, authenticate with Identity and Access Management (IAM). For more information, see Security for server client libraries.
## Initialize Cloud Firestore
Initialize an instance of Cloud Firestore:
### Mobile and web SDKs
### Web
import { initializeApp } from "firebase/app";
import { getFirestore } from "firebase/firestore";
// TODO: Replace the following with your app's Firebase project configuration
// See: https://support.google.com/firebase/answer/7015592
const firebaseConfig = {
FIREBASE_CONFIGURATION
};
// Initialize Firebase
const app = initializeApp(firebaseConfig);
// Initialize Cloud Firestore and get a reference to the service
const db = getFirestore(app);
Replace FIREBASE_CONFIGURATION with your web app's
firebaseConfig.
To persist data when the device loses its connection, see the Enable Offline Data documentation.
### Web
import firebase from "firebase/app";
import "firebase/firestore";
// TODO: Replace the following with your app's Firebase project configuration
// See: https://support.google.com/firebase/answer/7015592
const firebaseConfig = {
FIREBASE_CONFIGURATION
};
// Initialize Firebase
firebase.initializeApp(firebaseConfig);
// Initialize Cloud Firestore and get a reference to the service
const db = firebase.firestore();
Replace FIREBASE_CONFIGURATION with your web app's
firebaseConfig.
To persist data when the device loses its connection, see the Enable Offline Data documentation.
Swift
Note: This product is not available on watchOS and App Clip targets.
import FirebaseCore
import FirebaseFirestore
FirebaseApp.configure()
let db = Firestore.firestore()AppDelegate.swift
Objective-C
Note: This product is not available on watchOS and App Clip targets.
@import FirebaseCore;
@import FirebaseFirestore;
// Use Firebase library to configure APIs
[FIRApp configure];
FIRFirestore *defaultFirestore = [FIRFirestore firestore];AppDelegate.m
### Kotlin
// Access a Cloud Firestore instance from your Activity
val db = Firebase.firestoreDocSnippets.kt
### Java
// Access a Cloud Firestore instance from your Activity
FirebaseFirestore db = FirebaseFirestore.getInstance();DocSnippets.java
### Dart
db = FirebaseFirestore.instance;
C++
// Make sure the call to `Create()` happens some time before you call Firestore::GetInstance().
App::Create();
Firestore* db = Firestore::GetInstance();AppDelegate.mm
Unity
using Firebase.Firestore;
using Firebase.Extensions;
FirebaseFirestore db = FirebaseFirestore.DefaultInstance;
### Server client libraries
Java
The Cloud Firestore SDK is initialized in different ways depending on
your environment. Below are the most common methods. For a complete reference,
see
Initialize
the Admin SDK.
Initialize on Google Cloud
import com.google.auth.oauth2.GoogleCredentials;
import com.google.cloud.firestore.Firestore;
import com.google.firebase.FirebaseApp;
import com.google.firebase.FirebaseOptions;
// Use the application default credentials
GoogleCredentials credentials = GoogleCredentials.getApplicationDefault();
FirebaseOptions options = new FirebaseOptions.Builder()
.setCredentials(credentials)
.setProjectId(projectId)
.build();
FirebaseApp.initializeApp(options);
Firestore db = FirestoreClient.getFirestore();
Initialize on your own server
To use the Firebase Admin SDK on your own server, use a
service account.
Go to
IAM & admin > Service accounts
in the Google Cloud console. Generate a new private key and save the JSON
file. Then use the file to initialize the SDK:
import com.google.auth.oauth2.GoogleCredentials;
import com.google.cloud.firestore.Firestore;
import com.google.firebase.FirebaseApp;
import com.google.firebase.FirebaseOptions;
// Use a service account
InputStream serviceAccount = new FileInputStream("path/to/serviceAccount.json");
GoogleCredentials credentials = GoogleCredentials.fromStream(serviceAccount);
FirebaseOptions options = new FirebaseOptions.Builder()
.setCredentials(credentials)
.build();
FirebaseApp.initializeApp(options);
Firestore db = FirestoreClient.getFirestore();
Python
The Cloud Firestore SDK is initialized in different ways depending on
your environment. Below are the most common methods. For a complete reference,
see
Initialize
the Admin SDK.
Initialize on Google Cloud
import firebase_admin
from firebase_admin import firestore
# Application Default credentials are automatically created.
app = firebase_admin.initialize_app()
db = firestore.client()firestore.py
An existing application default credential can also be used to initialize the SDK.
import firebase_admin
from firebase_admin import credentials
from firebase_admin import firestore
# Use the application default credentials.
cred = credentials.ApplicationDefault()
firebase_admin.initialize_app(cred)
db = firestore.client()firestore.py
Initialize on your own server
To use the Firebase Admin SDK on your own server, use a
service account.
Go to
IAM & admin > Service accounts
in the Google Cloud console. Generate a new private key and save the JSON
file. Then use the file to initialize the SDK:
import firebase_admin
from firebase_admin import credentials
from firebase_admin import firestore
# Use a service account.
cred = credentials.Certificate('path/to/serviceAccount.json')
app = firebase_admin.initialize_app(cred)
db = firestore.client()firestore.py
### Python
The Cloud Firestore SDK is initialized in different ways depending on
your environment. Below are the most common methods. For a complete reference,
see
Initialize
the Admin SDK.
Initialize on Google Cloud
import firebase_admin
from firebase_admin import firestore_async
# Application Default credentials are automatically created.
app = firebase_admin.initialize_app()
db = firestore_async.client()firestore_async.py
An existing application default credential can also be used to initialize the SDK.
import firebase_admin
from firebase_admin import credentials
from firebase_admin import firestore_async
# Use the application default credentials.
cred = credentials.ApplicationDefault()
firebase_admin.initialize_app(cred)
db = firestore_async.client()firestore_async.py
Initialize on your own server
To use the Firebase Admin SDK on your own server, use a
service account.
Go to
IAM & admin > Service accounts
in the Google Cloud console. Generate a new private key and save the JSON
file. Then use the file to initialize the SDK:
import firebase_admin
from firebase_admin import credentials
from firebase_admin import firestore_async
# Use a service account.
cred = credentials.Certificate('path/to/serviceAccount.json')
app = firebase_admin.initialize_app(cred)
db = firestore_async.client()firestore_async.py
Node.js
The Cloud Firestore SDK is initialized in different ways depending on
your environment. Below are the most common methods. For a complete reference,
see
Initialize
the Admin SDK.
Initialize on Cloud Functions
const { initializeApp, applicationDefault, cert } = require('firebase-admin/app');
const { getFirestore, Timestamp, FieldValue, Filter } = require('firebase-admin/firestore');
initializeApp();
const db = getFirestore();
index.js
Initialize on Google Cloud
const { initializeApp, applicationDefault, cert } = require('firebase-admin/app');
const { getFirestore, Timestamp, FieldValue, Filter } = require('firebase-admin/firestore');
initializeApp({
credential: applicationDefault()
});
const db = getFirestore();index.js
Initialize on your own server
To use the Firebase Admin SDK on your own server (or any other Node.js environment),
use a service account.
Go to IAM & admin > Service accounts in the Google Cloud console. Generate a new private key and save the JSON file. Then use the file to initialize the SDK:
const { initializeApp, applicationDefault, cert } = require('firebase-admin/app');
const { getFirestore, Timestamp, FieldValue, Filter } = require('firebase-admin/firestore');
const serviceAccount = require('./path/to/serviceAccountKey.json');
initializeApp({
credential: cert(serviceAccount)
});
const db = getFirestore();
index.js
Go
The Cloud Firestore SDK is initialized in different ways depending on
your environment. Below are the most common methods. For a complete reference,
see
Initialize
the Admin SDK.
Initialize on Google Cloud
import (
"log"
firebase "firebase.google.com/go"
"google.golang.org/api/option"
)
// Use the application default credentials
ctx := context.Background()
conf := &firebase.Config{ProjectID: projectID}
app, err := firebase.NewApp(ctx, conf)
if err != nil {
log.Fatalln(err)
}
client, err := app.Firestore(ctx)
if err != nil {
log.Fatalln(err)
}
defer client.Close()
Initialize on your own server
To use the Firebase Admin SDK on your own server, use a
service account.
Go to
IAM & admin > Service accounts
in the Google Cloud console. Generate a new private key and save the JSON
file. Then use the file to initialize the SDK:
import (
"log"
firebase "firebase.google.com/go"
"google.golang.org/api/option"
)
// Use a service account
ctx := context.Background()
sa := option.WithCredentialsFile("path/to/serviceAccount.json")
app, err := firebase.NewApp(ctx, nil, sa)
if err != nil {
log.Fatalln(err)
}
client, err := app.Firestore(ctx)
if err != nil {
log.Fatalln(err)
}
defer client.Close()
PHP
### PHP
To authenticate to Cloud Firestore, set up Application Default Credentials.
For more information, see
Set up authentication for a local development environment.
```dart
use Google\Cloud\Firestore\FirestoreClient;
/**
* Initialize Cloud Firestore with default project ID.
*/
function setup_client_create(string $projectId = null)
{
// Create the Cloud Firestore client
if (empty($projectId)) {
// The `projectId` parameter is optional and represents which project the
// client will act on behalf of. If not supplied, the client falls back to
// the default project inferred from the environment.
$db = new FirestoreClient();
printf('Created Cloud Firestore client with default project ID.' . PHP_EOL);
} else {
$db = new FirestoreClient([
'projectId' => $projectId,
]);
printf('Created Cloud Firestore client with project ID: %s' . PHP_EOL, $projectId);
}
}
```
C#
### C#
To authenticate to Cloud Firestore, set up Application Default Credentials.
For more information, see
Set up authentication for a local development environment.
```dart
FirestoreDb db = FirestoreDb.Create(project);
Console.WriteLine("Created Cloud Firestore client with project ID: {0}", project);
```
Ruby
```dart
require "google/cloud/firestore"
# The `project_id` parameter is optional and represents which project the
# client will act on behalf of. If not supplied, the client falls back to the
# default project inferred from the environment.
firestore = Google::Cloud::Firestore.new project_id: project_id
puts "Created Cloud Firestore client with given project ID."quickstart.rb
```
## Set a document
To create or overwrite a single document, use the following language-specific set() methods:
### Web
Use the setDoc() method:
import { doc, setDoc } from "firebase/firestore";
// Add a new document in collection "cities"
await setDoc(doc(db, "cities", "LA"), {
name: "Los Angeles",
state: "CA",
country: "USA"
});set_document.js
### Web
Use the set() method:
// Add a new document in collection "cities"
db.collection("cities").doc("LA").set({
name: "Los Angeles",
state: "CA",
country: "USA"
})
.then(() => {
console.log("Document successfully written!");
})
.catch((error) => {
console.error("Error writing document: ", error);
});test.firestore.js
Swift
Use the setData() method:
Note: This product is not available on watchOS and App Clip targets.
// Add a new document in collection "cities"
do {
try await db.collection("cities").document("LA").setData([
"name": "Los Angeles",
"state": "CA",
"country": "USA"
])
print("Document successfully written!")
} catch {
print("Error writing document: \(error)")
}ViewController.swift
Objective-C
Use the setData: method:
Note: This product is not available on watchOS and App Clip targets.
// Add a new document in collection "cities"
[[[self.db collectionWithPath:@"cities"] documentWithPath:@"LA"] setData:@{
@"name": @"Los Angeles",
@"state": @"CA",
@"country": @"USA"
} completion:^(NSError * _Nullable error) {
if (error != nil) {
NSLog(@"Error writing document: %@", error);
} else {
NSLog(@"Document successfully written!");
}
}];ViewController.m
### Kotlin
Use the set() method:
val city = hashMapOf(
"name" to "Los Angeles",
"state" to "CA",
"country" to "USA",
)
db.collection("cities").document("LA")
.set(city)
.addOnSuccessListener { Log.d(TAG, "DocumentSnapshot successfully written!") }
.addOnFailureListener { e -> Log.w(TAG, "Error writing document", e) }DocSnippets.kt
### Java
Use the set() method:
Map<String, Object> city = new HashMap<>();
city.put("name", "Los Angeles");
city.put("state", "CA");
city.put("country", "USA");
db.collection("cities").document("LA")
.set(city)
.addOnSuccessListener(new OnSuccessListener<Void>() {
@Override
public void onSuccess(Void aVoid) {
Log.d(TAG, "Document
