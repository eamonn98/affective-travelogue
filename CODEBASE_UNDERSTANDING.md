# Affective Travelogue Codebase Overview

This document provides a comprehensive overview of the `Affective Travelogue` platform's architecture and codebase structure to facilitate an understanding of the entire app.

## High-Level Architecture
The project is split into a **Vue 3 Frontend** (Single-Page Application) and a **Python FastAPI Backend** that handles routing, AI generation, and evaluation for travelogues. Docker is used for potential orchestration (`docker-compose.yml`), although local setups use `uv` directly for Python dependency management.

### Backend (`/backend`)
The backend is a RESTful API powered by Python 3 and FastAPI, designed to manage travel routes, voice/text waypoints, generate cohesive travelogues utilizing AI, and handle their evaluation.

**Key Technologies:**
- **FastAPI**: Main web framework.
- **Python Package Manager**: managed by `uv` (`pyproject.toml`, `uv.lock`).
- **Data Models**: Pydantic schemas corresponding to database tables/graphs.
- **Testing**: Managed with Hurl (`tests.hurl`) allowing for elegant scriptable integration testing.

**Core Directories & Files:**
- `/api`: Contains the route definitions (`routers`) logically separating endpoints (routes, waypoints, generation, evaluation).
- `/models`: Houses the Pydantic schemas and database models (Neo4j/Cypher models).
- `/services`: Contains the business logic implementations for AI-synthesis and travelogue evaluation (using NLP metrics like BERTScore).
- `/utils`: Helper functions, logging setups, or configurations.
- `openapi.yaml`: A strictly defined OpenAPI 3.1.0 specification documenting the API interactions explicitly. 

### Frontend (`/frontend`)
The frontend is a Vue 3 Progressive Web App built with Vite and TypeScript, featuring dynamic map navigation and state management.

**Key Technologies:**
- **Vue 3 (Composition API)** & **TypeScript**.
- **Vite**: Ultra-fast bundler and dev server.
- **Vuetify**: Main UI component framework following Material Design principles.
- **Pinia**: Centralized state management for things like the active route and waypoints.
- **MapLibre GL & @maplibre/maplibre-gl-directions**: Core libraries for rendering interactive maps and route planning.
- **Axios**: HTTP client managing API communication.

**Core Directories & Files:**
- `/src/api`: Contains the Axios instance (`client.ts`) and the newly wired `types.ts` (interfaces mimicking `openapi.yaml`) alongside `services.ts` for unified fetching logic.
- `/src/components`: Reusable Vue components (UI elements, layout specifics).
- `/src/views`: Top-level page components bound to `vue-router`.
- `/src/stores`: Pinia stores containing business state across the UI.
- `/src/utils`: Frontend utility scripts.
- `/src/router.ts`: Configuration of routes across the single page app.

## API Integration (Front-to-Back Wiring)
Based on the defined `openapi.yaml`, the frontend successfully encapsulates all endpoints via custom Axios wrappers.

The newly formed frontend implementations reside in:
1. **`frontend/src/api/types.ts`**: Typescript schema representations of OpenAPI components (e.g., `RouteCreate`, `RouteResponse`, `WaypointCreate`, `EvaluationResponse`).
2. **`frontend/src/api/services.ts`**: Axios calls wrapping the endpoints:
   - **Routes**: `POST /api/routes/`, `GET /api/routes/{id}`, `PATCH /api/routes/{id}`, `DELETE /api/routes/{id}`, `POST /api/routes/{id}/finalise`
   - **Waypoints**: `POST /api/waypoints/`
   - **Generation**: `POST /api/generate/{route_id}`
   - **Evaluation**: `POST /api/evaluate/{route_id}`
   - **Health`: `GET /health`

This clear modularization maintains sync with the OpenAPI spec, allowing the frontend map logic to comfortably store paths and waypoints before generating AI travelogues.
