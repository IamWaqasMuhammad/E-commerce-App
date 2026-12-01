# Project Instructions for AI Coding Agents

Before planning, generating, or modifying any code in this repository, you MUST read and follow:
1. **Root API Documentation File** — Check the project root for the API documentation file (`API_DOCS.md`, `api_documentation.md`, etc.) before writing models, repositories, or endpoints. Never guess JSON keys or routes.
2. `docs/AGENT_RULES.md` — Strict coding rules, GetX conventions, Supabase data layer constraints, `#8E6CEF` Light/Dark design tokens, and forbidden packages.
3. `docs/ARCHITECTURE.md` — Feature-First folder structure, unidirectional data flow, and scaffolding checklist.

## Non-Negotiables
- **State Management, DI & Routing:** GetX (`get`) ONLY. Never use Riverpod, Bloc, or Provider.
- **Backend & Auth:** Supabase (`supabase_flutter`) ONLY supporting **Email/Password, Google Sign-In, and Facebook Login**. Never add Firebase dependencies.
- **No Code Generation:** Never use `build_runner`, `freezed`, or `json_serializable`. Write explicit manual `fromJson`/`toJson` methods.
- **Design System:** Primary color `#8E6CEF`. Every screen and widget must support both **Light and Dark themes** using `AppColors` / `Theme.of(context)`.
- **Separation of Concerns:** Views call Controllers; Controllers call Repositories; only Repositories call `Supabase.instance.client` or external APIs.