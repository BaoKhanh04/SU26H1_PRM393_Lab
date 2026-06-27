# AI Task Manager (AGM2)

An intelligent productivity application built with Flutter that features user authentication, SQLite local database persistence, and Google Gemini AI integration. The project is organized using a clean, scalable **Feature-First Architecture** designed for long-term maintainability.

---

## 🎨 Design Philosophy & UI/UX

This application follows a premium visual design system based on **Material Design 3**, featuring:
- **Harmonious Color Palette**: Tailored HSL colors, slate borders, and dynamic teal and mint accents.
- **Dark & Light Themes**: Seamless visual transition reflecting device settings or manual locking.
- **Premium Components**: Reusable card layout containers, inputs with validation helpers, action status buttons, and drag-and-drop Kanban columns.

---

## 📂 Architecture Layout

The codebase uses a **Feature-First Architecture** structured as follows:

```
lib/
  main.dart                    # Application entry point & theme initialization
  core/                        # Shared Layer (feature-agnostic)
    models/                    # Data models (TaskModel, UserModel, subtasks)
    prompts/                   # Gemini AI prompt templates
    services/                  # Database, notifications, Gemini API, and backup cache
    theme/                     # Design tokens & styles
    utils/                     # Common utilities (date formatters)
    widgets/                   # Reusable UI primitives (buttons, cards, text fields)
  features/                    # Feature Layer (modular slices)
    auth/                      # Sign in, Sign up, session management
    dashboard/                 # HomeScreen layout containing the navigation shell
    tasks/                     # Task manager lists, drag targets, Kanban columns
    pomodoro/                  # Focus timers & session indicators
    statistics/                # Productivity metrics and visual distribution charts
    profile/                   # Avatar customization & password controls
    settings/                  # Personalization preferences (Theme mode, colors)
```

For a detailed breakdown of each folder and file, see the [Architecture Documentation](docs/architecture.md).

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (>= 3.12.0)
- A Google Gemini API key from [Google AI Studio](https://aistudio.google.com/apikey)

### Setup & Installation

1. **Clone the Repository**
2. **Retrieve Dependencies**
   ```bash
   flutter pub get
   ```
3. **Configure Environment variables**
   Create a `.env` file in the root of the project (if it doesn't already exist) and define your Google Gemini key:
   ```env
   GEMINI_API_KEY=YOUR_GEMINI_API_KEY_HERE
   ```
4. **Run the Application**
   ```bash
   flutter run
   ```

---

## 📖 Project Documentation

Detailed design documents are available in the [docs/](docs/) folder:

1. **[Active Features List](docs/features.md)**: Details user capabilities, authentication parameters, Kanban boards, Pomodoro timer rules, stats streaking, and personalization scopes.
2. **[Architecture Structure & Directory Guide](docs/architecture.md)**: Explains the Feature-First directory structure, file mappings, and architectural dependency rules with Mermaid charts.
3. **[Technical Flows & Sequence Charts](docs/flows.md)**: Explains step-by-step sequence diagrams showing user log-in validation, AI task compilation request-response loops, and database sync processes.
