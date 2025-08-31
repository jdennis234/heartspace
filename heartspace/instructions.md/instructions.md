# Heartbreak Recovery — Product Requirements Document (PRD)

*Simple, grade-5 English. Numbered so you can point to parts when building in Cursor.*

---

## 1) App Overview
This app helps people get through a breakup. It shows a big no-contact timer, gives daily support, lets you write in a journal, and shows simple progress. It is for anyone who wants calm, private help.

---

## 2) Main Goals
1. Help you keep no-contact and feel proud of your streak.  
2. Give fast calm help when feelings are strong.  
3. Let you write, read, and find your notes.  
4. Show clear progress so you know you are healing.  
5. Keep the app simple, friendly, and easy to read.  
6. Put helpful tools and links in one **Resources** page.

---

## 3) User Stories (US-###)
- **US-001**: As a user, I want to see a big no-contact timer so that I know my streak.  
- **US-002**: As a user, I want a Soothe button so that I can calm down quickly.  
- **US-003**: As a user, I want daily pledges/affirmations so that I feel supported.  
- **US-004**: As a user, I want to write a journal so that I can let my feelings out.  
- **US-005**: As a user, I want to search past entries so that I can find things later.  
- **US-006**: As a user, I want an Ick List so that I remember why I’m moving on.  
- **US-007**: As a user, I want to save my breakup reason so that I don’t forget during weak moments.  
- **US-008**: As a user, I want a progress percent and a simple chart so that I can see healing over time.  
- **US-009**: As a user, I want gentle achievements so that I feel proud of milestones.  
- **US-010**: As a user, I want an AI chat friend so that I can talk anytime.  
- **US-011**: As a user, I want clear settings so that I can control reminders and data.  
- **US-012**: As a user, I want a safe **Text My Ex (simulator)** so that I can vent without sending anything.  
- **US-013**: As a user, I want a **Resources** page so that I can find help and tools in one place.

---

## 4) Features (F-###)
- **F-001 No-Contact Counter**  
  **Does:** Shows days + live hours/minutes/seconds since last contact.  
  **Where:** Home and No-Contact screens.  
  **On error:** Show “Timer unavailable” and a small **Try Again** button.

- **F-002 Soothe Button**  
  **Does:** Opens a modal with four choices: *Breathe*, *Ground*, *Affirmation*, *Quick Tip*.  
  **Where:** Big on Home; also on No-Contact screen.  
  **On error:** Show “Couldn’t load this exercise. Pick another.”

- **F-003 Daily Pledges / Affirmations**  
  **Does:** Shows a short line each day; can remind you with a notification.  
  **Where:** Card on Home; daily reminder at a chosen time.  
  **On error:** Use a safe fallback line.

- **F-004 Journal (Create/Read/Edit/Delete)**  
  **Does:** Make new notes, read, edit, and delete.  
  **Where:** Journal tab (list + entry screens).  
  **On error:** Show “Couldn’t save right now.” Keep the text on screen.

- **F-005 Journal Search**  
  **Does:** Filters the list as you type.  
  **Where:** Search bar on Journal list.  
  **On error:** Show “No results” or “Search not working.”

- **F-006 Ick List**  
  **Does:** Add short “icks,” see them in a list, delete with a trash icon.  
  **Where:** From Home shortcut and in Resources.  
  **On error:** Show “Couldn’t save this item.” Keep the text.

- **F-007 Breakup Reason**  
  **Does:** Big text box to write why you ended things; big Save button.  
  **Where:** From Home card or Settings shortcut.  
  **On error:** Show “Not saved yet.” Keep the text.

- **F-008 Progress Ring + Date Hint**  
  **Does:** Big percent ring called *Moving On*; friendly date hint (“on track by [date]”).  
  **Where:** Progress screen.  
  **On error:** Show “Progress not ready.”

- **F-009 Recovery Timeline (Chart)**  
  **Does:** Simple line chart; 7/30/90 day toggle; milestone dots.  
  **Where:** From Progress → “View Recovery Timeline”.  
  **On error:** Show “Add data to see your trend.”

- **F-010 Achievements**  
  **Does:** Badges for 7, 14, 30, 60, 90 days, etc.  
  **Where:** Trophy icon.  
  **On error:** Show “No badges yet.”

- **F-011 AI Chat Support**  
  **Does:** Chat bubbles with a friendly helper; quick prompt chips; send button.  
  **Where:** Resources tab or Home Support button.  
  **On error:** Show “Chat isn’t available. Try again soon.”

- **F-012 Settings**  
  **Does:** Change reminder time, turn things on/off, export data, delete data, view privacy and about.  
  **Where:** Gear icon.  
  **On error:** Show “Settings not saved.” Keep last known values.

- **F-013 Text My Ex (Simulator)**  
  **Does:** Safe chat area to type what you wish to say; nothing is sent; delete any bubble.  
  **Where:** Button on Home; also in Resources.  
  **On error:** Show “Simulator not ready.”

- **F-014 Resources Hub**  
  **Does:** A page with helpful cards/links to app tools and info.  
  **Where:** **Resources** tab in the bottom bar.  
  **On error:** Show “Resources not available right now.”

- **F-015 Articles & Guides (optional)**  
  **Does:** Short helpful reads; tap to open.  
  **Where:** On the Resources page.  
  **On error:** Show “Couldn’t open this article.”

---

## 5) Screens (S-###)
- **S-001 Onboarding** — Welcome slides → **Get Started**.  
  **From:** App launch. **To:** S-002.

- **S-002 Home (Dashboard)** — Big streak timer, short message, **Support (AI Chat)** + **Journal** buttons, *Moving On* bar, **Remember Why** card, **Text My Ex** button, **Ick List** button, top trophy + gear, bottom tabs (Home, Journal, Progress, Resources).  
  **From:** S-001 or tabs. **To:** S-003/S-004/S-006/S-007/S-008/S-009/S-010/S-011/S-012/S-013/S-014.

- **S-003 No-Contact Tracker** — Full-screen counter, milestone badges, Soothe button.  
  **From:** Home. **To:** Back.

- **S-004 Journal List** — Search, list of entries, **+ New Entry**.  
  **From:** Home or tabs. **To:** S-005 (new/view).

- **S-005 Journal Entry** — Big text area, Save, Edit/Delete if viewing.  
  **From:** S-004. **To:** Back.

- **S-006 Ick List** — Add an ick, delete an ick.  
  **From:** Home or Resources. **To:** Back.

- **S-007 Breakup Reason** — One big text box + Save.  
  **From:** Home card or Settings. **To:** Back.

- **S-008 Progress** — Big ring %, date hint, stage card, benefits list, **View Recovery Timeline** button.  
  **From:** Tabs or Home. **To:** S-009.

- **S-009 Recovery Timeline** — Line chart with 7/30/90 toggle.  
  **From:** S-008. **To:** Back.

- **S-010 AI Chat Support** — Assistant/user bubbles, quick chips, input + send.  
  **From:** Home (Support button) or Resources tab. **To:** Back.

- **S-011 Settings** — Notification time/toggles, export, delete data, privacy/about.  
  **From:** Gear icon. **To:** Back.

- **S-012 Achievements** — Badge list with dates.  
  **From:** Trophy icon. **To:** Back.

- **S-013 Text My Ex (Simulator)** — Safe vent chat UI; delete bubbles; input + send.  
  **From:** Home button or Resources. **To:** Back.

- **S-014 Resources** — Cards/links: **AI Chat Support**, **Ick List**, **Breakup Reason**; *(optional)* **Articles & Guides** list.  
  **From:** **Resources** tab in bottom bar. **To:** Linked screens above.

---

## 6) Data (D-###)
- **D-001 Profile:** nickname (optional), breakup date (optional).  
- **D-002 No-Contact:** last contact time, list of resets, current streak days.  
- **D-003 Milestones:** which badges are unlocked and when.  
- **D-004 “Remember Why” Note:** one saved note from Home card.  
- **D-005 Journal Entries:** date, text, last edited.  
- **D-006 Ick List Items:** text, date added.  
- **D-007 Pledge Log:** date completed, line shown that day.  
- **D-008 Timeline Data:** simple points for charts (mood/streak).  
- **D-009 Settings:** notification time, on/off toggles.  
- **D-010 AI Chat History (short):** last few messages.  
- **D-011 Text My Ex Messages:** list of typed bubbles (local only).  
- **D-012 Resource Items (optional):** title, type (article/tool), link or file, saved (yes/no).

---

## 7) Extra Details
- No account needed. Data is saved on the phone.  
- Internet is not required for core features.  
- Ask for **Notifications** permission for daily pledges.  
- Works in **Dark Mode** (default look).  
- Gentle haptics on milestones and Save actions.  
- Large text and big buttons for easy reading.

---

## 8) Build Steps (B-###)
1. **B-001** Build **S-001 Onboarding** and **S-002 Home** with **F-001** (timer) and **F-002** (Soothe). Add **D-001** and **D-002**.  
2. **B-002** Add **F-003** (Daily Pledges) to Home and **S-011 Settings** for reminder time (**D-009**).  
3. **B-003** Build **S-004 Journal List** + **S-005 Journal Entry** with **F-004** and **F-005** (uses **D-005**).  
4. **B-004** Build **S-006 Ick List** with **F-006** (uses **D-006**).  
5. **B-005** Build **S-007 Breakup Reason** with **F-007** (uses **D-004**).  
6. **B-006** Create **S-008 Progress** with **F-008** and link to **S-009** (chart, **F-009**, uses **D-002, D-008**).  
7. **B-007** Add **S-012 Achievements** with **F-010** (uses **D-003**).  
8. **B-008** Build **S-010 AI Chat Support** with **F-011** (store short history in **D-010**).  
9. **B-009** Build **S-013 Text My Ex** with **F-013** (store messages in **D-011**).  
10. **B-010** Build **S-014 Resources** with **F-014** and link cards to **S-010**, **S-006**, **S-007**; *(optional)* add **F-015** using **D-012**.  
11. **B-011** Connect Home shortcuts: **Remember Why** card (**D-004**), Ick List, Progress, Support.  
12. **B-012** Polish: toasts for “Saved,” gentle haptics, empty states, readable colors, large tap targets.  
13. **B-013** Test all **US-001 → US-013** paths. Make basic app icon and screenshots.
