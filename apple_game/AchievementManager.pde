class AppleCatalogEntry {
  String name;
  String message;
  PImage screenshot;

  AppleCatalogEntry(String entryName, String entryMessage, PImage entryScreenshot) {
    name = entryName;
    message = entryMessage;
    screenshot = entryScreenshot;
  }
}

AppleCatalogEntry[] appleCatalogEntries;

void setupAppleCatalog() {
  java.io.File screenshotDirectory = new java.io.File(sketchPath("screenshots"));
  java.io.File[] screenshotFiles = screenshotDirectory.listFiles();
  if (screenshotFiles == null) {
    throw new RuntimeException(
      "図鑑画像フォルダーを読み込めません: "
        + screenshotDirectory.getAbsolutePath()
    );
  }
  java.util.Arrays.sort(screenshotFiles);

  int screenshotCount = 0;
  for (int i = 0; i < screenshotFiles.length; i++) {
    java.io.File screenshotFile = screenshotFiles[i];
    if (isAppleCatalogScreenshotFile(screenshotFile)) {
      screenshotCount++;
    }
  }

  appleCatalogEntries = new AppleCatalogEntry[screenshotCount + 1];
  appleCatalogEntries[0] =
    new AppleCatalogEntry("リンゴ", "いつもの、普通のリンゴ。", appleImage);

  int entryIndex = 1;
  for (int i = 0; i < screenshotFiles.length; i++) {
    java.io.File screenshotFile = screenshotFiles[i];
    if (!isAppleCatalogScreenshotFile(screenshotFile)) {
      continue;
    }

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
    appleCatalogEntries[entryIndex++] = new AppleCatalogEntry(
      screenshotFile.getName(),
      "スクリーンショット",
      screenshot
    );
  }
}

boolean isAppleCatalogScreenshotFile(java.io.File screenshotFile) {
  return screenshotFile.isFile()
    && screenshotFile.getName()
      .toLowerCase(java.util.Locale.ROOT)
      .endsWith(".png");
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