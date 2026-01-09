/**
 * Claude Voice Interface Server (v7 - HTTP Polling)
 *
 * Uses HTTP endpoints for reliable iOS communication:
 * - POST /api/session - Start a new session
 * - POST /api/message - Send a message to Claude
 * - GET /api/status/:sessionId - Poll for response
 */

const express = require('express');
const http = require('http');
const { spawn, exec } = require('child_process');
const path = require('path');
const crypto = require('crypto');

const app = express();
const server = http.createServer(app);

const PORT = process.env.PORT || 3000;

// Parse JSON bodies
app.use(express.json());

// Serve static files (the web interface)
app.use(express.static(path.join(__dirname, 'public')));

// Global storage for sessions
const sessions = new Map();
// sessionId -> {
//   isFirstMessage: boolean,
//   isProcessing: boolean,
//   pendingResponse: { type: 'response'|'error', content: string } | null,
//   lastActivity: number
// }

// Generate a UUID for session persistence
function generateSessionId() {
    return crypto.randomUUID();
}

// Start a new session
app.post('/api/session', (req, res) => {
    const sessionId = generateSessionId();

    sessions.set(sessionId, {
        isFirstMessage: true,
        isProcessing: false,
        pendingResponse: null,
        lastActivity: Date.now()
    });

    console.log(`[API] New session created: ${sessionId}`);

    res.json({
        success: true,
        sessionId: sessionId,
        message: 'Session started - ready for messages!'
    });
});

// Send a message to Claude
app.post('/api/message', (req, res) => {
    const { sessionId, content } = req.body;

    if (!sessionId || !sessions.has(sessionId)) {
        return res.status(400).json({
            success: false,
            error: 'Invalid or expired session. Please start a new session.'
        });
    }

    if (!content || !content.trim()) {
        return res.status(400).json({
            success: false,
            error: 'Message content is required.'
        });
    }

    const session = sessions.get(sessionId);

    if (session.isProcessing) {
        return res.status(409).json({
            success: false,
            error: 'Please wait for the current response to complete.'
        });
    }

    // Mark as processing
    session.isProcessing = true;
    session.pendingResponse = null;
    session.lastActivity = Date.now();

    console.log(`[API] Message received for session ${sessionId}: ${content.substring(0, 50)}...`);

    // Respond immediately that we've received the message
    res.json({
        success: true,
        status: 'processing',
        message: 'Message received, processing...'
    });

    // Process with Claude asynchronously
    processWithClaude(sessionId, content.trim());
});

// Poll for response status
app.get('/api/status/:sessionId', (req, res) => {
    const { sessionId } = req.params;

    if (!sessionId || !sessions.has(sessionId)) {
        return res.status(400).json({
            success: false,
            error: 'Invalid or expired session.'
        });
    }

    const session = sessions.get(sessionId);
    session.lastActivity = Date.now();

    if (session.isProcessing) {
        return res.json({
            success: true,
            status: 'processing'
        });
    }

    if (session.pendingResponse) {
        const response = session.pendingResponse;
        session.pendingResponse = null; // Clear after delivery

        return res.json({
            success: true,
            status: 'complete',
            type: response.type,
            content: response.content
        });
    }

    // No response pending, not processing
    res.json({
        success: true,
        status: 'ready'
    });
});

// End a session
app.post('/api/session/end', (req, res) => {
    const { sessionId } = req.body;

    if (sessionId && sessions.has(sessionId)) {
        sessions.delete(sessionId);
        console.log(`[API] Session ended: ${sessionId}`);
    }

    res.json({
        success: true,
        message: 'Session ended'
    });
});

// Process message with Claude
function processWithClaude(sessionId, message) {
    const session = sessions.get(sessionId);
    if (!session) return;

    // Escape the message for shell (replace double quotes with escaped quotes)
    const escapedMessage = message.replace(/"/g, '\\"');

    // Build full command string for shell execution
    let command;

    if (session.isFirstMessage) {
        // First message: create new session with --session-id
        command = `claude -p --session-id ${sessionId} --dangerously-skip-permissions "${escapedMessage}"`;
    } else {
        // Subsequent messages: resume session with --resume
        command = `claude -p --resume ${sessionId} --dangerously-skip-permissions "${escapedMessage}"`;
    }

    console.log(`[Claude] Running: ${command.replace(escapedMessage, '<message>')}`);

    let outputBuffer = '';
    let errorBuffer = '';

    // Use spawn with shell and explicitly ignore stdin to prevent hanging
    const claudeProcess = spawn(command, [], {
        cwd: process.env.USERPROFILE || process.env.HOME || process.cwd(),
        env: { ...process.env, FORCE_COLOR: '0' },
        shell: true,
        windowsHide: true,
        stdio: ['ignore', 'pipe', 'pipe'] // Close stdin, pipe stdout/stderr
    });

    console.log(`[Claude] Process spawned with PID: ${claudeProcess.pid}`);

    claudeProcess.stdout.on('data', (data) => {
        const text = data.toString();
        console.log(`[Claude] stdout chunk: ${text.substring(0, 100)}`);
        outputBuffer += text;
    });

    claudeProcess.stderr.on('data', (data) => {
        const text = data.toString();
        console.log(`[Claude] stderr: ${text.substring(0, 100)}`);
        errorBuffer += text;
    });

    claudeProcess.on('close', (code) => {
        console.log(`[Claude] Process exited with code ${code}`);

        const session = sessions.get(sessionId);
        if (!session) return;

        session.isProcessing = false;
        session.isFirstMessage = false;

        if (code === 0 && outputBuffer.trim()) {
            session.pendingResponse = {
                type: 'response',
                content: outputBuffer.trim()
            };
            console.log(`[Claude] Response stored for session ${sessionId}`);
        } else if (errorBuffer.trim()) {
            session.pendingResponse = {
                type: 'error',
                content: errorBuffer.trim()
            };
        } else {
            session.pendingResponse = {
                type: 'error',
                content: 'No response received from Claude.'
            };
        }
    });

    claudeProcess.on('error', (err) => {
        console.error(`[Claude] Process error:`, err);

        const session = sessions.get(sessionId);
        if (session) {
            session.isProcessing = false;
            session.pendingResponse = {
                type: 'error',
                content: `Failed to run Claude: ${err.message}`
            };
        }
    });
}

// Health check endpoint
app.get('/health', (req, res) => {
    res.json({
        status: 'ok',
        activeSessions: sessions.size,
        uptime: process.uptime()
    });
});

// Clean up old sessions every 5 minutes
setInterval(() => {
    const now = Date.now();
    const timeout = 30 * 60 * 1000; // 30 minutes

    sessions.forEach((session, sessionId) => {
        if ((now - session.lastActivity) > timeout) {
            sessions.delete(sessionId);
            console.log(`[Cleanup] Removed stale session: ${sessionId}`);
        }
    });
}, 5 * 60 * 1000);

// Start server
server.listen(PORT, '0.0.0.0', () => {
    console.log('');
    console.log('╔═══════════════════════════════════════════════════════════════╗');
    console.log('║     Claude Voice Interface Server (v7 - HTTP Polling)         ║');
    console.log('╠═══════════════════════════════════════════════════════════════╣');
    console.log(`║  Local:     http://localhost:${PORT}                             ║`);
    console.log('║  Network:   http://<your-tailscale-ip>:' + PORT + '               ║');
    console.log('╠═══════════════════════════════════════════════════════════════╣');
    console.log('║  HTTP polling for reliable iOS support!                       ║');
    console.log('╚═══════════════════════════════════════════════════════════════╝');
    console.log('');
});

// Graceful shutdown
process.on('SIGINT', () => {
    console.log('\nShutting down...');
    server.close(() => {
        console.log('Server closed');
        process.exit(0);
    });
});
