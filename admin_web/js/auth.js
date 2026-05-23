// ── Auth Module ──────────────────────────────────────────────────────────────

function signIn(email, password) {
    return auth.signInWithEmailAndPassword(email, password);
}

function signOut() {
    return auth.signOut().then(() => {
        window.location.href = "index.html";
    });
}

// Guard: redirect unauthenticated users away from dashboard
function guardDashboard() {
    auth.onAuthStateChanged((user) => {
        if (!user) window.location.href = "index.html";
    });
}

// Guard: redirect authenticated users away from login
function guardLogin() {
    auth.onAuthStateChanged((user) => {
        if (user) window.location.href = "dashboard.html";
    });
}
