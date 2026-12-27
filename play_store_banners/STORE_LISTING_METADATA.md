# Docxpress - Play Store Listing & Firebase Details

- **App Name**: Docxpress
- **Package Name**: `com.ranesh.docxpress`
- **Short Description**: Fast & secure offline document viewer, scanner, PDF editor & converter suite.
- **Full Description**: (See below)
- **Version**: `1.0.8+17`

---

## 🛠️ Firebase Remote Config Setup (Optional)

Your app **already has fallback default values built directly into the codebase** (`RemoteConfigService.dart`). 
If Firebase Remote Config is not set up in the Firebase Console yet, the app will **work 100% smoothly offline** using these built-in defaults:

| Remote Config Key | Type | Default Value | Description |
| :--- | :---: | :---: | :--- |
| `free_daily_tool_limit` | `Number` | `3` | Max free usage per tool per day |
| `pro_unlimited_tools` | `Boolean` | `true` | Give Pro users unlimited tool access |
| `free_allowed_accent_change` | `Boolean` | `false` | Restrict theme accent changing to Pro users |
| `tool_scan_limit` | `Number` | `3` | Limit for Smart Camera Scanner |
| `tool_ocr_limit` | `Number` | `3` | Limit for Image OCR Text Extractor |

### How to add Remote Config parameters in Firebase Console:
1. Go to [Firebase Console](https://console.firebase.google.com/) -> Select project for `com.ranesh.docxpress`.
2. Open **Build** -> **Remote Config**.
3. Click **Add parameter** (or **Create configuration**).
4. Add the keys from the table above (e.g. key: `free_daily_tool_limit`, value: `3`).
5. Click **Publish changes**.

---

## 📦 App Package Details

* **Package Name**: `com.ranesh.docxpress`
* **Release AAB Path**: `DocExpress/release/Docxpress_v1.0.8_build17.aab`
