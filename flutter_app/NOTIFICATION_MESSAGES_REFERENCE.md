# 🔔 Notification Messages Reference

## Complete List of Notification Messages for Every Task

---

## 📄 Document Conversion Notifications

### PDF to DOCX
**Success**:
```
Title: ✅ Job Completed
Body: Pdf To Docx completed for document.pdf
Actions: [Open] [Share]
```

**Failure**:
```
Title: ❌ Job Failed
Body: Pdf To Docx failed for document.pdf: Backend conversion failed
Actions: [Retry] [View Details]
```

**Progress**:
```
Title: Converting PDF to DOCX
Body: 45% complete
Progress Bar: ████████░░░░░░░░
```

---

### PDF to PPTX
**Success**:
```
Title: ✅ Job Completed
Body: Pdf To Pptx completed for presentation.pdf
Actions: [Open] [Share]
```

**Failure**:
```
Title: ❌ Job Failed
Body: Pdf To Pptx failed for presentation.pdf: Conversion error
Actions: [Retry] [View Details]
```

---

### DOCX to PDF
**Success**:
```
Title: ✅ Job Completed
Body: Docx To Pdf completed for document.docx
Actions: [Open] [Share]
```

**Failure**:
```
Title: ❌ Job Failed
Body: Docx To Pdf failed for document.docx: Backend service unavailable
Actions: [Retry] [View Details]
```

---

### PPTX to PDF
**Success**:
```
Title: ✅ Job Completed
Body: Pptx To Pdf completed for presentation.pptx
Actions: [Open] [Share]
```

**Failure**:
```
Title: ❌ Job Failed
Body: Pptx To Pdf failed for presentation.pptx: Invalid file format
Actions: [Retry] [View Details]
```

---

### Image to PDF
**Success**:
```
Title: ✅ Job Completed
Body: Image To Pdf completed for photo.jpg
Actions: [Open] [Share]
```

**Failure**:
```
Title: ❌ Job Failed
Body: Image To Pdf failed for photo.jpg: Image processing error
Actions: [Retry] [View Details]
```

**Progress** (Multiple images):
```
Title: Converting Images to PDF
Body: Processing image 3 of 10
Progress Bar: ███░░░░░░░░░░░░░
```

---

### Text to PDF
**Success**:
```
Title: ✅ Job Completed
Body: Text To Pdf completed for note.txt
Actions: [Open] [Share]
```

**Failure**:
```
Title: ❌ Job Failed
Body: Text To Pdf failed for note.txt: Text encoding error
Actions: [Retry] [View Details]
```

---

## 🗜️ Compression Notifications

### Image Compression
**Success**:
```
Title: ✅ Job Completed
Body: Compress Image completed for photo.jpg
Actions: [Open] [Share]
```

**Failure**:
```
Title: ❌ Job Failed
Body: Compress Image failed for photo.jpg: File too large
Actions: [Retry] [View Details]
```

**Progress**:
```
Title: Compressing Image
Body: 60% complete
Progress Bar: ████████████░░░░
```

---

### Video Compression
**Success**:
```
Title: ✅ Job Completed
Body: Compress Video completed for video.mp4
Actions: [Open] [Share]
```

**Failure**:
```
Title: ❌ Job Failed
Body: Compress Video failed for video.mp4: Codec not supported
Actions: [Retry] [View Details]
```

**Progress**:
```
Title: Compressing Video
Body: Processing... 25% complete
Progress Bar: ████░░░░░░░░░░░░
```

---

### PDF Compression
**Success**:
```
Title: ✅ Job Completed
Body: Compress Pdf completed for document.pdf
Actions: [Open] [Share]
```

**Failure**:
```
Title: ❌ Job Failed
Body: Compress Pdf failed for document.pdf: PDF is corrupted
Actions: [Retry] [View Details]
```

---

### Batch Image Compression
**Success**:
```
Title: ✅ Batch Job Completed
Body: 8 of 10 jobs completed successfully, 2 failed
Actions: [View All]
```

**Progress**:
```
Title: Compressing Images
Body: Processing image 5 of 10
Progress Bar: ████████░░░░░░░░
```

---

## 📑 PDF Operations Notifications

### PDF Merge
**Success**:
```
Title: ✅ Job Completed
Body: Pdf Merge completed for merged_document.pdf
Actions: [Open] [Share]
```

**Failure**:
```
Title: ❌ Job Failed
Body: Pdf Merge failed for merged_document.pdf: Incompatible PDF versions
Actions: [Retry] [View Details]
```

**Progress**:
```
Title: Merging PDFs
Body: Merging 3 of 5 files
Progress Bar: ██████░░░░░░░░░░
```

---

### PDF Split
**Success**:
```
Title: ✅ Job Completed
Body: Pdf Split completed for document.pdf
Actions: [Open Folder] [Share]
```

**Failure**:
```
Title: ❌ Job Failed
Body: Pdf Split failed for document.pdf: Invalid page range
Actions: [Retry] [View Details]
```

---

### PDF Rotate
**Success**:
```
Title: ✅ Job Completed
Body: Pdf Rotate completed for document.pdf
Actions: [Open] [Share]
```

**Failure**:
```
Title: ❌ Job Failed
Body: Pdf Rotate failed for document.pdf: PDF is password protected
Actions: [Retry] [View Details]
```

---

### PDF Reorder Pages
**Success**:
```
Title: ✅ Job Completed
Body: Pdf Reorder completed for document.pdf
Actions: [Open] [Share]
```

**Failure**:
```
Title: ❌ Job Failed
Body: Pdf Reorder failed for document.pdf: Page index out of range
Actions: [Retry] [View Details]
```

---

### PDF Extract Images
**Success**:
```
Title: ✅ Job Completed
Body: Pdf Extract Images completed for document.pdf
Actions: [Open Folder] [Share]
```

**Failure**:
```
Title: ❌ Job Failed
Body: Pdf Extract Images failed for document.pdf: No images found
Actions: [Retry] [View Details]
```

**Progress**:
```
Title: Extracting Images from PDF
Body: Processing page 12 of 50
Progress Bar: ████░░░░░░░░░░░░
```

---

### PDF Extract Text
**Success**:
```
Title: ✅ Job Completed
Body: Pdf Extract Text completed for document.pdf
Actions: [Open] [Share]
```

**Failure**:
```
Title: ❌ Job Failed
Body: Pdf Extract Text failed for document.pdf: Text extraction error
Actions: [Retry] [View Details]
```

---

### PDF Add Watermark
**Success**:
```
Title: ✅ Job Completed
Body: Pdf Add Watermark completed for document.pdf
Actions: [Open] [Share]
```

**Failure**:
```
Title: ❌ Job Failed
Body: Pdf Add Watermark failed for document.pdf: Watermark image invalid
Actions: [Retry] [View Details]
```

---

## 📸 Image Operations Notifications

### Image Resize
**Success**:
```
Title: ✅ Job Completed
Body: Image Resize completed for photo.jpg
Actions: [Open] [Share]
```

**Failure**:
```
Title: ❌ Job Failed
Body: Image Resize failed for photo.jpg: Invalid dimensions
Actions: [Retry] [View Details]
```

---

### Image Rotate
**Success**:
```
Title: ✅ Job Completed
Body: Image Rotate completed for photo.jpg
Actions: [Open] [Share]
```

**Failure**:
```
Title: ❌ Job Failed
Body: Image Rotate failed for photo.jpg: Image format not supported
Actions: [Retry] [View Details]
```

---

### Image Crop
**Success**:
```
Title: ✅ Job Completed
Body: Image Crop completed for photo.jpg
Actions: [Open] [Share]
```

**Failure**:
```
Title: ❌ Job Failed
Body: Image Crop failed for photo.jpg: Crop area out of bounds
Actions: [Retry] [View Details]
```

---

### Image Grayscale
**Success**:
```
Title: ✅ Job Completed
Body: Image Grayscale completed for photo.jpg
Actions: [Open] [Share]
```

**Failure**:
```
Title: ❌ Job Failed
Body: Image Grayscale failed for photo.jpg: Processing error
Actions: [Retry] [View Details]
```

---

### Image Blur
**Success**:
```
Title: ✅ Job Completed
Body: Image Blur completed for photo.jpg
Actions: [Open] [Share]
```

**Failure**:
```
Title: ❌ Job Failed
Body: Image Blur failed for photo.jpg: Invalid blur radius
Actions: [Retry] [View Details]
```

---

### Image Sharpen
**Success**:
```
Title: ✅ Job Completed
Body: Image Sharpen completed for photo.jpg
Actions: [Open] [Share]
```

**Failure**:
```
Title: ❌ Job Failed
Body: Image Sharpen failed for photo.jpg: Processing error
Actions: [Retry] [View Details]
```

---

### Image Negate
**Success**:
```
Title: ✅ Job Completed
Body: Image Negate completed for photo.jpg
Actions: [Open] [Share]
```

**Failure**:
```
Title: ❌ Job Failed
Body: Image Negate failed for photo.jpg: Color inversion error
Actions: [Retry] [View Details]
```

---

## 📱 Scan Operations Notifications

### Document Scan
**Success**:
```
Title: ✅ Job Completed
Body: Document Scan completed for scanned_doc.pdf
Actions: [Open] [Share]
```

**Failure**:
```
Title: ❌ Job Failed
Body: Document Scan failed: Camera permission denied
Actions: [Retry] [View Details]
```

**Progress**:
```
Title: Processing Scan
Body: Applying filters and enhancements
Progress Bar: ████████████████
```

---

### OCR Text Recognition
**Success**:
```
Title: ✅ Job Completed
Body: Ocr Text Recognition completed for document.jpg
Actions: [Open] [Share]
```

**Failure**:
```
Title: ❌ Job Failed
Body: Ocr Text Recognition failed for document.jpg: No text detected
Actions: [Retry] [View Details]
```

**Progress**:
```
Title: Recognizing Text
Body: Analyzing image...
Progress Bar: ██████████░░░░░░
```

---

## 🔄 Batch Operations Notifications

### Batch Conversion
**Success**:
```
Title: ✅ Batch Job Completed
Body: 15 of 20 jobs completed successfully, 5 failed
Actions: [View All]
```

**Failure**:
```
Title: ❌ Batch Job Failed
Body: 0 of 10 jobs completed, all failed
Actions: [View Details]
```

**Progress**:
```
Title: Batch Conversion
Body: Processing file 7 of 20
Progress Bar: ███████░░░░░░░░░
```

---

### Batch Compression
**Success**:
```
Title: ✅ Batch Job Completed
Body: 12 of 12 jobs completed successfully
Actions: [View All]
```

**Progress**:
```
Title: Batch Compression
Body: Compressing file 9 of 12
Progress Bar: ████████████░░░░
```

---

## 📤 Upload/Download Notifications

### File Upload
**Success**:
```
Title: ✅ Upload Complete
Body: document.pdf uploaded successfully
Actions: [View] [Share]
```

**Failure**:
```
Title: ❌ Upload Failed
Body: document.pdf upload failed: Network error
Actions: [Retry] [View Details]
```

**Progress**:
```
Title: Uploading File
Body: 3.2 MB of 10 MB uploaded
Progress Bar: ███░░░░░░░░░░░░░
```

---

### File Download
**Success**:
```
Title: ✅ Download Complete
Body: document.pdf downloaded successfully
Actions: [Open] [Share]
```

**Failure**:
```
Title: ❌ Download Failed
Body: document.pdf download failed: Connection timeout
Actions: [Retry] [View Details]
```

**Progress**:
```
Title: Downloading File
Body: 7.5 MB of 15 MB downloaded
Progress Bar: ████████░░░░░░░░
```

---

## 🔐 Account Notifications

### Account Created
```
Title: 🎉 Welcome to DocXpress!
Body: Your account has been created successfully
Actions: [Get Started]
```

---

### Password Changed
```
Title: 🔒 Password Updated
Body: Your password has been changed successfully
Actions: [OK]
```

---

### Account Deleted
```
Title: 👋 Account Deleted
Body: Your account and all data have been removed
Actions: [OK]
```

---

### Login from New Device
```
Title: 🔐 New Login Detected
Body: Your account was accessed from a new device
Actions: [View Details] [Secure Account]
```

---

## 💾 Storage Notifications

### Low Storage Warning
```
Title: ⚠️ Low Storage Space
Body: Only 100 MB remaining. Delete old files to free up space
Actions: [Manage Storage] [Dismiss]
```

---

### Storage Full
```
Title: ❌ Storage Full
Body: Cannot save files. Please free up space
Actions: [Manage Storage]
```

---

### Backup Complete
```
Title: ✅ Backup Complete
Body: All files backed up successfully
Actions: [View Backup]
```

---

## 🔄 Sync Notifications

### Sync Complete
```
Title: ✅ Sync Complete
Body: 15 files synced to cloud
Actions: [View Files]
```

---

### Sync Failed
```
Title: ❌ Sync Failed
Body: Unable to sync files: No internet connection
Actions: [Retry] [View Details]
```

---

### Offline Jobs Synced
```
Title: ✅ Offline Jobs Synced
Body: 5 offline jobs uploaded to cloud
Actions: [View Jobs]
```

---

## 📊 Summary Notifications

### Daily Summary
```
Title: 📊 Daily Summary
Body: You completed 25 jobs today. Great work!
Actions: [View Stats]
```

---

### Weekly Summary
```
Title: 📈 Weekly Summary
Body: 150 jobs completed this week. You're on fire!
Actions: [View Stats]
```

---

## 🎯 Special Notifications

### App Update Available
```
Title: 🚀 Update Available
Body: DocXpress v1.1.0 is now available with new features
Actions: [Update Now] [Later]
```

---

### Feature Tip
```
Title: 💡 Did You Know?
Body: You can batch convert multiple files at once
Actions: [Learn More] [Dismiss]
```

---

### Rate App Reminder
```
Title: ⭐ Enjoying DocXpress?
Body: Rate us on the Play Store to help others discover the app
Actions: [Rate Now] [Later] [Never]
```

---

## 📝 Notification Format Rules

### Title Format:
- **Success**: `✅ Job Completed`
- **Failure**: `❌ Job Failed`
- **Progress**: `[Job Type]` (e.g., "Converting PDF")
- **Batch**: `✅ Batch Job Completed` or `❌ Batch Job Failed`

### Body Format:
- **Success**: `[Job Type] completed for [filename]`
- **Failure**: `[Job Type] failed for [filename]: [error message]`
- **Progress**: `[Progress description]` or `[X]% complete`
- **Batch**: `[X] of [Y] jobs completed successfully[, Z failed]`

### Job Type Formatting:
- Input: `compress_image` → Output: `Compress Image`
- Input: `pdf_to_docx` → Output: `Pdf To Docx`
- Input: `document_convert` → Output: `Document Convert`

---

## 🎨 Notification Icons

- ✅ Success
- ❌ Failure
- 📦 Batch
- 🔄 Progress/Sync
- ⚠️ Warning
- 🔒 Security
- 💾 Storage
- 📊 Stats
- 🚀 Update
- 💡 Tip
- ⭐ Rating

---

## 📱 Action Buttons

### Common Actions:
- **[Open]** - Opens the file
- **[Share]** - Shares the file
- **[Retry]** - Retries the failed operation
- **[View Details]** - Shows error details
- **[View All]** - Shows all jobs
- **[Dismiss]** - Dismisses the notification
- **[OK]** - Acknowledges the notification

---

## 🔢 Notification IDs

- **Job notifications**: Job ID hash (unique per job)
- **Progress notifications**: 1000 + job index
- **Batch notifications**: 2000 + batch ID
- **System notifications**: 9000+

---

## ⏱️ Notification Timing

- **Immediate**: Job completion/failure
- **Progressive**: Every 10% for long jobs
- **Delayed**: Summary notifications (daily/weekly)
- **Scheduled**: Reminders and tips

---

**Total Notification Types**: 50+
**Total Messages**: 100+
**Languages Supported**: English (expandable)

---

**Made with ❤️ for DocXpress**
