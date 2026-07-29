BEGIN;

--
-- Function: gen_random_uuid_v7()
-- Source: https://gist.github.com/kjmph/5bd772b2c2df145aa645b837da7eca74
-- License: MIT (copyright notice included on the generator source code).
--
create or replace function gen_random_uuid_v7()
returns uuid
as $$
begin
  -- use random v4 uuid as starting point (which has the same variant we need)
  -- then overlay timestamp
  -- then set version 7 by flipping the 2 and 1 bit in the version 4 string
  return encode(
    set_bit(
      set_bit(
        overlay(uuid_send(gen_random_uuid())
                placing substring(int8send(floor(extract(epoch from clock_timestamp()) * 1000)::bigint) from 3)
                from 1 for 6
        ),
        52, 1
      ),
      53, 1
    ),
    'hex')::uuid;
end
$$
language plpgsql
volatile;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "team_todo" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "team" text NOT NULL,
    "title" text NOT NULL,
    "assignee" text NOT NULL,
    "priority" bigint NOT NULL,
    "completed" boolean NOT NULL DEFAULT false,
    "position" bigint NOT NULL
);

-- Indexes
CREATE INDEX "team_todo_team_position" ON "team_todo" USING btree ("team", "position");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "serverpod_live_channel_cursor" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "channel" text NOT NULL,
    "cursor" bigint NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_live_channel_cursor_channel_unique" ON "serverpod_live_channel_cursor" USING btree ("channel");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "serverpod_live_command_receipt" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "actorKey" text NOT NULL,
    "commandId" uuid NOT NULL,
    "accepted" boolean NOT NULL,
    "message" text,
    "eventCursor" bigint,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_live_command_receipt_actor_command_unique" ON "serverpod_live_command_receipt" USING btree ("actorKey", "commandId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "serverpod_live_durable_event" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "channel" text NOT NULL,
    "cursor" bigint NOT NULL,
    "eventType" text NOT NULL,
    "payloadJson" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_live_durable_event_channel_cursor_unique" ON "serverpod_live_durable_event" USING btree ("channel", "cursor");
CREATE INDEX "serverpod_live_durable_event_channel_cursor" ON "serverpod_live_durable_event" USING btree ("channel", "cursor");


--
-- MIGRATION VERSION FOR shared_team_todos
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('shared_team_todos', '20260729181251321', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260729181251321', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20260129180959368', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260129180959368', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_idp
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_idp', '20260213194423028', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260213194423028', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_live
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_live', '20260729140642855', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260729140642855', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_core
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_core', '20260129181112269', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260129181112269', "timestamp" = now();


COMMIT;
