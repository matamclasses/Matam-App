import os
import re

html_path = 'admin_web/index.html'
js_path = 'admin_web/app.js'

with open(html_path, 'r', encoding='utf-8') as f:
    html = f.read()

# Replace sidebar nav
nav_start = html.find('<nav class="sidebar-nav">')
nav_end = html.find('</nav>') + 6
new_nav = '''    <nav class="sidebar-nav">
      <button class="nav-item active" data-tab="classes" onclick="switchTab('classes')">
        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M4 19.5A2.5 2.5 0 016.5 17H20"/><path d="M6.5 2H20v20H6.5A2.5 2.5 0 014 19.5v-15A2.5 2.5 0 016.5 2z"/></svg>
        <span>Curriculum</span>
      </button>
      <button class="nav-item" data-tab="notifications" onclick="switchTab('notifications')">
        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M18 8A6 6 0 006 8c0 7-3 9-3 9h18s-3-2-3-9"/><path d="M13.73 21a2 2 0 01-3.46 0"/></svg>
        <span>Notifications</span>
      </button>
      <button class="nav-item" data-tab="users" onclick="switchTab('users')">
        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M17 21v-2a4 4 0 00-4-4H5a4 4 0 00-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M23 21v-2a4 4 0 00-3-3.87"/><path d="M16 3.13a4 4 0 010 7.75"/></svg>
        <span>Users</span>
      </button>
      <button class="nav-item" data-tab="promo" onclick="switchTab('promo')">
        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polygon points="5 3 19 12 5 21 5 3"/><circle cx="12" cy="12" r="10"/></svg>
        <span>Promo Video</span>
      </button>
    </nav>'''
html = html[:nav_start] + new_nav + html[nav_end:]

# Replace main content sections (chapters, lessons, tests) with a single classes tab
main_start = html.find('<!-- CHAPTERS TAB -->')
main_end = html.find('<!-- NOTIFICATIONS TAB -->')
new_main = '''    <!-- CLASSES TAB -->
    <section class="tab-content active" id="tab-classes">
      <div class="page-header">
        <h1>🏫 Curriculum by Class</h1>
        <p>Select a class to manage its chapters, lessons, and tests</p>
      </div>

      <div class="class-selector" style="display:flex;gap:12px;margin-bottom:32px;overflow-x:auto;">
        <button class="btn btn-primary class-pill" data-class="6" onclick="selectClass('6')">Class 6</button>
        <button class="btn btn-outline class-pill" data-class="7" onclick="selectClass('7')">Class 7</button>
        <button class="btn btn-outline class-pill" data-class="8" onclick="selectClass('8')">Class 8</button>
        <button class="btn btn-outline class-pill" data-class="9" onclick="selectClass('9')">Class 9</button>
        <button class="btn btn-outline class-pill" data-class="10" onclick="selectClass('10')">Class 10</button>
      </div>

      <!-- CHAPTERS SECTION -->
      <h2 style="margin-bottom:16px;border-bottom:2px solid var(--border);padding-bottom:8px;">📚 Chapters (Class <span class="lbl-class">6</span>)</h2>
      <div class="content-grid" style="margin-bottom:48px;">
        <div class="card form-card">
          <h3>Add New Chapter</h3>
          <form id="chapterForm" onsubmit="saveChapter(event)">
            <div class="form-group">
              <label>Chapter Title *</label>
              <input type="text" id="ch_title" placeholder="e.g. Rational Numbers" required>
            </div>
            <div class="form-group">
              <label>Description</label>
              <textarea id="ch_desc" placeholder="Brief description..." rows="3"></textarea>
            </div>
            <div class="form-row">
              <div class="form-group">
                <label>Subject</label>
                <select id="ch_subject">
                  <option value="Mathematics">Mathematics</option>
                  <option value="Science">Science</option>
                  <option value="Social Science">Social Science</option>
                </select>
              </div>
              <div class="form-group">
                <label>Board</label>
                <select id="ch_board">
                  <option value="BOSEM">BOSEM</option>
                </select>
              </div>
            </div>
            <div class="form-group">
              <label>Module Number</label>
              <div class="number-stepper">
                <button type="button" onclick="stepNumber('ch_module', -1)">−</button>
                <input type="number" id="ch_module" value="1" min="1">
                <button type="button" onclick="stepNumber('ch_module', 1)">+</button>
              </div>
            </div>
            <button type="submit" class="btn btn-primary" id="chapterBtn">
              <span>Publish Chapter</span>
              <div class="btn-spinner"></div>
            </button>
          </form>
        </div>
        <div class="card list-card">
          <h3>Published Chapters</h3>
          <div id="chaptersList" class="items-list"><div class="loading-placeholder">Loading...</div></div>
        </div>
      </div>

      <!-- LESSONS SECTION -->
      <h2 style="margin-bottom:16px;border-bottom:2px solid var(--border);padding-bottom:8px;">🎬 Lessons (Class <span class="lbl-class">6</span>)</h2>
      <div class="content-grid" style="margin-bottom:48px;">
        <div class="card form-card">
          <h3>Add New Lesson</h3>
          <form id="lessonForm" onsubmit="saveLesson(event)">
            <div class="form-group">
              <label>Select Chapter *</label>
              <select id="ls_course" required>
                <option value="">— Choose a chapter —</option>
              </select>
            </div>
            <div class="form-group">
              <label>Video Section *</label>
              <select id="ls_section" required>
                <option value="basics_videos">📗 Basics — Build foundation</option>
                <option value="exercise_videos">✏️ Exercises — Practice &amp; solve</option>
              </select>
            </div>
            <div class="form-group">
              <label>Video Title *</label>
              <input type="text" id="ls_title" placeholder="e.g. Introduction to Fractions" required>
            </div>
            <div class="form-group">
              <label>YouTube Video URL *</label>
              <input type="url" id="ls_video" placeholder="https://youtube.com/watch?v=..." required>
            </div>
            <button type="submit" class="btn btn-primary" id="lessonBtn">
              <span>Add Video to Chapter</span>
              <div class="btn-spinner"></div>
            </button>
          </form>
        </div>
        <div class="card list-card">
          <h3>Published Lessons</h3>
          <div id="lessonsList" class="items-list"><div class="loading-placeholder">Loading...</div></div>
        </div>
      </div>

      <!-- TESTS SECTION -->
      <h2 style="margin-bottom:16px;border-bottom:2px solid var(--border);padding-bottom:8px;">📝 Tests (Class <span class="lbl-class">6</span>)</h2>
      <div class="content-grid" style="margin-bottom:48px;">
        <div class="card form-card">
          <h3>Create Test</h3>
          <form id="testForm" onsubmit="saveTest(event)">
            <div class="form-group">
              <label>Test Title *</label>
              <input type="text" id="ts_title" placeholder="e.g. Chapter 3 Quiz" required>
            </div>
            <div class="form-row">
              <div class="form-group">
                <label>Board</label>
                <select id="ts_board">
                  <option value="BOSEM">BOSEM</option>
                </select>
              </div>
              <div class="form-group">
                <label>Difficulty</label>
                <select id="ts_difficulty">
                  <option value="Easy">Easy</option>
                  <option value="Medium" selected>Medium</option>
                  <option value="Hard">Hard</option>
                </select>
              </div>
            </div>
            <div class="questions-section">
              <div class="questions-header">
                <h4>Questions</h4>
                <button type="button" class="btn btn-outline" onclick="addQuestion()">+ Add Question</button>
              </div>
              <div id="questionsContainer"></div>
            </div>
            <button type="submit" class="btn btn-primary" id="testBtn">
              <span>Publish Test</span>
              <div class="btn-spinner"></div>
            </button>
          </form>
        </div>
        <div class="card list-card">
          <h3>Published Tests</h3>
          <div id="testsList" class="items-list"><div class="loading-placeholder">Loading...</div></div>
        </div>
      </div>
    </section>
'''
html = html[:main_start] + new_main + html[main_end:]

with open(html_path, 'w', encoding='utf-8') as f:
    f.write(html)

with open(js_path, 'r', encoding='utf-8') as f:
    js = f.read()

# Add global selectedClass
js = js.replace('let chaptersCache = [];', 'let chaptersCache = [];\nwindow.currentClass = "6";')

# Add selectClass function
js = js.replace('window.switchTab = function(tab) {', '''window.selectClass = function(cls) {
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

window.switchTab = function(tab) {''')

# Modify saveChapter
js = js.replace("class_level: document.getElementById('ch_class').value,", "class_level: window.currentClass,")

# Modify saveTest
js = js.replace("class_level: document.getElementById('ts_class').value,", "class_level: window.currentClass,")

# Modify renderChapters to filter and store snapshot
js = re.sub(r'function renderChapters\(snap\) \{', '''function renderChapters(snap) {
  window.lastChaptersSnap = snap;''', js)
js = js.replace('snap.docs.map(d => {', 'snap.docs.filter(d => d.data().class_level === window.currentClass).map(d => {')

# Modify populateChapterDropdown to filter
js = js.replace('chaptersCache.map(c =>', 'chaptersCache.filter(c => c.class_level === window.currentClass).map(c =>')

# Modify listenLessons to be renderLessons and listenLessons
old_listen_lessons = '''function listenLessons() {
  // Listen to chapters and display their videos as "lessons"
  const q = query(collection(db, 'chapters'), orderBy('createdAt', 'desc'));
  onSnapshot(q, (snap) => {
    const container = document.getElementById('lessonsList');
    if (snap.empty) { container.innerHTML = '<div class="empty-state">No lessons yet</div>'; return; }

    let html = '';
    snap.docs.forEach(d => {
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
    container.innerHTML = html || '<div class="empty-state">No videos yet</div>';
  });
}'''

new_listen_lessons = '''function listenLessons() {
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
};'''

js = js.replace(old_listen_lessons, new_listen_lessons)

# Also need to call renderLessons inside listenChapters
js = js.replace('renderChapters(snap);\n    populateChapterDropdown();', 'renderChapters(snap);\n    renderLessons(snap);\n    populateChapterDropdown();')

# Modify listenTests
old_listen_tests = '''function listenTests() {
  const q = query(collection(db, 'tests'), orderBy('createdAt', 'desc'));
  onSnapshot(q, (snap) => {
    const container = document.getElementById('testsList');
    if (snap.empty) { container.innerHTML = '<div class="empty-state">No tests yet</div>'; return; }
    container.innerHTML = snap.docs.map(d => {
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
}'''

new_listen_tests = '''function listenTests() {
  const q = query(collection(db, 'tests'), orderBy('createdAt', 'desc'));
  onSnapshot(q, (snap) => {
    window.lastTestsSnap = snap;
    renderTests(snap);
  });
}

window.renderTests = function(snap) {
  const container = document.getElementById('testsList');
  const filteredDocs = snap.docs.filter(d => d.data().class_level === window.currentClass);
  if (filteredDocs.length === 0) { container.innerHTML = '<div class="empty-state">No tests for this class</div>'; return; }
  container.innerHTML = filteredDocs.map(d => {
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
};'''

js = js.replace(old_listen_tests, new_listen_tests)

with open(js_path, 'w', encoding='utf-8') as f:
    f.write(js)

print("Refactored successfully")
