# Profile Photo Change Implementation

This document explains how the profile photo change functionality has been implemented in the RemindMe app.

## API Endpoint Used

```
POST https://backend-python-jdcw.onrender.com/api/{user_id}/profile/photo
Content-Type: application/json

Body:
{
  "photo_url": "https://..."
}

Response:
{
  "message": "Profile photo updated successfully"
}
```

## Implementation Details

### 1. UserData Class (`lib/user_data.dart`)

Added a new method `updateProfilePhoto(String photoUrl)` that:
- Sends a POST request to the profile photo API endpoint
- Updates the local avatar data on success
- Returns a boolean indicating success/failure

### 2. ProfileScreen Class (`lib/profile_screen.dart`)

Enhanced the existing profile picture functionality:

#### Modified `_pickImage()` method:
- Shows a loading dialog during upload
- Calls the upload functionality
- Updates the UI on success/failure
- Refreshes profile data to get the updated avatar

#### Added `_uploadImageToServer()` method:
- Handles the image upload process
- Calls the backend upload service
- Updates the profile photo via API

#### Enhanced `_removeProfilePicture()` method:
- Shows loading dialog
- Calls API to remove photo (sends empty photo_url)
- Updates UI based on response

#### Added `_uploadToBackend()` method:
- Contains the actual image upload logic
- Has a flag to switch between development and production modes
- Currently uses placeholder URLs for development
- Ready for real multipart upload implementation

## Configuration

### Development Mode (Current)
- Set `useRealUpload = false` in `_uploadToBackend()` method
- Uses placeholder URLs from picsum.photos
- Simulates 2-second upload delay

### Production Mode
- Set `useRealUpload = true` in `_uploadToBackend()` method
- Requires implementing an image upload endpoint on your backend
- Uses real multipart file upload

## Backend Requirements

To enable real image uploads, your backend needs:

1. An image upload endpoint (e.g., `/api/upload/image`)
2. Handle multipart/form-data requests
3. Return JSON response with image URL:
   ```json
   {
     "success": true,
     "image_url": "https://your-cdn.com/uploads/image123.jpg"
   }
   ```

## Usage Flow

1. User taps profile picture
2. Modal appears with Camera/Gallery/Remove options
3. User selects image source
4. Image picker opens
5. After selection, upload process starts:
   - Loading dialog shows
   - Image uploads to server (or uses placeholder)
   - Profile photo API is called with the image URL
   - UI updates with success/error message
   - Profile data refreshes to show new avatar

## Error Handling

- Image picker errors
- Upload failures
- API call failures
- Network connectivity issues

All errors show user-friendly snackbar messages.

## Dependencies

- `http`: For API calls and multipart uploads
- `image_picker`: For selecting images from camera/gallery
- `shared_preferences`: For storing user data locally

## Future Enhancements

1. Image compression before upload
2. Multiple image format support
3. Crop functionality
4. Upload progress indicator
5. Integration with cloud storage services (Cloudinary, Firebase Storage, etc.)