<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Account Profile Screen</title>
  <style>
    * {
      box-sizing: border-box;
      margin: 0;
      padding: 0;
      font-family: 'Roboto', 'Segoe UI', Arial, sans-serif;
    }

    html, body {
      width: 100%;
      height: 100%;
      background-color: #eef2f7;
      overflow-x: hidden;
    }

    .profile-screen {
      width: 100%;
      min-height: 100vh;
      background-color: #eef2f7;
      padding: 24px 16px 32px;
      display: flex;
      flex-direction: column;
      align-items: center;
      position: relative;
    }

    .top-bar {
      width: 100%;
      display: flex;
      align-items: center;
      justify-content: center;
      position: relative;
      height: 36px;
      margin-bottom: 18px;
    }

    .email-address {
      font-size: 16px;
      font-weight: 500;
      color: #202124;
      letter-spacing: 0.1px;
    }

    .close-btn {
      position: absolute;
      right: 4px;
      top: 50%;
      transform: translateY(-50%);
      width: 36px;
      height: 36px;
      border: none;
      background: transparent;
      color: #202124;
      font-size: 28px;
      font-weight: 300;
      line-height: 1;
      cursor: pointer;
      display: flex;
      align-items: center;
      justify-content: center;
      border-radius: 50%;
    }

    .close-btn:hover,
    .close-btn:active {
      background-color: rgba(0, 0, 0, 0.06);
    }

    .avatar-container {
      position: relative;
      width: 96px;
      height: 96px;
      margin-bottom: 14px;
    }

    .avatar-circle {
      width: 100%;
      height: 100%;
      border-radius: 50%;
      background-color: #0b8196;
      color: #ffffff;
      font-size: 46px;
      font-weight: 400;
      display: flex;
      align-items: center;
      justify-content: center;
      overflow: hidden;
      user-select: none;
    }

    .avatar-circle img {
      width: 100%;
      height: 100%;
      object-fit: cover;
    }

    .camera-badge {
      position: absolute;
      right: -2px;
      bottom: 0px;
      width: 30px;
      height: 30px;
      border-radius: 50%;
      background-color: #ffffff;
      border: 1px solid #e0e4ea;
      box-shadow: 0 1px 4px rgba(0, 0, 0, 0.12);
      display: flex;
      align-items: center;
      justify-content: center;
      cursor: pointer;
    }

    .display-name {
      font-size: 23px;
      font-weight: 400;
      color: #202124;
      margin-bottom: 34px;
    }

    .menu-cards {
      width: 100%;
      max-width: 440px;
      display: flex;
      flex-direction: column;
      gap: 4px;
    }

    .card-item {
      width: 100%;
      background-color: #ffffff;
      padding: 20px 22px;
      display: flex;
      align-items: center;
      gap: 18px;
      font-size: 18px;
      font-weight: 400;
      color: #202124;
      cursor: pointer;
      border: none;
      text-align: left;
      transition: background-color 0.15s ease;
    }

    .card-item:hover,
    .card-item:active {
      background-color: #f4f6f9;
    }

    .card-top {
      border-top-left-radius: 26px;
      border-top-right-radius: 26px;
      border-bottom-left-radius: 6px;
      border-bottom-right-radius: 6px;
    }

    .card-bottom {
      border-top-left-radius: 6px;
      border-top-right-radius: 6px;
      border-bottom-left-radius: 26px;
      border-bottom-right-radius: 26px;
    }

    .card-icon {
      width: 24px;
      height: 24px;
      stroke: #3c4043;
      fill: none;
      stroke-width: 1.9;
      stroke-linecap: round;
      stroke-linejoin: round;
      flex-shrink: 0;
    }

    #avatarUploadInput {
      display: none;
    }

    .toast {
      position: fixed;
      bottom: 24px;
      left: 50%;
      transform: translateX(-50%);
      background: #202124;
      color: #ffffff;
      padding: 10px 18px;
      border-radius: 20px;
      font-size: 14px;
      opacity: 0;
      pointer-events: none;
      transition: opacity 0.2s ease;
    }

    .toast.show {
      opacity: 1;
    }
  </style>
</head>
<body>
  <div class="profile-screen">
    <div class="top-bar">
      <span class="email-address">yourname@gmail.com</span>
      <button type="button" class="close-btn" onclick="showToast('बंद किया गया')" aria-label="Close">&times;</button>
    </div>

    <div class="avatar-container">
      <div class="avatar-circle" id="avatarDisplay">A</div>
      <button type="button" class="camera-badge" id="changePhotoBtn" aria-label="Change profile photo">
        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#202124" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
          <path d="M23 19a2 2 0 0 1-2 2H3a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h4l2-3h6l2 3h4a2 2 0 0 1 2 2z"></path>
          <circle cx="12" cy="13" r="4"></circle>
        </svg>
      </button>
    </div>

    <div class="display-name">Your Name</div>

    <div class="menu-cards">
      <button type="button" class="card-item card-top" onclick="showToast('Settings खोली गई')">
        <svg class="card-icon" viewBox="0 0 24 24">
          <circle cx="12" cy="12" r="3"></circle>
          <path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 1 1-2.83 2.83l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 0 1-4 0v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 1 1-2.83-2.83l.06-.06a1.65 1.65 0 0 0 .33-1.82 1.65 1.65 0 0 0-1.51-1H3a2 2 0 0 1 0-4h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 1 1 2.83-2.83l.06.06a1.65 1.65 0 0 0 1.82.33H9a1.65 1.65 0 0 0 1-1.51V3a2 2 0 0 1 4 0v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 1 1 2.83 2.83l-.06.06a1.65 1.65 0 0 0-.33 1.82V9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 0 1 0 4h-.09a1.65 1.65 0 0 0-1.51 1z"></path>
        </svg>
        <span>Settings</span>
      </button>

      <button type="button" class="card-item card-bottom" onclick="showToast('Updates खोला गया')">
        <svg class="card-icon" viewBox="0 0 24 24">
          <rect x="3" y="4" width="18" height="18" rx="2" ry="2"></rect>
          <line x1="16" y1="2" x2="16" y2="6"></line>
          <line x1="8" y1="2" x2="8" y2="6"></line>
          <line x1="3" y1="10" x2="21" y2="10"></line>
          <line x1="8" y1="14" x2="16" y2="14"></line>
          <line x1="8" y1="18" x2="13" y2="18"></line>
        </svg>
        <span>Updates</span>
      </button>
    </div>

    <input type="file" id="avatarUploadInput" accept="image/*" />
    <div id="toast" class="toast"></div>
  </div>

  <script>
    const changePhotoBtn = document.getElementById('changePhotoBtn');
    const avatarUploadInput = document.getElementById('avatarUploadInput');
    const avatarDisplay = document.getElementById('avatarDisplay');
    const toast = document.getElementById('toast');
    let toastTimer;

    function showToast(msg) {
      toast.textContent = msg;
      toast.classList.add('show');
      clearTimeout(toastTimer);
      toastTimer = setTimeout(() => toast.classList.remove('show'), 2000);
    }

    const savedAvatar = localStorage.getItem('profile_avatar');
    if (savedAvatar) {
      avatarDisplay.innerHTML = `<img src="${savedAvatar}" alt="Profile Photo" />`;
    }

    changePhotoBtn.addEventListener('click', () => {
      avatarUploadInput.click();
    });

    avatarUploadInput.addEventListener('change', (e) => {
      const file = e.target.files[0];
      if (file && file.type.startsWith('image/')) {
        const reader = new FileReader();
        reader.onload = (ev) => {
          const dataUrl = ev.target.result;
          avatarDisplay.innerHTML = `<img src="${dataUrl}" alt="Profile Photo" />`;
          try {
            localStorage.setItem('profile_avatar', dataUrl);
          } catch (_) {}
        };
        reader.readAsDataURL(file);
      }
    });
  </script>
</body>
</html>
