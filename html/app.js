const alertsRoot = document.getElementById('alerts');
const MAX_ALERTS = 4;
const ALERT_LIFETIME_MS = 7000;
let audioCtx = null;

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

function pushAlert(payload) {
  if (!alertsRoot || !payload) return;

  const sevClass = severityClass(payload.severity);
  const playerName = safeText(payload.playerName || 'Unknown');
  const targetId = Number(payload.targetId || 0);
  const reason = safeText(payload.reason || 'detection');
  const score = Number(payload.score || 0);
  const threshold = Number(payload.threshold || 0);
  const points = Number(payload.points || 0);
  const timestamp = safeText(payload.timestamp || '');
  const tag = safeText(payload.tag || 'Console :: Dectects');
  const mainText = safeText(payload.mainText || `${playerName} (ID ${targetId}) triggered ${reason}`);
  const subText = safeText(payload.subText || 'Admin intervention may be needed based on severity and score trend.');

  playThemedChime(payload.severity);

  const card = document.createElement('div');
  card.className = 'alert-card';
  card.innerHTML = `
    <div class="alert-accent ${sevClass}"></div>
    <div class="alert-content">
      <div class="alert-top">
        <span class="alert-tag">${tag}</span>
        <span class="alert-time">${timestamp}</span>
      </div>
      <div class="alert-main">${mainText}</div>
      <div class="alert-sub">${subText}</div>
      <div class="alert-metrics">
        <div class="metric">
          <span class="metric-label">Severity</span>
          <span class="metric-value">${safeText(payload.severity || 'LOW')}</span>
        </div>
        <div class="metric">
          <span class="metric-label">Score</span>
          <span class="metric-value">${score}/${threshold}</span>
        </div>
        <div class="metric">
          <span class="metric-label">Delta</span>
          <span class="metric-value">+${points}</span>
        </div>
      </div>
    </div>
  `;

  alertsRoot.prepend(card);

  while (alertsRoot.children.length > MAX_ALERTS) {
    alertsRoot.removeChild(alertsRoot.lastElementChild);
  }

  window.setTimeout(() => {
    card.classList.add('exiting');
    window.setTimeout(() => card.remove(), 240);
  }, ALERT_LIFETIME_MS);
}

window.addEventListener('message', (event) => {
  const data = event.data;
  if (!data || typeof data !== 'object') return;

  if (data.type === 'pushAlert') {
    pushAlert(data.payload);
  }
});
