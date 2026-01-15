# ProLoads AI Chat Widget

A production-ready, embeddable AI chat assistant for truck drivers to query load information through natural language conversations.

![ProLoads Chat Widget](https://img.shields.io/badge/version-1.0.0-blue.svg)
![License](https://img.shields.io/badge/license-MIT-green.svg)

## 🚛 Features

- **Professional UI**: Trucking/logistics themed interface with blue and orange brand colors
- **Mobile-First**: Fully responsive design that works on phones, tablets, and desktop
- **Real-Time Chat**: Typing indicators, auto-scroll, and instant responses
- **Session Persistence**: Conversations saved in localStorage
- **Error Handling**: Automatic retry mechanism with user feedback
- **Quick Actions**: Pre-defined buttons for common queries
- **Easy Integration**: Works with React, React Native, and plain HTML
- **n8n Integration**: Connects to your n8n AI workflow backend
- **Production Ready**: Complete error handling, logging, and configuration options

## 📁 Files Included

1. **proloads-chat-widget.html** - Complete chat widget (HTML + CSS + JavaScript)
2. **PROLOADS_INTEGRATION_GUIDE.md** - Comprehensive integration documentation
3. **README_PROLOADS.md** - This file
4. **example-integration.html** - Example implementation
5. **n8n-workflow-example.json** - Sample n8n workflow

## 🚀 Quick Start

### 1. Update Configuration

Open `proloads-chat-widget.html` and update the webhook URL:

```javascript
const PROLOADS_CONFIG = {
    webhook: {
        url: 'https://YOUR-N8N-INSTANCE/webhook/proloads-ai-assistant',
        // ... other settings
    }
};
```

### 2. Set Driver ID

Inject the driver ID from your app:

```javascript
// After widget loads
window.proloadsChat.setDriverId('DRV-12345');
```

### 3. Embed in Your App

**HTML/JavaScript:**
```html
<script src="proloads-chat-widget.html"></script>
<script>
    window.proloadsChat.setDriverId(currentUser.driverId);
</script>
```

**React:**
```jsx
useEffect(() => {
    if (window.proloadsChat) {
        window.proloadsChat.setDriverId(user.driverId);
    }
}, [user.driverId]);
```

**React Native:**
```jsx
<WebView
    source={{ uri: 'https://your-domain.com/proloads-chat-widget.html' }}
    injectedJavaScript={`window.proloadsChat.setDriverId('${driverId}');`}
/>
```

## 📖 Full Documentation

See **PROLOADS_INTEGRATION_GUIDE.md** for:
- Detailed integration instructions for all platforms
- Complete API reference
- n8n webhook setup guide
- Customization options
- Troubleshooting guide
- Security best practices

## 🎨 Customization

### Change Colors

Edit CSS variables:

```css
:root {
    --primary-blue: #2563eb;
    --accent-orange: #f97316;
}
```

### Modify Quick Actions

Edit the HTML:

```html
<button class="quick-action-btn" data-message="Your custom query">
    🎯 Custom Action
</button>
```

## 🔌 n8n Webhook Setup

### Expected Request

```json
{
    "action": "sendMessage",
    "sessionId": "DRV-12345",
    "chatInput": "Show me my next pickup"
}
```

### Expected Response

Plain text response from your AI:

```
Your next pickup is at ABC Warehouse, 123 Main St, Dallas, TX at 08:00 AM tomorrow.
```

### Sample Workflow

1. Webhook Trigger → 2. Query Supabase → 3. OpenAI Chat → 4. Respond

See `n8n-workflow-example.json` for a complete example workflow you can import.

## 🧪 Testing

1. Open `proloads-chat-widget.html` in a browser
2. Open console (F12) and run:

```javascript
proloadsChat.setDriverId('DRV-TEST-001');
proloadsChat.setWebhookUrl('https://your-n8n.com/webhook/proloads-ai-assistant');
```

3. Send test messages

## 📱 Platform Support

| Platform | Support |
|----------|---------|
| Web (Chrome, Firefox, Safari, Edge) | ✅ Full |
| React | ✅ Full |
| React Native | ✅ Full |
| iOS Native (WebView) | ✅ Full |
| Android Native (WebView) | ✅ Full |
| Electron | ✅ Full |

## 🔒 Security

- Driver ID validated on backend
- HTTPS required for webhooks
- Input sanitization recommended
- Rate limiting on n8n recommended
- Consider adding JWT authentication

## 🐛 Troubleshooting

**Chat not appearing?**
- Check browser console for errors
- Verify HTML file loaded correctly

**Webhook not responding?**
- Test webhook URL with curl
- Check n8n workflow is active
- Verify CORS settings

**Messages not persisting?**
- Check localStorage is enabled
- Verify not in incognito mode

See PROLOADS_INTEGRATION_GUIDE.md for more troubleshooting tips.

## 📊 Browser Support

- Chrome 90+
- Firefox 88+
- Safari 14+
- Edge 90+
- iOS Safari 14+
- Chrome Android 90+

## 📄 License

MIT License - Free to use and modify for ProLoads application.

## 🤝 Support

For questions or issues:
- Email: support@proloads.com
- Documentation: Full integration guide included
- Example: See `example-integration.html`

## 🎯 Roadmap

- [ ] Voice input support
- [ ] File attachment support
- [ ] Push notifications
- [ ] Multi-language support
- [ ] Dark mode
- [ ] Chat export functionality
- [ ] Admin dashboard
- [ ] Analytics integration

## 👏 Credits

Built for ProLoads truck drivers with ❤️

---

**Ready to deploy!** Just update the webhook URL and start chatting. 🚀
