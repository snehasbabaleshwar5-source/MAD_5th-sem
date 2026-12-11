/**
 * Counsellor Dashboard & Visual Analytics (Chart.js)
 * Implements:
 * - Real-time statistics aggregation
 * - Risk distribution, age vulnerability, and domain breakdown charts
 * - Active counsellor referrals management & scheduling
 * - Emergency safeguarding queue
 * - Follow-up longitudinal tracking
 */

const Dashboard = {
  charts: {},

  async init() {
    await this.loadStats();
    await this.loadReferrals();
    await this.loadFollowUps();
  },

  async loadStats() {
    try {
      const res = await fetch("/api/dashboard/stats");
      const data = await res.json();

      // Update Metric Counters
      document.getElementById("statTotalChildren").textContent = data.total_children || 0;
      document.getElementById("statTotalScreenings").textContent = data.total_screenings || 0;
      document.getElementById("statLowRisk").textContent = data.risk_breakdown?.Low || 0;
      document.getElementById("statModRisk").textContent = data.risk_breakdown?.Moderate || 0;
      document.getElementById("statHighRisk").textContent = data.risk_breakdown?.High || 0;
      document.getElementById("statPendingRefs").textContent = data.referral_stats?.pending || 0;

      // Render Charts
      this.renderRiskChart(data.risk_breakdown);
      this.renderAgeChart(data.age_distribution);
      this.renderDomainRadarChart(data.symptom_averages);

      // Render Urgent Alerts
      this.renderUrgentAlerts(data.urgent_cases);

    } catch (err) {
      console.error("Error loading dashboard stats:", err);
    }
  },

  renderRiskChart(riskData = {}) {
    const ctx = document.getElementById("chartRiskDist")?.getContext("2d");
    if (!ctx) return;

    if (this.charts.risk) this.charts.risk.destroy();

    this.charts.risk = new Chart(ctx, {
      type: "doughnut",
      data: {
        labels: ["Low Risk", "Moderate Risk", "High Risk"],
        datasets: [{
          data: [riskData.Low || 0, riskData.Moderate || 0, riskData.High || 0],
          backgroundColor: ["#10b981", "#f59e0b", "#ef4444"],
          borderWidth: 2,
          borderColor: "#ffffff"
        }]
      },
      options: {
        responsive: true,
        maintainAspectRatio: false,
        plugins: {
          legend: { position: "bottom" },
          tooltip: {
            callbacks: {
              label: function(item) {
                return ` ${item.label}: ${item.raw} children`;
              }
            }
          }
        },
        cutout: "65%"
      }
    });
  },

  renderAgeChart(ageData = {}) {
    const ctx = document.getElementById("chartAgeDist")?.getContext("2d");
    if (!ctx) return;

    if (this.charts.age) this.charts.age.destroy();

    this.charts.age = new Chart(ctx, {
      type: "bar",
      data: {
        labels: ["Ages 6-9", "Ages 10-13", "Ages 14-17"],
        datasets: [{
          label: "Children Screened",
          data: [ageData["6-9"] || 0, ageData["10-13"] || 0, ageData["14-17"] || 0],
          backgroundColor: ["#818cf8", "#38bdf8", "#c084fc"],
          borderRadius: 6
        }]
      },
      options: {
        responsive: true,
        maintainAspectRatio: false,
        plugins: {
          legend: { display: false }
        },
        scales: {
          y: {
            beginAtZero: true,
            ticks: { stepSize: 1 }
          }
        }
      }
    });
  },

  renderDomainRadarChart(domainAverages = {}) {
    const ctx = document.getElementById("chartDomainRadar")?.getContext("2d");
    if (!ctx) return;

    if (this.charts.radar) this.charts.radar.destroy();

    const labels = ["Internalizing (Mood)", "Externalizing (Behavior)", "Attention & Focus", "Trauma & Safety"];
    const values = [
      domainAverages.Internalizing || 0,
      domainAverages.Externalizing || 0,
      domainAverages.Attention || 0,
      domainAverages["Trauma & Safety"] || 0
    ];

    this.charts.radar = new Chart(ctx, {
      type: "radar",
      data: {
        labels: labels,
        datasets: [{
          label: "Average Symptom Intensity",
          data: values,
          backgroundColor: "rgba(79, 70, 229, 0.2)",
          borderColor: "#4f46e5",
          pointBackgroundColor: "#4f46e5",
          borderWidth: 2
        }]
      },
      options: {
        responsive: true,
        maintainAspectRatio: false,
        scales: {
          r: {
            angleLines: { color: "#e2e8f0" },
            suggestedMin: 0,
            suggestedMax: 6
          }
        }
      }
    });
  },

  renderUrgentAlerts(urgentCases = []) {
    const container = document.getElementById("urgentSafeguardingQueue");
    if (!container) return;

    if (!urgentCases || urgentCases.length === 0) {
      container.innerHTML = `
        <div class="alert-banner alert-success" style="margin-bottom:0;">
          <span>✅ No active emergency safeguarding alerts. All high-risk cases stabilized.</span>
        </div>
      `;
      return;
    }

    let html = "";
    urgentCases.forEach(c => {
      html += `
        <div class="alert-banner alert-danger" style="display:flex; justify-content:space-between; align-items:center;">
          <div>
            <strong>🚨 HIGH RISK SAFEGUARDING CASE: ${c.pseudonymous_id} (${c.nickname || 'Child'}, Age ${c.age})</strong>
            <div style="font-size:0.85rem; margin-top:0.25rem;">
              Location: ${c.shelter_location} | Screening Score: ${c.total_score}/${c.max_score} | Priority: <b>${c.priority}</b>
            </div>
            <div style="font-size:0.8rem; opacity:0.9; margin-top:0.2rem;">
              ${c.referral_notes}
            </div>
          </div>
          <div style="display:flex; gap:0.5rem;">
            <button class="btn btn-sm btn-danger" onclick="Dashboard.openActionModal(${c.id}, '${c.pseudonymous_id}')">
              Manage Intervention
            </button>
          </div>
        </div>
      `;
    });
    container.innerHTML = html;
  },

  async loadReferrals() {
    const tableBody = document.getElementById("tableReferralsBody");
    if (!tableBody) return;

    try {
      const res = await fetch("/api/referrals");
      const data = await res.json();
      const refs = data.referrals || [];

      if (refs.length === 0) {
        tableBody.innerHTML = `<tr><td colspan="7" style="text-align:center; padding:1.5rem; color:var(--text-muted);">No active referrals found.</td></tr>`;
        return;
      }

      let rows = "";
      refs.forEach(r => {
        const priorityBadge = r.priority === 'Emergency' 
          ? `<span class="risk-badge risk-high">Emergency</span>`
          : `<span class="risk-badge risk-moderate">${r.priority}</span>`;

        const statusBadge = r.status === 'completed'
          ? `<span class="risk-badge risk-low">Completed</span>`
          : (r.status === 'scheduled' ? `<span class="risk-badge" style="background:#e0f2fe; color:#0369a1;">Scheduled</span>` : `<span class="risk-badge risk-moderate">Pending</span>`);

        rows += `
          <tr>
            <td><strong>${r.pseudonymous_id}</strong></td>
            <td>${r.nickname || '-'} (Age ${r.age})</td>
            <td>${priorityBadge}</td>
            <td>${statusBadge}</td>
            <td>${r.assigned_counsellor_name || 'Unassigned'}</td>
            <td>${r.scheduled_date || 'Not Scheduled'}</td>
            <td>
              <button class="btn btn-sm btn-primary" onclick="Dashboard.openActionModal(${r.id}, '${r.pseudonymous_id}', '${r.status}', '${r.scheduled_date || ''}')">
                Update
              </button>
            </td>
          </tr>
        `;
      });
      tableBody.innerHTML = rows;

    } catch (e) {
      console.error("Error loading referrals:", e);
    }
  },

  async loadFollowUps() {
    const tableBody = document.getElementById("tableFollowUpBody");
    if (!tableBody) return;

    try {
      const res = await fetch("/api/follow-ups");
      const data = await res.json();
      const list = data.follow_ups || [];

      if (list.length === 0) {
        tableBody.innerHTML = `<tr><td colspan="5" style="text-align:center; padding:1.5rem; color:var(--text-muted);">No follow-ups scheduled.</td></tr>`;
        return;
      }

      let rows = "";
      list.forEach(f => {
        rows += `
          <tr>
            <td><strong>${f.pseudonymous_id}</strong> (${f.nickname || '-'})</td>
            <td>${f.shelter_location}</td>
            <td><b>${f.scheduled_date}</b></td>
            <td><span class="risk-badge ${f.status === 'completed' ? 'risk-low' : 'risk-moderate'}">${f.status}</span></td>
            <td>${f.notes || 'Routine check-in'}</td>
          </tr>
        `;
      });
      tableBody.innerHTML = rows;
    } catch (e) {
      console.error("Error loading followups:", e);
    }
  },

  openActionModal(refId, pseudoId, currentStatus, currentSched) {
    const modal = document.getElementById("modalReferralAction");
    if (!modal) return;

    document.getElementById("refModalChildId").textContent = pseudoId;
    document.getElementById("refModalIdHidden").value = refId;
    if (currentStatus) document.getElementById("refModalStatus").value = currentStatus;
    if (currentSched) document.getElementById("refModalDate").value = currentSched;

    modal.classList.add("active");
  },

  closeActionModal() {
    const modal = document.getElementById("modalReferralAction");
    if (modal) modal.classList.remove("active");
  },

  async saveReferralAction() {
    const refId = document.getElementById("refModalIdHidden").value;
    const status = document.getElementById("refModalStatus").value;
    const schedDate = document.getElementById("refModalDate").value;
    const notes = document.getElementById("refModalNotes").value;

    try {
      await fetch(`/api/referrals/${refId}`, {
        method: "PUT",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          status: status,
          scheduled_date: schedDate,
          referral_notes: notes
        })
      });

      this.closeActionModal();
      await this.loadStats();
      await this.loadReferrals();
      alert("Referral updated successfully!");
    } catch (e) {
      alert("Error updating referral.");
    }
  }
};
