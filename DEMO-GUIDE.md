# ROOTS · Demo guide

Live demo ke steps. Naye features 5 December 2026 ko jode gaye.

## 1. Start karna (demo se 10 minute pehle)

1. `Desktop/ROOTS` folder mein **START-DEMO.command** par double-click karo.
2. Terminal khulega aur "ROOTS is ready" likha aayega. **Is terminal ko band mat karna.** Band kiya to app band ho jaayega.
3. Browser mein ye kholo:
   - **Laptop/projector ke liye:** http://127.0.0.1:5174/android-preview.html (app Android phone ke frame mein dikhega, presentation ke liye best)
   - Normal: http://127.0.0.1:5174
4. Internet on rakho. Map tiles, live weather aur official scheme websites ko internet chahiye. Video upload ke liye demo server chalna chahiye.

Kuch atak jaaye to terminal mein Ctrl+C dabao aur START-DEMO.command dobara chalao. Purana data save rahega.

## 2. Accounts

| Kaun | Mobile | Code |
| --- | --- | --- |
| Farmer (Mohan Singh, Ludhiana) | 9876543210 | 123456 |
| Admin | 9000000001 | 654321 |

Code screen par hi dikh jaata hai. Ye demo mode hai, isme SMS nahi jaata.

## 3. Demo flow

**Step 1 · Welcome screen (30 sec)**
- Tagline dikhao. Upar right mein **हिन्दी** dabao, poora app Hindi mein ho jaayega. Dobara dabao to English.
- Bolo: "Indian farmers ke liye app hai, bade buttons, kam typing, Hindi aur English dono."

**Step 2 · Farmer login (30 sec)**
- "I already have an account" dabao, number 9876543210 daalo, Continue dabao.
- Screen par code 123456 dikhega, use daal ke "Verify and continue" dabao.
- Bolo: "Real version mein ye OTP SMS se aata hai. Backend mein SMS gateway ka code ready hai, demo mein code screen pe dikhta hai."

**Step 3 · Home feed (1 min)**
- "Namaste, Mohan Singh!" greeting dikhao.
- Search box mein **rice** likho, rice wali story aa jaayegi. Phir search khaali kar do.
- Crop chips dikhao (Wheat, Rice, Apple, Coffee).
- Kisi story ki photo par tap karo, puri story khulegi. **"Listen to experience"** dabao, story bol ke sunayi jaayegi (laptop ki awaaz on rakhna).
- Wapas aao aur bookmark icon dabao, story save ho jaayegi. Phir neeche **Saved** tab mein dikhao.

**Home → Weather (30 sec)**
- **Weather** dabao. ROOTS profile ke village se jagah dhundhta hai. Mohan ke liye Ludhiana, Punjab aayega.
- Aaj ka temperature, baarish ka chance, hawa aur aane wale 6 din dikhao. **Change place** dabake Patna jaise district ya shahar ko search karo, phir list se jagah chuno.
- GPS permission ki zaroorat nahi. Internet na ho to message aur **Try again** button dikhenge. Open-Meteo ka free endpoint non-commercial use ke liye hai aur data [CC BY 4.0](https://open-meteo.com/en/licence) ke under milta hai.

**Home → Schemes (30 sec)**
- **Schemes** kholo. **PM-KISAN** search karo, ya benefit filter se **Crop insurance** chuno.
- Scheme par description, kisko faayda, **Last updated** aur **Official website** dikhao.
- Bolo, "ROOTS ki team list update karti hai. Latest rules aur eligibility ke liye sarkari link kholo." API Setu par myScheme listed hai, par uske documented access ke liye registration aur credentials chahiye. Demo mein automatic sync off hai.

**Step 4 · Experience post karna (1.5 min)**
- Neeche beech wala **+ (Post)** dabao.
- Crop chuno, title daalo (jaise "Neem spray se aphids kam hue"), apna experience likho.
- Optional cheezein:
  - **"Speak your experience"** mic se bol ke likhwata hai. Isme Chrome aur mic permission chahiye.
  - **Gallery** se photo laga sakte ho. Demo se pehle ek baar try kar lena.
  - **Video** dabao aur gallery se MP4, MOV ya WebM chuno. Android par **Record with camera** bhi milta hai. Max **25 MB aur 60 sec**. Demo ke liye apna chhota sample clip ready rakho.
  - Pending ya changes waala post **Me → My experiences → Edit and send for review** se kholo. **Replace video** ya **Remove video** dabake phir submit karo.
- **Send for review** dabao, message aayega "Experience sent for review".
- **Me → My experiences** kholo, tumhara post **"Waiting for review"** dikhega.
- Bolo: "Koi bhi post seedha public nahi hota. Pehle admin check karta hai, taaki galat jaankari na faile."

**Me → Give feedback (30 sec)**
- **Give feedback** dabao, 1–5 stars mein se rating do, **Bug / Idea / Other** chuno aur message likho.
- **Send feedback** ke baad thank-you message dikhega. Ek account se ek ghante mein 5 submissions ho sakte hain.

**Step 5 · Beej, AI farm buddy (1 min)**
- Neeche right mein jo chhota character hai (**Beej**), **us par tap karo**.
- Suggested sawaal dabao: "How can I test my soil?" ya "Where can I check PM-KISAN?"
- Khud type karke pucho: "How do I save a story?"
- Bolo: "Beej sirf reviewed jaankari se jawab deta hai aur official links deta hai. Ye fertilizer dose ya crop diagnosis guess nahi karta, ye safety ke liye hai."

**Step 6 · Community map (30 sec)**
- Upar right mein gol icon (logo wala) dabao, **Farmer communities** map khulega: Ludhiana, Patna, Shimla, Karnataka.
- Bolo: "Ye sample district communities hain, real farmers ki location nahi."

**Step 7 · Admin review (1.5 min)**
- **Me → Sign out** dabao, phir welcome screen par **Admin sign in**.
- 9000000001 daalo, code 654321.
- **Pending** queue mein tumhara naya post sabse upar hoga.
- Naye video wale post par **Play video** dabake dekho, phir **Approve experience** dabao. Kisi doosre post par **Ask for a change** dabao aur reason chuno.
- **Feedback** tab mein farmer ka message, category aur rating dikhao. Naya feedback sabse upar aata hai.
- **Schemes** tab mein **Add scheme**, **Edit** aur **Hide / Show** milenge. Demo ke liye kisi asli scheme ki visibility badlo aur dikhane ke baad wapas set karo. Nayi entry ke liye Hindi aur English naam aur official HTTPS `.gov.in` link chahiye.
- **Approved** filter dabake dikhao.
- Bolo: "Admin ka role server decide karta hai. Farmer admin wala page khol hi nahi sakta, server mana kar deta hai (403)."

**Step 8 · Wapas farmer (1 min)**
- Sign out karo, phir farmer se login karo.
- Home pe refresh (↻) dabao. Approved post ab signed-in farmers ke feed mein hai. Card par **Play video** dabao. Title par tap karke poora experience aur video kholo.
- **Notifications** mein review ka update dikhega.
- Browser reload karo. User logged in rehta hai aur data save rehta hai.

## 4. Dhyan rakhna

- **Same number ka code 30 second mein dobara nahi maang sakte.** Farmer se admin aur wapas farmer jaane mein waise bhi itna time lag jaata hai.
- Beej se **ye mat puchna:** "मैं किसान हूँ, मेरी फसल में कीड़े हैं". Isme "किसान" word ki wajah se PM-KISAN ka galat jawab aata hai (known bug). "Urea kitna daalun" ya "pattiyan peeli ho rahi hain" poochoge to Beej politely mana karega. Ye safety feature ki tarah dikha sakte ho.
- Beej jawab app ki language mein deta hai. Hindi jawab chahiye to pehle app Hindi mein karo.
- **Lease / Borrow** dabane par likha aata hai "next milestone". Agar koi puche to bolo ye agla feature hai.
- Map aur weather ko internet chahiye. Video upload aur processing ke liye backend machine par `ffmpeg` aur `ffprobe` PATH mein hone chahiye. Docker image mein dono included hain.
- Tumhare laptop ke browser mein agar pehle koi aur account logged in hai to pehle sign out kar lena.

## 5. Tech stack (agar koi puche)

| Part | Kya use hua |
| --- | --- |
| App | Flutter / Dart (Android aur web) |
| Backend API | Java 21, Spring Boot 3.5 |
| Database | H2 (MySQL mode). MySQL + Docker setup bhi included hai |
| Beej assistant | Python, FastAPI. 6 reviewed Hindi/English topics par retrieval chalta hai |
| Map | OpenStreetMap (flutter_map) |
| Weather | Open-Meteo ka keyless endpoint, Spring Backend ke through |
| Video | FFmpeg se MP4, private files `backend/data/uploads/` mein, `video_player` se playback |
| Security | OTP limits, server-side roles, sessions hashed form mein store hote hain |

**Abhi kya baaki hai (honest answer):** real SMS gateway connect karna, MySQL ke saath online hosting, posts ka automatic translation, LLM wala smarter Beej, push notifications, Lease/Borrow aur friends feature.

## 6. Test results (3 Dec 2026)

- Flutter analyzer: koi issue nahi. Flutter tests: 34/34 pass.
- Backend tests: 9/9 pass. Beej (FastAPI) tests: 3/3 pass.
- Browser mein ye sab haath se check kiya: login, search, story padhna, save, post bhejna, "waiting for review", Beej, map, Hindi switch, admin approve, "ask for a change", feed update, reload ke baad bhi login rehna, Android frame view.
- Ye check nahi hua: photo upload ka file picker, mic se bolna, aur Listen ki awaaz (inke liye asli browser ya phone chahiye). Demo se pehle ek baar khud try kar lena.


## 7. Naye features ke test (5 Dec 2026)

- Flutter analyzer clean, Flutter tests 39/39, backend tests 14/14 aur Beej tests 3/3 pass.
- Chrome ke Android frame mein farmer aur admin dono se check kiya. Ludhiana ka live weather, Patna search aur offline retry chale. Scheme search aur official website khuli. Admin ne sample entry add, edit aur hide ki, aur woh farmer list se gayab hui. Farmer ka feedback admin inbox mein sabse upar aaya.
- WebM upload kiya, admin ne video chalaya aur change maanga. Farmer ne video hataya, MOV lagaya aur dubara bheja. Approval ke baad feed aur story dono mein video chala. Bina login video URL ne 401 diya.
- Web release rebuild hua aur Android frame `build/web` mein copy hua. Android debug APK build hua. Emulator par login, live weather, video ke gallery aur camera options aur approved video playback check kiya.
- Browser checks existing H2 database ki temporary copy par hue. Physical Android phone ki camera recording aur live MySQL/Docker setup check nahi hue.
