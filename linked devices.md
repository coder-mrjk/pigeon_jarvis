1. Core Concept
Whenever a user logs into the same account from multiple devices, every active session should appear in a Linked Devices / Active Sessions section inside the app.
This allows the user to:
* See all devices currently logged into their account
* View device details
* Identify suspicious logins
* Manually log out any device remotely
The system should behave similarly to Google Account → Your Devices or Telegram Active Sessions.

2. Session Detection Logic
Whenever a login occurs:
1. The system should create a new session entry in the database.
2. The session should contain detailed device metadata.
3. That session must remain active until the user logs out or the session expires.
4. If the device logs out or loses authentication, the session must automatically disappear from the Linked Devices list.

3. Device Information Collection
For every login session, the system must capture the following information:
Account Info
* User ID
* Email ID used for login
* Login method
    * Google
    * Email/Password
Device Information
* Device Type
* Device Model
* Operating System
* OS Version
* Platform
* Browser (if web)
* App Version (if using mobile/desktop app)
Technical Metadata
* Session ID
* Login Time
* Last Active Time
* IP Address
* Approximate Location 

4. Device Name Formatting Rules
The device name must follow clear human-readable formatting.
Android (Using APK App)
If the user logs in using the Android APK app, display:

Poco X5 (Android 14) – App

or

Samsung Galaxy S21 (Android 13) – App

Format:

[Device Model] (Android [Version]) – App


Android (Using Chrome Browser)
If the login happens through Chrome browser on Android, display:

Android 14 (Chrome)

Format:

Android [Version] (Browser Name)


macOS (Using Browser)
Example:

macOS 14 (Chrome)

Format:

macOS [Version] (Browser Name)

Example:

macOS 14 (Safari)


macOS (Using Native Mac App)
If the user installs and uses the native macOS application, the system should request permission to read the system device name.
Example:

MacBook Air M1 (macOS 14) – App

Format:

[Mac Device Name] (macOS [Version]) – App


5. Permissions for Device Name
For native apps (Android / macOS / Windows):
The app should ask permission to access:
* Device Name
* OS Version
Example permission request:
"Allow the app to access your device name to improve account security and show active sessions."
If permission is denied:
Fallback display format:

Android 14 – App

or

macOS 14 – App


6. Linked Devices UI Section
Inside the user Settings, there must be a section called:

Linked Devices


Each Device Card Must Display
* Device Name
* Platform (App / Browser)
* Browser name (if applicable)
* Login Time
* Last Active Time
* Location (optional)
* IP address (optional)
Example:

MacBook Air M1 (macOS 14) – App
Last Active: 2 minutes ago
Location: Chennai, India

Another example:

Android 14 (Chrome)
Last Active: Just now


7. Current Device Indicator
The device currently being used must be labeled clearly.
Example:

MacBook Air M1 (macOS 14) – App
Current Device

This device cannot be kicked remotely.

8. Manual Kick / Remote Logout Feature
Each session must include a Kick Device button.
Example UI:

[ Device Info ]

MacBook Air M1 (macOS 14) – App
Last Active: 2 minutes ago

[ Kick Device symbol ]


Kick Device Behavior
When clicked:
1. The session is immediately invalidated.
2. The device receives a forced logout signal.
3. The user on that device is logged out.
4. The session disappears from the Linked Devices list.

Confirmation Popup
Before kicking a device:

Remove this device?

This will log the device out of your account immediately.

[Cancel] [Remove]


9. Automatic Session Removal
A session must be removed when:
* User logs out manually
* Session expires
* Device is kicked
* Token becomes invalid
Once removed, it must immediately disappear from the Linked Devices list.

10. Security Features
Recommended security additions:
Suspicious Login Alert
If login occurs from:
* New device
* New location
* New OS
Send notification:

New login detected

Device: Android 14 (Chrome)
Location: Mumbai, India
Time: 10:24 PM



11. Cross Platform Compatibility
Must support:
* Android App
* Android Browser
* iOS App
* iOS Browser
* macOS App
* macOS Browser
* Windows App
* Windows Browser

12. Real Time Update
If a device is kicked:
* The device should be logged out instantly
* UI should refresh automatically
* Session list updates in real time

💡 End Goal
The system should provide a secure, transparent, and user-controlled multi-device login management system, giving users full visibility and control over their active sessions across all devices and platforms.