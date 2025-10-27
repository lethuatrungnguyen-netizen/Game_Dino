import 'package:flutter/material.dart';

class C {
  // World
  static const double W = 800;
  static const double H = 300;
  static const double groundY = 260;

  // Dino
  static const double dinoX = 40;
  static const double dinoW = 40;
  static const double dinoH = 45;
  static const double gravity = 980;
  static const double jumpV = -420;

  // Obstacle
  static const double obsW = 45;
  static const double obsH = 45;
  static const double baseSpeed = 140;
  static const double speedGrowthPerSec = 0.01;

  // Items
  static const double itemW = 30;
  static const double itemH = 30;
  static const double itemSpawnMin = 10;
  static const double itemSpawnMax = 20;

  // Boosts
  static const double boostMultiplier = 1.25;
  static const double boostDuration = 5.0;
  static const double jumpBoostDuration = 6.0;
  static const double jumpBoostMultiplier = 1.2;
  static const int healAmount = 10;

  // HP
  static const int maxHP = 50;
  static const int hitDamage = 10;
  static const double iframe = 0.7;

  // Fly item
  static const double flyCooldownMin = 5;
  static const double flyCooldownMax = 10;
  static const double flyItemChance = 0.28;

  // Ptero
  static const double pteroW = 50;
  static const double pteroH = 50;
  static const double pteroMinY = 90;
  static const double pteroMaxY = 180;

  // Form3 (invincible)
  static const double form3ItemChance = 0.12;
  static const double form3CooldownMin = 15;
  static const double form3CooldownMax = 36;
  static const double form3Duration = 10;

  // Colors
  static const Color groundDark = Color(0xFFD4C40F);
  static const Color groundLine = Color(0xFF131409);
  static const Color skyTop = Color(0xFF0F172A);
  static const Color skyBottom = Color(0xFF1E293B);

  // Audio
  static const String bgmAsset = 'audio/nhacnen.mp3';
}

class Palette {
  static const TextStyle hud = TextStyle(
    color: Color.fromARGB(255, 0, 13, 17),
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );
  static const TextStyle hint = TextStyle(
    color: Color.fromARGB(179, 0, 10, 11),
    fontSize: 18,
    fontWeight: FontWeight.w700,
  );
}
