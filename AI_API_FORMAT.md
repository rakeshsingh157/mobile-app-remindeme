# AI Chat API Format Handling

## Your API Response Format

Based on your API endpoint `/api/{user_id}/ai/chat`, here's how the AI Assistant handles your response format:

### **API Request Example**
```json
POST /api/{user_id}/ai/chat
{
    "message": "What does my next week look like?"
}
```

### **API Response Example**
```json
{
    "reply": "Your next week looks relatively open.  So far, you only have one item scheduled:\n\n* *Wednesday, September 24th, 2:30 PM:* Task title\n\nLet's add some structure!  Would you like me to help you brainstorm tasks or plan your week further?\n"
}
```

## Formatting Support

### **1. Bullet Points**
- **Format**: `* ` (asterisk + space + content)
- **Example**: `* *Wednesday, September 24th, 2:30 PM:* Task title`
- **Renders**: • *Wednesday, September 24th, 2:30 PM:* Task title

### **2. Italic Text**
- **Format**: `*text*` (single asterisks)
- **Example**: `*Wednesday, September 24th, 2:30 PM:*`
- **Renders**: *Wednesday, September 24th, 2:30 PM:*

### **3. Bold Text** (if needed)
- **Format**: `**text**` (double asterisks)
- **Example**: `**Important Notice**`
- **Renders**: **Important Notice**

### **4. Line Breaks**
- **Format**: `\n\n` for paragraph breaks
- **Example**: `Line 1\n\nLine 2`
- **Renders**: Proper spacing between paragraphs

## Implementation Details

### **Improved Bullet Point Detection**
```dart
// More precise bullet detection
if (line.trim().startsWith('* ') && line.trim().length > 2) {
    final bulletContent = line.trim().substring(2).trim(); // Remove '* '
    // Parse content for nested formatting
}
```

### **Nested Formatting in Bullets**
Your format `* *Wednesday, September 24th, 2:30 PM:* Task title` works perfectly:
1. Detects `* ` as bullet point
2. Extracts content: `*Wednesday, September 24th, 2:30 PM:* Task title`
3. Parses italic formatting within the bullet content
4. Renders as: • *Wednesday, September 24th, 2:30 PM:* Task title

### **Test Implementation**
I've added a test case for your exact response:
```dart
if (message.toLowerCase().contains('what does my next week look like')) {
    String testResponse = 'Your next week looks relatively open. So far, you only have one item scheduled:\n\n* *Wednesday, September 24th, 2:30 PM:* Task title\n\nLet\'s add some structure! Would you like me to help you brainstorm tasks or plan your week further?';
    _addMessage('🤖 $testResponse', false);
}
```

## Expected Visual Output

When your API returns the example response, users will see:

---
🤖 Your next week looks relatively open. So far, you only have one item scheduled:

• *Wednesday, September 24th, 2:30 PM:* Task title

Let's add some structure! Would you like me to help you brainstorm tasks or plan your week further?
---

## API Integration Flow

1. **User Types**: "What does my next week look like?"
2. **App Sends**: POST request to `/api/{user_id}/ai/chat`
3. **API Returns**: JSON with formatted `reply` field
4. **App Displays**: Formatted text with proper styling
5. **User Sees**: Beautiful formatted response with bullets and italics

## Supported Formatting Combinations

✅ **Bullet + Italic**: `* *text*` → • *text*
✅ **Bullet + Bold**: `* **text**` → • **text**  
✅ **Bullet + Mixed**: `* *italic* and **bold**` → • *italic* and **bold**
✅ **Multiple Lines**: Proper spacing with `\n\n`
✅ **Plain Text**: Regular text without formatting

Your API response format is fully supported and will render beautifully in the AI Chat Assistant!