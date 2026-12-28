Source: https://firebase.google.com/docs/auth/flutter/password-auth

Firebase
Documentation
Authentication
Products – Build your app
Send feedback
# Authenticate with Firebase using password-based accounts on Flutter
Stay organized with collections
Save and categorize content based on your preferences.
You can use Firebase Authentication to let your users authenticate with
Firebase using email addresses and passwords.
### offline_bolt AI prompt for AI assistance
For AI assistance, copy the prompt below into your
AI coding agent
(like Gemini in Android Studio, Antigravity, Claude Code, Codex, and Cursor).
You can customize the prompt and iterate with your agent. Visit
Firebase agent skills
for detailed installation info.
Help me use Firebase in my app.1. Make sure that **Firebase agent skills** are installed and updated. For Claude Code, Codex, or Cursor agents, help me install the Firebase plugin. For other agents, run `npx skills add firebase/agent-skills`. Always try to use **Firebase agent skills** for Firebase-related tasks.2. Help me set up and use Firebase Authentication with email and password authentication in my app.
## Before you begin
If you haven't already, follow the steps in the Get started guide.
Enable Email/Password as a sign-in provider for your Firebase project:
In the Firebase console, go to Security >
Authentication.
In the Sign in method tab, enable the Email/Password sign-in
provider.
Click Save.
## Create a password-based account
To create a new user account with a password, call the createUserWithEmailAndPassword()
method:
```dart
try {
final credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
email: emailAddress,
password: password,
);
} on FirebaseAuthException catch (e) {
if (e.code == 'weak-password') {
print('The password provided is too weak.');
} else if (e.code == 'email-already-in-use') {
print('The account already exists for that email.');
}
} catch (e) {
print(e);
}
```
Typically, you would do this from your app's sign-up screen. When a new user
signs up using your app's sign-up form, complete any new account validation
steps that your app requires, such as verifying that the new account's password
was correctly typed and meets your complexity requirements.
If the new account was created successfully, the user is also signed in. If you
are listening to changes in authentication state, a new
event will be sent to your listeners.
As a follow-up to creating a new account, you can
Verify the user's email address.
Note: To protect your project from abuse, Firebase limits the number of new
email/password and anonymous sign-ups that your application can have from the
same IP address in a short period of time. You can request and schedule
temporary changes to this quota from the Security > Authentication >
Sign-in method tab
of the Firebase console.
## Sign in a user with an email address and password
The steps for signing in a user with a password are similar to the steps for
creating a new account. From your your app's sign-in screen, call
signInWithEmailAndPassword():
```dart
try {
final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
email: emailAddress,
password: password
);
} on FirebaseAuthException catch (e) {
if (e.code == 'user-not-found') {
print('No user found for that email.');
} else if (e.code == 'wrong-password') {
print('Wrong password provided for that user.');
}
}
```
Caution: When a user uninstalls your app on iOS or macOS, the user's authentication
state can persist between app re-installs, as the Firebase iOS SDK persists
authentication state to the system keychain.
See issue #4661
for more information.
## Next steps
After a user creates a new account, this account is stored as part of your
Firebase project, and can be used to identify a user across every app in your
project, regardless of what sign-in method the user used.
In your apps, you can get the user's basic profile information from the
User object. See Manage Users.
In your Firebase Realtime Database and Cloud Storage Security Rules, you can
get the signed-in user's unique user ID from the auth variable, and use it to
control what data a user can access.
You can allow users to sign in to your app using multiple authentication
providers by linking auth provider credentials) to an
existing user account.
To sign out a user, call signOut():
```dart
await FirebaseAuth.instance.signOut();
```
Send feedback
