import assert from "node:assert/strict";
import test from "node:test";
import Database from "better-sqlite3";

import {
  ASSURANCE,
  type BootstrapContext,
  type BootstrapEvidence,
} from "./isolated-owner-bootstrap-verifier.js";

import {
  createIsolatedOwnerBootstrapSqliteVerifier,
  ensureIsolatedOwnerBootstrapTables,
} from "./isolated-owner-bootstrap-sqlite-provider.js";

const NOW = "2026-12-01T12:00:00.000Z";

function fixture() {
  const db = new Database(":memory:");
  db.pragma("foreign_keys = ON");

  ensureIsolatedOwnerBootstrapTables(db);

  const evidence: BootstrapEvidence = {
    bootstrapId: "bootstrap-1",
    installationId: "installation-1",
    authorizationId: "authorization-1",
    assurance: ASSURANCE,
    createdAt: "2026-12-01T11:50:00.000Z",
    expiresAt: "2026-12-01T12:10:00.000Z",
    candidateCredentialId: null,
  };

  const context: BootstrapContext = {
    installationId: "installation-1",
    now: NOW,
  };

  db.prepare(`
    INSERT INTO ellis_isolated_owner_bootstrap (
      bootstrap_id,
      installation_id,
      authorization_id,
      assurance,
      authority_status,
      authenticated_at,
      authentication_expires_at,
      authentication_status,
      recovery_clear,
      emergency_denial_clear
    ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, 1, 1)
  `).run(
    evidence.bootstrapId,
    evidence.installationId,
    evidence.authorizationId,
    ASSURANCE,
    "ACTIVE",
    "2026-12-01T11:59:00.000Z",
    "2026-12-01T12:05:00.000Z",
    "VERIFIED",
  );

  const verifier = createIsolatedOwnerBootstrapSqliteVerifier(db);

  const state = () => {
    const row = db.prepare(`
      SELECT consumed, consumed_at
      FROM ellis_isolated_owner_bootstrap
      WHERE bootstrap_id = ?
    `).get(evidence.bootstrapId) as {
      consumed: number;
      consumed_at: string | null;
    };

    const auditCount = db.prepare(`
      SELECT COUNT(*) AS count
      FROM ellis_isolated_owner_bootstrap_audit
    `).get() as { count: number };

    return {
      consumed: row.consumed,
      consumedAt: row.consumed_at,
      auditCount: auditCount.count,
    };
  };

  return { db, evidence, context, verifier, state };
}

test("consumes an eligible bootstrap with one audit", async () => {
  const f = fixture();

  try {
    assert.deepEqual(
      await f.verifier.verifyAndConsume(f.evidence, f.context),
      { status: "ELIGIBLE" },
    );

    assert.deepEqual(f.state(), {
      consumed: 1,
      consumedAt: NOW,
      auditCount: 1,
    });
  } finally {
    f.db.close();
  }
});

test("rejects replay without a second audit", async () => {
  const f = fixture();

  try {
    assert.equal(
      (await f.verifier.verifyAndConsume(f.evidence, f.context)).status,
      "ELIGIBLE",
    );

    assert.equal(
      (await f.verifier.verifyAndConsume(f.evidence, f.context)).status,
      "REJECTED",
    );

    assert.equal(f.state().auditCount, 1);
  } finally {
    f.db.close();
  }
});

test("rejects concurrent duplicate attempts", async () => {
  const f = fixture();

  try {
    const decisions = await Promise.all([
      f.verifier.verifyAndConsume(f.evidence, f.context),
      f.verifier.verifyAndConsume(f.evidence, f.context),
    ]);

    assert.deepEqual(
      decisions.map((decision) => decision.status).sort(),
      ["ELIGIBLE", "REJECTED"],
    );

    assert.equal(f.state().auditCount, 1);
  } finally {
    f.db.close();
  }
});

test("rolls back consumption when audit insertion fails", async () => {
  const f = fixture();

  try {
    f.db.exec(`
      CREATE TRIGGER reject_bootstrap_audit
      BEFORE INSERT ON ellis_isolated_owner_bootstrap_audit
      BEGIN
        SELECT RAISE(ABORT, 'Simulated audit failure');
      END;
    `);

    assert.equal(
      (await f.verifier.verifyAndConsume(f.evidence, f.context)).status,
      "REJECTED",
    );

    assert.deepEqual(f.state(), {
      consumed: 0,
      consumedAt: null,
      auditCount: 0,
    });
  } finally {
    f.db.close();
  }
});

test("rejects revoked authority without effects", async () => {
  const f = fixture();

  try {
    f.db.prepare(`
      UPDATE ellis_isolated_owner_bootstrap
      SET authority_status = 'REVOKED'
    `).run();

    assert.equal(
      (await f.verifier.verifyAndConsume(f.evidence, f.context)).status,
      "REJECTED",
    );

    assert.equal(f.state().consumed, 0);
    assert.equal(f.state().auditCount, 0);
  } finally {
    f.db.close();
  }
});

test("rejects denied authentication without effects", async () => {
  const f = fixture();

  try {
    f.db.prepare(`
      UPDATE ellis_isolated_owner_bootstrap
      SET authentication_status = 'DENIED'
    `).run();

    assert.equal(
      (await f.verifier.verifyAndConsume(f.evidence, f.context)).status,
      "REJECTED",
    );

    assert.equal(f.state().auditCount, 0);
  } finally {
    f.db.close();
  }
});

test("rejects mismatched installation and candidate enrollment", async () => {
  const f = fixture();

  try {
    assert.equal(
      (
        await f.verifier.verifyAndConsume(
          { ...f.evidence, installationId: "installation-2" },
          f.context,
        )
      ).status,
      "REJECTED",
    );

    assert.equal(
      (
        await f.verifier.verifyAndConsume(
          { ...f.evidence, candidateCredentialId: "candidate-1" },
          f.context,
        )
      ).status,
      "REJECTED",
    );

    assert.equal(f.state().auditCount, 0);
  } finally {
    f.db.close();
  }
});

test("rejects expired authentication and unresolved recovery", async () => {
  const f = fixture();

  try {
    f.db.prepare(`
      UPDATE ellis_isolated_owner_bootstrap
      SET authentication_expires_at = ?
    `).run("2026-12-01T11:59:59.000Z");

    assert.equal(
      (await f.verifier.verifyAndConsume(f.evidence, f.context)).status,
      "REJECTED",
    );

    f.db.prepare(`
      UPDATE ellis_isolated_owner_bootstrap
      SET authentication_expires_at = ?,
          recovery_clear = 0
    `).run("2026-12-01T12:05:00.000Z");

    assert.equal(
      (await f.verifier.verifyAndConsume(f.evidence, f.context)).status,
      "REJECTED",
    );

    assert.equal(f.state().auditCount, 0);
  } finally {
    f.db.close();
  }
});

test("audit is append-only", async () => {
  const f = fixture();

  try {
    assert.equal(
      (await f.verifier.verifyAndConsume(f.evidence, f.context)).status,
      "ELIGIBLE",
    );

    assert.throws(() => {
      f.db.prepare(`
        UPDATE ellis_isolated_owner_bootstrap_audit
        SET occurred_at = ?
      `).run("2026-12-01T12:01:00.000Z");
    });

    assert.throws(() => {
      f.db.prepare(`
        DELETE FROM ellis_isolated_owner_bootstrap_audit
      `).run();
    });

    assert.equal(f.state().auditCount, 1);
  } finally {
    f.db.close();
  }
});
