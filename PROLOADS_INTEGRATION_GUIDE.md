# ProLoads Chat Widget - Integration Guide

## Overview

The ProLoads Chat Widget is a production-ready, embeddable AI chat assistant designed for truck drivers to query their load information through natural language conversations.

**Features:**
- 🎨 Professional trucking/logistics themed UI
- 📱 Fully responsive (mobile-first design)
- 💾 Session persistence with localStorage
- ⚡ Real-time typing indicators
- 🔄 Automatic retry on errors
- 📋 Copy message to clipboard
- 🚀 Quick action buttons
- ⚙️ Highly configurable
- 🔌 Easy integration with React, React Native, and plain HTML

---

## Quick Start

### 1. Basic HTML Integration

Simply include the `proloads-chat-widget.html` file in your project:

```html
<!DOCTYPE html>
<html>
<head>
    <title>My App</title>
</head>
<body>
    <!-- Your app content -->

    <!-- Include the chat widget -->
    <iframe src="proloads-chat-widget.html" style="border: none; position: fixed; bottom: 0; right: 0; width: 100%; height: 100%; pointer-events: none;"></iframe>
</body>
</html>
```

Or embed it directly in your HTML page by copying the entire content.

---

## Configuration

### 1. Update Webhook URL

Open `proloads-chat-widget.html` and locate the `PROLOADS_CONFIG` object:

```javascript
const PROLOADS_CONFIG = {
    webhook: {
        url: 'https://[YOUR-N8N-INSTANCE]/webhook/proloads-ai-assistant',
        method: 'POST',
        timeout: 30000,
    },
    // ... other config
};
```

Replace `[YOUR-N8N-INSTANCE]` with your actual n8n instance URL.

### 2. Set Driver ID

The driver ID should be injected from your parent application. See integration examples below.

### 3. Customize Theme Colors

Update CSS variables in the `:root` section:

```css
:root {
    --primary-blue: #2563eb;
    --accent-orange: #f97316;
    /* ... other colors */
}
```

---

## Integration Methods

### Method 1: React Integration

#### Option A: Direct Embed

```jsx
import { useEffect } from 'react';

function App() {
    const user = { driverId: 'DRV-12345' }; // From your auth system

    useEffect(() => {
        // Wait for widget to load
        const interval = setInterval(() => {
            if (window.proloadsChat) {
                window.proloadsChat.setDriverId(user.driverId);
                window.proloadsChat.setWebhookUrl(process.env.REACT_APP_N8N_WEBHOOK_URL);
                clearInterval(interval);
            }
        }, 100);

        return () => clearInterval(interval);
    }, [user.driverId]);

    return (
        <div className="App">
            {/* Your app content */}
        </div>
    );
}
```

#### Option B: As a Component

Create `ChatWidget.jsx`:

```jsx
import { useEffect } from 'react';

export default function ChatWidget({ driverId, webhookUrl }) {
    useEffect(() => {
        // Load the widget script
        const script = document.createElement('script');
        script.src = '/proloads-chat-widget.html';
        document.body.appendChild(script);

        script.onload = () => {
            if (window.proloadsChat) {
                window.proloadsChat.setDriverId(driverId);
                window.proloadsChat.setWebhookUrl(webhookUrl);
            }
        };

        return () => {
            document.body.removeChild(script);
        };
    }, [driverId, webhookUrl]);

    return null; // Widget renders itself
}

// Usage:
<ChatWidget
    driverId={currentUser.driverId}
    webhookUrl={process.env.REACT_APP_N8N_WEBHOOK_URL}
/>
```

---

### Method 2: React Native Integration

#### Using WebView

```jsx
import React, { useRef } from 'react';
import { WebView } from 'react-native-webview';

export default function ProLoadsChatScreen({ route }) {
    const { driverId } = route.params;
    const webViewRef = useRef(null);

    const injectedJavaScript = `
        (function() {
            // Wait for widget to be ready
            const checkWidget = setInterval(() => {
                if (window.proloadsChat) {
                    window.proloadsChat.setDriverId('${driverId}');
                    window.proloadsChat.setWebhookUrl('${process.env.N8N_WEBHOOK_URL}');
                    clearInterval(checkWidget);
                }
            }, 100);
        })();
        true; // Required for iOS
    `;

    return (
        <WebView
            ref={webViewRef}
            source={{ uri: 'https://your-domain.com/proloads-chat-widget.html' }}
            // OR for local file:
            // source={{ uri: 'file:///android_asset/proloads-chat-widget.html' }}
            injectedJavaScript={injectedJavaScript}
            javaScriptEnabled={true}
            domStorageEnabled={true}
            style={{ flex: 1 }}
            onMessage={(event) => {
                // Handle messages from widget if needed
                console.log('Message from widget:', event.nativeEvent.data);
            }}
        />
    );
}
```

#### Bundling HTML File

1. Place `proloads-chat-widget.html` in your assets folder
2. For Android: `android/app/src/main/assets/`
3. For iOS: Add to Xcode project

---

### Method 3: Plain HTML/JavaScript

#### Embed Directly

```html
<!DOCTYPE html>
<html>
<head>
    <title>ProLoads Dashboard</title>
</head>
<body>
    <h1>My Dashboard</h1>

    <!-- Copy entire content of proloads-chat-widget.html here -->

    <script>
        // Configure after widget loads
        document.addEventListener('DOMContentLoaded', () => {
            if (window.proloadsChat) {
                // Get driver ID from your auth system
                const driverId = localStorage.getItem('driver_id');
                window.proloadsChat.setDriverId(driverId);
            }
        });
    </script>
</body>
</html>
```

#### Load as External File

```html
<!DOCTYPE html>
<html>
<head>
    <title>ProLoads Dashboard</title>
</head>
<body>
    <h1>My Dashboard</h1>

    <iframe
        src="proloads-chat-widget.html"
        id="chat-widget-frame"
        style="
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            border: none;
            pointer-events: none;
            z-index: 999999;
        "
        allow="clipboard-write"
    ></iframe>

    <script>
        const frame = document.getElementById('chat-widget-frame');

        frame.onload = () => {
            // Access widget through iframe
            const widget = frame.contentWindow.proloadsChat;

            if (widget) {
                widget.setDriverId('DRV-12345');
                widget.setWebhookUrl('https://your-n8n.com/webhook/proloads-ai-assistant');
            }
        };
    </script>
</body>
</html>
```

---

### Method 4: iOS Native (WKWebView)

```swift
import UIKit
import WebKit

class ChatViewController: UIViewController, WKScriptMessageHandler {
    var webView: WKWebView!
    var driverId: String

    init(driverId: String) {
        self.driverId = driverId
        super.init(nibName: nil, bundle: nil)
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        // Configure WebView
        let config = WKWebViewConfiguration()
        config.preferences.javaScriptEnabled = true

        webView = WKWebView(frame: view.bounds, configuration: config)
        view.addSubview(webView)

        // Load widget
        if let url = Bundle.main.url(forResource: "proloads-chat-widget", withExtension: "html") {
            webView.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
        }

        // Inject configuration after load
        webView.evaluateJavaScript("""
            if (window.proloadsChat) {
                window.proloadsChat.setDriverId('\(driverId)');
                window.proloadsChat.setWebhookUrl('https://your-n8n.com/webhook/proloads-ai-assistant');
            }
        """)
    }
}
```

---

### Method 5: Android Native (WebView)

```kotlin
import android.webkit.WebView
import android.webkit.WebViewClient
import android.os.Bundle
import androidx.appcompat.app.AppCompatActivity

class ChatActivity : AppCompatActivity() {
    private lateinit var webView: WebView
    private var driverId: String = ""

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        driverId = intent.getStringExtra("DRIVER_ID") ?: "DRV-00000"

        webView = WebView(this)
        webView.settings.javaScriptEnabled = true
        webView.settings.domStorageEnabled = true

        webView.webViewClient = object : WebViewClient() {
            override fun onPageFinished(view: WebView?, url: String?) {
                super.onPageFinished(view, url)

                // Inject configuration
                webView.evaluateJavascript("""
                    if (window.proloadsChat) {
                        window.proloadsChat.setDriverId('$driverId');
                        window.proloadsChat.setWebhookUrl('https://your-n8n.com/webhook/proloads-ai-assistant');
                    }
                """, null)
            }
        }

        // Load from assets
        webView.loadUrl("file:///android_asset/proloads-chat-widget.html")

        setContentView(webView)
    }
}
```

---

## API Reference

### Configuration Object

```javascript
const PROLOADS_CONFIG = {
    webhook: {
        url: string,          // n8n webhook URL
        method: 'POST',       // HTTP method
        timeout: number,      // Request timeout in ms
    },
    driverId: string,         // Driver ID (DRV-XXXXX format)
    ui: {
        enableSound: boolean,           // Enable sound notifications
        enableNotifications: boolean,   // Enable browser notifications
        autoScroll: boolean,            // Auto-scroll to new messages
        showTimestamps: boolean,        // Show message timestamps
        maxRetries: number,             // Max retry attempts on error
    },
    debug: boolean,           // Enable console logging
    storageKeys: {
        messages: string,     // localStorage key for messages
        sessionId: string,    // localStorage key for session
        settings: string,     // localStorage key for settings
    }
};
```

### Public Methods

#### `setDriverId(driverId: string)`
Updates the driver ID used for webhook requests.

```javascript
window.proloadsChat.setDriverId('DRV-12345');
```

#### `setWebhookUrl(url: string)`
Updates the n8n webhook URL.

```javascript
window.proloadsChat.setWebhookUrl('https://new-url.com/webhook/proloads');
```

#### `open()`
Programmatically opens the chat window.

```javascript
window.proloadsChat.open();
```

#### `close()`
Programmatically closes the chat window.

```javascript
window.proloadsChat.close();
```

#### `copyToClipboard(text: string)`
Copies text to clipboard (used internally, but available publicly).

```javascript
window.proloadsChat.copyToClipboard('Some text');
```

---

## n8n Webhook Setup

### Webhook Endpoint

Create a webhook in n8n with the following configuration:

**Webhook Node Configuration:**
- **Webhook ID**: `proloads-ai-assistant`
- **HTTP Method**: `POST`
- **Response Mode**: Respond on Receive
- **Response Data**: Last Node

### Expected Request Payload

```json
{
    "action": "sendMessage",
    "sessionId": "DRV-12345",
    "chatInput": "Show me my next pickup"
}
```

### Expected Response Format

The webhook should return plain text (the AI response):

```
Your next pickup is scheduled for 08:00 AM tomorrow at ABC Warehouse, 123 Main St, Dallas, TX. Load #12345.
```

### Example n8n Workflow

```
1. Webhook Trigger (receives chat input)
   ↓
2. Set Node (extract sessionId/chatInput)
   ↓
3. Supabase Node (query driver loads by sessionId)
   ↓
4. OpenAI Node (generate response with context)
   ↓
5. Respond to Webhook (return text response)
```

### Sample OpenAI Prompt

```
You are an AI assistant for ProLoads, a trucking dispatch application.

Driver ID: {{$json.sessionId}}
Question: {{$json.chatInput}}

Available Load Data:
{{$json.loads}}

Provide helpful, concise answers about the driver's loads, pickups, deliveries, broker contacts, and status.
```

---

## Customization

### Change Colors

Edit CSS variables in `proloads-chat-widget.html`:

```css
:root {
    --primary-blue: #2563eb;      /* Change to your brand color */
    --accent-orange: #f97316;     /* Change to your accent color */
    --dark-bg: #1e293b;
    --light-bg: #f8fafc;
}
```

### Change Icons

Replace emoji icons with your own:

```javascript
// Chat button icon
chatButton.textContent = '💬'; // Change emoji

// Or use SVG:
chatButton.innerHTML = '<svg>...</svg>';
```

### Modify Quick Actions

Edit the quick actions buttons:

```html
<div class="quick-actions">
    <button class="quick-action-btn" data-message="Your custom message">
        🎯 Custom Action
    </button>
</div>
```

### Add Custom Styling

Add your own CSS at the end of the `<style>` section:

```css
/* Custom styles */
.chat-header {
    background: linear-gradient(135deg, #your-color-1, #your-color-2);
}

.message.user .message-bubble {
    background: #your-custom-color;
}
```

---

## Testing

### Test Locally

1. Open `proloads-chat-widget.html` in a browser
2. Open browser console (F12)
3. Update configuration:

```javascript
proloadsChat.setDriverId('DRV-TEST-001');
proloadsChat.setWebhookUrl('https://your-n8n-test-instance.com/webhook/proloads-ai-assistant');
```

4. Send test messages and verify webhook is called

### Test n8n Webhook

Use curl to test your webhook:

```bash
curl -X POST https://your-n8n.com/webhook/proloads-ai-assistant \
  -H "Content-Type: application/json" \
  -d '{
    "action": "sendMessage",
    "sessionId": "DRV-12345",
    "chatInput": "Show me my loads"
  }'
```

### Debug Mode

Enable debug logging:

```javascript
PROLOADS_CONFIG.debug = true;
```

This will log all operations to the browser console.

---

## Production Checklist

- [ ] Update webhook URL to production n8n instance
- [ ] Set `debug: false` in config
- [ ] Test on multiple devices (iOS, Android, Desktop)
- [ ] Test error handling (disconnect internet, invalid responses)
- [ ] Verify localStorage persistence works
- [ ] Test with real driver IDs and load data
- [ ] Verify mobile responsiveness
- [ ] Test quick action buttons
- [ ] Verify copy to clipboard works
- [ ] Test retry mechanism on errors
- [ ] Minify HTML/CSS/JS (optional, for performance)
- [ ] Set up error monitoring (Sentry, LogRocket, etc.)
- [ ] Add analytics tracking (optional)

---

## Troubleshooting

### Issue: Chat not appearing

**Solution:**
- Check browser console for JavaScript errors
- Verify the HTML file loaded correctly
- Check z-index conflicts with parent app

### Issue: Webhook not responding

**Solution:**
- Verify n8n webhook URL is correct
- Check network tab in browser dev tools
- Test webhook directly with curl
- Check CORS settings on n8n

### Issue: Driver ID not set

**Solution:**
- Ensure `setDriverId()` is called after widget loads
- Add delay or check for `window.proloadsChat` availability

### Issue: Messages not persisting

**Solution:**
- Check browser localStorage is enabled
- Verify localStorage quota not exceeded
- Check for private/incognito mode

### Issue: Styling conflicts

**Solution:**
- Widget uses high z-index (999999)
- All styles are scoped to widget elements
- Use iframe if conflicts persist

---

## Security Considerations

1. **Driver ID Validation**: Validate driver IDs on the backend (n8n workflow)
2. **Rate Limiting**: Implement rate limiting in n8n to prevent abuse
3. **Input Sanitization**: Sanitize user input in n8n before processing
4. **HTTPS Only**: Always use HTTPS for webhook URLs
5. **Authentication**: Consider adding JWT or API key to webhook requests

Example with API key:

```javascript
async callWebhook(message) {
    const response = await fetch(this.config.webhook.url, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json',
            'Authorization': `Bearer ${YOUR_API_KEY}`, // Add auth
        },
        body: JSON.stringify({
            action: 'sendMessage',
            sessionId: this.config.driverId,
            chatInput: message
        })
    });
}
```

---

## Performance Optimization

1. **Lazy Loading**: Load widget only when needed
2. **Message Limit**: Limit stored messages to prevent localStorage overflow
3. **Debouncing**: Debounce input to prevent excessive typing events
4. **Image Optimization**: Use SVG icons instead of emojis for better performance
5. **Minification**: Minify HTML/CSS/JS for production

---

## Browser Support

- ✅ Chrome 90+
- ✅ Firefox 88+
- ✅ Safari 14+
- ✅ Edge 90+
- ✅ iOS Safari 14+
- ✅ Chrome Android 90+

---

## License

This chat widget is provided as-is for use in the ProLoads application.

---

## Support

For issues or questions:
- Email: support@proloads.com
- GitHub: https://github.com/your-repo/proloads-chat
- Documentation: https://docs.proloads.com/chat-widget

---

## Changelog

### v1.0.0 (2026-01-15)
- Initial release
- Complete chat interface with typing indicators
- n8n webhook integration
- Session persistence with localStorage
- Mobile-responsive design
- Quick action buttons
- Error handling and retry mechanism
- Copy to clipboard functionality
- Professional trucking theme

---

**Built with ❤️ for ProLoads truck drivers**
