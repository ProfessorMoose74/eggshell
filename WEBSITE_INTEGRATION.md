# EGGSHELL Website Integration Guide

## Quick Installation - One-Liner Command

Add this to your website for users to copy and run:

### For GitHub Repository:
```bash
curl -fsSL https://raw.githubusercontent.com/YOUR_USERNAME/eggshell/main/web_installer.sh | bash
```

### Alternative with wget:
```bash
wget -qO- https://raw.githubusercontent.com/YOUR_USERNAME/eggshell/main/web_installer.sh | bash
```

## HTML Integration Examples

### 1. Simple Installation Button

```html
<div class="install-section">
    <h2>Install EGGSHELL</h2>
    <p>Run this command in your terminal:</p>
    <div class="code-block">
        <code id="install-cmd">curl -fsSL https://raw.githubusercontent.com/YOUR_USERNAME/eggshell/main/web_installer.sh | bash</code>
        <button onclick="copyToClipboard('install-cmd')">Copy</button>
    </div>
</div>

<script>
function copyToClipboard(elementId) {
    const text = document.getElementById(elementId).textContent;
    navigator.clipboard.writeText(text).then(() => {
        alert('Command copied to clipboard!');
    });
}
</script>
```

### 2. Advanced Installation Widget

```html
<!DOCTYPE html>
<html>
<head>
    <style>
        .installer-widget {
            max-width: 800px;
            margin: 40px auto;
            padding: 30px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            border-radius: 15px;
            box-shadow: 0 10px 40px rgba(0,0,0,0.2);
            color: white;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }
        
        .installer-widget h1 {
            margin-top: 0;
            font-size: 2.5em;
            text-align: center;
        }
        
        .install-methods {
            display: flex;
            gap: 20px;
            margin-top: 30px;
        }
        
        .install-method {
            flex: 1;
            background: rgba(255,255,255,0.1);
            padding: 20px;
            border-radius: 10px;
            backdrop-filter: blur(10px);
        }
        
        .install-method h3 {
            margin-top: 0;
            color: #ffd700;
        }
        
        .command-box {
            background: rgba(0,0,0,0.3);
            padding: 15px;
            border-radius: 5px;
            margin: 10px 0;
            position: relative;
            font-family: 'Courier New', monospace;
        }
        
        .copy-btn {
            position: absolute;
            right: 10px;
            top: 50%;
            transform: translateY(-50%);
            background: #4CAF50;
            border: none;
            color: white;
            padding: 5px 15px;
            border-radius: 4px;
            cursor: pointer;
            transition: background 0.3s;
        }
        
        .copy-btn:hover {
            background: #45a049;
        }
        
        .copy-btn.copied {
            background: #2196F3;
        }
        
        .requirements {
            margin-top: 30px;
            padding: 20px;
            background: rgba(255,255,255,0.1);
            border-radius: 10px;
        }
        
        .req-list {
            list-style: none;
            padding: 0;
        }
        
        .req-list li:before {
            content: "✓ ";
            color: #4CAF50;
            font-weight: bold;
            margin-right: 10px;
        }
        
        .distro-selector {
            margin: 20px 0;
            text-align: center;
        }
        
        .distro-btn {
            background: rgba(255,255,255,0.2);
            border: 2px solid white;
            color: white;
            padding: 10px 20px;
            margin: 5px;
            border-radius: 25px;
            cursor: pointer;
            transition: all 0.3s;
        }
        
        .distro-btn:hover, .distro-btn.active {
            background: white;
            color: #764ba2;
        }
    </style>
</head>
<body>
    <div class="installer-widget">
        <h1>🥚 Install EGGSHELL</h1>
        <p style="text-align: center; font-size: 1.2em;">
            Transform your Linux desktop into a modern, user-friendly environment
        </p>
        
        <div class="distro-selector">
            <button class="distro-btn active" onclick="selectDistro('all')">All Distributions</button>
            <button class="distro-btn" onclick="selectDistro('ubuntu')">Ubuntu</button>
            <button class="distro-btn" onclick="selectDistro('opensuse')">openSUSE</button>
            <button class="distro-btn" onclick="selectDistro('fedora')">Fedora</button>
            <button class="distro-btn" onclick="selectDistro('arch')">Arch</button>
        </div>
        
        <div class="install-methods">
            <div class="install-method">
                <h3>Quick Install</h3>
                <p>One-line installation command:</p>
                <div class="command-box">
                    <code id="quick-install">curl -fsSL https://raw.githubusercontent.com/YOUR_USERNAME/eggshell/main/web_installer.sh | bash</code>
                    <button class="copy-btn" onclick="copyCommand('quick-install', this)">Copy</button>
                </div>
            </div>
            
            <div class="install-method">
                <h3>Manual Install</h3>
                <p>Clone and install step by step:</p>
                <div class="command-box">
                    <code id="manual-install">git clone https://github.com/YOUR_USERNAME/eggshell.git
cd eggshell
./install_eggshell.sh</code>
                    <button class="copy-btn" onclick="copyCommand('manual-install', this)">Copy</button>
                </div>
            </div>
        </div>
        
        <div class="requirements">
            <h3>System Requirements</h3>
            <ul class="req-list">
                <li>Linux Kernel 5.15 or higher</li>
                <li>2GB free disk space</li>
                <li>Active internet connection</li>
                <li>Supported distributions: Ubuntu 22.04+, openSUSE 15.6+, Fedora 38+, Arch Linux</li>
            </ul>
        </div>
    </div>
    
    <script>
        function copyCommand(elementId, button) {
            const text = document.getElementById(elementId).textContent;
            navigator.clipboard.writeText(text).then(() => {
                button.textContent = 'Copied!';
                button.classList.add('copied');
                setTimeout(() => {
                    button.textContent = 'Copy';
                    button.classList.remove('copied');
                }, 2000);
            });
        }
        
        function selectDistro(distro) {
            // Update active button
            document.querySelectorAll('.distro-btn').forEach(btn => {
                btn.classList.remove('active');
            });
            event.target.classList.add('active');
            
            // Update installation command based on distro
            const quickInstallEl = document.getElementById('quick-install');
            if (distro === 'all') {
                quickInstallEl.textContent = 'curl -fsSL https://raw.githubusercontent.com/YOUR_USERNAME/eggshell/main/web_installer.sh | bash';
            } else {
                quickInstallEl.textContent = `curl -fsSL https://raw.githubusercontent.com/YOUR_USERNAME/eggshell/main/web_installer.sh | bash -s -- --distro=${distro}`;
            }
        }
    </script>
</body>
</html>
```

### 3. React Component Example

```jsx
import React, { useState } from 'react';
import { Terminal, Copy, Check, Download } from 'lucide-react';

const EggshellInstaller = () => {
    const [copied, setCopied] = useState(false);
    const installCommand = 'curl -fsSL https://raw.githubusercontent.com/YOUR_USERNAME/eggshell/main/web_installer.sh | bash';
    
    const copyToClipboard = async () => {
        await navigator.clipboard.writeText(installCommand);
        setCopied(true);
        setTimeout(() => setCopied(false), 2000);
    };
    
    return (
        <div className="installer-container">
            <div className="installer-header">
                <Terminal size={48} />
                <h2>Install EGGSHELL Desktop Environment</h2>
            </div>
            
            <div className="install-command">
                <code>{installCommand}</code>
                <button onClick={copyToClipboard} className="copy-button">
                    {copied ? <Check size={20} /> : <Copy size={20} />}
                    {copied ? 'Copied!' : 'Copy'}
                </button>
            </div>
            
            <div className="install-options">
                <a href="https://github.com/YOUR_USERNAME/eggshell" className="option-link">
                    <Download size={20} />
                    View on GitHub
                </a>
                <a href="/docs/installation" className="option-link">
                    Installation Guide
                </a>
            </div>
        </div>
    );
};

export default EggshellInstaller;
```

## WordPress Integration

### Shortcode for WordPress

Add this to your theme's `functions.php`:

```php
function eggshell_installer_shortcode() {
    ob_start();
    ?>
    <div class="eggshell-installer">
        <h3>Install EGGSHELL</h3>
        <p>Copy and run this command in your terminal:</p>
        <div class="command-container">
            <pre id="eggshell-cmd">curl -fsSL https://raw.githubusercontent.com/YOUR_USERNAME/eggshell/main/web_installer.sh | bash</pre>
            <button onclick="copyEggshellCommand()">Copy Command</button>
        </div>
    </div>
    <script>
    function copyEggshellCommand() {
        const cmd = document.getElementById('eggshell-cmd').textContent;
        navigator.clipboard.writeText(cmd).then(function() {
            alert('Installation command copied!');
        });
    }
    </script>
    <style>
    .eggshell-installer {
        background: #f5f5f5;
        padding: 20px;
        border-radius: 8px;
        margin: 20px 0;
    }
    .command-container {
        background: #2d2d2d;
        color: #f0f0f0;
        padding: 15px;
        border-radius: 4px;
        position: relative;
    }
    .command-container pre {
        margin: 0;
        font-family: 'Courier New', monospace;
        white-space: pre-wrap;
        word-wrap: break-word;
    }
    .command-container button {
        position: absolute;
        top: 10px;
        right: 10px;
        background: #4CAF50;
        color: white;
        border: none;
        padding: 8px 16px;
        border-radius: 4px;
        cursor: pointer;
    }
    </style>
    <?php
    return ob_get_clean();
}
add_shortcode('eggshell_installer', 'eggshell_installer_shortcode');
```

Then use `[eggshell_installer]` in any post or page.

## API Endpoints for Installation Status

If you want to track installations, create these endpoints on your server:

```javascript
// Node.js/Express example
app.post('/api/eggshell/install-start', (req, res) => {
    const { distro, kernel, timestamp } = req.body;
    // Log installation start
    console.log(`Installation started: ${distro} (${kernel}) at ${timestamp}`);
    res.json({ status: 'tracked' });
});

app.post('/api/eggshell/install-complete', (req, res) => {
    const { distro, success, timestamp } = req.body;
    // Log installation completion
    console.log(`Installation ${success ? 'completed' : 'failed'}: ${distro} at ${timestamp}`);
    res.json({ status: 'tracked' });
});
```

## CDN Setup

For better performance, consider hosting the installer on a CDN:

1. Upload `web_installer.sh` to your CDN
2. Update the URLs in your website to point to the CDN:
   ```
   https://cdn.your-domain.com/eggshell/web_installer.sh
   ```

## Security Considerations

1. **HTTPS Only**: Always serve the installer over HTTPS
2. **Checksum Verification**: Add SHA256 checksum verification:
   ```bash
   curl -fsSL https://your-site.com/installer.sh | sha256sum -c <(echo "CHECKSUM_HERE  -") && curl -fsSL https://your-site.com/installer.sh | bash
   ```
3. **Version Pinning**: Consider creating versioned installers:
   ```
   https://your-site.com/eggshell/v1.0/installer.sh
   ```

## Customization

Replace the following placeholders in the scripts:
- `YOUR_USERNAME` - Your GitHub username
- `your-website.com` - Your actual website domain
- `your-domain.com` - Your CDN domain if using CDN

## Testing

Before going live, test the installation on:
- [ ] Ubuntu 22.04 / 24.04
- [ ] openSUSE Leap 15.6 / Tumbleweed
- [ ] Fedora 38+
- [ ] Arch Linux
- [ ] Debian 11+

## Support Page Template

Create a support page at `https://your-website.com/eggshell/support` with:
- Installation troubleshooting guide
- FAQ section
- Contact form or support email
- Link to GitHub issues