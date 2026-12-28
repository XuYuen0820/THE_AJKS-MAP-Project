Source: https://firebase.google.com/docs/firestore/manage-data/delete-data

Learn how Firestore can scale to power your enterprise applications, now with MongoDB compatibility. Learn more in Google Cloud.
Firebase
Documentation
Firestore
Products – Build your app
Send feedback
# Delete data from Cloud Firestore
Stay organized with collections
Save and categorize content based on your preferences.
The following examples demonstrate how to delete documents, fields, and
collections.
### offline_bolt AI prompt for AI assistance
For AI assistance, copy the prompt below into your
AI coding agent
(like Gemini in Android Studio, Antigravity, Claude Code, Codex, and Cursor).
You can customize the prompt and iterate with your agent. Visit
Firebase agent skills
for detailed installation info.
Help me use Firebase in my app.1. Make sure that **Firebase agent skills** are installed and updated. For Claude Code, Codex, or Cursor agents, help me install the Firebase plugin. For other agents, run `npx skills add firebase/agent-skills`. Always try to use **Firebase agent skills** for Firebase-related tasks.2. Help me delete documents, fields, and collections from Cloud Firestore in my app.
## Delete documents
To delete a document, use the following language-specific delete() methods:
### Web
Use the deleteDoc() method:
import { doc, deleteDoc } from "firebase/firestore";
await deleteDoc(doc(db, "cities", "DC"));delete_document.js
### Web
Use the delete() method:
db.collection("cities").doc("DC").delete().then(() => {
console.log("Document successfully deleted!");
}).catch((error) => {
console.error("Error removing document: ", error);
});test.firestore.js
Swift
Use the delete() method:
Note: This product is not available on watchOS and App Clip targets.
do {
try await db.collection("cities").document("DC").delete()
print("Document successfully removed!")
} catch {
print("Error removing document: \(error)")
}ViewController.swift
Objective-C
Use the deleteDocumentWithCompletion: method:
Note: This product is not available on watchOS and App Clip targets.
[[[self.db collectionWithPath:@"cities"] documentWithPath:@"DC"]
deleteDocumentWithCompletion:^(NSError * _Nullable error) {
if (error != nil) {
NSLog(@"Error removing document: %@", error);
} else {
NSLog(@"Document successfully removed!");
}
}];ViewController.m
### Kotlin
Use the delete() method:
db.collection("cities").document("DC")
.delete()
.addOnSuccessListener { Log.d(TAG, "DocumentSnapshot successfully deleted!") }
.addOnFailureListener { e -> Log.w(TAG, "Error deleting document", e) }DocSnippets.kt
### Java
Use the delete() method:
db.collection("cities").document("DC")
.delete()
.addOnSuccessListener(new OnSuccessListener<Void>() {
@Override
public void onSuccess(Void aVoid) {
Log.d(TAG, "DocumentSnapshot successfully deleted!");
}
})
.addOnFailureListener(new OnFailureListener() {
@Override
public void onFailure(@NonNull Exception e) {
Log.w(TAG, "Error deleting document", e);
}
});DocSnippets.java
### Dart
Use the delete() method:
db.collection("cities").doc("DC").delete().then(
(doc) => print("Document deleted"),
onError: (e) => print("Error updating document $e"),
);firestore.dart
Java
Use the delete() method:
```dart
// asynchronously delete a document
ApiFuture writeResult = db.collection("cities").document("DC").delete();
// ...
System.out.println("Update time : " + writeResult.get().getUpdateTime());ManageDataSnippets.java
```
Python
Use the delete() method:
```dart
db.collection("cities").document("DC").delete()snippets.py
```
### Python
Use the delete() method:
```dart
await db.collection("cities").document("DC").delete()snippets.py
```
C++
Use the Delete() method:
db->Collection("cities").Document("DC").Delete().OnCompletion(
[](const Future<void>& future) {
if (future.error() == Error::kErrorOk) {
std::cout << "DocumentSnapshot successfully deleted!" << std::endl;
} else {
std::cout << "Error deleting document: " << future.error_message()
<< std::endl;
}
});snippets.cpp
Node.js
Use the delete() method:
```dart
const res = await db.collection('cities').doc('DC').delete();index.js
```
Go
Use the Delete() method:
```dart
import (
"context"
"log"
"cloud.google.com/go/firestore"
)
func deleteDoc(ctx context.Context, client *firestore.Client) error {
_, err := client.Collection("cities").Doc("DC").Delete(ctx)
if err != nil {
// Handle any errors in an appropriate way, such as returning them.
log.Printf("An error has occurred: %s", err)
}
return err
}
save_data_delete_doc.go
```
PHP
Use the delete() method:
```dart
$db->collection('samples/php/cities')->document('DC')->delete();data_delete_doc.php
```
Unity
Use the DeleteAsync() method:
DocumentReference cityRef = db.Collection("cities").Document("DC");
cityRef.DeleteAsync();
C#
Use the DeleteAsync() method:
```dart
DocumentReference cityRef = db.Collection("cities").Document("DC");
await cityRef.DeleteAsync();Program.cs
```
Ruby
Use the delete() method:
```dart
city_ref = firestore.doc "#{collection_path}/DC"
city_ref.deletedelete_data.rb
```
Warning: Deleting a document does not delete its subcollections!
When you delete a document, Cloud Firestore does not automatically
delete the documents within its
subcollections. You can still access the subcollection documents by reference.
For example, you can access the document at path
/mycoll/mydoc/mysubcoll/mysubdoc even
if you delete the parent document at /mycoll/mydoc.
Non-existent parent documents appear in the console,
but they don't appear in query results and snapshots.
If you want to delete a document and all the documents within its
subcollections, you must do so manually. For more information, see
Delete Collections.
## Delete fields
To delete specific fields from a document, use the following language-specific FieldValue.delete() methods
when you update a document:
### Web
Use the deleteField() method:
import { doc, updateDoc, deleteField } from "firebase/firestore";
const cityRef = doc(db, 'cities', 'BJ');
// Remove the 'capital' field from the document
await updateDoc(cityRef, {
capital: deleteField()
});update_delete_field.js
### Web
Use the FieldValue.delete() method:
var cityRef = db.collection('cities').doc('BJ');
// Remove the 'capital' field from the document
var removeCapital = cityRef.update({
capital: firebase.firestore.FieldValue.delete()
});test.firestore.js
Swift
Use the FieldValue.delete() method:
Note: This product is not available on watchOS and App Clip targets.
do {
try await db.collection("cities").document("BJ").updateData([
"capital": FieldValue.delete(),
])
print("Document successfully updated")
} catch {
print("Error updating document: \(error)")
}ViewController.swift
Objective-C
Use the fieldValueForDelete: method:
Note: This product is not available on watchOS and App Clip targets.
[[[self.db collectionWithPath:@"cities"] documentWithPath:@"BJ"] updateData:@{
@"capital": [FIRFieldValue fieldValueForDelete]
} completion:^(NSError * _Nullable error) {
if (error != nil) {
NSLog(@"Error updating document: %@", error);
} else {
NSLog(@"Document successfully updated");
}
}];ViewController.m
### Kotlin
Use the FieldValue.delete() method:
val docRef = db.collection("cities").document("BJ")
// Remove the 'capital' field from the document
val updates = hashMapOf<String, Any>(
"capital" to FieldValue.delete(),
)
docRef.update(updates).addOnCompleteListener { }DocSnippets.kt
### Java
Use the FieldValue.delete() method:
DocumentReference docRef = db.collection("cities").document("BJ");
// Remove the 'capital' field from the document
Map<String,Object> updates = new HashMap<>();
updates.put("capital", FieldValue.delete());
docRef.update(updates).addOnCompleteListener(new OnCompleteListener<Void>() {
// ...
// ...DocSnippets.java
### Dart
Use the FieldValue.delete() method:
final docRef = db.collection("cities").doc("BJ");
// Remove the 'capital' field from the document
final updates = <String, dynamic>{
"capital": FieldValue.delete(),
};
docRef.update(updates);firestore.dart
Java
Use the FieldValue.delete() method:
```dart
DocumentReference docRef = db.collection("cities").document("BJ");
Map updates = new HashMap<>();
updates.put("capital", FieldValue.delete());
// Update and delete the "capital" field in the document
ApiFuture writeResult = docRef.update(updates);
System.out.println("Update time : " + writeResult.get());ManageDataSnippets.java
```
Python
Use the firestore.DELETE_FIELD method:
```dart
city_ref = db.collection("cities").document("BJ")
city_ref.update({"capital": firestore.DELETE_FIELD})snippets.py
```
### Python
Use the firestore.DELETE_FIELD method:
```dart
city_ref = db.collection("cities").document("BJ")
await city_ref.update({"capital": firestore.DELETE_FIELD})snippets.py
```
C++
Use the FieldValue::Delete() method:
DocumentReference doc_ref = db->Collection("cities").Document("BJ");
doc_ref.Update({{"capital", FieldValue::Delete()}})
.OnCompletion([](const Future<void>& future) { /*...*/ });snippets.cpp
Node.js
Use the FieldValue.delete() method:
```dart
// Create a document reference
const cityRef = db.collection('cities').doc('BJ');
// Remove the 'capital' field from the document
const res = await cityRef.update({
capital: FieldValue.delete()
});index.js
```
Go
Use the firestore.Delete method:
```dart
import (
"context"
"log"
"cloud.google.com/go/firestore"
)
func deleteField(ctx context.Context, client *firestore.Client) error {
_, err := client.Collection("cities").Doc("BJ").Update(ctx, []firestore.Update{
{
Path:  "capital",
Value: firestore.Delete,
},
})
if err != nil {
// Handle any errors in an appropriate way, such as returning them.
log.Printf("An error has occurred: %s", err)
}
// ...
return err
}
save_data_delete_field.go
```
PHP
Use the FieldValue::deleteField() method:
```dart
$cityRef = $db->collection('samples/php/cities')->document('BJ');
$cityRef->update([
['path' => 'capital', 'value' => FieldValue::deleteField()]
]);data_delete_field.php
```
Unity
Use the FieldValue.Delete method:
DocumentReference cityRef = db.Collection("cities").Document("BJ");
Dictionary<string, object> updates = new Dictionary<string, object>
{
{ "Capital", FieldValue.Delete }
};
C#
Use the FieldValue.Delete method:
```dart
DocumentReference cityRef = db.Collection("cities").Document("BJ");
Dictionary updates = new Dictionary
{
{ "Capital", FieldValue.Delete }
};
await cityRef.UpdateAsync(updates);Program.cs
```
Ruby
Use the firestore.field_delete method:
```dart
city_ref = firestore.doc "#{collection_path}/BJ"
city_ref.update({ capital: firestore.field_delete })delete_data.rb
```
## Delete collections
To delete an entire collection or subcollection in Cloud Firestore,
retrieve (read) all the documents within the collection or subcollection and delete
them. This process incurs both read and delete costs. If you have larger
collections, you may want to delete the documents in smaller batches to avoid
out-of-memory errors. Repeat the process until you've deleted the entire
collection or subcollection.
Deleting a collection requires coordinating an unbounded number of
individual delete requests. If you need to delete entire collections, do so only
from a trusted server environment. While it is possible to delete a collection
from a mobile/web client, doing so has negative security and performance implications.
The following snippets are simplified for clarity and don't include error
handling, security, deleting subcollections, or performance optimizations. To learn more
about one recommended approach to deleting collections in production, see
Deleting Collections and Subcollections.
Web
// Deleting collections from a Web client is not recommended.
Swift
Note: This product is not available on watchOS and App Clip targets.
// Deleting collections from an Apple client is not recommended.
Objective-C
Note: This product is not available on watchOS and App Clip targets.
// Deleting collections from an Apple client is not recommended.
### Kotlin
// Deleting collections from an Android client is not recommended.
### Java
// Deleting collections from an Android client is not recommended.
### Dart
Deleting collections from the client is not recommended.
Java
```dart
import com.google.api.core.ApiFuture;
import com.google.cloud.firestore.CollectionReference;
import com.google.cloud.firestore.Firestore;
import com.google.cloud.firestore.FirestoreOptions;
public class DeleteCollection {
/**
* Delete a collection and all its subcollections.
*
* @param projectId The Google Cloud project ID
* @param collectionName The name of the collection to delete
*/
public static void deleteCollection(String projectId, String collectionName) throws Exception {
FirestoreOptions firestoreOptions =
FirestoreOptions.getDefaultInstance().toBuilder().setProjectId(projectId).build();
try (Firestore db = firestoreOptions.getService()) {
CollectionReference collection = db.collection(collectionName);
ApiFuture future = db.recursiveDelete(collection);
future.get();
System.out.println("Collection and all its subcollections deleted successfully.");
}
}
public static void main(String[] args) throws Exception {
String projectId = "example-project-id";
String collectionName = "example-collection-name";
deleteCollection(projectId, collectionName);
}
}DeleteCollection.java
```
Python
```dart
def delete_collection(coll_ref):
print(f"Recursively deleting collection: {coll_ref}")
db.recursive_delete(coll_ref)
snippets.py
```
### Python
```dart
async def delete_collection(coll_ref):
await db.recursive_delete(coll_ref)
snippets.py
```
C++
// This is not supported. Delete data using CLI as discussed below.
Node.js
```dart
async function deleteCollection(db, collectionPath) {
const collectionRef = db.collection(collectionPath);
return await db.recursiveDelete(collectionRef);
}
index.js
```
Go
```dart
import (
"context"
"fmt"
"io"
"cloud.google.com/go/firestore"
"google.golang.org/api/iterator"
)
func deleteCollection(w io.Writer, projectID, collectionName string,
batchSize int) error {
// Instantiate a client
ctx := context.Background()
client, err := firestore.NewClient(ctx, projectID)
if err != nil {
return err
}
col := client.Collection(collectionName)
bulkwriter := client.BulkWriter(ctx)
for {
// Get a batch of documents
iter := col.Limit(batchSize).Documents(ctx)
numDeleted := 0
// Iterate through the documents, adding
// a delete operation for each one to the BulkWriter.
for {
doc, err := iter.Next()
if err == iterator.Done {
break
}
if err != nil {
return err
}
bulkwriter.Delete(doc.Ref)
numDeleted++
}
// If there are no documents to delete,
// the process is over.
if numDeleted == 0 {
bulkwriter.End()
break
}
bulkwriter.Flush()
}
fmt.Fprintf(w, "Deleted collection \"%s\"", collectionName)
return nil
}
save_data_delete_collection.go
```
PHP
```dart
function data_delete_collection(string $projectId, string $collectionName, int $batchSize)
{
// Create the Cloud Firestore client
$db = new FirestoreClient([
'projectId' => $projectId,
]);
$collectionReference = $db->collection($collectionName);
$documents = $collectionReference->limit($batchSize)->documents();
