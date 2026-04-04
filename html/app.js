const alertsRoot = document.getElementById('alerts');
let uiConfig = {
  maxAlerts: 5,
  alertLifetimeMs: 7000,
  soundEnabled: true,
  position: 'top-right'
};
let audioCtx = null;
const activeAlertsByReplaceKey = new Map();

function safeText(value) {
  return String(value == null ? '' : value)
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#39;');
}

function severityClass(value) {
  const sev = String(value || 'LOW').toLowerCase();
  if (sev === 'critical') return 'critical';
  if (sev === 'medium') return 'medium';
  return 'low';
}

function sanitizeTheme(value) {
  const normalized = String(value || 'generic')
    .toLowerCase()
    .replace(/[^a-z-]/g, '')
    .replace(/-+/g, '-')
    .replace(/^-|-$/g, '');
  return normalized || 'generic';
}

function getAudioContext() {
  if (audioCtx) return audioCtx;
  const Ctx = window.AudioContext || window.webkitAudioContext;
  if (!Ctx) return null;
  audioCtx = new Ctx();
  return audioCtx;
}

function playTone(ctx, freq, startAt, duration, gainValue) {
  const osc = ctx.createOscillator();
  const gain = ctx.createGain();

  osc.type = 'triangle';
  osc.frequency.setValueAtTime(freq, startAt);
  gain.gain.setValueAtTime(0.0001, startAt);
  gain.gain.exponentialRampToValueAtTime(gainValue, startAt + 0.01);
  gain.gain.exponentialRampToValueAtTime(0.0001, startAt + duration);

  osc.connect(gain);
  gain.connect(ctx.destination);

  osc.start(startAt);
  osc.stop(startAt + duration + 0.02);
}

function playThemedChime(severity) {
  if (!uiConfig.soundEnabled) return;

  const ctx = getAudioContext();
  if (!ctx) return;

  const sev = String(severity || 'LOW').toLowerCase();
  const now = ctx.currentTime + 0.01;

  if (sev === 'critical') {
    playTone(ctx, 220, now, 0.12, 0.08);
    playTone(ctx, 196, now + 0.11, 0.12, 0.08);
    playTone(ctx, 174, now + 0.22, 0.16, 0.08);
    return;
  }

  if (sev === 'medium') {
    playTone(ctx, 392, now, 0.09, 0.065);
    playTone(ctx, 523, now + 0.1, 0.14, 0.065);
    return;
  }

  playTone(ctx, 523, now, 0.08, 0.05);
  playTone(ctx, 659, now + 0.09, 0.12, 0.05);
}

function applyLayout() {
  if (!alertsRoot) return;

  alertsRoot.style.top = '';
  alertsRoot.style.right = '';
  alertsRoot.style.bottom = '';
  alertsRoot.style.left = '';
  alertsRoot.style.alignItems = '';

  switch (String(uiConfig.position || 'top-right').toLowerCase()) {
    case 'top-left':
      alertsRoot.style.top = '3.2vh';
      alertsRoot.style.left = '1.2vw';
      break;
    case 'bottom-right':
      alertsRoot.style.bottom = '3.2vh';
      alertsRoot.style.right = '1.2vw';
      break;
    case 'bottom-left':
      alertsRoot.style.bottom = '3.2vh';
      alertsRoot.style.left = '1.2vw';
      break;
    default:
      alertsRoot.style.top = '3.2vh';
      alertsRoot.style.right = '1.2vw';
      break;
  }
}

function normalizeMetric(metric) {
  if (!metric || typeof metric !== 'object') return null;
  const label = safeText(metric.label || 'Info');
  const value = safeText(metric.value == null ? '' : metric.value);
  if (!value) return null;
  return { label, value };
}

function buildMetricsHtml(payload) {
  let metrics = [];
  if (Array.isArray(payload.metrics)) {
    metrics = payload.metrics.map(normalizeMetric).filter(Boolean);
  }

  if (!metrics.length) {
    return '';
  }

  const items = metrics.map((metric) => `
    <div class="metric">
      <span class="metric-label">${metric.label}</span>
      <span class="metric-value">${metric.value}</span>
    </div>
  `).join('');

  return `<div class="alert-metrics">${items}</div>`;
}

function applyConfig(configPayload) {
  if (!configPayload || typeof configPayload !== 'object') return;

  if (Number.isFinite(Number(configPayload.maxAlerts))) {
    uiConfig.maxAlerts = Math.max(1, Math.min(10, Number(configPayload.maxAlerts)));
  }
  if (Number.isFinite(Number(configPayload.alertLifetimeMs))) {
    uiConfig.alertLifetimeMs = Math.max(1000, Math.min(30000, Number(configPayload.alertLifetimeMs)));
  }
  if (typeof configPayload.soundEnabled === 'boolean') {
    uiConfig.soundEnabled = configPayload.soundEnabled;
  }
  if (typeof configPayload.position === 'string' && configPayload.position.trim() !== '') {
    uiConfig.position = configPayload.position;
  }

  applyLayout();
}

function sanitizeMs(value, minValue, maxValue, fallback) {
  if (!Number.isFinite(Number(value))) return fallback;
  return Math.max(minValue, Math.min(maxValue, Number(value)));
}

function pushAlert(payload) {
  if (!alertsRoot || !payload) return;

  const sevClass = severityClass(payload.severity);
  const theme = sanitizeTheme(payload.theme);
  const timestamp = safeText(payload.timestamp || '');
  const tag = safeText(payload.tag || 'Notification');
  const mainText = safeText(payload.mainText || 'New notification');
  const subText = safeText(payload.subText || '');
  const metricsHtml = buildMetricsHtml(payload);
  const delayMs = sanitizeMs(payload.delayMs, 0, 8000, 0);
  const fadeInMs = sanitizeMs(payload.fadeInMs, 80, 4000, 260);
  const fadeOutMs = sanitizeMs(payload.fadeOutMs, 80, 4000, 220);
  const lifetimeMs = sanitizeMs(payload.lifetimeMs, 1000, 60000, uiConfig.alertLifetimeMs);
  const pulseEnabled = payload.pulseEnabled === true;
  const pulseIntervalMs = sanitizeMs(payload.pulseIntervalMs, 0, 5000, 0);
  const pulseDurationMs = sanitizeMs(payload.pulseDurationMs, 80, 2000, 180);
  const replaceKey = typeof payload.replaceKey === 'string' ? payload.replaceKey.trim() : '';

  window.setTimeout(() => playThemedChime(payload.severity), delayMs);

  const card = document.createElement('div');
  card.className = `alert-card theme-${theme}`;
  if (replaceKey) {
    card.dataset.replaceKey = replaceKey;
  }
  card.style.setProperty('--alert-delay-ms', `${delayMs}ms`);
  card.style.setProperty('--alert-in-ms', `${fadeInMs}ms`);
  card.style.setProperty('--alert-out-ms', `${fadeOutMs}ms`);
  card.style.setProperty('--alert-pulse-ms', `${pulseDurationMs}ms`);
  card.innerHTML = `
    <div class="alert-accent ${sevClass}"></div>
    <div class="alert-content">
      <div class="alert-top">
        <span class="alert-tag">${tag}</span>
        <span class="alert-time">${timestamp}</span>
      </div>
      <div class="alert-main">${mainText}</div>
      <div class="alert-sub">${subText}</div>
      ${metricsHtml}
    </div>
  `;

  const accentEl = card.querySelector('.alert-accent');
  let pulseTimer = null;

  const triggerPulse = () => {
    if (!accentEl) return;
    accentEl.classList.remove('pulse-beat');
    void accentEl.offsetWidth;
    accentEl.classList.add('pulse-beat');
  };

  if (replaceKey && activeAlertsByReplaceKey.has(replaceKey)) {
    const existing = activeAlertsByReplaceKey.get(replaceKey);
    if (existing && existing.isConnected) {
      existing.remove();
    }
    activeAlertsByReplaceKey.delete(replaceKey);
  }

  alertsRoot.prepend(card);
  if (replaceKey) {
    activeAlertsByReplaceKey.set(replaceKey, card);
  }

  while (alertsRoot.children.length > uiConfig.maxAlerts) {
    const removed = alertsRoot.lastElementChild;
    alertsRoot.removeChild(removed);
    if (removed && removed.dataset && removed.dataset.replaceKey) {
      activeAlertsByReplaceKey.delete(removed.dataset.replaceKey);
    }
  }

  if (pulseEnabled && pulseIntervalMs > 0) {
    window.setTimeout(() => {
      triggerPulse();
      pulseTimer = window.setInterval(triggerPulse, pulseIntervalMs);
    }, delayMs);
  }

  window.setTimeout(() => {
    card.classList.add('exiting');
    if (pulseTimer) {
      window.clearInterval(pulseTimer);
      pulseTimer = null;
    }
    window.setTimeout(() => {
      if (replaceKey) {
        activeAlertsByReplaceKey.delete(replaceKey);
      }
      card.remove();
    }, fadeOutMs + 30);
  }, delayMs + lifetimeMs);
}

window.addEventListener('message', (event) => {
  const data = event.data;
  if (!data || typeof data !== 'object') return;

  if (data.type === 'setConfig') {
    applyConfig(data.payload);
    return;
  }

  if (data.type === 'pushAlert') {
    pushAlert(data.payload);
  }
});

applyLayout();

function signalReadyToClient() {
  if (typeof GetParentResourceName !== 'function') return;

  fetch(`https://${GetParentResourceName()}/dgNotificationsReady`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json; charset=UTF-8' },
    body: '{}'
  }).catch(() => {
    // Silent failure: client will retry config sync.
  });
}

if (document.readyState === 'loading') {
  document.addEventListener('DOMContentLoaded', signalReadyToClient, { once: true });
} else {
  signalReadyToClient();
}

// Safety retry in case CEF/NUI loads slowly.
window.setTimeout(signalReadyToClient, 300);
