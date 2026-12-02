"""Small bilingual retrieval service. No LLM, provider key, or live agronomy claims."""
import re
from fastapi import FastAPI
from pydantic import BaseModel, Field
from typing import Literal

app = FastAPI(title="ROOTS · Beej knowledge service", version="0.2.0")

KNOWLEDGE = [
    {"keys": ["share", "post", "experience", "upload", "अनुभव", "फोटो", "साझा"],
     "en": "Tap Post in the bottom bar. Choose your crop, add a title and describe what happened in your field. You can attach a photo. Send it for review; an admin checks it before it appears in the community. You can follow its status in Me → My experiences.",
     "hi": "नीचे Post दबाएँ। फसल चुनें, शीर्षक और खेत का अनुभव लिखें। चाहें तो फोटो जोड़ें। समीक्षा के लिए भेजें; एडमिन की स्वीकृति के बाद अनुभव समुदाय में दिखेगा। Me में अपने अनुभव की स्थिति देखें।",
     "title": "ROOTS · Sharing an experience", "url": None},
    {"keys": ["save", "bookmark", "saved", "सहेज", "पसंद"],
     "en": "Tap the bookmark on a story to save it. Open Saved in the bottom bar to read it again. Your saved stories stay with your account when you sign in again.",
     "hi": "अनुभव पर बुकमार्क दबाकर सहेजें। नीचे Saved में वे अनुभव फिर मिलेंगे। दोबारा प्रवेश करने पर भी आपके सहेजे अनुभव मिलेंगे।",
     "title": "ROOTS · Saved stories", "url": None},
    {"keys": ["review", "pending", "approve", "status", "समीक्षा", "स्वीकृत", "स्थिति"],
     "en": "A pending experience is visible to you and the review team. An approved experience appears in the community. If an admin asks for changes, read their reason in My experiences. Open that experience and choose Edit and send for review to make the change.",
     "hi": "समीक्षा में अनुभव केवल आपको और एडमिन को दिखता है। स्वीकृत अनुभव समुदाय में दिखता है। सुधार माँगे जाने पर My experiences में कारण पढ़ें। सुधारकर समीक्षा के लिए भेजें दबाकर अनुभव बदलें और दोबारा भेजें।",
     "title": "ROOTS · Review status", "url": None},
    {"keys": ["language", "hindi", "english", "भाषा", "हिंदी", "हिन्दी"],
     "en": "Tap हिन्दी at the top to change the interface language. Your preference is saved to your profile. Community experiences stay in the language in which their author wrote them; automatic translation is not connected yet.",
     "hi": "ऊपर हिन्दी या English दबाकर ऐप की भाषा बदलें। पसंद आपकी प्रोफ़ाइल में सहेजी जाती है। किसान के अनुभव मूल भाषा में दिखते हैं; स्वतः अनुवाद अभी उपलब्ध नहीं है।",
     "title": "ROOTS · Languages", "url": None},
    {"keys": ["soil", "test", "fertilizer", "मिट्टी", "खाद", "उर्वरक"],
     "en": "A soil test is a useful starting point for a field-specific discussion about nutrients. Ask your local agriculture extension centre about soil sampling and the Soil Health Card programme. I cannot calculate a fertilizer dose from a chat message.",
     "hi": "मिट्टी की जाँच से खेत की पोषण ज़रूरत समझने में मदद मिलती है। नमूना लेने और मृदा स्वास्थ्य कार्ड के लिए स्थानीय कृषि केंद्र से पूछें। केवल संदेश से खाद की मात्रा तय नहीं की जा सकती।",
     "title": "Soil Health Card · official portal", "url": "https://soilhealth.dac.gov.in/"},
    {"keys": ["scheme", "kisan", "pm", "योजना", "किसान", "सम्मान"],
     "en": "For PM-KISAN information, use the official government portal. Eligibility, registration and beneficiary status must be checked there or with your local authorised centre. ROOTS does not confirm eligibility or submit applications.",
     "hi": "PM-KISAN की जानकारी के लिए सरकारी पोर्टल देखें। पात्रता, पंजीकरण और लाभार्थी स्थिति वहीं या अधिकृत केंद्र से जाँचें। ROOTS पात्रता तय या आवेदन जमा नहीं करता।",
     "title": "PM-KISAN · official portal", "url": "https://pmkisan.gov.in/"},
]

class Question(BaseModel):
    question: str = Field(min_length=1, max_length=1000)
    language: Literal["en", "hi"] = "en"

@app.get("/health")
def health():
    return {"status": "up", "mode": "curated-retrieval", "documents": len(KNOWLEDGE)}

@app.post("/ask")
def ask(q: Question):
    text = q.question.casefold()
    def score(doc):
        return sum(1 for word in doc["keys"] if (word in text if not word.isascii() else re.search(r"\b" + re.escape(word) + r"\b", text)))
    best = max(KNOWLEDGE, key=score)
    if score(best) == 0:
        answer = ("I can help with sharing experiences, saved stories, review status, languages, soil-test information and official scheme links. For a crop problem, share the crop, location, growth stage and clear photos with your local agriculture extension officer. I cannot diagnose a crop or recommend a pesticide dose here." if q.language == "en" else "मैं अनुभव साझा करने, सहेजे अनुभव, समीक्षा, भाषा, मिट्टी की जाँच और सरकारी योजना के लिंक में मदद कर सकता हूँ। फसल की समस्या के लिए फसल, स्थान, अवस्था और साफ़ फोटो स्थानीय कृषि अधिकारी को दिखाएँ। यहाँ रोग की पहचान या दवा की मात्रा तय नहीं की जाती।")
        return {"answer": answer, "mode": "curated-retrieval", "matched": False, "sources": []}
    return {"answer": best[q.language], "mode": "curated-retrieval", "matched": True, "sources": [{"title": best["title"], "url": best["url"]}]}
