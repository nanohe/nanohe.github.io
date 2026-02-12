---
title: Web Game Design Tech Stack
date: 2026-02-12 10:00:00
tags:
  - Game Development
  - Phaser
  - TypeScript
  - Tech Stack
  - Web Games
categories:
  - Game Dev
---

A practical tech stack for building web games, based on the learning path. These are the core technologies, frameworks, and tools you'll work with.

## Core Web Technologies

| Technology | Role |
|------------|------|
| **HTML** | Page structure and canvas container |
| **CSS** | Layout, responsive design, UI styling |
| **JavaScript / TypeScript** | Game logic, DOM, event handling, browser APIs |

Understanding the **DOM**, **event handling**, and how browsers render content is essential. TypeScript adds type safety and better tooling for larger projects.

## Rendering Layer

| Technology | Use case |
|------------|----------|
| **Canvas API** | Raw drawing surface — shapes, frames, clearing and redrawing. Understanding this makes every framework make more sense. |
| **WebGL** | Hardware-accelerated 2D/3D graphics (often abstracted by frameworks) |

## Game Frameworks & Engines

### 2D

| Framework | Best for |
|-----------|----------|
| **Phaser 3** | Full-featured: game loop, physics, asset loading, input, animations, scenes. Industry standard for 2D web games. |
| **PixiJS** | Pure rendering engine — fast 2D graphics without game logic. Use when you want more control over architecture. |

### 3D

| Framework | Best for |
|-----------|----------|
| **Three.js** | Most popular 3D web library. Great docs and community. |
| **Babylon.js** | Full 3D engine with physics, particles, and advanced features. |

## Asset Pipeline & Tools

| Tool | Purpose |
|------|---------|
| **Sprite sheets / texture atlases** | Optimized 2D art — Phaser handles these natively. |
| **Aseprite** | Pixel art creation and animation |
| **Tiled** | Level and map editor |
| **TexturePacker** | Sprite atlas generation |

## Asset Sources

- **OpenGameArt** — Free, open game assets
- **itch.io** — Asset packs and game assets
- **Kenney.nl** — High-quality free assets

## Persistence & Backend

| Approach | Use case |
|----------|----------|
| **localStorage** | High scores, simple save states, preferences |
| **Backend API** | Leaderboards, user accounts, cloud saves |

## Summary

For most 2D web games, a typical stack is:

- **TypeScript** + **Phaser 3** + **Canvas/WebGL**
- **Sprite sheets** and **texture atlases** for art
- **Tiled** for level design (if needed)
- **localStorage** or a simple backend for persistence

Start with the core stack and add tools as your project grows.
