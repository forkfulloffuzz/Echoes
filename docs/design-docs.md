# Design Document: _Echoes_ (Working Title)

**Project Goal:** A high-tension, 2D top-down stealth game where the player navigates a pitch-black environment using sound as their only visual medium. The core experience centers on the "Blink" mechanic: enemies move when you can’t see them, and you can only see when you make noise.

---

## 1. Core Pillar: Sensory Paradox

The fundamental conflict of the game is **The Price of Sight**.

- To see the world, the player must create sound.
- Sound reveals the player to the "Angels" (Echo-Husks).
- Silence is safety, but it is also total blindness.

---

## 2. Technical Mechanics (The Sound-Visual System)

### A. Sound Propagation (Visual Mapping)

- **The Ripple:** Sound is visualized as an expanding ring. When the ring "touches" a tile or object, that object is rendered visible for a brief moment.
- **The Decay:** Visibility fades rapidly after the ripple passes. Players must rely on **spatial memory** to navigate between pulses.
- **Material Interaction:** \* _Reflective (Metal/Glass):_ Ripples bounce or travel further, providing high visibility but attracting distant enemies.
  - _Dampening (Carpet/Grass):_ Ripples are muffled, providing near-zero visibility but allowing for silent movement.

### B. Movement & Input

- **Standard Walk:** Creates consistent, small-radius ripples.
- **Stealth Crawl:** Zero-sound movement (total blindness).
- **The "Ping" (Active Pulse):** A manual burst of sound. Can be "charged" for a larger reveal at the cost of extreme noise.
- **The Sonic Boom (High Risk):** A directional dash that reveals a massive area but alerts every enemy in a wide radius.

---

## 3. The Enemies: Echo-Husks ("Angels")

The AI is governed by the **Observation Rule**:

- **Observed State:** If a sound ripple is currently "touching" a Husk, it is frozen in a static pose.
- **Dark State:** In total darkness (no active ripples touching it), the Husk moves at high speed toward the player’s last known coordinates or current position (depending on difficulty).

**Behavioral Loop:**

1. **Idle:** Stationary in the dark until a sound is detected.
2. **Stalk:** Moves silently toward the source of the noise.
3. **Lunge:** If the player is within range and the screen is black, the Husk closes the gap instantly.

---

## 4. Level Design Strategy

### Challenge Types

- **The Memory Maze:** A complex path with obstacles that the player must "snapshot" with a Ping and then navigate in the dark.
- **The Chokepoint:** A narrow hallway containing a stationary Husk. The player must use a "Decoy" sound (e.g., throwing a stone) to lure the Husk away before sneaking past in silence.
- **The Noise Trap:** Areas with "Cracked Glass" or "Creaky Floors" that force the player to reveal their location if they don't move slowly.

### Environmental Ambiance

- **Dripping Pipes:** Periodic, rhythmic pings that act as "safe" light sources.
- **Machinery:** Constant "visual noise" zones that allow for clear sight but act as "deafening" zones where the player cannot hear/detect approaching Husks.

---

## 5. Development Roadmap (Iteration Loop)

**Phase 1: The Sensory MVP (Current Focus)**

- Implement 2D Top-Down movement.
- Create the "Ripple Shader/Mask" that reveals tiles based on distance from the player.
- Fine-tune the **fade-out time** of the visuals to balance tension vs. playability.

**Phase 2: The Silent Predator**

- Implement the "Echo-Husk" freeze/move logic.
- Test the "Jump-scare" factor: Ensuring the Husk feels like it's "teleporting" closer in the dark.

**Phase 3: Risk/Reward Tuning**

- Add the "Sonic Boom" dash and the "Decoy Throw."
- Implement a "Speedrun Timer" and "Minimal Ping" scoring system.

---

## 6. Artistic Direction

- **Style:** High-contrast 2D. Pitch-black background.
- **Ripples:** Neon blue or white "sonar" lines.
- **Danger:** Red ripples or jagged visual distortions for loud noises/enemy alerts.
- **Audio:** Heavy focus on binaural 3D sound. Deep drones and sharp, echoing cracks.
  ds
