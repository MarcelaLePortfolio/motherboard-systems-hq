import { randomUUID } from "node:crypto";
import type { Database } from "better-sqlite3";

import {
  ASSURANCE,
  type BootstrapContext,
  type BootstrapDecision,
  type BootstrapEvidence,
} from "./isolated-owner-bootstrap-verifier.js";

/**
 * Ellis Stage 3 / Corridor 17 / UC-01.
 *
 * Isolated, nonproduction SQLite owner-bootstrap consumption.
 *
 * This is a separate synchronous implementation because better-sqlite3
 * cannot safely await the existing asynchronous verifier callback inside
 * a write transaction.
 *
 * The original asynchronous verifier remains unchanged.
 *
 * This module does not establish owner authority, authenticate a human,
 * issue credentials, enroll devices, publish trust, or integrate with
 * production infrastructure.
 *
 * Database contents are trusted inputs only when independently established
 * and protected by the authorized trusted composition boundary.
 */

const ID = /^[A-Za-z0-9_-]{1,128}$/;

const REJECTED: BootstrapDecision = Object.freeze({
  status: "REJECTED",
});

const ELIGIBLE: BootstrapDecision = Object.freeze({
  status: "ELIGIBLE",
});

type BootstrapRow = {
  bootstrap_id: string;
  installation_id: string;
  authorization_id: string;
  assurance: string;
  authority_status: string;
  authenticated_at: string | null;
  authentication_expires_at: string | null;
  authentication_status: string | null;
  consumed: number;
  conflicting: number;
  recovery_clear: number;
  emergency_denial_clear: number;
};

function validId(value: unknown): value is string {
  return typeof value === "string" && ID.test(value);
}

function timestamp(value: unknown): number | null {
  if (typeof value !== "string") return null;

  const parsed = Date.parse(value);

  if (
    !Number.isFinite(parsed) ||
    new Date(parsed).toISOString() !== value
  ) {
    return null;
  }

  return parsed;
}

function validEvidence(
  evidence: BootstrapEvidence,
  context: BootstrapContext,
): boolean {
  if (
    !evidence ||
    !context ||
    !validId(evidence.bootstrapId) ||
    !validId(evidence.installationId) ||
    !validId(evidence.authorizationId) ||
    !validId(context.installationId) ||
    evidence.installationId !== context.installationId ||
    evidence.assurance !== ASSURANCE ||
    evidence.candidateCredentialId !== null
  ) {
    return false;
  }

  const now = timestamp(context.now);
  const created = timestamp(evidence.createdAt);
  const expires = timestamp(evidence.expiresAt);

  return (
    now !== null &&
    created !== null &&
    expires !== null &&
    created <= now &&
    expires > now &&
    expires > created
  );
}

function eligibleRow(
  row: BootstrapRow | undefined,
  evidence: BootstrapEvidence,
  context: BootstrapContext,
): boolean {
  if (
    !row ||
    row.bootstrap_id !== evidence.bootstrapId ||
    row.installation_id !== context.installationId ||
    row.authorization_id !== evidence.authorizationId ||
    row.assurance !== ASSURANCE ||
    row.authority_status !== "ACTIVE" ||
    row.authentication_status !== "VERIFIED" ||
    row.consumed !== 0 ||
    row.conflicting !== 0 ||
    row.recovery_clear !== 1 ||
    row.emergency_denial_clear !== 1
  ) {
    return false;
  }

  const now = timestamp(context.now);
  const authenticatedAt = timestamp(row.authenticated_at);
  const authenticationExpires = timestamp(
    row.authentication_expires_at,
  );

  return (
    now !== null &&
    authenticatedAt !== null &&
    authenticationExpires !== null &&
    authenticatedAt <= now &&
    authenticationExpires > now &&
    authenticationExpires > authenticatedAt
  );
}

export function ensureIsolatedOwnerBootstrapTables(db: Database): void {
  db.exec(`
    CREATE TABLE IF NOT EXISTS ellis_isolated_owner_bootstrap (
      bootstrap_id TEXT PRIMARY KEY,
      installation_id TEXT NOT NULL,
      authorization_id TEXT NOT NULL,
      assurance TEXT NOT NULL
        CHECK (assurance = 'OWNER_ATTESTED_NONPRODUCTION'),
      authority_status TEXT NOT NULL
        CHECK (authority_status IN ('ACTIVE', 'REVOKED')),
      authenticated_at TEXT,
      authentication_expires_at TEXT,
      authentication_status TEXT
        CHECK (
          authentication_status IS NULL
          OR authentication_status IN ('VERIFIED', 'DENIED')
        ),
      consumed INTEGER NOT NULL DEFAULT 0
        CHECK (consumed IN (0, 1)),
      conflicting INTEGER NOT NULL DEFAULT 0
        CHECK (conflicting IN (0, 1)),
      recovery_clear INTEGER NOT NULL DEFAULT 0
        CHECK (recovery_clear IN (0, 1)),
      emergency_denial_clear INTEGER NOT NULL DEFAULT 0
        CHECK (emergency_denial_clear IN (0, 1)),
      consumed_at TEXT,
      CHECK (
        (consumed = 0 AND consumed_at IS NULL)
        OR
        (consumed = 1 AND consumed_at IS NOT NULL)
      )
    );

    CREATE TABLE IF NOT EXISTS ellis_isolated_owner_bootstrap_audit (
      audit_id TEXT PRIMARY KEY,
      bootstrap_id TEXT NOT NULL UNIQUE,
      installation_id TEXT NOT NULL,
      authorization_id TEXT NOT NULL,
      operation TEXT NOT NULL CHECK (operation = 'CONSUME'),
      occurred_at TEXT NOT NULL,
      FOREIGN KEY (bootstrap_id)
        REFERENCES ellis_isolated_owner_bootstrap(bootstrap_id)
    );

    CREATE TRIGGER IF NOT EXISTS
      ellis_isolated_owner_bootstrap_audit_no_update
    BEFORE UPDATE ON ellis_isolated_owner_bootstrap_audit
    BEGIN
      SELECT RAISE(ABORT, 'Bootstrap audit is append-only');
    END;

    CREATE TRIGGER IF NOT EXISTS
      ellis_isolated_owner_bootstrap_audit_no_delete
    BEFORE DELETE ON ellis_isolated_owner_bootstrap_audit
    BEGIN
      SELECT RAISE(ABORT, 'Bootstrap audit is append-only');
    END;
  `);
}

/**
 * Only the isolated trusted caller may supply this database connection.
 *
 * A successful result establishes atomic database consumption, not the
 * independent provenance of the stored authority or authentication.
 */
export function createIsolatedOwnerBootstrapSqliteVerifier(
  db: Database,
): Readonly<{
  verifyAndConsume(
    evidence: BootstrapEvidence,
    context: BootstrapContext,
  ): Promise<BootstrapDecision>;
}> {
  if (
    !db ||
    typeof db.prepare !== "function" ||
    typeof db.transaction !== "function"
  ) {
    throw new Error("SQLite bootstrap database required.");
  }

  return Object.freeze({
    async verifyAndConsume(
      evidence: BootstrapEvidence,
      context: BootstrapContext,
    ): Promise<BootstrapDecision> {
      try {
        if (!validEvidence(evidence, context)) {
          return REJECTED;
        }

        const commit = db.transaction((): boolean => {
          const row = db.prepare(`
            SELECT *
            FROM ellis_isolated_owner_bootstrap
            WHERE bootstrap_id = ?
          `).get(evidence.bootstrapId) as BootstrapRow | undefined;

          if (!eligibleRow(row, evidence, context)) {
            return false;
          }

          const updated = db.prepare(`
            UPDATE ellis_isolated_owner_bootstrap
            SET consumed = 1,
                consumed_at = ?
            WHERE bootstrap_id = ?
              AND installation_id = ?
              AND authorization_id = ?
              AND consumed = 0
              AND conflicting = 0
              AND recovery_clear = 1
              AND emergency_denial_clear = 1
              AND authority_status = 'ACTIVE'
              AND authentication_status = 'VERIFIED'
          `).run(
            context.now,
            evidence.bootstrapId,
            context.installationId,
            evidence.authorizationId,
          );

          if (updated.changes !== 1) {
            throw new Error("Bootstrap consumption conflict.");
          }

          db.prepare(`
            INSERT INTO ellis_isolated_owner_bootstrap_audit (
              audit_id,
              bootstrap_id,
              installation_id,
              authorization_id,
              operation,
              occurred_at
            ) VALUES (?, ?, ?, ?, 'CONSUME', ?)
          `).run(
            randomUUID(),
            evidence.bootstrapId,
            context.installationId,
            evidence.authorizationId,
            context.now,
          );

          return true;
        });

        return commit.immediate() === true ? ELIGIBLE : REJECTED;
      } catch {
        return REJECTED;
      }
    },
  });
}
