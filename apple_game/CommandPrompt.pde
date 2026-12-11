boolean isCommandPromptOpen = false;
boolean suppressNextCommandSlashTyped = false;
String commandPromptInput = "";
ArrayList<String> commandPromptHistory = new ArrayList<String>();
int commandPromptHistoryIndex = 0;
String commandPromptDraft = "/";
String commandMessage = "";
int commandMessageStartedAt = 0;
PFont commandPromptFont;
final int COMMAND_MESSAGE_VISIBLE_DURATION_MS = 5000;
final int COMMAND_MESSAGE_FADE_DURATION_MS = 500;

void startCommandPrompt() {
  isCommandPromptOpen = true;
  commandPromptInput = "/";
  commandPromptHistoryIndex = commandPromptHistory.size();
  commandPromptDraft = commandPromptInput;
  suppressNextCommandSlashTyped = true;
}

void handleCommandPromptKeyPressed(int pressedKeyCode, char pressedKey) {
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
  for (int i = 0; i < commandAppleColorNames.length; i++) {
    if (requestedCommand.equals(commandAppleColorNames[i])) {
      resetAppleBreakReaction();
      resetGameState();
      appleColorImage = commandAppleColorImages[i];
      beginGameAction();
      return;
    }
  }

  if (requestedCommand.equals("real")) {
    resetAppleBreakReaction();
    resetGameState();
    appleColorImage = realAppleImage;
    beginGameAction();
    return;
  }

  if (requestedCommand.equals("sad")) {
    resetAppleBreakReaction();
    resetGameState();
    appleColorImage = sadAppleImage;
    beginGameAction();
    return;
  }

  if (requestedCommand.equals("party")) {
    resetAppleBreakReaction();
    resetGameState();
    startPartyMode();
    beginGameAction();
    return;
  }

  if (commandPromptInput.equals("/explosion")) {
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
  fill(255);
  textAlign(LEFT, TOP);
  textSize(20);
  text("Ctrl+R：リセット", 20, 16);
  textSize(16);
  text("/black：黒リンゴ", 20, 42);
  text("/explosion：爆破", 20, 64);
  text("/orange：オレンジリンゴ", 20, 86);
  text("/pink：ピンクリンゴ", 20, 108);
  text("/purple：紫リンゴ", 20, 130);
  text("/real：リアルリンゴ", 20, 152);
  text("/sky：水色リンゴ", 20, 174);
  text("/white：白リンゴ", 20, 196);
  text("/yellow_green：黄緑リンゴ", 20, 218);
  text("/sad：悲しいリンゴ", 20, 240);
  text("/party：リンゴで画面を埋める", 20, 262);

  float inputTop = 540;
  float inputHeight = height - inputTop;
  noStroke();
  fill(0);
  rect(0, inputTop, width, inputHeight);

  textSize(16);
  textAlign(RIGHT, CENTER);
  fill(245);
  text("Enter: 送信", width - 30, inputTop + inputHeight / 2.0);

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
  String caret = (millis() / 500) % 2 == 0 ? "_" : "";
  fill(255);
  text(visibleInput + caret, 32, inputTop + inputHeight / 2.0);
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
