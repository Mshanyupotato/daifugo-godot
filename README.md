# Daifugo Card Game

[English](#english) | [Français](#français) | [Русский](#русский)

---

## English
<a name="english"></a>

A digital implementation of the Japanese card game Daifugo (大富豪) built with Godot Engine 4.4.

### Features

- Traditional Japanese Daifugo rules
- 2-4 players (1 human + up to 3 AI opponents)
- Two AI difficulty levels (Easy and Hard)
- Multiple languages support (English, French, Russian)
- Special card effects (8s clear the table, Revolution with 4 cards)
- Score tracking system
- Role-based gameplay (Daifugo, Fugo, Hinmin, Daihinmin)

### Game Rules

#### Basic Rules
- Players aim to get rid of all their cards first
- Card hierarchy: 3 (lowest) → 4 → 5 → ... → K → A → 2 (highest)
- Players can play single cards or sets of the same rank
- Must play cards higher than the previous play
- Pass if unable to play

#### Special Rules
- Revolution: Playing four cards of the same rank reverses the card hierarchy
- 8-Cut: Playing an 8 clears the table and gives you another turn
- Winner's Advantage: The winner of each round (Daifugo) starts the next round
- Scoring System:
  - Daifugo (President): 5 points
  - Fugo (Vice-President): 3 points
  - Hinmin (Poor): 1 point
  - Daihinmin (Very Poor): 0 points

### Project Structure

```
daifugo/
├── autoload
│   ├── localization_manager.gd
│   └── game_manager.gd
├── .godot
│   ├── .gdignore
│   └── imported/
│       └── ...
├── scenes
│   ├── main_menu.tscn
│   ├── player.tscn
│   ├── ai_player.tscn
│   ├── card.tscn
│   ├── game.tscn
│   ├── main_menu.gd
│   ├── card.gd
│   ├── game.gd
│   └── ai_player.gd
├── translations
│   ├── text.csv
│   ├── text.en.translation
│   ├── text.fr.translation
│   └── text.ru.translation
├── scripts
│   └── player.gd
├── icon.svg
├── project.godot
├── LICENSE
└── README.md
```

### Development

#### Prerequisites
- Godot Engine 4.4
- Basic knowledge of GDScript

#### Setup

1. Clone the repository:

   ```
   git clone https://github.com/yourusername/your-repo-name.git
   ```

2. Open the project in [Godot Engine 4.4](https://godotengine.org/download).

3. Run the main scene:

   ```
   scenes/main_menu.tscn
   ```

### License

This project is licensed under the MIT License - see the LICENSE file for details.

### Contact

For bug reports and feature requests, please use the GitHub issues system. 

---

## Français
<a name="français"></a>

Une implémentation numérique du jeu de cartes japonais Daifugo (大富豪) développée avec le moteur Godot 4.4.

### Fonctionnalités

* Règles traditionnelles du Daifugo japonais
* 2 à 4 joueurs (1 joueur humain + jusqu’à 3 IA)
* Deux niveaux de difficulté pour l’IA (Facile et Difficile)
* Prise en charge de plusieurs langues (anglais, français, russe)
* Effets spéciaux de cartes (8 vide la table, Révolution avec 4 cartes identiques)
* Système de score
* Jeu basé sur les rôles (Daifugo, Fugo, Hinmin, Daihinmin)

### Règles du Jeu

#### Règles de Base

* L’objectif est de se débarrasser de toutes ses cartes en premier
* Hiérarchie des cartes : 3 (plus faible) → 4 → ... → K → A → 2 (plus forte)
* On peut jouer des cartes seules ou des groupes de cartes de même valeur
* Il faut jouer des cartes plus fortes que la combinaison précédente
* On passe si on ne peut pas jouer

#### Règles Spéciales

* Révolution : 4 cartes identiques inversent la hiérarchie
* 8-Cut : Jouer un 8 vide la table et donne un nouveau tour
* Avantage du gagnant : Le Daifugo commence le tour suivant
* Système de points :

  * Daifugo (Président) : 5 points
  * Fugo (Vice-Président) : 3 points
  * Hinmin (Pauvre) : 1 point
  * Daihinmin (Très Pauvre) : 0 point

### Structure du Projet

```
daifugo/
├── autoload
│   ├── localization_manager.gd
│   └── game_manager.gd
├── .godot
│   ├── .gdignore
│   └── imported/
│       └── ...
├── scenes
│   ├── main_menu.tscn
│   ├── player.tscn
│   ├── ai_player.tscn
│   ├── card.tscn
│   ├── game.tscn
│   ├── main_menu.gd
│   ├── card.gd
│   ├── game.gd
│   └── ai_player.gd
├── translations
│   ├── text.csv
│   ├── text.en.translation
│   ├── text.fr.translation
│   └── text.ru.translation
├── scripts
│   └── player.gd
├── icon.svg
├── project.godot
├── LICENSE
└── README.md
```

### Développement

#### Prérequis

* Godot Engine 4.4
* Connaissances de base en GDScript

#### Installation

1. Cloner le dépôt :

   ```bash
   git clone https://github.com/yourusername/your-repo-name.git
   ```

2. Ouvrir le projet dans [Godot Engine 4.4](https://godotengine.org/download).

3. Lancer la scène principale :

   ```
   scenes/main_menu.tscn
   ```

### Licence

Ce projet est sous licence MIT – voir le fichier LICENSE pour plus d'informations.

### Contact

Pour signaler des bugs ou demander des fonctionnalités, veuillez utiliser le système de tickets GitHub.

---

## Русский
<a name="русский"></a>

Цифровая реализация японской карточной игры Daifugo (大富豪), созданная на Godot Engine 4.4.

### Особенности

* Классические правила японского Daifugo
* 2–4 игрока (1 человек + до 3 ИИ)
* Два уровня сложности ИИ (Лёгкий и Сложный)
* Поддержка нескольких языков (английский, французский, русский)
* Специальные эффекты карт (8 очищает стол, Революция из 4 карт)
* Подсчёт очков
* Игровые роли (Daifugo, Fugo, Hinmin, Daihinmin)

### Правила Игры

#### Основные Правила

* Цель — первым избавиться от всех карт
* Иерархия карт: 3 (самая слабая) → 4 → ... → K → A → 2 (самая сильная)
* Можно выкладывать одиночные карты или наборы одного достоинства
* Нужно играть карты сильнее предыдущих
* Если нет подходящей карты — пас

#### Особые Правила

* Революция: 4 одинаковые карты меняют иерархию
* 8-Cut: 8 сбрасывает карты на столе и даёт ещё один ход
* Преимущество победителя: Daifugo начинает следующий раунд
* Система очков:

  * Daifugo (Президент): 5 очков
  * Fugo (Вице-президент): 3 очка
  * Hinmin (Бедный): 1 очко
  * Daihinmin (Очень бедный): 0 очков

### Структура Проекта

```
daifugo/
├── autoload
│   ├── localization_manager.gd
│   └── game_manager.gd
├── .godot
│   ├── .gdignore
│   └── imported/
│       └── ...
├── scenes
│   ├── main_menu.tscn
│   ├── player.tscn
│   ├── ai_player.tscn
│   ├── card.tscn
│   ├── game.tscn
│   ├── main_menu.gd
│   ├── card.gd
│   ├── game.gd
│   └── ai_player.gd
├── translations
│   ├── text.csv
│   ├── text.en.translation
│   ├── text.fr.translation
│   └── text.ru.translation
├── scripts
│   └── player.gd
├── icon.svg
├── project.godot
├── LICENSE
└── README.md
```

### Разработка

#### Необходимое

* Godot Engine 4.4
* Базовые знания GDScript

#### Установка

1. Клонируйте репозиторий:

   ```bash
   git clone https://github.com/yourusername/your-repo-name.git
   ```

2. Откройте проект в [Godot Engine 4.4](https://godotengine.org/download).

3. Запустите главную сцену:

   ```
   scenes/main_menu.tscn
   ```

### Лицензия

Проект распространяется под лицензией MIT. Подробнее см. файл LICENSE.

### Контакты

Об ошибках и предложениях сообщайте через систему Issues на GitHub.
