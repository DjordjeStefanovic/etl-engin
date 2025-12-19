# ETL En Gin - Copilot Instructions

## Project Overview
JHipster 9.0.0-beta.0 monolithic application with Spring Boot 3.5.8 backend, React 18.3 frontend, and PostgreSQL/H2 database. Uses JWT authentication, Redis caching, and Liquibase migrations.

## Architecture

### Backend Structure (Java 25)
- **Package**: `com.djordjes.scaffold`
- **Entry point**: `EtlEnGinApp.java` - main Spring Boot application
- **Layers** (enforced by ArchUnit in `TechnicalStructureTest`):
  - `domain/` - JPA entities (extend `AbstractAuditingEntity` for audit fields)
  - `repository/` - Spring Data JPA repositories
  - `service/` - Business logic layer with DTOs in `service/dto/`
  - `web/rest/` - REST controllers (prefix `/api`)
  - `security/` - JWT auth, `SecurityUtils`, `AuthoritiesConstants`
  - `config/` - Spring configuration classes

**Layer access rules**: Config → Web → Service → Persistence/Security → Domain (strictly enforced)

### Frontend Structure (React + TypeScript)
- **Path**: `src/main/webapp/app/`
- **State**: Redux Toolkit (`@reduxjs/toolkit`) with custom middleware in `app/config/`
- **Routing**: React Router 7 with lazy loading via `react-loadable`
- **UI**: Reactstrap (Bootstrap 5), FontAwesome icons
- **Build**: Webpack 5 with custom configs in `webpack/`

## Development Commands

### Backend
```bash
./mvnw              # Full build with frontend
./mvnw -Dskip.installnodenpm -Dskip.npm  # Backend only
./mvnw generate-sources  # Generate OpenAPI delegates from src/main/resources/swagger/api.yml
```

### Frontend
```bash
./npmw start        # Webpack dev server (auto-refresh)
./npmw backend:start # Spring Boot in parallel
npm run watch       # Both simultaneously
```

### Testing
```bash
./mvnw verify       # Backend tests (JUnit, ArchUnit, Cucumber)
npm test            # Frontend tests (Jest + React Testing Library)
```

### Docker Services
```bash
npm run docker:db:up    # PostgreSQL
npm run docker:redis:up # Redis cache
npm run services:up     # All services from src/main/docker/services.yml
```

## Code Patterns

### API-First Development
1. Define endpoints in `src/main/resources/swagger/api.yml`
2. Run `./mvnw generate-sources` to create delegate interfaces in `target/generated-sources/openapi/`
3. Implement delegates with `@Service` classes
4. Controllers use `@RestController` and inject delegate implementations

### Entity Creation
- Extend `AbstractAuditingEntity<Long>` for `createdBy`, `createdDate`, `lastModifiedBy`, `lastModifiedDate`
- Use `@Cache(usage = CacheConcurrencyStrategy.NONSTRICT_READ_WRITE)` for L2 cache
- Liquibase changelogs go in `src/main/resources/config/liquibase/changelog/`
- Reference in `master.xml` with JHipster needle comments

### REST Controllers
```java
@RestController
@RequestMapping("/api")
public class MyResource {
    // Use constructor injection (no @Autowired)
    // Return ResponseEntity<> for REST endpoints
    // Throw specific exceptions from web/rest/errors/
}
```

### Frontend State Management
- Redux slices in `app/shared/reducers/`
- Use `useAppDispatch()` and `useAppSelector()` hooks (typed)
- Async actions with `createAsyncThunk` from Redux Toolkit
- API calls via `axios` configured in `app/config/axios-interceptor.ts`

### Security
- JWT tokens in `Authorization: Bearer <token>` header
- Base64 secret in `application-dev.yml` (rotate for production!)
- Role checks via `hasAnyAuthority()` in `app/shared/auth/private-route.tsx`
- Backend uses `@PreAuthorize` with `AuthoritiesConstants.ADMIN` / `USER`

## Profiles & Configuration

### Spring Profiles
- **dev**: H2 database, hot reload, debug logging, Redis on localhost:6379
- **prod**: PostgreSQL, optimized build, no DevTools
- **api-docs**: Enables Swagger UI at `/swagger-ui/`
- **tls**: HTTPS on localhost:8443

Activate via `--spring.profiles.active=dev,api-docs` or `SPRING_PROFILES_ACTIVE` env var

### Environment Files
- `application.yml` - base config
- `application-dev.yml` - dev overrides (port 8077, H2 database)
- `application-prod.yml` - production settings
- `webpack/environment.js` - frontend build variables

## Build & Deploy

### Production Build
```bash
./mvnw -Pprod clean verify  # Creates optimized jar in target/
java -jar target/*.jar      # Run with prod profile
```

### Docker
```bash
npm run java:docker:prod    # Build Docker image with Jib (AMD64)
npm run java:docker:arm64   # For ARM64 (M1/M2 Macs)
```

## Testing Standards

### Backend
- **Unit tests**: `src/test/java/` mirroring `src/main/java/` structure
- **Architecture**: `TechnicalStructureTest` enforces layer boundaries
- **BDD**: Cucumber tests in `cucumber/` package
- Use `@SpringBootTest` for integration tests

### Frontend
- **Location**: `*.spec.tsx` files colocated with components
- **Config**: `jest.conf.js` with `jest-fixed-jsdom` environment
- **Coverage**: Reports in `target/test-results/`
- Mock Redux store with `setupStore()` from testing utilities

## Key Conventions

- Use `./mvnw` and `./npmw` wrappers (installs correct Node/Maven versions)
- Never commit `application-dev.yml` JWT secrets to production
- Frontend uses TypeScript aliases defined in `tsconfig.json`
- All REST endpoints return `application/problem+json` for errors (RFC 7807)
- Dates use `Instant` (backend) and `dayjs` (frontend) - configured in `app/config/dayjs.ts`
- I18n translations in `src/main/webapp/i18n/` (React-Intl format)

## Common Issues

### "CORS blocked"
Add origin to `jhipster.cors.allowed-origins` in `application-dev.yml`

### Redis connection errors
Run `docker compose -f src/main/docker/redis.yml up` or disable cache with `spring.cache.type: none`

### OpenAPI generation fails
Ensure `src/main/resources/swagger/api.yml` is valid OpenAPI 3.0.1. Test with Swagger Editor: `docker compose -f src/main/docker/swagger-editor.yml up`

### ArchUnit test failures
Respect layer access rules: Web can't directly access Domain, Service layer is mandatory between Web and Persistence.
