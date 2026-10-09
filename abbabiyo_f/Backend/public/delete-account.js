// Delete-account form. Kept out of the HTML: the Content-Security-Policy
// (helmet) blocks inline scripts and onclick attributes.
// Enable/disable delete button based on checkbox
document
  .getElementById("confirmation")
  .addEventListener("change", function () {
    document.getElementById("deleteBtn").disabled = !this.checked;
  });

// Handle form submission
document
  .getElementById("deleteAccountForm")
  .addEventListener("submit", async function (e) {
    e.preventDefault();

    const phoneNumber = document.getElementById("phoneNumber").value;
    const reason = document.getElementById("reason").value;
    const confirmation = document.getElementById("confirmation").checked;

    if (!confirmation) {
      alert("Please confirm that you want to delete your account.");
      return;
    }

    if (!phoneNumber) {
      alert("Please enter your phone number.");
      return;
    }

    // Show final confirmation
    if (
      !confirm(
        "Are you absolutely sure you want to delete your account? This cannot be undone.",
      )
    ) {
      return;
    }

    try {
      const response = await fetch("/api/account-deletion-request", {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
        },
        body: JSON.stringify({
          phoneNumber,
          reason,
          timestamp: new Date().toISOString(),
        }),
      });

      if (response.ok) {
        document.getElementById("deleteAccountForm").innerHTML = `
                  <div style="text-align: center; padding: 20px;">
                      <h3 style="color: #2e7d32; margin-bottom: 15px;">✅ Request Submitted</h3>
                      <p>Your account deletion request has been submitted successfully.</p>
                      <p>We will process your request within 30 days and send a confirmation to your registered contact.</p>
                      <p style="margin-top: 20px; font-size: 0.9em; color: #666;">
                          If you change your mind, you can contact support before the deletion is processed.
                      </p>
                  </div>
              `;
      } else {
        throw new Error("Failed to submit request");
      }
    } catch (error) {
      alert(
        "There was an error submitting your request. Please try again or contact support.",
      );
      console.error("Error:", error);
    }
  });

document.getElementById("cancelBtn").addEventListener("click", function () {
  window.history.back() || (window.location.href = "/");
});
