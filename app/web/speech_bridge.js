let _jalWhisperWorker = null;
let _jalHindiModel = null;

async function _jalLoadHindiModel() {
  if (!_jalHindiModel) {
    await import('/speech/vosk.js');
    _jalHindiModel = await window.Vosk.createModel('/speech/hi.tar.gz', -1);
  }
  return _jalHindiModel;
}

async function _jalTranscribeWave(wave, isHindi) {
  if (isHindi) {
    try {
      const model = await _jalLoadHindiModel();
      return await new Promise((resolve, reject) => {
        const r = new model.KaldiRecognizer(16000);
        const parts = [];
        let timer = setTimeout(() => { r.remove(); reject(new Error('Hindi ASR timeout')); }, 25000);
        r.on('result', (m) => {
          parts.push(m.result.text);
          clearTimeout(timer);
          timer = setTimeout(() => { r.remove(); resolve(parts.join(' ').trim()); }, 280);
        });
        r.on('error', () => { clearTimeout(timer); r.remove(); reject(new Error('Hindi ASR error')); });
        r.acceptWaveformFloat(wave, 16000);
        r.retrieveFinalResult();
      });
    } catch (e) {
      console.warn('Vosk fallback to Whisper:', e);
    }
  }

  _jalWhisperWorker ||= new Worker('/speech-worker.js', { type: 'module' });
  return await new Promise((resolve, reject) => {
    const t = setTimeout(() => {
      _jalWhisperWorker.terminate();
      _jalWhisperWorker = null;
      reject(new Error('Speech transcription timed out'));
    }, 60000);
    _jalWhisperWorker.onmessage = (e) => {
      clearTimeout(t);
      if (e.data.error) reject(new Error(e.data.error));
      else resolve(e.data.text || '');
    };
    _jalWhisperWorker.onerror = (e) => {
      clearTimeout(t);
      _jalWhisperWorker = null;
      reject(new Error(e.message));
    };
    _jalWhisperWorker.postMessage({ wave, lang: isHindi ? 'hindi' : 'english' });
  });
}

window.jalsaakshiRecordAndTranscribe = async function (isHindi, seconds) {
  try {
    if (!navigator.mediaDevices || !navigator.mediaDevices.getUserMedia) {
      return JSON.stringify({ text: '', error: 'Microphone unavailable in this browser.' });
    }
    const stream = await navigator.mediaDevices.getUserMedia({
      audio: { noiseSuppression: true, echoCancellation: true },
    });
    const chunks = [];
    const rec = new MediaRecorder(stream);
    rec.ondataavailable = (ev) => { if (ev.data && ev.data.size > 0) chunks.push(ev.data); };

    const blob = await new Promise((resolve) => {
      rec.onstop = () => {
        stream.getTracks().forEach((t) => t.stop());
        resolve(new Blob(chunks, { type: rec.mimeType || 'audio/webm' }));
      };
      rec.start();
      setTimeout(() => { if (rec.state === 'recording') rec.stop(); }, (seconds || 5) * 1000);
    });

    const raw = await blob.arrayBuffer();
    const ctx = new AudioContext();
    let audio;
    try {
      audio = await ctx.decodeAudioData(raw);
    } finally {
      await ctx.close();
    }
    const rate = 16000;
    const off = new OfflineAudioContext(1, Math.ceil(rate * Math.min(audio.duration, 25)), rate);
    const src = off.createBufferSource();
    src.buffer = audio;
    src.connect(off.destination);
    src.start();
    const wave = (await off.startRendering()).getChannelData(0);
    if (!wave.some((v) => Math.abs(v) > 0.008)) {
      return JSON.stringify({ text: '', error: 'No speech detected.' });
    }
    const text = await _jalTranscribeWave(wave, !!isHindi);
    return JSON.stringify({ text: text.slice(0, 500), error: null });
  } catch (e) {
    return JSON.stringify({ text: '', error: String(e) });
  }
};
