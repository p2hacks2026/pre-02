final float APPLE_CATALOG_VIEWPORT_TOP = 88;
final float APPLE_CATALOG_VIEWPORT_BOTTOM_MARGIN = 20;
final float APPLE_CATALOG_CARD_HEIGHT = 80;
final float APPLE_CATALOG_CARD_GAP = 5;
final float APPLE_CATALOG_SECTION_HEADER_HEIGHT = 28;
final float APPLE_CATALOG_SCROLLBAR_X = 534;
final float APPLE_CATALOG_SCROLLBAR_WIDTH = 8;
final float APPLE_CATALOG_SCROLLBAR_MIN_THUMB_HEIGHT = 30;

float appleCatalogScrollOffset = 0;
boolean isAppleCatalogScrollbarDragging = false;
float appleCatalogScrollbarGrabOffset = 0;
boolean isAppleCatalogUpKeyDown = false;
boolean isAppleCatalogDownKeyDown = false;
boolean hasAppleCatalogKeyRepeated = false;
int appleCatalogKeyLastScrollAt = 0;
final int APPLE_CATALOG_KEY_INITIAL_REPEAT_DELAY_MS = 300;
final int APPLE_CATALOG_KEY_REPEAT_DELAY_MS = 90;

void drawAppleCatalogScreen(float panelLeft, float panelTop) {
  updateAppleCatalogKeyScroll();
  pushStyle();
  float viewportTop = getAppleCatalogViewportTop(panelTop);
  float viewportHeight = getAppleCatalogViewportHeight();
  float cardX = panelLeft + 22;
  float cardWidth = PAUSE_PANEL_WIDTH - 56;
  float contentHeight = getAppleCatalogContentHeight();
  float maxScrollOffset = getAppleCatalogMaxScrollOffset();
  appleCatalogScrollOffset = constrain(
    appleCatalogScrollOffset,
    0,
    maxScrollOffset
  );

  textAlign(LEFT, CENTER);
  textSize(12);
  fill(125);
  text("条件を満たすとカードが解放されます", panelLeft + 42, panelTop + 72);

  rectMode(CORNER);
  noStroke();
  fill(238);
  rect(
    panelLeft + APPLE_CATALOG_SCROLLBAR_X,
    viewportTop,
    APPLE_CATALOG_SCROLLBAR_WIDTH,
    viewportHeight,
    4
  );
  float thumbHeight = getAppleCatalogScrollbarThumbHeight(
    contentHeight,
    viewportHeight
  );
  float thumbTravel = viewportHeight - thumbHeight;
  float thumbY = viewportTop;
  if (maxScrollOffset > 0) {
    thumbY += thumbTravel * appleCatalogScrollOffset / maxScrollOffset;
  }
  fill(160);
  rect(
    panelLeft + APPLE_CATALOG_SCROLLBAR_X,
    thumbY,
    APPLE_CATALOG_SCROLLBAR_WIDTH,
    thumbHeight,
    4
  );

  imageMode(CORNER);
  float contentY = 0;
  String previousCategory = "";
  for (int i = 0; i < appleCatalogEntries.length; i++) {
    AppleCatalogEntry entry = appleCatalogEntries[i];
    String category = getAppleCatalogCategory(entry);
    if (!category.equals(previousCategory)
      && !category.equals("default")) {
      float headerY = viewportTop + contentY - appleCatalogScrollOffset;
      if (headerY >= viewportTop
        && headerY + APPLE_CATALOG_SECTION_HEADER_HEIGHT
          <= viewportTop + viewportHeight) {
        drawAppleCatalogSectionHeader(
          getAppleCatalogSectionTitle(category),
          cardX,
          headerY,
          cardWidth
        );
      }
      contentY += APPLE_CATALOG_SECTION_HEADER_HEIGHT;
    }

    float cardY = viewportTop + contentY - appleCatalogScrollOffset;
    if (cardY < viewportTop
      || cardY + APPLE_CATALOG_CARD_HEIGHT > viewportTop + viewportHeight) {
      contentY += APPLE_CATALOG_CARD_HEIGHT + APPLE_CATALOG_CARD_GAP;
      previousCategory = category;
      continue;
    }

    fill(250);
    stroke(220);
    strokeWeight(1);
    rect(cardX, cardY, cardWidth, APPLE_CATALOG_CARD_HEIGHT, 8);

    if (!entry.unlocked) {
      textAlign(CENTER, CENTER);
      noStroke();
      fill(120);
      textSize(52);
      text("？", cardX + 56, cardY + APPLE_CATALOG_CARD_HEIGHT / 2.0);
    } else {
      imageMode(CENTER);
      float imageScale = min(
        108.0 / entry.screenshot.width,
        70.0 / entry.screenshot.height
      );
      image(
        entry.screenshot,
        cardX + 56,
        cardY + APPLE_CATALOG_CARD_HEIGHT / 2.0,
        entry.screenshot.width * imageScale,
        entry.screenshot.height * imageScale
      );
    }

    textAlign(LEFT, CENTER);
    noStroke();
    fill(55);
    textAlign(LEFT, TOP);
    textSize(16);
    text(
      entry.unlocked ? entry.name : "？？？",
      cardX + 126,
      cardY + 7,
      cardWidth - 142,
      20
    );
    fill(105);
    textSize(12);
    String visibleMessage = entry.unlocked
      || category.equals("command")
      ? entry.message
      : "？？？？？？？？？？";
    text(
      visibleMessage,
      cardX + 126,
      cardY + 30,
      cardWidth - 142,
      42
    );
    contentY += APPLE_CATALOG_CARD_HEIGHT + APPLE_CATALOG_CARD_GAP;
    previousCategory = category;
  }
  popStyle();
}

void drawAppleCatalogSectionHeader(
  String title,
  float x,
  float y,
  float width
) {
  pushStyle();
  textAlign(LEFT, CENTER);
  textSize(14);
  fill(80);
  text(title, x, y + APPLE_CATALOG_SECTION_HEADER_HEIGHT / 2.0);
  float dividerX = x + textWidth(title) + 12;
  stroke(205);
  strokeWeight(1);
  line(
    dividerX,
    y + APPLE_CATALOG_SECTION_HEADER_HEIGHT / 2.0,
    x + width,
    y + APPLE_CATALOG_SECTION_HEADER_HEIGHT / 2.0
  );
  popStyle();
}

String getAppleCatalogCategory(AppleCatalogEntry entry) {
  if (entry.screenshotPath.equals("screenshots/default.png")) {
    return "default";
  }
  if (entry.screenshotPath.startsWith("screenshots/keyboard/")) {
    return "keyboard";
  }
  if (entry.screenshotPath.startsWith("screenshots/mouse/")) {
    return "mouse";
  }
  return "command";
}

String getAppleCatalogSectionTitle(String category) {
  if (category.equals("keyboard")) {
    return "キーボード";
  }
  if (category.equals("mouse")) {
    return "マウス";
  }
  return "コマンド";
}

float getAppleCatalogViewportTop(float panelTop) {
  return panelTop + APPLE_CATALOG_VIEWPORT_TOP;
}

float getAppleCatalogViewportHeight() {
  return PAUSE_PANEL_HEIGHT
    - APPLE_CATALOG_VIEWPORT_TOP
    - APPLE_CATALOG_VIEWPORT_BOTTOM_MARGIN;
}

float getAppleCatalogContentHeight() {
  float contentHeight = 0;
  String previousCategory = "";
  for (int i = 0; i < appleCatalogEntries.length; i++) {
    String category = getAppleCatalogCategory(appleCatalogEntries[i]);
    if (!category.equals(previousCategory)
      && !category.equals("default")) {
      contentHeight += APPLE_CATALOG_SECTION_HEADER_HEIGHT;
    }
    contentHeight += APPLE_CATALOG_CARD_HEIGHT + APPLE_CATALOG_CARD_GAP;
    previousCategory = category;
  }
  return max(0, contentHeight - APPLE_CATALOG_CARD_GAP);
}

float getAppleCatalogMaxScrollOffset() {
  return max(
    0,
    getAppleCatalogContentHeight() - getAppleCatalogViewportHeight()
  );
}

void snapAppleCatalogScrollOffsetToCard() {
  float maxScrollOffset = getAppleCatalogMaxScrollOffset();
  float nearestOffset = maxScrollOffset;
  float nearestDistance = abs(appleCatalogScrollOffset - maxScrollOffset);
  float contentY = 0;
  String previousCategory = "";
  for (int i = 0; i < appleCatalogEntries.length; i++) {
    String category = getAppleCatalogCategory(appleCatalogEntries[i]);
    if (!category.equals(previousCategory)
      && !category.equals("default")) {
      float headerOffset = constrain(contentY, 0, maxScrollOffset);
      float distance = abs(appleCatalogScrollOffset - headerOffset);
      if (distance < nearestDistance) {
        nearestOffset = headerOffset;
        nearestDistance = distance;
      }
      contentY += APPLE_CATALOG_SECTION_HEADER_HEIGHT;
    }

    float cardOffset = constrain(contentY, 0, maxScrollOffset);
    float distance = abs(appleCatalogScrollOffset - cardOffset);
    if (distance < nearestDistance) {
      nearestOffset = cardOffset;
      nearestDistance = distance;
    }
    contentY += APPLE_CATALOG_CARD_HEIGHT + APPLE_CATALOG_CARD_GAP;
    previousCategory = category;
  }
  appleCatalogScrollOffset = nearestOffset;
}

float getAppleCatalogScrollbarThumbHeight(
  float contentHeight,
  float viewportHeight
) {
  if (contentHeight <= viewportHeight) {
    return viewportHeight;
  }
  return max(
    APPLE_CATALOG_SCROLLBAR_MIN_THUMB_HEIGHT,
    viewportHeight * viewportHeight / contentHeight
  );
}

boolean isMouseOverAppleCatalogViewport(
  float pointX,
  float pointY,
  float panelLeft,
  float panelTop
) {
  float viewportTop = getAppleCatalogViewportTop(panelTop);
  float viewportBottom = viewportTop + getAppleCatalogViewportHeight();
  float scrollAreaLeft = panelLeft + 22;
  float scrollAreaRight = panelLeft + PAUSE_PANEL_WIDTH - 18;
  return pointX >= scrollAreaLeft
    && pointX <= scrollAreaRight
    && pointY >= viewportTop
    && pointY <= viewportBottom;
}

void handleAppleCatalogMouseWheel(float pointX, float pointY, float wheelCount) {
  float panelLeft = (width - PAUSE_PANEL_WIDTH) / 2.0;
  float panelTop = (height - PAUSE_PANEL_HEIGHT) / 2.0;
  if (!isMouseOverAppleCatalogViewport(
    pointX,
    pointY,
    panelLeft,
    panelTop
  )) {
    return;
  }
  appleCatalogScrollOffset = constrain(
    appleCatalogScrollOffset
      + wheelCount * (APPLE_CATALOG_CARD_HEIGHT + APPLE_CATALOG_CARD_GAP),
    0,
    getAppleCatalogMaxScrollOffset()
  );
  snapAppleCatalogScrollOffsetToCard();
}

void handleAppleCatalogKeyPressed(int pressedKeyCode) {
  if (pressedKeyCode == java.awt.event.KeyEvent.VK_UP) {
    if (!isAppleCatalogUpKeyDown) {
      isAppleCatalogUpKeyDown = true;
      scrollAppleCatalogBy(-1);
      appleCatalogKeyLastScrollAt = millis();
      hasAppleCatalogKeyRepeated = false;
    }
  } else if (pressedKeyCode == java.awt.event.KeyEvent.VK_DOWN) {
    if (!isAppleCatalogDownKeyDown) {
      isAppleCatalogDownKeyDown = true;
      scrollAppleCatalogBy(1);
      appleCatalogKeyLastScrollAt = millis();
      hasAppleCatalogKeyRepeated = false;
    }
  }
}

void handleAppleCatalogKeyReleased(int releasedKeyCode) {
  if (releasedKeyCode == java.awt.event.KeyEvent.VK_UP) {
    isAppleCatalogUpKeyDown = false;
  } else if (releasedKeyCode == java.awt.event.KeyEvent.VK_DOWN) {
    isAppleCatalogDownKeyDown = false;
  }
  if (!isAppleCatalogUpKeyDown && !isAppleCatalogDownKeyDown) {
    hasAppleCatalogKeyRepeated = false;
  }
}

void updateAppleCatalogKeyScroll() {
  if (isAppleCatalogUpKeyDown == isAppleCatalogDownKeyDown) {
    return;
  }
  int repeatDelay = hasAppleCatalogKeyRepeated
    ? APPLE_CATALOG_KEY_REPEAT_DELAY_MS
    : APPLE_CATALOG_KEY_INITIAL_REPEAT_DELAY_MS;
  int now = millis();
  if (now - appleCatalogKeyLastScrollAt < repeatDelay) {
    return;
  }

  scrollAppleCatalogBy(isAppleCatalogDownKeyDown ? 1 : -1);
  appleCatalogKeyLastScrollAt = now;
  hasAppleCatalogKeyRepeated = true;
}

void scrollAppleCatalogBy(int direction) {
  float scrollStep = APPLE_CATALOG_CARD_HEIGHT + APPLE_CATALOG_CARD_GAP;
  appleCatalogScrollOffset = constrain(
    appleCatalogScrollOffset + direction * scrollStep,
    0,
    getAppleCatalogMaxScrollOffset()
  );
  snapAppleCatalogScrollOffsetToCard();
}

void resetAppleCatalogKeyScrollState() {
  isAppleCatalogUpKeyDown = false;
  isAppleCatalogDownKeyDown = false;
  hasAppleCatalogKeyRepeated = false;
  appleCatalogKeyLastScrollAt = 0;
}

boolean beginAppleCatalogScrollbarDrag(
  float pointX,
  float pointY,
  float panelLeft,
  float panelTop
) {
  float trackX = panelLeft + APPLE_CATALOG_SCROLLBAR_X;
  float trackTop = getAppleCatalogViewportTop(panelTop);
  float trackHeight = getAppleCatalogViewportHeight();
  float contentHeight = getAppleCatalogContentHeight();
  float maxScrollOffset = getAppleCatalogMaxScrollOffset();
  if (maxScrollOffset <= 0
    || pointX < trackX - 5
    || pointX > trackX + APPLE_CATALOG_SCROLLBAR_WIDTH + 5
    || pointY < trackTop
    || pointY > trackTop + trackHeight) {
    return false;
  }

  float thumbHeight = getAppleCatalogScrollbarThumbHeight(
    contentHeight,
    trackHeight
  );
  float thumbTravel = trackHeight - thumbHeight;
  float thumbTop = trackTop
    + thumbTravel * appleCatalogScrollOffset / maxScrollOffset;
  if (pointY >= thumbTop && pointY <= thumbTop + thumbHeight) {
    appleCatalogScrollbarGrabOffset = pointY - thumbTop;
  } else {
    appleCatalogScrollbarGrabOffset = thumbHeight / 2.0;
    setAppleCatalogScrollbarThumbPosition(
      pointY - appleCatalogScrollbarGrabOffset,
      trackTop,
      thumbTravel,
      maxScrollOffset
    );
  }
  isAppleCatalogScrollbarDragging = true;
  return true;
}

void handleAppleCatalogScrollbarDrag(float pointY, float panelTop) {
  if (!isAppleCatalogScrollbarDragging) {
    return;
  }
  float trackTop = getAppleCatalogViewportTop(panelTop);
  float trackHeight = getAppleCatalogViewportHeight();
  float thumbHeight = getAppleCatalogScrollbarThumbHeight(
    getAppleCatalogContentHeight(),
    trackHeight
  );
  setAppleCatalogScrollbarThumbPosition(
    pointY - appleCatalogScrollbarGrabOffset,
    trackTop,
    trackHeight - thumbHeight,
    getAppleCatalogMaxScrollOffset()
  );
}

void setAppleCatalogScrollbarThumbPosition(
  float thumbTop,
  float trackTop,
  float thumbTravel,
  float maxScrollOffset
) {
  if (thumbTravel <= 0 || maxScrollOffset <= 0) {
    appleCatalogScrollOffset = 0;
    return;
  }
  float clampedThumbTop = constrain(thumbTop, trackTop, trackTop + thumbTravel);
  appleCatalogScrollOffset =
    (clampedThumbTop - trackTop) / thumbTravel * maxScrollOffset;
}