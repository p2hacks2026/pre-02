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
final int APPLE_CATALOG_LOCKED_ENTRY_COUNT = 10;

void setupAppleCatalog() {
  appleCatalogEntries = new AppleCatalogEntry[
    1 + APPLE_CATALOG_LOCKED_ENTRY_COUNT
  ];
  appleCatalogEntries[0] =
    new AppleCatalogEntry("リンゴ", "いつもの、普通のリンゴ。", appleImage);

  for (int i = 1; i < appleCatalogEntries.length; i++) {
    appleCatalogEntries[i] =
      new AppleCatalogEntry("？？？", "？？？？？？？？？？", null);
  }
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