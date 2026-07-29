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
-- ACTION ALTER TABLE
--
DROP INDEX "board_card_board_unique";
ALTER TABLE "board_card" ADD COLUMN "title" text NOT NULL DEFAULT 'Untitled'::text;
CREATE INDEX "board_card_board_position" ON "board_card" USING btree ("board", "position");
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
-- MIGRATION VERSION FOR collaborative_board
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('collaborative_board', '20260729141707127', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260729141707127', "timestamp" = now();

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
