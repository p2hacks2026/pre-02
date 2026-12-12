PImage virusImage;
PImage virus2Image;
PImage rottenAppleImage;
SoundFile appleMinigameDamageSound;
ArrayList<VirusEnemy> virusEnemies = new ArrayList<VirusEnemy>();
boolean isAppleMinigameStarted = false;
boolean isAppleMinigameGameOver = false;
int appleMinigameScore = 0;
int appleMinigameHighScore = 0;
int appleMinigameHp = 3;
int appleMinigameStartedAt = 0;
int appleMinigameLastUpdateAt = 0;
int appleMinigameNextSpawnAt = 0;
int appleMinigameNextVirus2SpawnAt = 0;
int appleMinigameInvulnerableUntil = 0;
final int APPLE_MINIGAME_BASE_ENEMY_LIMIT = 20;
final int APPLE_MINIGAME_MAX_ENEMY_LIMIT = 40;
final int APPLE_MINIGAME_ENEMY_LIMIT_GROWTH_SECONDS = 20;
final int APPLE_MINIGAME_VIRUS2_START_DELAY_MS = 60000;
final int APPLE_MINIGAME_HIT_INVULNERABILITY_MS = 1000;
final float APPLE_MINIGAME_BASE_VIRUS_SPEED = 70;
final float APPLE_MINIGAME_VIRUS2_SPEED = APPLE_MINIGAME_BASE_VIRUS_SPEED * 1.5;
final float APPLE_MINIGAME_PLAYER_HITBOX_SCALE = 0.891;
final float APPLE_MINIGAME_PLAYER_HITBOX_TOP_TRIM_RATIO = 0.10;
final float APPLE_MINIGAME_VIRUS_HITBOX_SCALE = 0.80;
final float APPLE_MINIGAME_VIRUS_HITBOX_CENTER_X_OFFSET_RATIO = 0.10;
final float APPLE_MINIGAME_VIRUS_HITBOX_TOP_TRIM_RATIO = 0.05;

class VirusEnemy {
  float x;
  float y;
  boolean isVirus2;

  VirusEnemy(float spawnX, float spawnY, boolean spawnVirus2) {
    x = spawnX;
    y = spawnY;
    isVirus2 = spawnVirus2;
  }
}

void loadAppleMinigameAssets() {
  virusImage = loadRequiredImage("apple_minigame/virus.PNG");
  virus2Image = loadRequiredImage("apple_minigame/virus2.PNG");
  rottenAppleImage = loadRequiredImage("apple_minigame/rotten_apple.PNG");
  appleMinigameDamageSound = new SoundFile(this, "apple_minigame/平手打ち1.mp3");
  appleMinigameDamageSound.amp(gameVolume);
}

void resetAppleMinigame() {
  virusEnemies.clear();
  isAppleMinigameStarted = false;
  isAppleMinigameGameOver = false;
  appleMinigameScore = 0;
  appleMinigameHp = 3;
  appleMinigameStartedAt = 0;
  appleMinigameLastUpdateAt = 0;
  appleMinigameNextSpawnAt = 0;
  appleMinigameNextVirus2SpawnAt = 0;
  appleMinigameInvulnerableUntil = 0;
}

void startAppleMinigame() {
  int now = millis();
  virusEnemies.clear();
  isAppleMinigameStarted = true;
  isAppleMinigameGameOver = false;
  appleMinigameScore = 0;
  appleMinigameHp = 3;
  appleMinigameStartedAt = now;
  appleMinigameLastUpdateAt = now;
  appleMinigameNextSpawnAt = now;
  appleMinigameNextVirus2SpawnAt = now + APPLE_MINIGAME_VIRUS2_START_DELAY_MS;
  appleMinigameInvulnerableUntil = 0;
}

void restartAppleMinigame() {
  startAppleMinigame();
  appleCenterX = width / 2.0;
  appleCenterY = height / 2.0;
  isMoveUpPressed = false;
  isMoveLeftPressed = false;
  isMoveDownPressed = false;
  isMoveRightPressed = false;
  lastAppleMoveDirectionX = 0;
  lastAppleMoveDirectionY = -1;
  isSecretSwordSwinging = false;
  secretSwordSwingStartedAt = 0;
  isAppleMoveMode = true;
  isAppleSwordScene = true;
  hasAwakenedSword = true;
  lastAppleMoveUpdateAt = millis();
}

void updateAppleMinigame() {
  if (!hasAwakenedSword || isAppleMinigameGameOver) {
    return;
  }
  if (!isAppleMinigameStarted) {
    startAppleMinigame();
  }

  int now = millis();
  float elapsedSeconds = constrain(
    (now - appleMinigameLastUpdateAt) / 1000.0,
    0,
    0.1
  );
  appleMinigameLastUpdateAt = now;

  float gameTimeSeconds = (now - appleMinigameStartedAt) / 1000.0;
  appleMinigameScore = (int) gameTimeSeconds;
  if (gameTimeSeconds >= 90) {
    unlockAppleCatalogEntryByScreenshotPath(
      "screenshots/keyboard/m_1m30s.png"
    );
  }
  if (gameTimeSeconds >= 120) {
    unlockAppleCatalogEntryByScreenshotPath(
      "screenshots/keyboard/m_2m.png"
    );
  }
  appleMinigameHighScore = max(
    appleMinigameHighScore,
    appleMinigameScore
  );
  int spawnInterval = max(
    500,
    2200 - (int)(gameTimeSeconds * 10)
  );
  int maxActiveEnemies = min(
    APPLE_MINIGAME_MAX_ENEMY_LIMIT,
    APPLE_MINIGAME_BASE_ENEMY_LIMIT
      + (int)(gameTimeSeconds / APPLE_MINIGAME_ENEMY_LIMIT_GROWTH_SECONDS)
  );
  if (now >= appleMinigameNextSpawnAt) {
    spawnAppleMinigameVirus(false, maxActiveEnemies);
    appleMinigameNextSpawnAt = now + spawnInterval;
  }
  if (gameTimeSeconds >= APPLE_MINIGAME_VIRUS2_START_DELAY_MS / 1000.0
    && now >= appleMinigameNextVirus2SpawnAt) {
    float virus2GameTimeSeconds = gameTimeSeconds
      - APPLE_MINIGAME_VIRUS2_START_DELAY_MS / 1000.0;
    int virus2SpawnInterval = max(
      500,
      2200 - (int)(virus2GameTimeSeconds * 10)
    );
    spawnAppleMinigameVirus(true, maxActiveEnemies);
    appleMinigameNextVirus2SpawnAt = now + virus2SpawnInterval;
  }

  PVector swordPivot = isSecretSwordSwinging
    ? getSecretSwordPivot()
    : null;
  float swingAngle = isSecretSwordSwinging
    ? getSecretSwordSwingAngle()
    : 0;

  for (int i = virusEnemies.size() - 1; i >= 0; i--) {
    VirusEnemy virus = virusEnemies.get(i);
    float dx = appleCenterX - virus.x;
    float dy = appleCenterY - virus.y;
    float distance = sqrt(dx * dx + dy * dy);
    if (distance > 0) {
      float virusSpeed = virus.isVirus2
        ? APPLE_MINIGAME_VIRUS2_SPEED
        : APPLE_MINIGAME_BASE_VIRUS_SPEED + gameTimeSeconds * 0.15;
      virus.x += dx / distance * virusSpeed * elapsedSeconds;
      virus.y += dy / distance * virusSpeed * elapsedSeconds;
    }

    if (isSecretSwordSwinging
      && isVirusHitBySword(virus, swordPivot, swingAngle)) {
      virusEnemies.remove(i);
      continue;
    }

    if (now >= appleMinigameInvulnerableUntil
      && isVirusTouchingApple(virus)) {
      virusEnemies.remove(i);
      appleMinigameHp--;
      appleMinigameDamageSound.play();
      appleMinigameInvulnerableUntil =
        now + APPLE_MINIGAME_HIT_INVULNERABILITY_MS;
      if (appleMinigameHp <= 0) {
        isAppleMinigameGameOver = true;
        unlockAppleCatalogEntryByScreenshotPath(
          "screenshots/keyboard/m_gameover.png"
        );
        isMoveUpPressed = false;
        isMoveLeftPressed = false;
        isMoveDownPressed = false;
        isMoveRightPressed = false;
        break;
      }
    } else if (now < appleMinigameInvulnerableUntil
      && isVirusTouchingApple(virus)) {
      virusEnemies.remove(i);
    }
  }
}

void spawnAppleMinigameVirus(boolean isVirus2, int maxActiveEnemies) {
  if (virusEnemies.size() >= maxActiveEnemies) {
    removeOldestAppleMinigameVirus();
  }

  float halfWidth = getAppleSwordSceneHalfWidth();
  float halfHeight = getAppleSwordSceneHalfHeight();
  int edge = (int) random(4);
  float spawnX = 0;
  float spawnY = 0;

  if (edge == 0) {
    spawnX = -halfWidth;
    spawnY = random(halfHeight, height - halfHeight);
  } else if (edge == 1) {
    spawnX = width + halfWidth;
    spawnY = random(halfHeight, height - halfHeight);
  } else if (edge == 2) {
    spawnX = random(halfWidth, width - halfWidth);
    spawnY = -halfHeight;
  } else {
    spawnX = random(halfWidth, width - halfWidth);
    spawnY = height + halfHeight;
  }
  virusEnemies.add(new VirusEnemy(spawnX, spawnY, isVirus2));
}

void removeOldestAppleMinigameVirus() {
  if (virusEnemies.size() == 0) {
    return;
  }
  virusEnemies.remove(0);
}

boolean isVirusTouchingApple(VirusEnemy virus) {
  float playerHalfWidth = getAppleMinigamePlayerHitboxHalfWidth();
  float playerHalfHeight = getAppleMinigamePlayerHitboxHalfHeight();
  float virusHalfWidth = getAppleMinigameVirusHitboxHalfWidth();
  float virusHalfHeight = getAppleMinigameVirusHitboxHalfHeight();
  float virusCenterX = virus.x + getAppleMinigameVirusHitboxCenterOffsetX();
  float virusCenterY = virus.y + getAppleMinigameVirusHitboxCenterOffsetY();
  float playerCenterY = appleCenterY
    + getAppleMinigamePlayerHitboxCenterOffsetY();

  return abs(virusCenterX - appleCenterX) <= playerHalfWidth + virusHalfWidth
    && abs(virusCenterY - playerCenterY) <= playerHalfHeight + virusHalfHeight;
}

float getAppleMinigamePlayerHitboxHalfWidth() {
  return getAppleSwordSceneHalfWidth()
    * APPLE_MINIGAME_PLAYER_HITBOX_SCALE;
}

float getAppleMinigamePlayerHitboxHalfHeight() {
  float originalTop = appleVisibleTopRatio
    * GAME_APPLE_HEIGHT * SECRET_APPLE_SCALE;
  float originalBottom = appleVisibleBottomRatio
    * GAME_APPLE_HEIGHT * SECRET_APPLE_SCALE;
  float trimmedTop = originalTop
    + (originalBottom - originalTop)
    * APPLE_MINIGAME_PLAYER_HITBOX_TOP_TRIM_RATIO;
  return (originalBottom - trimmedTop)
    * APPLE_MINIGAME_PLAYER_HITBOX_SCALE / 2.0;
}

float getAppleMinigamePlayerHitboxCenterOffsetY() {
  float originalTop = appleVisibleTopRatio
    * GAME_APPLE_HEIGHT * SECRET_APPLE_SCALE;
  float originalBottom = appleVisibleBottomRatio
    * GAME_APPLE_HEIGHT * SECRET_APPLE_SCALE;
  float trimmedTop = originalTop
    + (originalBottom - originalTop)
    * APPLE_MINIGAME_PLAYER_HITBOX_TOP_TRIM_RATIO;
  return (trimmedTop + originalBottom) / 2.0;
}

float getAppleMinigameVirusHitboxHalfWidth() {
  return getAppleSwordSceneHalfWidth()
    * APPLE_MINIGAME_VIRUS_HITBOX_SCALE;
}

float getAppleMinigameVirusHitboxHalfHeight() {
  return getAppleSwordSceneHalfHeight()
    * APPLE_MINIGAME_VIRUS_HITBOX_SCALE
    * (1 - APPLE_MINIGAME_VIRUS_HITBOX_TOP_TRIM_RATIO);
}

float getAppleMinigameVirusHitboxCenterOffsetX() {
  return -getAppleSwordSceneHalfWidth()
    * APPLE_MINIGAME_VIRUS_HITBOX_CENTER_X_OFFSET_RATIO;
}

float getAppleMinigameVirusHitboxCenterOffsetY() {
  return getAppleSwordSceneHalfHeight()
    * APPLE_MINIGAME_VIRUS_HITBOX_SCALE
    * APPLE_MINIGAME_VIRUS_HITBOX_TOP_TRIM_RATIO;
}

boolean isVirusHitBySword(
  VirusEnemy virus,
  PVector swordPivot,
  float swordAngle
) {
  float dx = virus.x + getAppleMinigameVirusHitboxCenterOffsetX()
    - swordPivot.x;
  float dy = virus.y + getAppleMinigameVirusHitboxCenterOffsetY()
    - swordPivot.y;
  float cosine = cos(swordAngle);
  float sine = sin(swordAngle);
  float localX = cosine * dx + sine * dy;
  float localY = sine * dx - cosine * dy;
  float swordImageHeight = height * SECRET_SWORD_SCALE;
  float hitboxCenterY = swordImageHeight
    * (SECRET_SWORD_PIVOT_Y_RATIO + 0.16);
  float hitboxHalfWidth =
    width * SECRET_SWORD_SWING_HITBOX_WIDTH_SCALE * SECRET_SWORD_SCALE / 2.0;
  float hitboxHalfHeight =
    height * SECRET_SWORD_SWING_HITBOX_HEIGHT_SCALE * SECRET_SWORD_SCALE / 2.0;
  float virusHalfWidth = getAppleMinigameVirusHitboxHalfWidth();
  float virusHalfHeight = getAppleMinigameVirusHitboxHalfHeight();
  float enemyExtentX = abs(cosine) * virusHalfWidth
    + abs(sine) * virusHalfHeight;
  float enemyExtentY = abs(sine) * virusHalfWidth
    + abs(cosine) * virusHalfHeight;

  return abs(localX) <= hitboxHalfWidth + enemyExtentX
    && abs(localY - hitboxCenterY) <= hitboxHalfHeight + enemyExtentY;
}

void drawAppleMinigameViruses() {
  float imageWidth = GAME_APPLE_WIDTH * SECRET_APPLE_SCALE;
  float imageHeight = GAME_APPLE_HEIGHT * SECRET_APPLE_SCALE;
  pushStyle();
  imageMode(CORNER);
  for (int i = 0; i < virusEnemies.size(); i++) {
    VirusEnemy virus = virusEnemies.get(i);
    PImage enemyImage = virus.isVirus2 ? virus2Image : virusImage;
    float enemyLeft = virus.x - imageWidth / 2.0;
    float enemyTop = virus.y - imageHeight / 2.0;
    float visibleLeft = max(0, enemyLeft);
    float visibleTop = max(0, enemyTop);
    float visibleRight = min(width, enemyLeft + imageWidth);
    float visibleBottom = min(height, enemyTop + imageHeight);
    if (visibleRight <= visibleLeft || visibleBottom <= visibleTop) {
      continue;
    }

    int sourceLeft = max(
      0,
      floor((visibleLeft - enemyLeft) / imageWidth * enemyImage.width)
    );
    int sourceTop = max(
      0,
      floor((visibleTop - enemyTop) / imageHeight * enemyImage.height)
    );
    int sourceRight = min(
      enemyImage.width,
      ceil((visibleRight - enemyLeft) / imageWidth * enemyImage.width)
    );
    int sourceBottom = min(
      enemyImage.height,
      ceil((visibleBottom - enemyTop) / imageHeight * enemyImage.height)
    );
    image(
      enemyImage,
      visibleLeft,
      visibleTop,
      visibleRight - visibleLeft,
      visibleBottom - visibleTop,
      sourceLeft,
      sourceTop,
      sourceRight,
      sourceBottom
    );
  }
  popStyle();
}

void drawAppleMinigameHud() {
  pushStyle();
  textSize(18);
  textAlign(LEFT, TOP);
  fill(35);
  text("HP", 18, 16);
  popStyle();

  for (int i = 0; i < appleMinigameHp; i++) {
    image(appleImage, 72 + i * 42, 30, 36, 27);
  }

  pushStyle();
  textSize(18);
  textAlign(RIGHT, TOP);
  fill(35);
  text("TIME  " + formatAppleMinigameTime(appleMinigameScore), width - 18, 16);
  fill(180, 105, 20);
  text(
    "BEST TIME  " + formatAppleMinigameTime(appleMinigameHighScore),
    width - 18,
    42
  );
  popStyle();
}

String formatAppleMinigameTime(int seconds) {
  return nf(seconds / 60, 2) + ":" + nf(seconds % 60, 2);
}

void drawAppleMinigameGameOver() {
  background(30, 34, 45);
  image(
    rottenAppleImage,
    width / 2.0,
    height * 0.32,
    width * 0.32,
    height * 0.32
  );

  pushStyle();
  textAlign(CENTER, CENTER);
  fill(255);
  textSize(44);
  text("GAME OVER", width / 2.0, height * 0.56);
  textSize(22);
  text("TIME  " + formatAppleMinigameTime(appleMinigameScore), width / 2.0, height * 0.66);
  fill(255, 215, 100);
  text(
    "BEST TIME  " + formatAppleMinigameTime(appleMinigameHighScore),
    width / 2.0,
    height * 0.72
  );
  textSize(18);
  text("Rキーでリスタート", width / 2.0, height * 0.84);
  text("Ctrl+Rでリセット", width / 2.0, height * 0.90);
  popStyle();
}
