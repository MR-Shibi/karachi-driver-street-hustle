# Karachi Driver Street Hustle · Android playtest 0.18.0

This is a private installation test. The browser release has stayed on 0.16.0. The Android build has its own local profile, separate from the browser or Windows career.

## First run

1. Transfer the signed APK to the phone by USB. Open it in Files and follow the Android installer. Keep the installed app to preserve your local save.
2. Start in landscape. The six lessons, licence, story, fares, shopping, repairs and home parking work offline. Use a fictional name and date on the in-game licence.
3. For a phone with 4 GB of physical RAM, start with **Settings → Graphics → Eco**. Eco caps rendering at 30 FPS. Balanced and High target 60 FPS and can use more power. The physics clock runs at 60 steps per second. The district retains its 20 traffic vehicles and 84 pedestrians.
4. Check the first launch with airplane mode on. Pass a lesson, close the game from the menu and reopen it. Confirm that the lesson and steering choice remain saved.

## Controls

- Tap the steering label by your left thumb during a lesson, parking or free drive to cycle **Buttons → Wheel → Tilt**. Steering sensitivity is under **Settings → Feel**.
- Drag the wheel around its rim and release to straighten. For tilt, hold the phone comfortably and tap **Recenter**. Use **Flip tilt** if the direction feels reversed. Button controls appear if the tilt sensor has no reading.
- Hold **Go** while steering. Hold **Brake** through a full stop for reverse. Use **Stop** for the handbrake. Drag on clear space to look around in chase view.
- On foot, drag the stick to walk and swipe elsewhere to look. Use the action at the lower right. Walk up to the car at home and drive it through the gate manually.
- In the offline career, the in-game driver's **Online** switch only accepts fictional passenger requests. It needs no internet connection.

## Drive with friends

Each participant needs this version and an in-game licence. Start with two devices on the same trusted Wi-Fi network or hotspot that allows devices to communicate.

1. On one device choose **Drive with friends → Host a drive**. Tap **Room** to show or hide the address and six-digit code.
2. The other players choose **Drive with friends**, type the host's IPv4 address, tap **Code**, enter the digits and choose **Join drive**. The host plus three guests can drive together. Keep the game in the foreground.
3. Use the numbered dots, arrows and distances to meet up. **Room** also has recovery and leave controls. Ending the host's drive closes the session for everyone.

Friends can see cars moving, brake lights, headlights and nearby horn signals. Friend cars pass through each other. Traffic and pedestrian simulation run locally. Fares, purchases and career damage stay out of the shared drive. Leaving or losing connection discards session damage.

Internet play uses direct UDP on port 28743. It requires a reachable host address. Hotspot isolation, firewalls or carrier NAT can prevent connections. This build has no hosted relay or matchmaking. The room code controls entry, and the transport is unencrypted. Use trusted networks and trusted players. Licence names, dates, wallet data and voice recordings are never part of a room packet.

## Verification

The signed ARMv7 and ARM64 APK targets Android API 36 with minimum API 24, OpenGL ES 3 and the Internet permission. Its package ID is `com.mrshibi.karachidriver.playtest`. The Android exporter uses the 4.8 templates, JDK 17 and Android SDK. Supply the release keystore through Godot's release signing environment variables outside the source tree. Use the same local playtest key and increase the version code for updates.

The desktop test pass covered 47 suites, including 18,000 district physics steps, four loopback peers and two complete game instances. An additional 35 checks exercised screen touches at 1600 × 720 with the mobile profile. Ten suites ran against the game files extracted from the APK in desktop Godot. The SDK verified v2/v3 signing and alignment.

The laptop GPU preview averaged 59.21 FPS over two minutes in Balanced mode and 59.94 after the first two seconds. A 1.27-second startup hitch was recorded. These figures cannot predict handset performance. Phone installation, real accelerometer alignment, keyboard behaviour, heat and connections between separate phones still need device testing. No game or APK was published.
