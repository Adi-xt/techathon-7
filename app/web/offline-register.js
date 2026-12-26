(async () => {
  if (!('serviceWorker' in navigator) || !window.isSecureContext) return;

  const status = document.getElementById('offline-install-status');
  const serviceWorker = navigator.serviceWorker;

  function show(state, message) {
    status.dataset.state = state;
    status.textContent = message;
    status.hidden = false;
  }

  function ready() {
    show('ready', 'Offline ready');
    window.setTimeout(() => {
      if (status.dataset.state === 'ready') status.hidden = true;
    }, 3500);
  }

  try {
    let response;
    try {
      response = await fetch('precache_manifest.json', { cache: 'no-store' });
    } catch (error) {
      if (serviceWorker.controller) {
        ready();
        return;
      }
      throw error;
    }
    if (!response.ok) return;

    const manifest = await response.arrayBuffer();
    const hash = await crypto.subtle.digest('SHA-256', manifest);
    const revision = Array.from(new Uint8Array(hash), b => b.toString(16).padStart(2, '0')).join('');
    const workerUrl = new URL('offline-worker.js', document.baseURI);
    workerUrl.searchParams.set('revision', revision);
    if (serviceWorker.controller?.scriptURL === workerUrl.href) {
      ready();
      return;
    }

    const registration = await serviceWorker.register(workerUrl, { updateViaCache: 'none' });
    function watch(worker) {
      if (!worker || worker.scriptURL !== workerUrl.href) return;
      function update() {
        if (worker.state === 'activated') {
          ready();
        } else if (worker.state === 'installed' && serviceWorker.controller) {
          show('update', 'Offline update saved. Close all JalSaakshi tabs to apply it.');
        } else if (worker.state === 'redundant') {
          show('error', 'Offline download failed. Reopen online to retry.');
        } else {
          show('preparing', 'Downloading offline files…');
        }
      }
      worker.addEventListener('statechange', update);
      update();
    }

    registration.addEventListener('updatefound', () => watch(registration.installing));
    watch(registration.installing ?? registration.waiting ?? registration.active);
  } catch (error) {
    console.warn('JalSaakshi offline setup:', error);
    show('error', 'Offline setup unavailable. Reopen online to retry.');
  }
})();
