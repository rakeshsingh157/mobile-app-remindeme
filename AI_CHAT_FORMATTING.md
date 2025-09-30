# AI Chat Formatting Implementation

## Overview
The AI Assistant screen now supports rich text formatting for chat responses from the backend API. This allows for better presentation of structured information like schedules, task lists, and formatted responses.

## Supported Formatting

### 1. **Bold Text**
- Syntax: `**text**`
- Example: `**Wednesday, September 24th, 2:30 PM:**`
- Renders: Text with bold font weight (FontWeight.w700)

### 2. *Italic Text*
- Syntax: `*text*` (single asterisk, not part of bold)
- Example: `*Task title*`
- Renders: Text with italic style and medium font weight (FontWeight.w600)

### 3. Bullet Points
- Syntax: Lines starting with `* ` (asterisk followed by space)
- Example: `* Wednesday, September 24th, 2:30 PM: Task title`
- Renders: Bullet symbol (•) followed by formatted content

### 4. Line Breaks and Spacing
- Multiple `\n` characters create proper spacing
- Empty lines are preserved for better readability

## API Response Example

```json
{
    "reply": "Your next week looks relatively open. So far, you only have one item scheduled:\n\n* **Wednesday, September 24th, 2:30 PM:** Task title\n\nLet's add some structure! Would you like me to help you brainstorm tasks or plan your week further?"
}
```

## Rendered Output
The above response would render as:

---
Your next week looks relatively open. So far, you only have one item scheduled:

• **Wednesday, September 24th, 2:30 PM:** Task title

Let's add some structure! Would you like me to help you brainstorm tasks or plan your week further?
---

## Implementation Details

### Key Functions
1. `_parseFormattedText(String text)` - Main parsing function that handles the entire text
2. `_parseLineFormatting(String text)` - Handles formatting within individual lines
3. Message bubble now uses `RichText` widget instead of simple `Text`

### Text Styling
- **Bold text**: White color, FontWeight.w700
- *Italic text*: 90% white opacity, FontWeight.w600, FontStyle.italic  
- Regular text: White color, FontWeight.w500
- Bullet points: 80% white opacity for bullet symbol

### Technical Features
- Regex-based parsing for **bold** and *italic* patterns
- Proper handling of nested formatting
- Line-by-line processing for bullet points
- Maintains original spacing and line breaks
- Fallback to simple text if no formatting detected

## Usage in API
The backend should format responses using standard markdown-style syntax:
- Use `**text**` for important information like dates, times, titles
- Use `*text*` for emphasis or secondary information
- Use `* item` for bullet point lists
- Use `\n\n` for paragraph breaks

## Testing
To test the formatting, try asking "What does my next week look like?" in the AI Assistant. The app will show a formatted response demonstrating all the supported text styles.