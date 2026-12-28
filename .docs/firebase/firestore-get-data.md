Source: https://firebase.google.com/docs/firestore/query-data/get-data

Learn how Firestore can scale to power your enterprise applications, now with MongoDB compatibility. Learn more in Google Cloud.
Firebase
Documentation
Firestore
Products – Build your app
Send feedback
# Get data with Cloud Firestore
Stay organized with collections
Save and categorize content based on your preferences.
There are three ways to retrieve data stored in Cloud Firestore. Any of
these methods can be used with documents, collections of documents, or the
results of queries:
Call a method to get the data once.
Set a listener to receive data-change events.
Bulk-load Firestore snapshot data from an external source via
data bundles. See the bundles doc for more
details.
When you set a listener, Cloud Firestore sends your listener an initial
snapshot of the data, and then another snapshot each time the document changes.
Note: While the code samples cover multiple languages, the text explaining the
samples refers to the Web method names.
### offline_bolt AI prompt for AI assistance
For AI assistance, copy the prompt below into your
AI coding agent
(like Gemini in Android Studio, Antigravity, Claude Code, Codex, and Cursor).
You can customize the prompt and iterate with your agent. Visit
Firebase agent skills
for detailed installation info.
Help me use Firebase in my app.1. Make sure that **Firebase agent skills** are installed and updated. For Claude Code, Codex, or Cursor agents, help me install the Firebase plugin. For other agents, run `npx skills add firebase/agent-skills`. Always try to use **Firebase agent skills** for Firebase-related tasks.2. Help me retrieve and read data from Cloud Firestore in my app.
## Before you begin
See Get started with Cloud Firestore to
create a Cloud Firestore database.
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
## Example data
To get started, write some data about cities so we can look at different ways to
read it back:
### Web
import { collection, doc, setDoc } from "firebase/firestore";
const citiesRef = collection(db, "cities");
await setDoc(doc(citiesRef, "SF"), {
name: "San Francisco", state: "CA", country: "USA",
capital: false, population: 860000,
regions: ["west_coast", "norcal"] });
await setDoc(doc(citiesRef, "LA"), {
name: "Los Angeles", state: "CA", country: "USA",
capital: false, population: 3900000,
regions: ["west_coast", "socal"] });
await setDoc(doc(citiesRef, "DC"), {
name: "Washington, D.C.", state: null, country: "USA",
capital: true, population: 680000,
regions: ["east_coast"] });
await setDoc(doc(citiesRef, "TOK"), {
name: "Tokyo", state: null, country: "Japan",
capital: true, population: 9000000,
regions: ["kanto", "honshu"] });
await setDoc(doc(citiesRef, "BJ"), {
name: "Beijing", state: null, country: "China",
capital: true, population: 21500000,
regions: ["jingjinji", "hebei"] });example_data.js
### Web
Learn
more about the tree-shakeable modular Web API and
its advantages over the namespaced API.
var citiesRef = db.collection("cities");
citiesRef.doc("SF").set({
name: "San Francisco", state: "CA", country: "USA",
capital: false, population: 860000,
regions: ["west_coast", "norcal"] });
citiesRef.doc("LA").set({
name: "Los Angeles", state: "CA", country: "USA",
capital: false, population: 3900000,
regions: ["west_coast", "socal"] });
citiesRef.doc("DC").set({
name: "Washington, D.C.", state: null, country: "USA",
capital: true, population: 680000,
regions: ["east_coast"] });
citiesRef.doc("TOK").set({
name: "Tokyo", state: null, country: "Japan",
capital: true, population: 9000000,
regions: ["kanto", "honshu"] });
citiesRef.doc("BJ").set({
name: "Beijing", state: null, country: "China",
capital: true, population: 21500000,
regions: ["jingjinji", "hebei"] });test.firestore.js
Swift
Note: This product is not available on watchOS and App Clip targets.
let citiesRef = db.collection("cities")
citiesRef.document("SF").setData([
"name": "San Francisco",
"state": "CA",
"country": "USA",
"capital": false,
"population": 860000,
"regions": ["west_coast", "norcal"]
])
citiesRef.document("LA").setData([
"name": "Los Angeles",
"state": "CA",
"country": "USA",
"capital": false,
"population": 3900000,
"regions": ["west_coast", "socal"]
])
citiesRef.document("DC").setData([
"name": "Washington D.C.",
"country": "USA",
"capital": true,
"population": 680000,
"regions": ["east_coast"]
])
citiesRef.document("TOK").setData([
"name": "Tokyo",
"country": "Japan",
"capital": true,
"population": 9000000,
"regions": 
