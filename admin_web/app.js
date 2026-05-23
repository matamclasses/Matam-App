// ─── Firebase Setup ─────────────────────────────────────────────────────────
import { initializeApp } from 'https://www.gstatic.com/firebasejs/10.12.0/firebase-app.js';
import { getAuth, signOut, onAuthStateChanged } from 'https://www.gstatic.com/firebasejs/10.12.0/firebase-auth.js';
import {
  getFirestore, collection, addDoc, getDocs, deleteDoc, doc, setDoc,
  query, orderBy, onSnapshot, serverTimestamp, where, updateDoc, arrayUnion, arrayRemove
} from 'https://www.gstatic.com/firebasejs/10.12.0/firebase-firestore.js';

const firebaseConfig = {
  apiKey: "AIzaSyBcwm8KEQCxnt2g6JlwrO5t75EBE8pbMbM",
  authDomain: "matam-app.firebaseapp.com",
  projectId: "matam-app",
  storageBucket: "matam-app.firebasestorage.app",
  messagingSenderId: "657450837125",
  appId: "1:657450837125:web:1b18cd382dcbff381875ec",
  measurementId: "G-DCH6S2FRJ4"
};

const app = initializeApp(firebaseConfig);
const auth = getAuth(app);
const db = getFirestore(app);

// ─── Auth Guard ──────────────────────────────────────────────────────────────
onAuthStateChanged(auth, async (user) => {
  if (!user) { window.location.href = 'login.html'; return; }
  try {
    const snap = await getDocs(query(collection(db, 'admin_emails'), where('email', '==', user.email)));
    if (snap.empty) { await signOut(auth); window.location.href = 'login.html'; return; }
  } catch { window.location.href = 'login.html'; return; }

  document.getElementById('adminEmail').textContent = user.email;
  document.getElementById('adminAvatar').textContent = user.email.charAt(0).toUpperCase();
  initDashboard();
});

// ─── Globals ─────────────────────────────────────────────────────────────────
let questions = [];
let chaptersCache = [];
window.currentClass = "6";

// ─── Tab Navigation ──────────────────────────────────────────────────────────
window.selectClass = function(cls) {
  window.currentClass = cls;
  document.querySelectorAll('.class-pill').forEach(b => {
    b.classList.remove('btn-primary');
    b.classList.add('btn-outline');
  });
  document.querySelector(`.class-pill[data-class="${cls}"]`).classList.remove('btn-outline');
  document.querySelector(`.class-pill[data-class="${cls}"]`).classList.add('btn-primary');
  
  document.querySelectorAll('.lbl-class').forEach(el => el.textContent = cls);
  
  // Re-render UI based on new class filter
  if(window.lastChaptersSnap) renderChapters(window.lastChaptersSnap);
  if(window.lastChaptersSnap) renderLessons(window.lastChaptersSnap);
  if(window.lastTestsSnap) renderTests(window.lastTestsSnap);
  populateChapterDropdown();
};

window.switchTab = function(tab) {
  document.querySelectorAll('.tab-content').forEach(t => t.classList.remove('active'));
  document.querySelectorAll('.nav-item').forEach(n => n.classList.remove('active'));
  document.getElementById('tab-' + tab).classList.add('active');
  document.querySelector(`[data-tab="${tab}"]`).classList.add('active');
};

// ─── Logout ──────────────────────────────────────────────────────────────────
window.logoutAdmin = async function() {
  await signOut(auth);
  window.location.href = 'login.html';
};

// ─── Toast ───────────────────────────────────────────────────────────────────
function showToast(msg, type = 'success') {
  const toast = document.getElementById('toast');
  toast.textContent = msg;
  toast.className = 'toast ' + type + ' show';
  setTimeout(() => toast.classList.remove('show'), 3000);
}

// ─── Number Stepper ──────────────────────────────────────────────────────────
window.stepNumber = function(id, delta) {
  const input = document.getElementById(id);
  const val = parseInt(input.value) + delta;
  if (val >= 1) input.value = val;
};

// ─── Button Loading ──────────────────────────────────────────────────────────
function setLoading(btnId, loading) {
  const btn = document.getElementById(btnId);
  if (loading) { btn.classList.add('loading'); btn.disabled = true; }
  else { btn.classList.remove('loading'); btn.disabled = false; }
}

// ─── Init Dashboard ───────────────────────────────────────────────────────────
function initDashboard() {
  listenChapters();
  listenLessons();
  listenTests();
  listenNotifications();
  listenUsers();
  listenPromoVideo();
}

// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
//  CHAPTERS
//  Writes to 'chapters' collection (matches Flutter ChaptersScreen)
// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
window.saveChapter = async function(e) {
  e.preventDefault();
  setLoading('chapterBtn', true);
  try {
    await addDoc(collection(db, 'chapters'), {
      title: document.getElementById('ch_title').value.trim(),
      description: document.getElementById('ch_desc').value.trim(),
      subject: document.getElementById('ch_subject').value,
      class_level: window.currentClass,
      board_type: document.getElementById('ch_board').value,
      order: parseInt(document.getElementById('ch_module').value),
      // Initialize empty video arrays for Flutter to consume
      basics_videos: [],
      exercise_videos: [],
      createdAt: serverTimestamp()
    });
    document.getElementById('chapterForm').reset();
    document.getElementById('ch_module').value = '1';
    showToast('Chapter published! ✅');
  } catch (err) {
    showToast('Error: ' + err.message, 'error');
  }
  setLoading('chapterBtn', false);
};

function listenChapters() {
  // Read from 'chapters' collection (matches Flutter)
  const q = query(collection(db, 'chapters'), orderBy('createdAt', 'desc'));
  onSnapshot(q, (snap) => {
    chaptersCache = snap.docs.map(d => ({ id: d.id, ...d.data() }));
    renderChapters(snap);
    renderLessons(snap);
    populateChapterDropdown();
  });
}

function renderChapters(snap) {
  window.lastChaptersSnap = snap;
  const container = document.getElementById('chaptersList');
  if (snap.empty) { container.innerHTML = '<div class="empty-state">No chapters yet</div>'; return; }
  container.innerHTML = snap.docs.filter(d => d.data().class_level === window.currentClass).map(d => {
    const data = d.data();
    const total = (data.basics_videos?.length || 0) + (data.exercise_videos?.length || 0);
    return `<div class="list-item">
      <div class="list-item-icon">📚</div>
      <div class="list-item-info">
        <div class="list-item-title">${esc(data.title)}</div>
        <div class="list-item-meta">${esc(data.subject || 'Mathematics')} • Class ${esc(data.class_level)} • ${esc(data.board_type)} • Order ${data.order || '—'} • ${total} video(s)</div>
      </div>
      <button class="delete-btn" onclick="deleteItem('chapters','${d.id}')" title="Delete">🗑</button>
    </div>`;
  }).join('');
}

function populateChapterDropdown() {
  const sel = document.getElementById('ls_course');
  const currentVal = sel.value;
  sel.innerHTML = '<option value="">— Choose a chapter —</option>' +
    chaptersCache.filter(c => c.class_level === window.currentClass).map(c => `<option value="${c.id}">${esc(c.title)} (${esc(c.subject || 'Math')} • Cl.${esc(c.class_level)})</option>`).join('');
  if (currentVal) sel.value = currentVal;
}

// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
//  LESSONS (VIDEOS)
//  Appends {title, url} into the chapter doc's video array using arrayUnion.
//  Flutter reads: chapters/{id}.basics_videos / concepts_videos / exercise_videos
// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
window.saveLesson = async function(e) {
  e.preventDefault();
  const chapterId = document.getElementById('ls_course').value;
  if (!chapterId) { showToast('Please select a chapter', 'error'); return; }

  const sectionKey = document.getElementById('ls_section').value; // basics_videos | concepts_videos | exercise_videos
  const title = document.getElementById('ls_title').value.trim();
  const url = document.getElementById('ls_video').value.trim();

  if (!sectionKey || !title || !url) {
    showToast('Please fill all required fields', 'error'); return;
  }

  setLoading('lessonBtn', true);
  try {
    // Append video object to the appropriate array inside the chapter document
    await updateDoc(doc(db, 'chapters', chapterId), {
      [sectionKey]: arrayUnion({ title, url })
    });
    document.getElementById('lessonForm').reset();
    showToast('Video added to chapter! ✅');
  } catch (err) {
    showToast('Error: ' + err.message, 'error');
  }
  setLoading('lessonBtn', false);
};

function listenLessons() {
  // Handled by listenChapters to avoid duplicate listeners.
}

window.renderLessons = function(snap) {
  const container = document.getElementById('lessonsList');
  const filteredDocs = snap.docs.filter(d => d.data().class_level === window.currentClass);
  if (filteredDocs.length === 0) { container.innerHTML = '<div class="empty-state">No lessons for this class</div>'; return; }

  let html = '';
  filteredDocs.forEach(d => {
    const data = d.data();
    const sections = [
      { key: 'basics_videos', label: '📗 Basics', videos: data.basics_videos || [] },
      { key: 'exercise_videos', label: '✏️ Exercises', videos: data.exercise_videos || [] },
    ];
    sections.forEach(sec => {
      sec.videos.forEach((v, idx) => {
        html += `<div class="list-item">
          <div class="list-item-icon">🎬</div>
          <div class="list-item-info">
            <div class="list-item-title">${esc(v.title)}</div>
            <div class="list-item-meta">${esc(data.title)} • ${sec.label}</div>
          </div>
          <button class="delete-btn" onclick="deleteVideo('${d.id}','${sec.key}',${idx})" title="Delete">🗑</button>
        </div>`;
      });
    });
  });
  container.innerHTML = html || '<div class="empty-state">No videos for this class</div>';
};

// Delete a specific video from a chapter's array
window.deleteVideo = async function(chapterId, sectionKey, videoIndex) {
  const chapter = chaptersCache.find(c => c.id === chapterId);
  if (!chapter) return;
  const videoToRemove = chapter[sectionKey]?.[videoIndex];
  if (!videoToRemove) return;
  if (!confirm('Delete this video?')) return;
  try {
    await updateDoc(doc(db, 'chapters', chapterId), {
      [sectionKey]: arrayRemove(videoToRemove)
    });
    showToast('Video deleted ✅');
  } catch (err) {
    showToast('Error: ' + err.message, 'error');
  }
};

// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
//  TESTS
// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
window.addQuestion = function() {
  questions.push({ question: '', options: ['', '', '', ''], answer_index: 0 });
  renderQuestions();
};

function renderQuestions() {
  const container = document.getElementById('questionsContainer');
  container.innerHTML = questions.map((q, qi) => `
    <div class="question-card">
      <div class="question-header">
        <span class="question-num">Q${qi + 1}</span>
        <button type="button" class="question-delete" onclick="removeQuestion(${qi})">✕</button>
      </div>
      <input class="question-input" placeholder="Type your question here..."
             value="${esc(q.question)}" onchange="updateQuestion(${qi}, 'question', this.value)">
      ${q.options.map((opt, oi) => `
        <div class="option-row">
          <input type="radio" name="q${qi}_answer" ${q.answer_index === oi ? 'checked' : ''}
                 onchange="updateQuestion(${qi}, 'answer', ${oi})">
          <input type="text" placeholder="Option ${['A','B','C','D'][oi]}"
                 value="${esc(opt)}" onchange="updateOption(${qi}, ${oi}, this.value)">
        </div>
      `).join('')}
      <div class="question-hint">● Select the correct answer using the radio button</div>
    </div>
  `).join('');
}

window.removeQuestion = function(qi) {
  questions.splice(qi, 1);
  renderQuestions();
};

window.updateQuestion = function(qi, field, value) {
  if (field === 'question') questions[qi].question = value;
  else if (field === 'answer') questions[qi].answer_index = value;
};

window.updateOption = function(qi, oi, value) {
  questions[qi].options[oi] = value;
};

window.saveTest = async function(e) {
  e.preventDefault();
  const title = document.getElementById('ts_title').value.trim();
  if (!title || questions.length === 0) {
    showToast('Add a title and at least one question', 'error');
    return;
  }
  setLoading('testBtn', true);
  try {
    await addDoc(collection(db, 'tests'), {
      title: title,
      class_level: window.currentClass,
      board_type: document.getElementById('ts_board').value,
      difficulty: document.getElementById('ts_difficulty').value,
      questions: questions.map(q => ({ ...q })),
      createdAt: serverTimestamp()
    });
    document.getElementById('ts_title').value = '';
    questions = [];
    renderQuestions();
    showToast('Test published! ✅');
  } catch (err) {
    showToast('Error: ' + err.message, 'error');
  }
  setLoading('testBtn', false);
};

function listenTests() {
  const q = query(collection(db, 'tests'), orderBy('createdAt', 'desc'));
  onSnapshot(q, (snap) => {
    const container = document.getElementById('testsList');
    if (snap.empty) { container.innerHTML = '<div class="empty-state">No tests yet</div>'; return; }
    container.innerHTML = snap.docs.filter(d => d.data().class_level === window.currentClass).map(d => {
      const data = d.data();
      const qCount = data.questions ? data.questions.length : 0;
      return `<div class="list-item">
        <div class="list-item-icon">📝</div>
        <div class="list-item-info">
          <div class="list-item-title">${esc(data.title)}</div>
          <div class="list-item-meta">Class ${esc(data.class_level)} • ${esc(data.board_type)} • ${esc(data.difficulty)} • ${qCount} Q</div>
        </div>
        <button class="delete-btn" onclick="deleteItem('tests','${d.id}')" title="Delete">🗑</button>
      </div>`;
    }).join('');
  });
}

// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
//  NOTIFICATIONS
//  Fan-out to every user's profiles/{uid}/notifications subcollection
//  so Flutter's getNotificationsStream() picks them up.
// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
window.sendNotification = async function(e) {
  e.preventDefault();
  setLoading('notifBtn', true);
  const title = document.getElementById('nf_title').value.trim();
  const body = document.getElementById('nf_body').value.trim();
  try {
    // 1. Get all user profiles
    const profilesSnap = await getDocs(collection(db, 'profiles'));

    // 2. Fan-out: write notification to each user's subcollection
    const fanOutPromises = profilesSnap.docs.map(profileDoc =>
      addDoc(collection(db, 'profiles', profileDoc.id, 'notifications'), {
        title,
        body,
        type: 'admin',
        isRead: false,
        createdAt: serverTimestamp()
      })
    );
    await Promise.all(fanOutPromises);

    // 3. Save to global_notifications for admin history
    await addDoc(collection(db, 'global_notifications'), {
      title,
      body,
      sentToCount: profilesSnap.size,
      createdAt: serverTimestamp()
    });

    document.getElementById('notifForm').reset();
    showToast(`Notification sent to ${profilesSnap.size} user(s)! ✅`);
  } catch (err) {
    showToast('Error: ' + err.message, 'error');
  }
  setLoading('notifBtn', false);
};

function listenNotifications() {
  const q = query(collection(db, 'global_notifications'), orderBy('createdAt', 'desc'));
  onSnapshot(q, (snap) => {
    const container = document.getElementById('notifsList');
    if (snap.empty) { container.innerHTML = '<div class="empty-state">No notifications sent yet</div>'; return; }
    container.innerHTML = snap.docs.filter(d => d.data().class_level === window.currentClass).map(d => {
      const data = d.data();
      const ts = data.createdAt?.toDate();
      const time = ts ? `${ts.getDate()}/${ts.getMonth()+1}/${ts.getFullYear()} ${ts.getHours()}:${String(ts.getMinutes()).padStart(2,'0')}` : '';
      return `<div class="list-item">
        <div class="list-item-icon">🔔</div>
        <div class="list-item-info">
          <div class="list-item-title">${esc(data.title)}</div>
          <div class="list-item-meta">${esc(data.body)}${time ? ' • ' + time : ''}${data.sentToCount ? ' • ' + data.sentToCount + ' users' : ''}</div>
        </div>
        <button class="delete-btn" onclick="deleteItem('global_notifications','${d.id}')" title="Delete">🗑</button>
      </div>`;
    }).join('');
  });
}

// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
//  SHARED
// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
window.deleteItem = async function(col, id) {
  if (!confirm('Are you sure you want to delete this?')) return;
  try {
    await deleteDoc(doc(db, col, id));
    showToast('Deleted ✅');
  } catch (err) {
    showToast('Error: ' + err.message, 'error');
  }
};

function esc(str) {
  if (!str) return '';
  const d = document.createElement('div');
  d.textContent = str;
  return d.innerHTML;
}

// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
//  USERS — Real-time signup & subscription analytics
// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
function listenUsers() {
  const tbody   = document.getElementById('usersTableBody');
  const statT   = document.getElementById('statTotal');
  const statP   = document.getElementById('statPaid');
  const statF   = document.getElementById('statFree');
  const statB   = document.getElementById('statBoards');

  onSnapshot(collection(db, 'profiles'), snap => {
    const users = snap.docs.map(d => ({ id: d.id, ...d.data() }));

    // ─ Stats ───────────────────────────────────────────────────────────────────
    const totalCount = users.length;
    const paidCount  = users.filter(u => {
      const sub = u.subscription;
      return sub && sub.status === 'active';
    }).length;
    const freeCount  = totalCount - paidCount;
    const boards     = new Set(users.map(u => u.board).filter(Boolean)).size;

    statT.textContent = totalCount;
    statP.textContent = paidCount;
    statF.textContent = freeCount;
    statB.textContent = boards;

    // ─ Table rows ──────────────────────────────────────────────────────────
    if (users.length === 0) {
      tbody.innerHTML = `<tr><td colspan="8" style="text-align:center;padding:32px;color:var(--text-muted)">No users have signed up yet.</td></tr>`;
      return;
    }
    tbody.innerHTML = users.map((u, i) => {
      const sub     = u.subscription || {};
      const isPaid  = sub.status === 'active';
      const plan    = sub.plan || 'Free Plan';
      const expiry  = sub.expiry_date ? new Date(sub.expiry_date.seconds * 1000).toLocaleDateString() : '—';
      const joined  = u.updatedAt ? new Date(u.updatedAt.seconds * 1000).toLocaleDateString() : '—';
      const badge   = isPaid
        ? `<span class="badge badge-paid">✅ Paid</span>`
        : `<span class="badge badge-free">🆓 Free</span>`;
      return `<tr>
        <td>${i + 1}</td>
        <td><strong>${esc(u.name || u.fullName || '—')}</strong></td>
        <td>${esc(u.email || '—')}</td>
        <td>Class ${esc(u.class || '—')}</td>
        <td>${esc(u.board || '—')}</td>
        <td>${esc(plan)}</td>
        <td>${badge}</td>
        <td>${joined}</td>
      </tr>`;
    }).join('');
  });
}

// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
//  PROMO VIDEO
// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
window.savePromoVideo = async function(e) {
  e.preventDefault();
  setLoading('promoBtn', true);
  try {
    await setDoc(doc(db, 'settings', 'hero_video'), {
      title: document.getElementById('pv_title').value.trim(),
      videoUrl: document.getElementById('pv_url').value.trim(),
      updatedAt: serverTimestamp()
    });
    document.getElementById('promoForm').reset();
    showToast('Promo Video Published! ✅');
  } catch (err) {
    showToast('Error: ' + err.message, 'error');
  }
  setLoading('promoBtn', false);
};

function listenPromoVideo() {
  const dRef = doc(db, 'settings', 'hero_video');
  onSnapshot(dRef, (dSnap) => {
    const list = document.getElementById('promoList');
    if (!dSnap.exists()) {
      list.innerHTML = '<div class="empty-state">No promo video set</div>';
      return;
    }
    const data = dSnap.data();
    list.innerHTML = `
      <div class="list-item">
        <div class="list-item-icon">🎥</div>
        <div class="list-item-info">
          <div class="list-item-title">${esc(data.title)}</div>
          <div class="list-item-meta">${esc(data.videoUrl)}</div>
        </div>
      </div>
    `;
    // Pre-fill form if empty
    if (!document.getElementById('pv_title').value) {
      document.getElementById('pv_title').value = data.title || '';
      document.getElementById('pv_url').value = data.videoUrl || '';
    }
  });
}
