let _jalTesseractWorker = null;

window.jalsaakshiRunTesseract = async function (base64Jpeg) {
  try {
    if (!window.Tesseract) {
      return JSON.stringify({ text: '', confidence: 0, error: 'Tesseract not loaded' });
    }
    if (!_jalTesseractWorker) {
      const origin = window.location.origin;
      _jalTesseractWorker = window.Tesseract.createWorker('eng', 1, {
        workerPath: origin + '/ocr/worker.min.js',
        corePath: origin + '/ocr/tesseract-core-lstm.js',
        langPath: origin + '/ocr',
        gzip: false,
        workerBlobURL: false,
        cacheMethod: 'none',
      });
    }
    const worker = await _jalTesseractWorker;
    const dataUrl = 'data:image/jpeg;base64,' + base64Jpeg;
    let bestText = '';
    let bestConf = 0;

    for (const mode of ['11', '6']) {
      await worker.setParameters({
        tessedit_pageseg_mode: mode,
        tessedit_char_whitelist: 'BS-0123456789',
      });
      const { data } = await worker.recognize(dataUrl);
      bestText += ' ' + (data.text || '');
      if (typeof data.confidence === 'number') {
        bestConf = Math.max(bestConf, data.confidence / 100.0);
      }
    }
    return JSON.stringify({ text: bestText.trim(), confidence: bestConf, error: null });
  } catch (e) {
    _jalTesseractWorker = null;
    return JSON.stringify({ text: '', confidence: 0, error: String(e) });
  }
};
