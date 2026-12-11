/**
 * Mimi AI Emotional Support Companion & Interactive Coping Tools
 * Supports:
 * - Empathetic chat with Mimi
 * - 4-7-8 Breathing Bubble Guide
 * - Feelings & Gratitude Journal
 * - 5-4-3-2-1 Grounding Sensory Detective Game
 * - Daily Positive Affirmations
 */

const Chatbot = {
  currentChildId: null,
  currentChildNickname: "Friend",
  breathingInterval: null,
  breathingStep: 0, // 0: inhale, 1: hold, 2: exhale
  breathingActive: false,

  affirmations: [
    "🌟 I am strong, brave, and doing the best I can.",
    "💛 My feelings are completely valid and normal.",
    "🛡️ I am safe right now, and caring people are here to help me.",
    "🌈 Even after the stormiest clouds, sunshine always returns.",
    "🧸 It is okay to ask for help whenever I feel heavy or overwhelmed.",
    "🎈 I matter to this world and my story is important."
  ],

  init(childId, nickname) {
    this.currentChildId = childId || 1;
    this.currentChildNickname = nickname || "Friend";
    const nameEl = document.getElementById("chatCompanionChildName");
    if (nameEl) nameEl.textContent = this.currentChildNickname;
    this.setupEventListeners();
  },

  setupEventListeners() {
    const sendBtn = document.getElementById("btnSendChat");
    const input = document.getElementById("chatInputText");

    if (sendBtn && input) {
      sendBtn.onclick = () => this.sendMessage();
      input.onkeypress = (e) => {
        if (e.key === "Enter") this.sendMessage();
      };
    }

    // Coping tool quick pills
    const pillBreathing = document.getElementById("pillToolBreathing");
    if (pillBreathing) pillBreathing.onclick = () => this.openBreathing();

    const pillJournal = document.getElementById("pillToolJournal");
    if (pillJournal) pillJournal.onclick = () => this.openJournal();

    const pillGrounding = document.getElementById("pillToolGrounding");
    if (pillGrounding) pillGrounding.onclick = () => this.openGrounding();

    const pillAffirm = document.getElementById("pillToolAffirm");
    if (pillAffirm) pillAffirm.onclick = () => this.openAffirmation();
  },

  async sendMessage(customText = null) {
    const input = document.getElementById("chatInputText");
    const text = customText || (input ? input.value.trim() : "");
    if (!text) return;

    if (input) input.value = "";
    this.appendMessage("child", text);

    // Show typing placeholder
    const typingId = this.showTypingIndicator();

    try {
      const res = await fetch("/api/chat/message", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          child_id: this.currentChildId,
          message: text
        })
      });

      const data = await res.json();
      this.removeTypingIndicator(typingId);

      if (data.reply) {
        this.appendMessage("ai", data.reply);
      }

      // Handle suggested action
      if (data.suggested_action === "open_breathing") {
        setTimeout(() => this.openBreathing(), 600);
      } else if (data.suggested_action === "open_journal") {
        setTimeout(() => this.openJournal(), 600);
      } else if (data.suggested_action === "open_grounding") {
        setTimeout(() => this.openGrounding(), 600);
      } else if (data.suggested_action === "open_affirmations") {
        setTimeout(() => this.openAffirmation(), 600);
      } else if (data.escalate) {
        // High distress detected in chat: show emergency safeguarding banner
        const alertBox = document.getElementById("chatSafeguardingAlert");
        if (alertBox) alertBox.style.display = "flex";
      }

    } catch (err) {
      this.removeTypingIndicator(typingId);
      this.appendMessage("ai", "I'm right here with you, friend! Sometimes my connection wobbles, but remember you can always talk to your shelter worker nearby.");
    }
  },

  appendMessage(sender, text) {
    const container = document.getElementById("chatMessagesArea");
    if (!container) return;

    const div = document.createElement("div");
    div.className = `message-bubble ${sender === "child" ? "message-user" : "message-ai"}`;
    div.innerHTML = text.replace(/\n/g, "<br>");
    container.appendChild(div);
    container.scrollTop = container.scrollHeight;
  },

  showTypingIndicator() {
    const container = document.getElementById("chatMessagesArea");
    if (!container) return null;

    const id = "typing-" + Date.now();
    const div = document.createElement("div");
    div.id = id;
    div.className = "message-bubble message-ai";
    div.style.fontStyle = "italic";
    div.style.opacity = "0.7";
    div.textContent = "Mimi is typing gently... 🦉";
    container.appendChild(div);
    container.scrollTop = container.scrollHeight;
    return id;
  },

  removeTypingIndicator(id) {
    if (!id) return;
    const el = document.getElementById(id);
    if (el) el.remove();
  },

  // ============================================================================
  // COPING TOOL 1: 4-7-8 CALM BREATHING
  // ============================================================================
  openBreathing() {
    const modal = document.getElementById("modalBreathing");
    if (modal) modal.classList.add("active");
    this.startBreathingCycle();
  },

  closeBreathing() {
    const modal = document.getElementById("modalBreathing");
    if (modal) modal.classList.remove("active");
    this.stopBreathingCycle();
  },

  startBreathingCycle() {
    this.breathingActive = true;
    const circle = document.getElementById("breathingOuterCircle");
    const text = document.getElementById("breathingStateText");
    const count = document.getElementById("breathingCountText");

    const phases = [
      { text: "Breathe In Slowly... 🌬️", duration: 4, scale: "scale(1.35)", innerText: "Inhale" },
      { text: "Hold Softly... 🌸", duration: 7, scale: "scale(1.35)", innerText: "Hold" },
      { text: "Breathe Out Gently... 🎈", duration: 8, scale: "scale(1.0)", innerText: "Exhale" }
    ];

    let currentPhase = 0;
    let secondsLeft = phases[currentPhase].duration;

    const tick = () => {
      if (!this.breathingActive) return;

      if (text) text.textContent = phases[currentPhase].text;
      if (count) count.textContent = `${secondsLeft}s`;
      if (circle) circle.style.transform = phases[currentPhase].scale;

      secondsLeft--;
      if (secondsLeft < 0) {
        currentPhase = (currentPhase + 1) % phases.length;
        secondsLeft = phases[currentPhase].duration;
      }
    };

    tick();
    if (this.breathingInterval) clearInterval(this.breathingInterval);
    this.breathingInterval = setInterval(tick, 1000);
  },

  stopBreathingCycle() {
    this.breathingActive = false;
    if (this.breathingInterval) {
      clearInterval(this.breathingInterval);
      this.breathingInterval = null;
    }
  },

  async finishBreathing() {
    this.closeBreathing();
    await fetch("/api/support-session", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        child_id: this.currentChildId,
        coping_tool_used: "breathing",
        mood_before: "tense",
        mood_after: "calm",
        notes: "Completed 4-7-8 breathing exercise."
      })
    });
    this.appendMessage("ai", "Well done on taking deep, calming breaths! How does your body feel now? 🎈");
  },

  // ============================================================================
  // COPING TOOL 2: FEELINGS & GRATITUDE JOURNAL
  // ============================================================================
  openJournal() {
    const modal = document.getElementById("modalJournal");
    if (modal) modal.classList.add("active");
  },

  closeJournal() {
    const modal = document.getElementById("modalJournal");
    if (modal) modal.classList.remove("active");
  },

  async saveJournal() {
    const textEl = document.getElementById("journalEntryText");
    const moodEl = document.querySelector(".mood-sticker.selected");
    const entry = textEl ? textEl.value.trim() : "";
    const mood = moodEl ? moodEl.getAttribute("data-mood") : "neutral";

    if (!entry) {
      alert("Please write or type a thought before saving!");
      return;
    }

    try {
      await fetch("/api/support-session", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          child_id: this.currentChildId,
          coping_tool_used: "journaling",
          mood_before: mood,
          mood_after: "lighter",
          journal_entry: entry,
          notes: "Child logged thoughts in Feelings Journal"
        })
      });

      this.closeJournal();
      if (textEl) textEl.value = "";
      this.appendMessage("ai", `I saved your journal entry safely in your private book. 📓 Thank you for expressing yourself so beautifully!`);
    } catch (e) {
      alert("Could not save journal entry. Please try again.");
    }
  },

  // ============================================================================
  // COPING TOOL 3: 5-4-3-2-1 GROUNDING GAME
  // ============================================================================
  openGrounding() {
    const modal = document.getElementById("modalGrounding");
    if (modal) modal.classList.add("active");
  },

  closeGrounding() {
    const modal = document.getElementById("modalGrounding");
    if (modal) modal.classList.remove("active");
  },

  async finishGrounding() {
    this.closeGrounding();
    await fetch("/api/support-session", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        child_id: this.currentChildId,
        coping_tool_used: "grounding",
        mood_before: "distracted",
        mood_after: "grounded",
        notes: "Completed 5-4-3-2-1 sensory grounding exercise."
      })
    });
    this.appendMessage("ai", "Awesome detective work! 🕵️ You grounded your senses in the present moment.");
  },

  // ============================================================================
  // COPING TOOL 4: POSITIVE AFFIRMATIONS
  // ============================================================================
  openAffirmation() {
    const modal = document.getElementById("modalAffirmation");
    const textEl = document.getElementById("affirmationCardText");
    if (textEl) {
      const rand = this.affirmations[Math.floor(Math.random() * this.affirmations.length)];
      textEl.textContent = rand;
    }
    if (modal) modal.classList.add("active");
  },

  closeAffirmation() {
    const modal = document.getElementById("modalAffirmation");
    if (modal) modal.classList.remove("active");
  },

  nextAffirmation() {
    const textEl = document.getElementById("affirmationCardText");
    if (textEl) {
      const rand = this.affirmations[Math.floor(Math.random() * this.affirmations.length)];
      textEl.textContent = rand;
    }
  }
};
