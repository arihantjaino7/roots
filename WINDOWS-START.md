# Windows par ROOTS start karna

Ye file Windows laptop wale Claude ko dene ke liye hai. Neeche wala prompt copy karke Claude Code mein paste karo.

## Pehle se install kar lo (jaldi kaam hoga)

- Git
- Python 3
- Node.js

Flutter, Java aur Android SDK repo mein nahi hain (wo Mac wale the, 23 GB). Claude unhe naye se install karega.

## Prompt

```text
GitHub repo https://github.com/arihantjaino7/roots clone karo (git clone), ek folder mein.
Latest working app import-2026-10-23/ROOTS/ mein hai (Flutter + Spring Boot + FastAPI), purani cheezein baaki folders mein hain.
Sabse pehle root ki HANDOFF.md, README.md aur CURRENT-WORKSPACE.txt padho, phir import-2026-10-23/ROOTS/README.md.
Scratch se recreate mat karna. Backend, features ya redesign mere agle request ke bina mat badalna.
Windows pe jo tools missing hain (Git, Python 3, Node, Flutter 3.47.7 stable, Java, Android SDK) unhe install/setup karo, pubspec.lock preserve karke `flutter pub get --enforce-lockfile` chalao, analyze aur tests chalao.
App ko chala ke dikhao. Jo sach mein run hua wahi report karo.
```

## Dhyan rakhne wali baatein

- `START-DEMO.command`, `Open-iPhone.command` aur `run.sh` Mac ke liye hain, Windows par nahi chalengi. Windows ke liye `run.ps1` aur `Open-iPhone.cmd` use karo.
- `CONTINUE-PROMPT.txt` purani ZIP wali hai ("ZIP extract karo"). Is repo mein ZIP extract nahi karni, seedha clone karna hai.
- 159 MB wali `ROOTS-progress-debug.apk` repo mein nahi hai (GitHub ki 100 MB limit). Zaroorat ho to Windows par dobara build karo.
- Android aur iOS build kabhi verify nahi hua. Browser preview ya demo pehle chalega.
