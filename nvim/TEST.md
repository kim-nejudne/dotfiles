# Day 2 Walkthrough — Data Model & GraphQL Server

**Goal:** Full schema in DB, GraphQL endpoint live, PokéAPI cache seeded.

Run top-to-bottom. Steps 1–2 (schema) gate everything else; 3–6 (GraphQL) and 7–8 (seed) can be done in either order after the migration lands.

> **Stack reality check.** This repo is **Next 16**, **Prisma 7** with a custom client output (`prisma/generated/client`) and the **Neon driver adapter**, not the Prisma 5 / `@prisma/client` setup the SPEC describes. Import Prisma via `@/lib/db` (already wired). Keep the existing `generator` and `datasource` blocks in `schema.prisma` untouched — only add models/enums.

---

## 1. Extend the Prisma schema

Open `prisma/schema.prisma`. **Leave the top two blocks exactly as they are:**

```prisma
generator client {
  provider = "prisma-client-js"
  output   = "./generated"
}

datasource db {
  provider = "postgresql"
}
```

Append the new enums and models from spec §4 (Day 1 already has `User`, `Team`, `TeamMember`, and the Auth.js tables — don't redefine them; just add the relation fields noted below):

```prisma
enum EpicStatus {
  ACTIVE
  COMPLETED
  CANCELLED
}

enum TaskStatus {
  TODO
  IN_PROGRESS
  DONE
}

model Project {
  id          String   @id @default(cuid())
  name        String
  description String?
  teamId      String
  team        Team     @relation(fields: [teamId], references: [id], onDelete: Cascade)
  epics       Epic[]
  createdAt   DateTime @default(now())

  @@index([teamId])
}

model Epic {
  id           String        @id @default(cuid())
  name         String
  description  String?
  projectId    String
  project      Project       @relation(fields: [projectId], references: [id], onDelete: Cascade)
  tasks        Task[]
  pokemonState PokemonState?
  status       EpicStatus    @default(ACTIVE)
  createdAt    DateTime      @default(now())

  @@index([projectId])
}

model Task {
  id          String     @id @default(cuid())
  title       String
  description String?
  storyPoints Int        @default(1)
  status      TaskStatus @default(TODO)
  epicId      String
  epic        Epic       @relation(fields: [epicId], references: [id], onDelete: Cascade)
  assigneeId  String?
  assignee    User?      @relation("assignee", fields: [assigneeId], references: [id])
  completedAt DateTime?
  createdAt   DateTime   @default(now())

  @@index([epicId])
}

model PokemonState {
  id        String         @id @default(cuid())
  epicId    String         @unique
  epic      Epic           @relation(fields: [epicId], references: [id], onDelete: Cascade)
  speciesId Int
  species   PokemonSpecies @relation(fields: [speciesId], references: [pokeApiId])
  currentXP Int            @default(0)
  level     Int            @default(1)
  isShiny   Boolean        @default(false)
  updatedAt DateTime       @updatedAt
}

model PokemonSpecies {
  pokeApiId      Int            @id
  name           String
  spriteUrl      String
  shinySpriteUrl String
  types          String[]
  evolvesIntoId  Int?
  evolutionLevel Int?
  states         PokemonState[]
}
```

Add these relation back-references to the **existing** models:

- `User`: add `tasks Task[] @relation("assignee")`
- `Team`: add `projects Project[]`

---

## 2. Migrate

```bash
npx prisma migrate dev --name domain-models
npx prisma generate
```

`migrate dev` writes a new folder under `prisma/migrations/` and applies it to the **dev** Neon branch. `prisma generate` regenerates the client into `prisma/generated/` (the custom output path — `@prisma/client` will _not_ have the new models, only the generated client does).

Verify in the Neon console (**dev** branch → Tables): `Project`, `Epic`, `Task`, `PokemonState`, `PokemonSpecies` plus the two new enum types.

> `String[]` (the `types` column) is a native Postgres array — fine on Neon, but it's why this schema can't run on SQLite if you ever add a local fallback.

---

## 3. Apollo Server at `/api/graphql`

```bash
npm install @apollo/server @as-integrations/next graphql graphql-tag
```

Create the SDL in `src/graphql/schema.ts` (types/queries/mutations/subscriptions straight from spec §5 — paste the full SDL there):

```ts
import gql from "graphql-tag";

export const typeDefs = gql`
  # ... full SDL from SPEC §5.1–§5.4 ...
  type Query {
    me: User
    project(id: ID!): Project
    projects(teamId: ID!): [Project!]!
    epic(id: ID!): Epic
    pokedex(teamId: ID!): [PokemonState!]!
  }
`;
```

Route handler — **Next 16 route handlers take a Web `Request` and must export each HTTP verb**. `@as-integrations/next` gives one handler we alias to both `GET` and `POST`:

```ts
// src/app/api/graphql/route.ts
import { ApolloServer } from "@apollo/server";
import { startServerAndCreateNextHandler } from "@as-integrations/next";
import { typeDefs } from "@/graphql/schema";
import { resolvers } from "@/graphql/resolvers";
import { auth } from "@/auth";
import { prisma } from "@/lib/db";

export type GraphQLContext = {
  session: Awaited<ReturnType<typeof auth>>;
  prisma: typeof prisma;
};

const server = new ApolloServer<GraphQLContext>({ typeDefs, resolvers });

const handler = startServerAndCreateNextHandler(server, {
  context: async () => ({ session: await auth(), prisma }),
});

export { handler as GET, handler as POST };
```

`await auth()` works here because route handlers can read the request cookies — the Auth.js session is resolved per request and dropped into resolver context.

---

## 4. Resolvers + auth context

Create `src/graphql/resolvers.ts`. Implement the read side first: `me`, `project`, `projects`, `epic`, `pokedex`.

- Every resolver pulls `session` from context. No `session?.user` → `throw new GraphQLError("UNAUTHENTICATED", { extensions: { code: "UNAUTHENTICATED" } })`.
- Team scoping is enforced with Prisma, not trust: before returning a project/epic/pokedex, confirm the user has a `TeamMember` row for that team. A helper `assertTeamMember(prisma, userId, teamId)` keeps this one-liner-able.
- Field resolvers: `PokemonState.xpToNextLevel` is **computed** (it's not a column) — derive it from `lib/xp.ts` once Day 5 exists; for now return a placeholder so the schema validates.

---

## 5. graphql-codegen → typed everything

```bash
npm install -D @graphql-codegen/cli @graphql-codegen/typescript @graphql-codegen/typescript-resolvers @graphql-codegen/typescript-operations
```

Point codegen at the **SDL file**, not the running server (no server needed to generate, and it works in CI):

```ts
// codegen.ts
import type { CodegenConfig } from "@graphql-codegen/cli";

const config: CodegenConfig = {
  schema: "src/graphql/**/*.ts",
  generates: {
    "src/generated/graphql.ts": {
      plugins: ["typescript", "typescript-resolvers", "typescript-operations"],
      config: { contextType: "@/app/api/graphql/route#GraphQLContext" },
    },
  },
};
export default config;
```

Add to `package.json` scripts: `"codegen": "graphql-codegen"`. Run `npm run codegen`. Output lands in `src/generated/graphql.ts` (kept under `src/` so the `@/*` alias resolves it; the SPEC's root `/generated` predates the `src/` layout).

Type the resolver map with the generated `Resolvers` type — TS will now flag any resolver that doesn't match the schema.

---

## 6. Zod schemas for mutation inputs

```bash
npm install zod
```

Create `src/lib/validation.ts` with one schema per mutation input (`CreateProjectInput`, `CreateEpicInput`, `CreateTaskInput`, …). Story points are the only tricky one — Fibonacci set, enforced here, reused Day 4:

```ts
import { z } from "zod";

export const STORY_POINTS = [1, 2, 3, 5, 8, 13] as const;
export const createTaskInput = z.object({
  title: z.string().min(1).max(200),
  epicId: z.string().cuid(),
  storyPoints: z.union(STORY_POINTS.map((n) => z.literal(n)) as never),
  assigneeId: z.string().cuid().optional(),
});
```

Mutations parse inputs at the top with `.parse()` — a `ZodError` becomes a `BAD_USER_INPUT` GraphQL error.

---

## 7. PokéAPI seed script

Create `src/lib/pokeapi.ts` with `seedPokemonSpecies()` — spec §10.2, but with the **evolution second pass** the spec leaves as a TODO:

1. Pass 1: fetch `?limit=151`, upsert each species (id, name, sprites, types).
2. Pass 2: for each species, fetch its `evolution-chain`, walk the chain, and set `evolvesIntoId` + `evolutionLevel` (the `min_level` on the next link's `evolution_details`).

Sprite fallback (risk register): if `sprites.front_default` is null, fall back to `https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/{id}.png`.

Make it runnable. Install a TS runner and add a script:

```bash
npm install -D tsx
```

Create `scripts/seed.ts` that imports and calls `seedPokemonSpecies()`, then `package.json`: `"seed": "tsx scripts/seed.ts"`.

---

## 8. Run the seed against dev

```bash
npm run seed
```

Verify in Neon (**dev** → `PokemonSpecies`): 151 rows, sprite URLs populated, and `evolvesIntoId`/`evolutionLevel` set for evolving lines (e.g. Bulbasaur #1 → `evolvesIntoId = 2`, `evolutionLevel = 16`; Eevee #133 → `evolvesIntoId = null`).

---

## Done when

`POST http://localhost:3000/api/graphql` with `query { me { name } }` returns your user (while signed in), and `query { pokedex(teamId: "...") }` runs against the seeded DB without error. Use the Apollo Sandbox at the same URL in a browser, or `curl`.

---

## Likely gotchas

- **`Cannot find module '@prisma/client'`:** this repo's client is generated to `prisma/generated/client`. Never import `@prisma/client` — always go through `@/lib/db`.
- **New models missing after migrate:** `prisma migrate dev` does not always regenerate the custom-output client. Run `npx prisma generate` explicitly.
- **Route handler 405 / "GET not exported":** Next 16 needs each verb exported by name. Aliasing one handler to both `GET` and `POST` (step 3) is required — Apollo Sandbox uses GET, operations use POST.
- **`auth()` returns null in resolvers:** the GraphQL fetch from the browser must be same-origin so the session cookie rides along. Cross-origin or missing `credentials` → no session.
- **Codegen can't find the schema:** point it at the SDL source files (`src/graphql/**/*.ts`), not `http://localhost:3000/api/graphql` — generating from a running server is flaky in CI and needs the server up.
- **Introspection in prod:** Apollo Server disables introspection in `NODE_ENV=production` by default. Leave it — don't re-enable for the public endpoint.
- **PokéAPI rate limits during seed:** 151 species + 151 evolution-chain calls back-to-back can get throttled. Add a small `await sleep(50)` between requests; the seed is one-shot so slow is fine.

