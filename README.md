# 🏎️🐦 F1 Bird — Assembly Language Game

F1 Bird is a Flappy Bird–style game built completely in **x86 Assembly (16-bit DOS)**.  
The player controls a bird and must survive by flying through moving pipes while the environment animates in real time.

This project demonstrates **low-level game development**, including direct video memory access, BIOS interrupts, real-time keyboard handling, and procedural object movement.

---

## 🎮 Game Features

### ✅ Title & Game Over Screens
- Large custom **ASCII art title screen**
- Dedicated **GAME OVER** screen with score display

### ✅ Real-Time Gameplay
- Continuous game loop  
- Gravity system pulls the bird down  
- Spacebar lets the bird fly upward  

### ✅ Pipe Obstacle System
- Multiple moving vertical pipes  
- Randomly generated gaps  
- Pipes move from **right to left**  
- Collision detection with pipes and boundaries  

### ✅ Animated Environment
- Randomly generated **twinkling stars**
- Decorative spike borders
- Moving clouds in day mode  

### ✅ Day / Night Mode
- Press **N** to toggle between modes  
- Changes colors, background, and visuals  
- Night mode includes animated star field  

### ✅ Score System
- Live score counter  
- Best score tracking  
- Score shown on game over screen  

### ✅ Low-Level Graphics
- Direct access to **0xB800 video memory**
- Manual screen clearing and drawing  
- Custom characters and coloring  

---

## 🕹️ Controls

| Key | Action |
|-----|--------|
Spacebar | Fly upward  
Enter | Start / Restart game  
N | Toggle day/night mode  
Q | Quit game  
ESC | Exit during gameplay  

---

## 🛠️ Technologies Used

- x86 Assembly (16-bit real mode)  
- BIOS interrupts (10h, 16h, 1Ah, 15h)  
- DOS `.COM` program  
- Real-time game loop  

---

## ▶️ How to Run

1. Install **DOSBox**
2. Mount your project folder:
   ```
   mount c path_to_project
   c:
   ```
3. Assemble:
   ```
   nasm F1_Bird.asm -o F1_Bird.com
   ```
4. Run:
   ```
   F1_Bird.com
   ```
### OR
- Visit the website ***xide.nullprime.com*** and just copy and paste the code written in F1_Bird.asm and enjoy
---

## 🎯 Objective

- Keep the bird in the air  
- Pass through pipe gaps  
- Avoid top and bottom spikes  
- Survive as long as possible  

---

## 📂 Project Structure

```
Flappy_Bird/
 └── F1_Bird.asm
```

---

## 👨‍💻 Author

**Ghulam Murtaza**  && **Hassan Shakil Pasha**
FAST NUCES – Data Science  
Assembly Language Game Project

---

## ⭐ Highlights

- Complete game in pure Assembly  
- No external libraries  
- Real-time rendering  
- Procedural obstacles  
- Classic retro-style gameplay  
