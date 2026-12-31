(function () {
  'use strict';

  const url = document.currentScript.dataset.heartbeatUrl;
  function heartbeat() {
    const csrf = document.querySelector('meta[name="csrf-token"]');
    if (!csrf) return;

    fetch(url, {
      method: 'POST',
      headers: { 'X-CSRF-Token': csrf.content, 'X-Requested-With': 'XMLHttpRequest' },
      body: new URLSearchParams({ current_url: window.location.pathname })
    }).catch(() => { /* Retry on the next heartbeat. */ });
  }

  heartbeat();
  window.setInterval(heartbeat, 30000);
})();
