class AppleCatalogEntry {
  String screenshotPath;
  String name;
  String message;
  String unlockCondition;
  PImage screenshot;
  boolean unlocked = false;

  AppleCatalogEntry(
    String entryScreenshotPath,
    String entryName,
    String entryMessage,
    String entryUnlockCondition
  ) {
    screenshotPath = entryScreenshotPath;
    name = entryName;
    message = entryMessage;
    unlockCondition = entryUnlockCondition;
  }
}

AppleCatalogEntry[] appleCatalogEntries;

void setupAppleCatalog() {
  java.util.ArrayList<AppleCatalogEntry> entries =
    new java.util.ArrayList<AppleCatalogEntry>();
  AppleCatalogEntry defaultEntry = new AppleCatalogEntry(
    "screenshots/default.png",
    "リンゴ",
    "始まりのリンゴ。ここからあなたのリンゴライフが始まる。",
    "ゲームをスタートする"
  );
  loadAppleCatalogEntryScreenshot(defaultEntry);
  defaultEntry.unlocked = true;
  entries.add(defaultEntry);

  String[][] definitions = {
    {"screenshots/keyboard/a.png", "怒れるリンゴ", "いかれるリンゴを止めるものは誰もいない。", "初期状態でAキーを押す"},
    {"screenshots/keyboard/b.png", "ブルーなリンゴ", "本物の青りんご", "初期状態でBキーを押す"},
    {"screenshots/keyboard/c.png", "カットリンゴ～みんなでおすそ分け～", "分けてうれしい", "初期状態でCキーを押す"},
    {"screenshots/keyboard/d.png", "落ち行くリンゴ", "落としていいのは落される覚悟のあるやつだけだ", "初期状態でDキーを押す"},
    {"screenshots/keyboard/e.png", "目リンゴ", "リンゴはいつだってあなたを見ている", "初期状態でEキーを押す"},
    {"screenshots/keyboard/f.png", "飛ぶリンゴ", "落ちるのなら飛ぶことだってできるだろう", "初期状態でFキーを押す"},
    {"screenshots/keyboard/g.png", "緑のリンゴ", "どう見たって緑だろ？", "初期状態でGキーを押す"},
    {"screenshots/keyboard/h.png", "ハーフリンゴ", "愛しいあなたは何処へ", "初期状態でHキーを押す"},
    {"screenshots/keyboard/i.png", "増殖リンゴ", "増やそうぜ", "初期状態でIキーを押す"},
    {"screenshots/keyboard/j.png", "跳ぶリンゴ", "誰よりも高く飛びたいのだ", "初期状態でJキーを押す"},
    {"screenshots/keyboard/k.png", "王様リンゴ", "リンゴ王国が君を待っている", "初期状態でKキーを押す"},
    {"screenshots/keyboard/l.png", "ラブアップル", "爆裂に愛してる", "初期状態でLキーを押す"},
    {"screenshots/keyboard/m.png", "動くリンゴ", "歩みを止めるな。画面の上の彼方まで。", "初期状態でMキーを押す"},
    {"screenshots/keyboard/m_1m30s.png", "生き残ったリンゴ", "愛するあなたが故郷で待ってる", "mキーのゲームで1分半生き残る"},
    {"screenshots/keyboard/m_2m.png", "英雄のリンゴ", "ここまで耐えられるあなたも英雄", "mキーのゲームで2分生き延びる"},
    {"screenshots/keyboard/m_gameover.png", "腐りゆくリンゴ", "早めに捨てよう", "初期状態でMキーを押す"},
    {"screenshots/keyboard/m_mini.png", "引き抜いたリンゴ", "この封印された剣を引き抜けたというのか", "mキーで剣を拾った。"},
    {"screenshots/keyboard/n.png", "命名されしリンゴ", "大事に育てよう", "Nキーでなずけをする"},
    {"screenshots/keyboard/o.png", "ドア付きリンゴ", "誰かが住んでるのかな？", "doorアニメーションが流れる"},
    {"screenshots/keyboard/o_worm.png", "タロウ", "Hi! 僕はタロウ！ 君はこれ以上知らない方がいい。", "bugアニメーションが流れる"},
    {"screenshots/keyboard/p.png", "ピクセルリンゴ", "目を覚ますと、そこは１と０の四角い世界だった、、、", "初期状態でPキーを押す"},
    {"screenshots/keyboard/q.png", "４分の１リンゴ", "、な、にあわ、、か、、な、", "初期状態でQキーを押す"},
    {"screenshots/keyboard/q_reverse.png", "４分の１リンゴ（おかわり）", "あ、た、、、せる、おが、い", "qキーのquarterリンゴをquarterリンゴreverseに変える"},
    {"screenshots/keyboard/r.png", "ウサギリンゴ", "月がきれいですね。走り出したい気分です。", "初期状態でRキーを押す"},
    {"screenshots/keyboard/s.png", "スマイルリンゴ", "リンゴが自我を持つ瞬間だった、、、", "初期状態でSキーを押す"},
    {"screenshots/keyboard/slash.png", "コマンドライン", "よくぞこのキーを見つけたな！\nここからは己の想像力が試される", "初期状態で/キーを押す"},
    {"screenshots/keyboard/t.png", "回転リンゴ", "こうして人類のエネルギー問題は解消された。", "初期状態でTキーを押す"},
    {"screenshots/keyboard/u.png", "荒ぶるリンゴ", "画像じゃ揺れが分からないって？気にすんなって", "初期状態でUキーを押す"},
    {"screenshots/keyboard/v.png", "消滅リンゴ", "その日、突如世界中のリンゴが消えた", "初期状態でVキーを押す"},
    {"screenshots/keyboard/w.png", "洗い立てリンゴ", "僕の１日はリンゴをきれいにするところから始まる。", "初期状態でWキーを押す"},
    {"screenshots/keyboard/x.png", "クリスマスリンゴ", "メリークリスマス！", "初期状態でXキーを押す"},
    {"screenshots/keyboard/y.png", "黄色いリンゴ", "我々と同じリンゴの惑星", "初期状態でYキーを押す"},
    {"screenshots/keyboard/z_big.png", "最大倍率リンゴ", "そんなリンゴが近くで見たいか？", "初期状態でZキーを押す"},
    {"screenshots/keyboard/z_small.png", "最小倍率リンゴ", "どれだけ遠くにいてもリンゴは君を見ている。", "初期状態でZキーを押す"},
    {"screenshots/mouse/click.png", "割れたリンゴ", "リンゴも心も酷使すると割れちゃいます", "画面を30回クリック"},
    {"screenshots/mouse/drag.png", "くにょくにょリンゴ", "やめてそんなに触らないで！", "画面上のリンゴをクリックしたのちドラッグ"},
    {"screenshots/mouse/leaf.png", "大樹なリンゴ", "立派に育ちました", "画面上のカーソルが虫眼鏡になるところをクリックしたのち、アニメーションが変わったところで画面をクリック。アニメーションが終わったのち画面上のカーソルが虫眼鏡になるところをクリック。アニメーションが終わったのちまた画面上のカーソルが虫眼鏡になるところをクリック"},
    {"screenshots/command/P2HACKS.png", "スタッフロール", "ここまでプレイしていただき誠にありがとうございました。", "/キーを押したあとP2HACKSと入力"},
    {"screenshots/command/black.png", "黒なリンゴ", "黒リンゴ解放運動", "/キーを押した後blackと入力"},
    {"screenshots/command/explosion.png", "弾けるリンゴ", "芸術は爆発だ", "/キーを押した後explosionと入力"},
    {"screenshots/3D.png", "3Dなリンゴ", "飛び出そう！この2次元の世界から！", "/キーを押した後3Dと入力"},
    {"screenshots/command/orange.png", "橙なリンゴ", "甘酸っぱい嫉妬心", "/キーを押した後orangeと入力"},
    {"screenshots/command/party.png", "パーティーなリンゴ", "たくさんのリンゴでレッツパーリナイ！", "/キーを押した後partyと入力"},
    {"screenshots/command/pink.png", "ピンクなリンゴ", "思春期真っ只中", "/キーを押した後pinkと入力"},
    {"screenshots/command/purple.png", "紫なリンゴ", "昔は私高級だったの", "/キーを押した後purpleと入力"},
    {"screenshots/command/real.png", "実写なリンゴ", "スーパーで税込み100円", "/キーを押した後realと入力"},
    {"screenshots/command/sad.png", "号泣なリンゴ", "別に泣いてねーし", "/キーを押した後sadと入力"},
    {"screenshots/command/sky.png", "空なリンゴ", "空と同化してみたい", "/キーを押した後skyと入力"},
    {"screenshots/command/white.png", "白なリンゴ", "白リンゴ至上主義", "/キーを押した後whiteと入力"},
    {"screenshots/command/yellow_green.png", "黄緑なリンゴ。", "ネタ切れじゃねーし", "/キーを押した後yellow_greenと入力"}
  };

  for (int i = 0; i < definitions.length; i++) {
    entries.add(
      new AppleCatalogEntry(
        definitions[i][0],
        definitions[i][1],
        definitions[i][2],
        definitions[i][3]
      )
    );
  }
  appleCatalogEntries = entries.toArray(
    new AppleCatalogEntry[entries.size()]
  );
}

void loadAppleCatalogEntryScreenshot(AppleCatalogEntry entry) {
  java.io.File screenshotFile =
    new java.io.File(sketchPath(entry.screenshotPath));
  PImage screenshot = loadImage(screenshotFile.getAbsolutePath());
  if (screenshot == null) {
    throw new RuntimeException(
      "図鑑画像を読み込めません: " + screenshotFile.getAbsolutePath()
    );
  }
  float imageScale = min(
    108.0 / screenshot.width,
    78.0 / screenshot.height
  );
  screenshot.resize(
    max(1, round(screenshot.width * imageScale)),
    max(1, round(screenshot.height * imageScale))
  );
  entry.screenshot = screenshot;
}

void unlockAppleCatalogEntry(AppleCatalogEntry entry) {
  if (entry.unlocked) {
    return;
  }
  loadAppleCatalogEntryScreenshot(entry);
  entry.unlocked = true;
}

void unlockAppleCatalogEntryByScreenshotPath(String screenshotPath) {
  for (int i = 0; i < appleCatalogEntries.length; i++) {
    AppleCatalogEntry entry = appleCatalogEntries[i];
    if (entry.screenshotPath.equals(screenshotPath)) {
      unlockAppleCatalogEntry(entry);
      return;
    }
  }
  throw new IllegalStateException(
    "図鑑カードが見つかりません: " + screenshotPath
  );
}

void unlockAppleCatalogInitialKey(char pressedKey) {
  char normalizedKey = Character.toLowerCase(pressedKey);
  if (normalizedKey < 'a' || normalizedKey > 'z') {
    return;
  }

  if (normalizedKey == 'z') {
    unlockAppleCatalogEntryByScreenshotPath("screenshots/keyboard/z_big.png");
    unlockAppleCatalogEntryByScreenshotPath("screenshots/keyboard/z_small.png");
    return;
  }
  if (normalizedKey == 'm') {
    unlockAppleCatalogEntryByScreenshotPath("screenshots/keyboard/m.png");
    unlockAppleCatalogEntryByScreenshotPath(
      "screenshots/keyboard/m_gameover.png"
    );
    return;
  }
  unlockAppleCatalogEntryByScreenshotPath(
    "screenshots/keyboard/" + normalizedKey + ".png"
  );
}

boolean isScreenshotKeyDown = false;
boolean isFreezeToggleKeyDown = false;
boolean isGameScreenFrozen = false;
boolean shouldFreezeAfterFrame = false;
PImage frozenGameFrame;

boolean handleGameShortcutKeyPressed() {
  int pressedKeyCode = keyEvent.getKeyCode();
  boolean freezeKey = key == '['
    || pressedKeyCode == java.awt.event.KeyEvent.VK_OPEN_BRACKET;
  if (freezeKey) {
    if (!isFreezeToggleKeyDown) {
      isFreezeToggleKeyDown = true;
      toggleGameScreenFreeze();
    }
    return true;
  }

  boolean screenshotKey = key == ']'
    || pressedKeyCode == java.awt.event.KeyEvent.VK_CLOSE_BRACKET;
  if (screenshotKey) {
    if (!isScreenshotKeyDown) {
      isScreenshotKeyDown = true;
      saveGameScreenshot();
    }
    return true;
  }
  return false;
}

void handleGameShortcutKeyReleased() {
  int releasedKeyCode = keyEvent.getKeyCode();
  if (releasedKeyCode == java.awt.event.KeyEvent.VK_CLOSE_BRACKET) {
    isScreenshotKeyDown = false;
  }
  if (releasedKeyCode == java.awt.event.KeyEvent.VK_OPEN_BRACKET) {
    isFreezeToggleKeyDown = false;
  }
}

void toggleGameScreenFreeze() {
  if (isGameScreenFrozen) {
    isGameScreenFrozen = false;
    frozenGameFrame = null;
    return;
  }
  shouldFreezeAfterFrame = !shouldFreezeAfterFrame;
}

void saveGameScreenshot() {
  java.io.File screenshotDirectory = new java.io.File(sketchPath("screenshots"));
  if (!screenshotDirectory.isDirectory() && !screenshotDirectory.mkdirs()) {
    throw new RuntimeException(
      "スクリーンショット保存先を作成できません: "
        + screenshotDirectory.getAbsolutePath()
    );
  }

  saveFrame(
    "screenshots/apple-" + System.currentTimeMillis() + ".png"
  );
}