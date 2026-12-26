# JalSaakshi AI
EY Techathon 7.0, Mission 2. Working prototype for water sample handover.

[View the 12-slide Round 1 presentation](presentation/JalSaakshi-Round-1.pdf)

## Launch
On this Mac double-click Start JalSaakshi.command. Alternatively run `node server.mjs` from this folder using Node 22 or later. Open http://localhost:4873 in a current Chromium browser. No npm install or key is needed. Keep the same address and browser profile. The server listens only on this computer. The public directory is a standalone web app for an HTTPS origin at its root if you later deploy to phones. No deployment or live government integration is included.

Allow the first load to finish before going offline. The initials menu shows offline readiness. Reload once before disconnecting. Offline storage depends on available browser space. Do not use private browsing for persistent records.

## Two-minute demonstration
1. Open the seeded Rampur village demo and choose Continue. Use Swap label, then Keep for review. Repeat for the other bottle. Both codes still exist but their pairing changed.
2. Choose Send for review, then Open in Lab review. Inspect the photos under Evidence, record the disposition and print the report to PDF. The reviewer signs with an alias. No automated safety judgement is available.
3. For a complete run choose Try a demo. Use a demo note or Record note. Select Hindi / Hinglish for “स्कूल के नल से सैंपल लिया। बोतल नंबर सत्रह है।” Read back and correct before confirming. Try a blurry photo before a correct one. Listen toggles spoken prompts, using the browser's installed voices.
4. For a clean field test use New batch. Print test labels from the batch log. Place each permanent B-code and removable S-code upright together on one mock bottle. Take a fresh close-up at each stage. The IDs use B- and S- followed by one to eight digits. Use a single bottle, strong contrast and minimal glare. The job sheet template is under Field guide. Import accepts its JSON format only.
5. Insights excludes demos. The job pack supports 1–12 sources and a fixed pair-comparison protocol. Adapt it to the actual EY-issued protocol before evaluation. Run `node test.mjs` for the synthetic rule test.

## Scope
The initial three example records and demo photos are synthetic. Real photos go through the same local OCR reader. The system checks recorded codes, not bottle contents. A wrong initial pair can persist. Speech parsing supports common source terms and spoken numbers, not unrestricted conversation. Hindi and English model accuracy varies, particularly in noise. Review the transcript and the photo. No field accuracy or live lab acceptance is claimed.

Field and lab views share one browser profile without authentication. The encrypted IndexedDB store and its key live on that profile. There is no remote sync. Only use consented, non-sensitive test data. Removing a batch deletes it from this app. Exported JSON and printed reports are unencrypted copies. Transfer cases only to trusted reviewers. On a second device use Lab review, Import handover for a pending exported case. Files are not authenticated, so check the original evidence. Use an approved identity, retention and access-control system before operational use.

## Included assets
- Tesseract.js, Tesseract.js-core and tessdata_fast English (Apache 2.0), https://github.com/naptha/tesseract.js and https://github.com/tesseract-ocr/tessdata_fast
- Hugging Face Transformers.js 3.7.2, ONNX Runtime Web and onnx-community/whisper-tiny quantized English transcription, https://huggingface.co/onnx-community/whisper-tiny
- Vosk browser 0.0.8 with embedded worker split into a separate script, https://github.com/ccoreilly/vosk-browser and https://alphacephei.com/vosk/models/vosk-model-small-hi-0.22.zip
- DM Sans and Newsreader via Fontsource. Licenses in public/fonts.
- Original panoramic illustration made with built-in ImageGen using the deck's collector artwork. Icons, source vignettes and synthetic bottle images are drawn in the app.
