/**
 * Main Single Page Application (SPA) Controller
 * Orchestrates:
 * 1. Authentication & Role-Based Access Control
 * 2. Child Registration with Pseudonymous Unique IDs
 * 3. Ethical Consent & Child Assent Flow
 * 4. Age-Appropriate Questionnaire Delivery (6-9, 10-13, 14-17)
 * 5. AI Scoring, Risk Classification & Flowchart Routing
 * 6. Tabs & Modals
 */

const App = {
  currentUser: null,
  activeChild: null,
  currentAgeGroup: "10-13",
  screeningAnswers: {},

  async init() {
    this.setupTabs();
    await this.checkAuth();
    this.loadEmergencyContacts();
  },

  // ============================================================================
  // TAB NAVIGATION
  // ============================================================================
  setupTabs() {
    const navButtons = document.querySelectorAll(".nav-btn");
    navButtons.forEach(btn => {
      btn.addEventListener("click", () => {
        const targetTab = btn.getAttribute("data-tab");
        this.switchTab(targetTab);
      });
    });
  },

  switchTab(tabId) {
    document.querySelectorAll(".nav-btn").forEach(b => b.classList.remove("active"));
    document.querySelectorAll(".tab-panel").forEach(p => p.classList.remove("active"));

    const activeBtn = document.querySelector(`.nav-btn[data-tab="${tabId}"]`);
    const activePanel = document.getElementById(tabId);

    if (activeBtn) activeBtn.classList.add("active");
    if (activePanel) activePanel.classList.add("active");

    if (tabId === "tabDashboard") {
      Dashboard.init();
    }
  },

  // ============================================================================
  // AUTHENTICATION (STEP 1)
  // ============================================================================
  async checkAuth() {
    try {
      const res = await fetch("/api/auth/me");
      const data = await res.json();
      if (data.authenticated) {
        this.currentUser = data.user;
        this.renderUserBadge();
      } else {
        // Auto-login with default NGO worker for effortless demo
        await this.loginUser("worker@shelter.org", "Worker@123");
      }
    } catch (e) {
      console.warn("Auth check failed:", e);
    }
  },

  async loginUser(identifier, password) {
    try {
      const res = await fetch("/api/auth/login", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ identifier, password })
      });
      const data = await res.json();
      if (res.ok) {
        this.currentUser = data.user;
        this.renderUserBadge();
        this.closeLoginModal();
      } else {
        alert(data.error || "Login failed");
      }
    } catch (e) {
      alert("Error connecting to authentication service.");
    }
  },

  renderUserBadge() {
    const badge = document.getElementById("authBadgeArea");
    if (!badge || !this.currentUser) return;

    badge.innerHTML = `
      <div class="auth-badge">
        <span style="font-size:0.85rem; font-weight:600;">👤 ${this.currentUser.full_name}</span>
        <span class="role-pill">${this.currentUser.role.replace('_', ' ')}</span>
        <button class="btn btn-sm btn-secondary" style="padding:0.2rem 0.5rem; font-size:0.75rem;" onclick="App.logout()">Logout</button>
      </div>
    `;
  },

  async logout() {
    await fetch("/api/auth/logout", { method: "POST" });
    this.currentUser = null;
    window.location.reload();
  },

  openLoginModal() {
    const modal = document.getElementById("modalAuth");
    if (modal) modal.classList.add("active");
  },

  closeLoginModal() {
    const modal = document.getElementById("modalAuth");
    if (modal) modal.classList.remove("active");
  },

  // ============================================================================
  // SCREENING FLOW WIZARD
  // ============================================================================
  goToWizardStep(stepNum) {
    document.querySelectorAll(".step-node").forEach(node => {
      const s = parseInt(node.getAttribute("data-step"));
      node.classList.remove("active");
      if (s < stepNum) node.classList.add("completed");
      else node.classList.remove("completed");
      if (s === stepNum) node.classList.add("active");
    });

    for (let i = 1; i <= 4; i++) {
      const content = document.getElementById(`wizardStepContent${i}`);
      if (content) content.style.display = (i === stepNum) ? "block" : "none";
    }
  },

  // STEP 1: REGISTER CHILD PROFILE
  async registerChildProfile() {
    const ageVal = document.getElementById("childAgeInput")?.value;
    const nickname = document.getElementById("childNicknameInput")?.value || "Friend";
    const gender = document.getElementById("childGenderInput")?.value || "prefer_not_to_say";
    const shelter = document.getElementById("childShelterInput")?.value || "Downtown Shelter";
    const notes = document.getElementById("childIntakeNotes")?.value || "";

    if (!ageVal) {
      alert("Please enter the child's age to proceed.");
      return;
    }

    try {
      const res = await fetch("/api/children", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          age: parseInt(ageVal),
          nickname,
          gender,
          shelter_location: shelter,
          notes
        })
      });

      const data = await res.json();
      if (!res.ok) {
        alert(data.error || "Registration failed");
        return;
      }

      this.activeChild = {
        id: data.child_id,
        pseudoId: data.pseudonymous_id,
        age: parseInt(ageVal),
        ageGroup: data.age_group,
        nickname: data.nickname
      };
      this.currentAgeGroup = data.age_group;

      // Update Consent & Screening UI indicators
      document.getElementById("consentChildDisplay").textContent = `${this.activeChild.pseudoId} (${this.activeChild.nickname}, Age ${this.activeChild.age})`;
      document.getElementById("screeningChildDisplay").textContent = `${this.activeChild.pseudoId} (Age Group: ${this.activeChild.ageGroup})`;

      // Proceed to Step 2: Consent
      this.goToWizardStep(2);

    } catch (e) {
      alert("Failed to register child profile.");
    }
  },

  // STEP 2: ETHICAL CONSENT & ASSENT
  playChildAssentAudio() {
    if ('speechSynthesis' in window) {
      const text = "Hello! We are here to listen and help you feel safe and happy. You can answer the questions or stop whenever you want. Everything is private!";
      const utterance = new SpeechSynthesisUtterance(text);
      utterance.pitch = 1.1;
      utterance.rate = 0.95;
      window.speechSynthesis.speak(utterance);
    } else {
      alert("Audio description: We want to check in on how you're feeling and help you feel safe. You can stop anytime!");
    }
  },

  async submitConsentAndAssent() {
    const guardianChecked = document.getElementById("consentGuardianCheck")?.checked;
    const childAssentChecked = document.getElementById("assentChildCheck")?.checked;
    const voluntaryChecked = document.getElementById("voluntaryAssentCheck")?.checked;
    const rel = document.getElementById("guardianRelationshipSelect")?.value || "Shelter Case Worker";
    const notes = document.getElementById("consentStaffNotes")?.value || "";

    if (!guardianChecked || !childAssentChecked || !voluntaryChecked) {
      alert("Ethical Requirement: Both Guardian Consent, Child Assent, and Voluntary Confirmation must be acknowledged.");
      return;
    }

    try {
      const res = await fetch("/api/consent", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          child_id: this.activeChild.id,
          guardian_consent_given: true,
          guardian_relationship: rel,
          guardian_notes: notes,
          child_assent_given: true,
          voluntary_acknowledged: true
        })
      });

      if (!res.ok) {
        const d = await res.json();
        alert(d.error || "Consent verification failed");
        return;
      }

      // Load Questionnaire & Go to Step 3
      await this.loadQuestionnaire(this.currentAgeGroup);
      this.goToWizardStep(3);

    } catch (e) {
      alert("Failed to record consent record.");
    }
  },

  // STEP 3: CONDUCT MENTAL HEALTH SCREENING
  async loadQuestionnaire(ageGroup) {
    try {
      const res = await fetch(`/api/questionnaire/${ageGroup}`);
      const data = await res.json();

      document.getElementById("questionnaireTitle").textContent = data.title;
      document.getElementById("questionnaireDesc").textContent = data.description;

      const container = document.getElementById("questionnaireQuestionsList");
      container.innerHTML = "";
      this.screeningAnswers = {};

      data.questions.forEach((q, idx) => {
        const item = document.createElement("div");
        item.className = "question-item";

        let optionsHtml = "";
        q.options.forEach(opt => {
          optionsHtml += `
            <button type="button" class="option-btn" data-qid="${q.id}" data-score="${opt.score}" onclick="App.selectOption('${q.id}', ${opt.score}, this)">
              ${opt.label}
            </button>
          `;
        });

        item.innerHTML = `
          <div class="question-text">
            <span>${idx + 1}. ${q.text}</span>
            ${q.is_critical ? '<span class="critical-badge">Safety Critical</span>' : ''}
          </div>
          <div class="options-row">
            ${optionsHtml}
          </div>
        `;
        container.appendChild(item);
      });

    } catch (e) {
      console.error("Error loading questionnaire:", e);
    }
  },

  selectOption(qid, score, btnEl) {
    this.screeningAnswers[qid] = score;
    const parentRow = btnEl.parentElement;
    parentRow.querySelectorAll(".option-btn").forEach(b => b.classList.remove("selected"));
    btnEl.classList.add("selected");
  },

  async submitScreening() {
    const questionsCount = document.querySelectorAll(".question-item").length;
    if (Object.keys(this.screeningAnswers).length < questionsCount) {
      if (!confirm("Some questions have not been answered. Proceed with current answers?")) {
        return;
      }
    }

    const obsNotes = document.getElementById("screeningObservations")?.value || "";

    try {
      const res = await fetch("/api/screenings", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          child_id: this.activeChild.id,
          age_group: this.currentAgeGroup,
          responses: this.screeningAnswers,
          observations: obsNotes
        })
      });

      const data = await res.json();
      if (!res.ok) {
        alert(data.error || "Screening submission error.");
        return;
      }

      // Step 4: Display AI Results & Flowchart Decision
      this.displayScreeningResults(data);
      this.goToWizardStep(4);

    } catch (e) {
      alert("Failed to submit screening.");
    }
  },

  // STEP 4: DISPLAY AI ANALYSIS & FLOWCHART DECISION
  displayScreeningResults(resultData) {
    const analysis = resultData.analysis;
    const nextStep = resultData.next_step;

    // Score & Risk Badge
    document.getElementById("resTotalScore").textContent = `${analysis.total_score} / ${analysis.max_score}`;
    
    const riskBadge = document.getElementById("resRiskLevelBadge");
    riskBadge.className = `risk-badge risk-${analysis.risk_level.toLowerCase()}`;
    riskBadge.textContent = `${analysis.risk_level} Risk`;

    // Domain Breakdown
    document.getElementById("resScoreInternalizing").textContent = analysis.internalizing_score;
    document.getElementById("resScoreExternalizing").textContent = analysis.externalizing_score;
    document.getElementById("resScoreAttention").textContent = analysis.attention_score;
    document.getElementById("resScoreTraumaSafety").textContent = analysis.trauma_safety_score;

    // AI Summary & Disclaimer
    document.getElementById("resAiSummaryText").textContent = analysis.ai_summary;
    document.getElementById("resDisclaimerText").textContent = analysis.clinical_disclaimer;

    // Flowchart Branch Decision Section
    const branchContainer = document.getElementById("flowchartBranchContainer");
    
    if (analysis.risk_level === "High") {
      branchContainer.innerHTML = `
        <div class="alert-banner alert-danger" style="flex-direction:column; gap:0.75rem;">
          <div style="font-size:1.15rem; font-weight:800;">🚨 HIGH RISK: IMMEDIATE SAFEGUARDING PROTOCOL ACTIVATED</div>
          <p>${nextStep.message}</p>
          <div style="background:#fff; border:1px solid #fecaca; border-radius:8px; padding:1rem; width:100%;">
            <strong>Safeguarding Protocol Checklist:</strong>
            <ul style="margin-top:0.5rem; margin-left:1.5rem; font-size:0.9rem;">
              ${nextStep.checklist.map(c => `<li>${c}</li>`).join('')}
            </ul>
          </div>
          <div style="margin-top:0.5rem; display:flex; gap:0.75rem; flex-wrap:wrap;">
            <a href="tel:1098" class="btn btn-danger">📞 Call Childline (1098)</a>
            <a href="tel:14416" class="btn btn-danger">📞 Call Tele-MANAS (14416)</a>
            <button class="btn btn-secondary" onclick="App.switchTab('tabDashboard')">View Counsellor Queue</button>
          </div>
        </div>
      `;
    } else if (analysis.risk_level === "Moderate") {
      branchContainer.innerHTML = `
        <div class="alert-banner alert-warning" style="flex-direction:column; gap:0.75rem;">
          <div style="font-size:1.1rem; font-weight:700;">📋 MODERATE RISK: REFER TO COUNSELLOR</div>
          <p>${nextStep.message}</p>
          <div style="display:flex; gap:0.75rem;">
            <button class="btn btn-primary" onclick="Dashboard.openActionModal(${nextStep.referral_id}, '${this.activeChild.pseudoId}', 'pending', '')">
              Schedule Counselling Session
            </button>
            <button class="btn btn-secondary" onclick="App.launchChatbot()">Provide Gentle Support Meanwhile</button>
          </div>
        </div>
      `;
    } else {
      branchContainer.innerHTML = `
        <div class="alert-banner alert-success" style="flex-direction:column; gap:0.75rem;">
          <div style="font-size:1.1rem; font-weight:700;">🌱 LOW RISK: PROVIDE AI-POWERED EMOTIONAL SUPPORT</div>
          <p>${nextStep.message}</p>
          <div style="display:flex; gap:0.75rem;">
            <button class="btn btn-success btn-lg" onclick="App.launchChatbot()">
              🦉 Launch Mimi Emotional Support Room
            </button>
          </div>
        </div>
      `;
    }
  },

  launchChatbot() {
    if (this.activeChild) {
      Chatbot.init(this.activeChild.id, this.activeChild.nickname);
    }
    this.switchTab("tabChatbot");
  },

  restartScreening() {
    this.activeChild = null;
    this.screeningAnswers = {};
    document.getElementById("childAgeInput").value = "";
    document.getElementById("childNicknameInput").value = "";
    document.getElementById("childIntakeNotes").value = "";
    this.goToWizardStep(1);
  },

  async loadEmergencyContacts() {
    try {
      const res = await fetch("/api/emergency-contacts");
      const data = await res.json();
      const list = data.emergency_contacts;
      const container = document.getElementById("emergencyContactsList");
      if (!container || !list) return;

      let html = "";
      Object.keys(list).forEach(k => {
        const item = list[k];
        html += `
          <div style="background:#fff; border:1px solid #fecaca; border-radius:8px; padding:1rem; margin-bottom:0.75rem;">
            <div style="display:flex; justify-content:space-between; align-items:center;">
              <div>
                <strong style="color:var(--danger-text); font-size:1rem;">${item.name}</strong>
                <p style="font-size:0.85rem; color:var(--text-muted);">${item.description}</p>
              </div>
              <a href="tel:${item.number}" class="btn btn-sm btn-danger" style="font-weight:700;">📞 ${item.number}</a>
            </div>
          </div>
        `;
      });
      container.innerHTML = html;
    } catch (e) {
      console.error("Emergency contacts load error:", e);
    }
  }
};

window.addEventListener("DOMContentLoaded", () => App.init());
