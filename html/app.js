const alertsRoot = document.getElementById('alerts');
const MAX_ALERTS = 4;
const ALERT_LIFETIME_MS = 7000;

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

  const card = document.createElement('div');
  card.className = 'alert-card';
  card.innerHTML = `
    <div class="alert-accent ${sevClass}"></div>
    <div class="alert-content">
      <div class="alert-top">
        <span class="alert-tag">DG Admin Detection</span>
        <span class="alert-time">${timestamp}</span>
      </div>
      <div class="alert-main">${playerName} (ID ${targetId}) triggered ${reason}</div>
      <div class="alert-sub">Admin intervention may be needed based on severity and score trend.</div>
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
