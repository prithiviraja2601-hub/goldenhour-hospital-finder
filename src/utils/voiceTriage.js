const KEYWORD_RULES = [
  { id: 'multiple_injuries', patterns: ['multiple', 'polytrauma', 'poly trauma', 'பல காய', 'பலத்த'] },
  { id: 'head', patterns: ['head', 'brain', 'skull', 'concussion', 'தலை'] },
  { id: 'spine', patterns: ['spine', 'spinal', 'back', 'neck', 'முதுகு', 'முதுகெலும்பு'] },
  { id: 'severe_bleeding', patterns: ['bleed', 'blood', 'hemorrhage', 'haemorrhage', 'இரத்த'] },
  { id: 'chest_abdomen', patterns: ['chest', 'abdomen', 'stomach', 'rib', 'internal', 'மார்பு', 'வயிறு'] },
  { id: 'fracture', patterns: ['fracture', 'broken', 'bone', 'leg', 'arm', 'எலும்பு', 'முறிவு'] },
  { id: 'burns', patterns: ['burn', 'fire', 'scald', 'தீ', 'தீக்காயம்'] },
  { id: 'cardiac', patterns: ['cardiac', 'heart', 'attack', 'cp', 'pulse', 'இதய', 'நெஞ்சு'] },
  { id: 'child', patterns: ['child', 'kid', 'baby', 'infant', 'pediatric', 'குழந்தை'] },
  { id: 'pregnancy', patterns: ['pregnan', 'maternity', 'labor', 'labour', 'delivery', 'கர்ப்ப', 'பிரசவ'] }
];

const CRITICAL_PATTERNS = [
  'unconscious',
  'critical',
  'not responding',
  'unresponsive',
  'coma',
  'severe',
  'மயக்கம்',
  'ஆபத்தான',
  'சுயநினைவு'
];

export function parseVoiceTranscript(transcript) {
  const normalized = (transcript || '').toLowerCase();
  let injuryId = null;

  for (const rule of KEYWORD_RULES) {
    if (rule.patterns.some((p) => normalized.includes(p))) {
      injuryId = rule.id;
      break;
    }
  }

  const isCritical = CRITICAL_PATTERNS.some((p) => normalized.includes(p));
  return { injuryId, isCritical };
}

export function isSpeechSupported() {
  return Boolean(
    typeof window !== 'undefined' &&
      (window.SpeechRecognition || window.webkitSpeechRecognition)
  );
}

export function startVoiceRecognition({ lang = 'en', onResult, onError, onEnd }) {
  const SpeechRecognition =
    window.SpeechRecognition || window.webkitSpeechRecognition;
  if (!SpeechRecognition) {
    onError?.('unsupported');
    return null;
  }

  const recognition = new SpeechRecognition();
  recognition.lang = lang === 'ta' ? 'ta-IN' : 'en-IN';
  recognition.interimResults = false;
  recognition.maxAlternatives = 1;

  recognition.onresult = (event) => {
    const transcript = event.results?.[0]?.[0]?.transcript || '';
    const parsed = parseVoiceTranscript(transcript);
    onResult?.(transcript, parsed);
  };

  recognition.onerror = (event) => {
    onError?.(event.error || 'error');
  };

  recognition.onend = () => {
    onEnd?.();
  };

  recognition.start();
  return recognition;
}
