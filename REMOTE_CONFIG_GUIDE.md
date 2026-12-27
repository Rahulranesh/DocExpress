# Docxpress - Firebase Remote Config & Force Update Guide

- **App Package**: `com.ranesh.docxpress`
- **Latest Release**: `v1.0.8+17`
- **AAB File Path**: `DocExpress/release/Docxpress_v1.0.8_build17.aab`
- **JSON Import File Path**: `DocExpress/release/firebase_remote_config_template.json`

---

## 🛠️ Complete Remote Config Parameters List

### 1. Update Control Parameters (Android & iOS)

| Parameter Key | Data Type | Default Value | Description / Purpose |
| :--- | :---: | :---: | :--- |
| `min_build_android` | `Number` | `1` | If user build code < this value $\rightarrow$ **Triggers Non-Dismissible Force Update** |
| `latest_build_android` | `Number` | `17` | If user build code < this value $\rightarrow$ **Triggers Dismissible Soft Update** |
| `min_version_android` | `String` | `"1.0.0"` | Minimum required version string for Android |
| `latest_version_android` | `String` | `"1.0.8"` | Latest version string for Android |
| `min_build_ios` | `Number` | `1` | Minimum required build number for iOS |
| `latest_build_ios` | `Number` | `17` | Latest build number for iOS |
| `min_version_ios` | `String` | `"1.0.0"` | Minimum required version string for iOS |
| `latest_version_ios` | `String` | `"1.0.8"` | Latest version string for iOS |
| `force_update_title` | `String` | `"Critical Update Required"` | Title displayed on Force Update modal |
| `force_update_message` | `String` | `"A critical update is available..."` | Message displayed on Force Update modal |
| `update_title` | `String` | `"New Update Available"` | Title displayed on Soft Update modal |
| `update_message` | `String` | `"A new version of Docxpress..."` | Message displayed on Soft Update modal |
| `store_url_android` | `String` | `"https://play.google.com/store/apps/details?id=com.ranesh.docxpress"` | Google Play Store link |
| `store_url_ios` | `String` | `"https://apps.apple.com/app/id6400000000"` | Apple App Store link |

---

### 2. General App & Tool Usage Limits

| Parameter Key | Data Type | Default Value | Description |
| :--- | :---: | :---: | :--- |
| `free_daily_tool_limit` | `Number` | `3` | Default free uses per tool per day |
| `pro_unlimited_tools` | `Boolean` | `true` | Grants unlimited tool access to Pro subscribers |
| `free_allowed_accent_change` | `Boolean` | `false` | Locks theme accent picker for Pro users |
| `tool_scan_limit` | `Number` | `3` | Smart Camera Scanner daily limit |
| `tool_ocr_limit` | `Number` | `3` | Image OCR Text Extractor daily limit |
| `tool_img_pdf_limit` | `Number` | `3` | Image to PDF daily limit |
| `tool_pdf_img_limit` | `Number` | `3` | PDF to Image daily limit |
| `tool_docx_pdf_limit` | `Number` | `3` | DOCX to PDF daily limit |
| `tool_pdf_docx_limit` | `Number` | `3` | PDF to DOCX daily limit |
| `tool_excel_pdf_limit` | `Number` | `3` | Excel to PDF daily limit |
| `tool_pdf_pptx_limit` | `Number` | `3` | PDF to PPTX daily limit |
| `tool_img_docx_limit` | `Number` | `3` | Image to DOCX daily limit |
| `tool_compress_limit` | `Number` | `3` | PDF Compressor daily limit |
| `tool_compress_img_limit` | `Number` | `3` | Image Compressor daily limit |
| `tool_compress_video_limit` | `Number` | `3` | Video Compressor daily limit |
| `tool_merge_limit` | `Number` | `3` | PDF Merger daily limit |
| `tool_split_limit` | `Number` | `3` | PDF Splitter daily limit |
| `tool_reorder_limit` | `Number` | `3` | PDF Page Reorder daily limit |
| `tool_watermark_limit` | `Number` | `3` | PDF Watermark daily limit |
| `tool_protect_limit` | `Number` | `3` | PDF Password Protection daily limit |
| `tool_unlock_limit` | `Number` | `3` | PDF Password Remover daily limit |
| `tool_format_limit` | `Number` | `3` | Image Format Converter daily limit |
| `tool_transform_limit` | `Number` | `3` | Image Crop/Rotate daily limit |

---

### ⚡ 1-Click Import Instructions

1. Open [Firebase Console](https://console.firebase.google.com/) $\rightarrow$ Project **`docxpress-4ca3f`**.
2. Navigate to **Build** $\rightarrow$ **Remote Config**.
3. Click **⋮ (Menu)** $\rightarrow$ **Import configuration**.
4. Choose `DocExpress/release/firebase_remote_config_template.json`.
5. Click **Publish changes**.
