import processing.sound.*;

float maxDistance;
float[] lightX;
float[] lightY;
color[] lightColors;
boolean showWreath = false; 

// 音乐相关变量
SoundFile bgMusic; // 播放你的本地音乐
SinOsc bell;       // 用于点击时的敲钟音效
boolean isMuted = false;

// 访客计数器变量
int visitCount = 1; 
float displayCount = 1;
PFont cnFont; 

void setup() {
  size(600, 600);
  noStroke();
  maxDistance = dist(0, 0, width, height);

  // 加载系统默认的中文字体，解决底部乱码问题
  cnFont = createFont("PingFang SC", 16, true);
  if (cnFont == null) {
    cnFont = createFont("Microsoft YaHei", 16, true);
  }

  // 初始化环形彩灯
  int n = 24;
  lightX = new float[n];
  lightY = new float[n];
  lightColors = new color[n];
  for (int k = 0; k < n; k++) {
    float angle = TWO_PI * k / n;
    float rx = width * 0.42;
    float ry = height * 0.38;
    lightX[k] = width / 2 + cos(angle) * rx;
    lightY[k] = height / 2 + sin(angle) * ry;
    if (k % 3 == 0)      lightColors[k] = color(220, 40, 50);
    else if (k % 3 == 1) lightColors[k] = color(40, 180, 90);
    else                 lightColors[k] = color(255, 210, 90);
  }

  // ================= 音频初始化 =================
  // 1. 加载本地音乐
  bgMusic = new SoundFile(this, "merrychristmas.mp3");
  if (bgMusic != null) {
    bgMusic.loop(); // 循环播放
    bgMusic.amp(0.4); // 音量调到 0.4，以免盖过敲钟声
  } else {
    println("加载音乐失败，请检查文件名，或尝试转换为 mp3/wav 格式。");
  }

  // 2. 初始化敲钟合成器
  bell = new SinOsc(this);
  bell.amp(0);
}

void draw() {
  // 深红背景
  background(120, 20, 25);

  // 中心柔光
  noStroke();
  for (int r = 300; r > 0; r -= 10) {
    fill(150, 30, 35, 3);
    ellipse(width / 2, height / 2, r * 2, r * 2);
  }

  // 飘雪
  fill(255, 255, 255, 160);
  for (int i = 0; i < 70; i++) {
    float sx = (i * 137.5 + frameCount * 0.5) % width;
    float sy = (i * 97.3 + frameCount * 0.7) % height;
    float rr = 1.5 + (i % 3);
    ellipse(sx, sy, rr * 2, rr * 2);
  }

  // 距离控制圆点
  for (int i = 0; i <= width; i += 30) {
    for (int j = 0; j <= height; j += 30) {
      float mouseDist = dist(mouseX, mouseY, i, j);
      float t = mouseDist / maxDistance;
      float diameter = t * 66.0;

      color gold = color(255, 200, 80, 70);
      color red = color(200, 40, 50, 55);
      color green = color(40, 140, 80, 55);
      color farColor = ((i / 30 + j / 30) % 2 == 0) ? red : green;
      color c = lerpColor(gold, farColor, t);

      fill(c);
      ellipse(i, j, diameter, diameter);
    }
  }

  // 环形彩灯
  for (int k = 0; k < lightX.length; k++) {
    for (int g = 30; g > 0; g -= 6) {
      fill(red(lightColors[k]), green(lightColors[k]), blue(lightColors[k]), 10);
      ellipse(lightX[k], lightY[k], g * 2, g * 2);
    }
    fill(lightColors[k]);
    ellipse(lightX[k], lightY[k], 10, 10);
  }

  // 文字
  draw3DText("2027", width / 2, height * 0.40, min(width, height) * 0.16);
  draw3DText("Merry Christmas", width / 2, height * 0.56, min(width, height) * 0.065);

  // 显示访问量
  drawVisitorCounter();

  // 底部提示文字
  textFont(cnFont);
  fill(255, 255, 255, 120);
  textAlign(CENTER, CENTER);
  textSize(14);
  text("点击画面点亮花环与敲钟 / 右键静音音乐", width / 2, height - 30);

  // 绘制马赛克花环
  if (showWreath) {
    drawMosaicWreath();
  }
}

// ================= 计数器显示逻辑 =================
void drawVisitorCounter() {
  displayCount = lerp(displayCount, visitCount, 0.1);
  int shownCount = (int)Math.round(displayCount);
  
  textAlign(CENTER, CENTER);
  textSize(8);
  fill(255, 210, 90, 200); 
  text("访问量 (Clicks): " + shownCount, width / 2, height - 60);
}

// ================= 交互逻辑 =================
void mousePressed() {
  if (mouseButton == RIGHT) {
    isMuted = !isMuted;
    if (bgMusic != null) {
      if (isMuted) bgMusic.pause(); 
      else bgMusic.play();
    }
  } else {
    showWreath = !showWreath;
    visitCount++; 
    
    // 点击时敲钟：先发声，然后利用新线程让它自然衰减
    if (!isMuted) {
      bell.freq(880.0); // 高音A
      bell.amp(0.5);    // 敲击瞬间声音大
      
      // 启动一个线程，在 800 毫秒内把音量降为 0
      new Thread(new Runnable() {
        public void run() {
          try {
            for(int i=0; i<10; i++){
              bell.amp(0.5 * (1.0 - i/10.0));
              Thread.sleep(80);
            }
            bell.amp(0);
          } catch(Exception e) {}
        }
      }).start();
    }
  }
}

void mouseDoubleClicked() {
  isMuted = !isMuted;
  if (bgMusic != null) {
    if (isMuted) bgMusic.pause(); 
    else bgMusic.play();
  }
}

// ================= 绘制函数 =================
void draw3DText(String txt, float cx, float cy, float sz) {
  textAlign(CENTER, CENTER);
  textSize(sz);

  for (int d = 8; d > 0; d--) {
    fill(120, 15, 20); 
    text(txt, cx + d, cy + d);
  }

  fill(255, 210, 90);
  text(txt, cx, cy);

  fill(255, 245, 200, 180);
  text(txt, cx - 1, cy - 2);

  noFill();
  stroke(180, 60, 40);
  strokeWeight(1.5);
  text(txt, cx, cy);
  noStroke();
}

void drawMosaicWreath() {
  fill(0, 0, 0, 120);
  rect(0, 0, width, height);

  float cx = width / 2;
  float cy = height / 2;
  float outerR = min(width, height) * 0.42;
  float innerR = outerR * 0.62;
  int block = 14; 

  for (int x = 0; x < width; x += block) {
    for (int y = 0; y < height; y += block) {
      float d = dist(x + block / 2, y + block / 2, cx, cy);
      if (d > innerR && d < outerR) {
        float rnd = random(1);
        color c;
        if (rnd < 0.12) {
          c = color(220, 40, 50);
        } else if (rnd < 0.22) {
          c = color(255, 210, 90);
        } else {
          c = color(40 + random(30), 140 + random(50), 80 + random(30));
        }
        fill(c);
        rect(x + 1, y + 1, block - 2, block - 2);

        if (random(1) < 0.06) {
          fill(255, 255, 255, 180);
          rect(x + block * 0.3, y + block * 0.3, block * 0.4, block * 0.4);
        }
      }
    }
  }

  drawMosaicBow(cx, cy - outerR, block);
}

void drawMosaicBow(float bx, float by, int block) {
  color red = color(220, 40, 50);
  color gold = color(255, 210, 90);

  for (int i = -3; i <= 3; i++) {
    for (int j = -2; j <= 2; j++) {
      if (abs(i) + abs(j) < 4) {
        fill(red);
        rect(bx + i * block, by + j * block, block - 2, block - 2);
      }
    }
  }

  fill(gold);
  rect(bx - block / 2, by - block / 2, block, block);
}
