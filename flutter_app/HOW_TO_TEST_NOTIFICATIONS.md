# 🔔 How to Test Notifications - Step by Step

## ✅ Prerequisites Check

Before testing, verify:
- [ ] Firebase configured (Android)
- [ ] `google-services.json` exists in `android/app/`
- [ ] Dependencies installed (`flutter pub get`)
- [ ] Android device connected (real device, not emulator)

---

## 🚀 Testing Steps

### Step 1: Run the App

```bash
cd flutter_app
flutter run
```

**Watch for these logs:**
```
🔔 [NOTIFICATION] Initializing...
🔔 [NOTIFICATION] FCM Token: eyJhbGc...
✅ [NOTIFICATION] Initialized successfully
```

If you see these ✅ notifications are ready!

---

### Step 2: Enable Notifications in App

1. **Open the app** on your device
2. **Tap "Settings"** (bottom navigation bar, gear icon)
3. **Find "Notifications" toggle** (should be near the top)
4. **Toggle it ON** (should turn blue/green)
5. **You should see**: "Notifications enabled" message

---

### Step 3: Test Image Compression (Easiest Test)

**Why this is easiest**: Image compression is fast and works offline

1. **Go back to Home** (tap back or home icon)
2. **Tap "Compress"** button
3. **Tap "Image Compression"**
4. **Select an image** from your gallery
5. **Adjust quality** (optional, default is fine)
6. **Tap "Compress Image"** button
7. **Wait 2-5 seconds**
8. **🎉 Notification should appear!**

**Expected notification:**
```
┌─────────────────────────────┐
│ DocXpress                   │
│ ✅ Job Completed            │
│ Compress Image completed    │
│ for your_image.jpg          │
└─────────────────────────────┘
```

---

### Step 4: Test Document Conversion

**Option A: Image to PDF (Works Offline)**

1. **Go to Home** → **Tap "Convert"**
2. **Tap "Image to PDF"**
3. **Select one or more images**
4. **Tap "Convert to PDF"**
5. **Wait for completion**
6. **🎉 Notification appears!**

**Option B: PDF Operations (Works Offline)**

1. **Go to Home** → **Tap "Convert"**
2. **Tap "PDF Tools"**
3. **Select "Merge PDFs"** or **"Split PDF"**
4. **Select PDF file(s)**
5. **Complete the operation**
6. **🎉 Notification appears!**

---

### Step 5: Test Failure Notification

**To trigger a failure notification:**

1. **Try to convert an invalid file**
2. **Or try backend conversion without server running**
3. **Example**: Convert PDF to DOCX (requires backend)
   - If backend is offline, you'll get failure notification

**Expected failure notification:**
```
┌─────────────────────────────┐
│ DocXpress                   │
│ ❌ Job Failed               │
│ Document Convert failed     │
│ for document.pdf: Backend   │
│ conversion failed           │
└─────────────────────────────┘
```

---

## 📱 What Triggers Notifications

### Automatic Triggers

| Action | Notification |
|--------|-------------|
| Image compression completes | ✅ Compress Image completed |
| Video compression completes | ✅ Compress Video completed |
| PDF compression completes | ✅ Compress Pdf completed |
| Document conversion completes | ✅ Document Convert completed |
| PDF merge completes | ✅ Pdf Merge completed |
| PDF split completes | ✅ Pdf Split completed |
| Any job fails | ❌ [Job Type] failed |

### When Notifications Appear

- **Foreground** (app open): Notification appears immediately
- **Background** (app minimized): Notification in notification tray
- **Terminated** (app closed): Notification in notification tray

---

## 🔍 Checking Logs

### Success Logs to Look For

```bash
# Notification service initialized
✅ [NOTIFICATION] Initialized successfully

# FCM token received
🔔 [NOTIFICATION] FCM Token: eyJhbGc...

# Job created
📋 [LOCAL STORAGE] Jobs: Creating job - type: compress_image

# Job completed
✅ [LOCAL STORAGE] Jobs: Job updated - status: completed

# Notification sent
✅ [NOTIFICATION] Local notification shown: Job Completed
```

### Error Logs

```bash
# Firebase not initialized
❌ [NOTIFICATION] Initialization failed: ...

# Permission denied
⚠️ [NOTIFICATION] Permission denied

# Job failed
❌ [LOCAL STORAGE] Jobs: Job updated - status: failed
```

---

## 🐛 Troubleshooting

### Problem: No Notification Appears

**Solution 1: Check Device Settings**
```
Settings → Apps → DocXpress → Notifications → Enable
```

**Solution 2: Check App Settings**
```
Open app → Settings → Notifications toggle → ON
```

**Solution 3: Check Logs**
```bash
flutter run --verbose
# Look for notification initialization errors
```

**Solution 4: Restart App**
```bash
# Stop app
flutter run
# Try again
```

---

### Problem: Notification Permission Not Requested

**For Android 13+:**
- Permission should be requested automatically
- If not, check device settings manually

**Check in code:**
```dart
// In notification_service.dart
// Android 13+ requires runtime permission
await _localNotifications
    .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
    ?.requestNotificationsPermission();
```

---

### Problem: Firebase Initialization Failed

**Check:**
1. `google-services.json` exists in `android/app/`
2. `firebase_options.dart` has real values (not placeholders)
3. Internet connection is active

**Fix:**
```bash
flutter clean
flutter pub get
flutter run
```

---

## 📊 Test Checklist

Use this checklist to verify everything works:

- [ ] App runs without errors
- [ ] Logs show "✅ [NOTIFICATION] Initialized successfully"
- [ ] FCM token appears in logs
- [ ] Settings has Notifications toggle
- [ ] Toggle can be turned ON/OFF
- [ ] Image compression shows notification
- [ ] Document conversion shows notification
- [ ] Notification appears in notification tray
- [ ] Tapping notification opens app
- [ ] Notification has correct title and message
- [ ] Notification has app icon
- [ ] Notification makes sound (if enabled)
- [ ] Notification vibrates (if enabled)

---

## 🎯 Quick Test (30 seconds)

**Fastest way to test:**

1. Run app: `flutter run`
2. Settings → Enable Notifications
3. Compress → Image Compression
4. Select any image
5. Tap "Compress Image"
6. Wait 3 seconds
7. See notification! 🎉

---

## 📸 What You Should See

### In App (Settings Screen)
```
┌─────────────────────────────┐
│ Settings                    │
├─────────────────────────────┤
│ 🔔 Notifications      [ON]  │
│ Get notified when jobs      │
│ complete                    │
└─────────────────────────────┘
```

### In Notification Tray
```
┌─────────────────────────────┐
│ DocXpress          now      │
│ ✅ Job Completed            │
│ Compress Image completed    │
│ for photo.jpg               │
└─────────────────────────────┘
```

### In Logs
```
🔔 [NOTIFICATION] Initializing...
✅ [NOTIFICATION] Initialized successfully
🔔 [NOTIFICATION] FCM Token: eyJhbGc...
📋 [LOCAL STORAGE] Jobs: Creating job
✅ [LOCAL STORAGE] Jobs: Job updated - status: completed
✅ [NOTIFICATION] Local notification shown: Job Completed
```

---

## 🎉 Success!

If you see notifications appearing when jobs complete, everything is working perfectly!

**What's working:**
- ✅ Firebase Cloud Messaging
- ✅ Local notifications
- ✅ Automatic job tracking
- ✅ Notification channels
- ✅ Permission handling
- ✅ Settings integration

---

## 🔜 Next Steps (Optional)

Want to enhance notifications?

1. **Add navigation**: Tap notification → Go to job details
2. **Add actions**: Download, Share, Delete buttons
3. **Add history**: Notification history screen
4. **Add preferences**: Per-type notification settings
5. **Add backend**: Push notifications from server

---

## 📞 Need Help?

**Quick Reference**: `NOTIFICATION_QUICK_REFERENCE.md`
**Features**: `NOTIFICATION_FEATURES.md`
**Setup**: `FIREBASE_SETUP_INSTRUCTIONS.md`

---

**Ready to test!** Run `flutter run` and follow Step 1-3 above! 🚀
