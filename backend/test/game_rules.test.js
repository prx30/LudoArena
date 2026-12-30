import test from "node:test";
import assert from "node:assert/strict";
import { legalTokensFor, resolveMove } from "../src/game_rules.js";

const fresh = () => Array.from({ length: 4 }, () => [-1, -1, -1, -1]);

test("only a six can leave base", () => {
  assert.deepEqual(legalTokensFor([-1, -1, -1, -1], 5), []);
  assert.deepEqual(legalTokensFor([-1, -1, -1, -1], 6), [0, 1, 2, 3]);
});

test("exact roll is required to finish", () => {
  assert.deepEqual(legalTokensFor([56, 55, 57, -1], 2), [1]);
});

test("a move captures an opponent on an unsafe square", () => {
  const tokens = fresh();
  tokens[0][0] = 4;
  tokens[1][0] = 44;
  const result = resolveMove(tokens, 0, 0, 1, 2);
  assert.equal(result.captured, true);
  assert.equal(result.tokens[1][0], -1);
});

test("safe squares protect tokens", () => {
  const tokens = fresh();
  tokens[0][0] = 7;
  tokens[1][0] = 47;
  const result = resolveMove(tokens, 0, 0, 1, 2);
  assert.equal(result.captured, false);
  assert.equal(result.tokens[1][0], 47);
});

test("six grants another turn and invalid moves are rejected", () => {
  const tokens = fresh();
  const result = resolveMove(tokens, 0, 0, 6, 2);
  assert.equal(result.extraTurn, true);
  assert.equal(result.nextPlayer, 0);
  assert.throws(() => resolveMove(tokens, 0, 0, 4, 2), /Illegal/);
});
