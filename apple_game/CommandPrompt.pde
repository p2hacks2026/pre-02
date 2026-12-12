boolean isCommandPromptOpen = false;
boolean suppressNextCommandSlashTyped = false;
boolean suppressNextCommandPromptKeyTyped = false;
String commandPromptInput = "";
ArrayList<String> commandPromptHistory = new ArrayList<String>();
int commandPromptHistoryIndex = 0;
String commandPromptDraft = "/";
String commandMessage = "";
int commandMessageStartedAt = 0;
PFont commandPromptFont;
final int COMMAND_MESSAGE_VISIBLE_DURATION_MS = 5000;
final int COMMAND_MESSAGE_FADE_DURATION_MS = 500;
final int COMMAND_PROMPT_YEN_KEY_CODE = 0x0200;

void startCommandPrompt() {
  isCommandPromptOpen = true;
  commandPromptInput = "/";
  commandPromptHistoryIndex = commandPromptHistory.size();
  commandPromptDraft = commandPromptInput;
  suppressNextCommandSlashTyped = true;
  suppressNextCommandPromptKeyTyped = false;
}

void handleCommandPromptKeyPressed(int pressedKeyCode, char pressedKey) {
  boolean isUnmappedShiftedCharacter = pressedKey == CODED
    && keyEvent.isShiftDown()
    && pressedKeyCode != java.awt.event.KeyEvent.VK_SHIFT
    && pressedKeyCode != java.awt.event.KeyEvent.VK_CONTROL
    && pressedKeyCode != java.awt.event.KeyEvent.VK_ALT
    && pressedKeyCode != java.awt.event.KeyEvent.VK_META
    && pressedKeyCode != java.awt.event.KeyEvent.VK_ALT_GRAPH
    && pressedKeyCode != java.awt.event.KeyEvent.VK_UP
    && pressedKeyCode != java.awt.event.KeyEvent.VK_DOWN
    && pressedKeyCode != java.awt.event.KeyEvent.VK_LEFT
    && pressedKeyCode != java.awt.event.KeyEvent.VK_RIGHT;
  boolean isShiftedBackslash = keyEvent.isShiftDown()
    && (pressedKeyCode == java.awt.event.KeyEvent.VK_BACK_SLASH
      || pressedKeyCode == COMMAND_PROMPT_YEN_KEY_CODE
      || pressedKey == '_'
      || pressedKey == '＿'
      || pressedKey == '|'
      || pressedKey == '\\');
  if (isUnmappedShiftedCharacter || isShiftedBackslash) {
    commandPromptInput += "_";
    suppressNextCommandPromptKeyTyped = true;
    return;
  }

  if (pressedKeyCode == java.awt.event.KeyEvent.VK_UP) {
    if (commandPromptHistoryIndex == commandPromptHistory.size()) {
      commandPromptDraft = commandPromptInput;
    }
    if (commandPromptHistoryIndex > 0) {
      commandPromptHistoryIndex--;
      commandPromptInput = commandPromptHistory.get(commandPromptHistoryIndex);
    }
    return;
  }

  if (pressedKeyCode == java.awt.event.KeyEvent.VK_DOWN) {
    if (commandPromptHistoryIndex < commandPromptHistory.size()) {
      commandPromptHistoryIndex++;
      commandPromptInput = commandPromptHistoryIndex == commandPromptHistory.size()
        ? commandPromptDraft
        : commandPromptHistory.get(commandPromptHistoryIndex);
    }
    return;
  }

  if (pressedKeyCode == java.awt.event.KeyEvent.VK_ENTER
    || pressedKey == ENTER
    || pressedKey == RETURN) {
    submitCommandPrompt();
    return;
  }

  if ((pressedKeyCode == java.awt.event.KeyEvent.VK_BACK_SPACE
    || pressedKey == BACKSPACE)
    && commandPromptInput.length() > 1) {
    int lastCodePoint = commandPromptInput.offsetByCodePoints(
      commandPromptInput.length(),
      -1
    );
    commandPromptInput = commandPromptInput.substring(0, lastCodePoint);
  }
}

void handleCommandPromptKeyTyped() {
  if (suppressNextCommandPromptKeyTyped) {
    suppressNextCommandPromptKeyTyped = false;
    if (key == CODED || key == '|' || key == '_' || key == '＿'
      || key == '\\') {
      return;
    }
  }

  if (key == '|' || key == '_' || key == '＿' || key == '\\') {
    commandPromptInput += "_";
    return;
  }

  if (keyEvent.isShiftDown()
    && (keyEvent.getKeyCode() == java.awt.event.KeyEvent.VK_BACK_SLASH
      || keyEvent.getKeyCode() == COMMAND_PROMPT_YEN_KEY_CODE)) {
    commandPromptInput += "_";
    return;
  }

  if (suppressNextCommandSlashTyped) {
    suppressNextCommandSlashTyped = false;
    if (key == '/'
      || keyEvent.getKeyCode() == java.awt.event.KeyEvent.VK_SLASH) {
      return;
    }
  }

  if (key != CODED && !Character.isISOControl(key)) {
    commandPromptInput += key;
  }
}

void submitCommandPrompt() {
  if (commandPromptInput.length() > 1) {
    commandPromptHistory.add(commandPromptInput);
  }

  String requestedCommand = commandPromptInput.substring(1);
  if (requestedCommand.equalsIgnoreCase("P2HACKS")) {
    unlockAppleCatalogEntryByScreenshotPath(
      "screenshots/command/P2HACKS.png"
    );
    resetGameState();
    showP2HacksThanksScreen();
    return;
  }

  for (int i = 0; i < commandAppleColorNames.length; i++) {
    if (requestedCommand.equals(commandAppleColorNames[i])) {
      unlockAppleCatalogEntryByScreenshotPath(
        "screenshots/command/" + commandAppleColorNames[i] + ".png"
      );
      resetAppleBreakReaction();
      resetGameState();
      appleColorImage = commandAppleColorImages[i];
      beginGameAction();
      return;
    }
  }

  if (requestedCommand.equals("real")) {
    unlockAppleCatalogEntryByScreenshotPath("screenshots/command/real.png");
    resetAppleBreakReaction();
    resetGameState();
    appleColorImage = realAppleImage;
    beginGameAction();
    return;
  }

  if (requestedCommand.equals("sad")) {
    unlockAppleCatalogEntryByScreenshotPath("screenshots/command/sad.png");
    resetAppleBreakReaction();
    resetGameState();
    appleColorImage = sadAppleImage;
    beginGameAction();
    return;
  }

  if (requestedCommand.equals("party")) {
    unlockAppleCatalogEntryByScreenshotPath("screenshots/command/party.png");
    resetAppleBreakReaction();
    resetGameState();
    startPartyMode();
    beginGameAction();
    return;
  }

  if (requestedCommand.equalsIgnoreCase("3D")) {
    unlockAppleCatalogEntryByScreenshotPath("screenshots/3D.png");
    resetAppleBreakReaction();
    resetGameState();
    startThreeDAppleMode();
    return;
  }

  if (commandPromptInput.equals("/explosion")) {
    unlockAppleCatalogEntryByScreenshotPath(
      "screenshots/command/explosion.png"
    );
    resetAppleBreakReaction();
    resetGameState();
    commandMessage = "";
    startExplosionAnimation();
    return;
  }

  resetAppleBreakReaction();
  resetGameState();
  commandMessage = "This command does not exist.";
  commandMessageStartedAt = millis();
}

void resetCommandPrompt() {
  isCommandPromptOpen = false;
  suppressNextCommandSlashTyped = false;
  suppressNextCommandPromptKeyTyped = false;
  commandPromptInput = "";
}

void drawCommandPrompt() {
  if (commandPromptFont == null) {
    commandPromptFont = createFont("Monospaced", 20, true);
  }

  pushStyle();
  rectMode(CORNER);
  noStroke();
  fill(0, 0, 0, 145);
  rect(0, 0, width, height);

  textFont(commandPromptFont);
  float inputTop = 540;
  float inputHeight = height - inputTop;
  noStroke();
  fill(0);
  rect(0, inputTop, width, inputHeight);

  textSize(20);
  textAlign(LEFT, CENTER);
  float maxInputWidth = width - 230;
  String visibleInput = commandPromptInput;
  String inputSuffix = commandPromptInput.substring(1);
  boolean isInputTruncated = false;
  while (inputSuffix.length() > 0
    && textWidth("/..." + inputSuffix + "_") > maxInputWidth) {
    int firstCodePointEnd = inputSuffix.offsetByCodePoints(0, 1);
    inputSuffix = inputSuffix.substring(firstCodePointEnd);
    isInputTruncated = true;
  }
  if (isInputTruncated) {
    visibleInput = "/" + "..." + inputSuffix;
  }
  String caret = "_";
  fill(255);
  text(visibleInput + caret, 32, inputTop + inputHeight / 2.0);
  popStyle();
}

void drawCommandPromptSuggestions() {
  float panelWidth = min(width - 48, 640);
  float panelX = (width - panelWidth) / 2.0;
  float panelTop = height - 302;
  float secondColumnX = panelX + panelWidth / 2.0 + 12;

  pushStyle();
  rectMode(CORNER);
  noStroke();
  fill(0, 0, 0, 210);
  rect(panelX, panelTop, panelWidth, 226);

  textFont(commandPromptFont);
  textAlign(LEFT, CENTER);
  fill(255);
  textSize(18);
  text("Available commands", panelX + 24, panelTop + 22);

  textSize(14);
  fill(190, 220, 255);
  text("Colors", panelX + 24, panelTop + 48);
  fill(255, 220, 180);
  text("Special effects", secondColumnX, panelTop + 48);

  textSize(16);
  fill(255);
  for (int i = 0; i < commandAppleColorNames.length; i++) {
    text(
      "/" + commandAppleColorNames[i],
      panelX + 24,
      panelTop + 70 + i * 21
    );
  }

  String[] specialCommands = {"P2HACKS", "real", "sad", "party", "3D", "explosion"};
  for (int i = 0; i < specialCommands.length; i++) {
    text(
      "/" + specialCommands[i],
      secondColumnX,
      panelTop + 70 + i * 21
    );
  }
  popStyle();
}

void drawCommandMessage() {
  if (commandMessage.length() == 0) {
    return;
  }

  int elapsed = millis() - commandMessageStartedAt;
  int totalDuration = COMMAND_MESSAGE_VISIBLE_DURATION_MS
    + COMMAND_MESSAGE_FADE_DURATION_MS;
  if (elapsed >= totalDuration) {
    commandMessage = "";
    return;
  }

  float alpha = 255;
  if (elapsed > COMMAND_MESSAGE_VISIBLE_DURATION_MS) {
    alpha = map(
      elapsed,
      COMMAND_MESSAGE_VISIBLE_DURATION_MS,
      totalDuration,
      255,
      0
    );
  }

  pushStyle();
  textAlign(LEFT, CENTER);
  textSize(16);
  fill(45, 45, 45, alpha);
  text(commandMessage, 20, height - 20);
  popStyle();
}
