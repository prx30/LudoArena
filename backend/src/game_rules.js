export const FINISHED = 57;
export const SAFE_SQUARES = new Set([0, 8, 13, 21, 26, 34, 39, 47]);
export const START_OFFSETS = [0, 13, 26, 39];

export function legalTokensFor(tokens, dice) {
  if (!Number.isInteger(dice) || dice < 1 || dice > 6) return [];
  return tokens.map((progress, index) => {
    if (progress === FINISHED) return -1;
    if (progress === -1) return dice === 6 ? index : -1;
    return progress + dice <= FINISHED ? index : -1;
  }).filter(index => index >= 0);
}

export function resolveMove(tokens, player, token, dice, playerCount) {
  if (!Number.isInteger(player) || player < 0 || player >= playerCount ||
      !Number.isInteger(token) || token < 0 || token > 3 ||
      !legalTokensFor(tokens[player], dice).includes(token)) {
    throw new Error("Illegal token move.");
  }
  const nextTokens = tokens.map(row => [...row]);
  const previous = nextTokens[player][token];
  const next = previous === -1 ? 0 : previous + dice;
  nextTokens[player][token] = next;
  let captured = false;
  if (next <= 51) {
    const landing = (next + START_OFFSETS[player]) % 52;
    if (!SAFE_SQUARES.has(landing)) {
      for (let opponent = 0; opponent < playerCount; opponent++) {
        if (opponent === player) continue;
        for (let other = 0; other < 4; other++) {
          const progress = nextTokens[opponent][other];
          if (progress >= 0 && progress <= 51 &&
              (progress + START_OFFSETS[opponent]) % 52 === landing) {
            nextTokens[opponent][other] = -1;
            captured = true;
          }
        }
      }
    }
  }
  const reachedHome = next === FINISHED;
  const winner = nextTokens[player].every(value => value === FINISHED) ? player : null;
  const extraTurn = dice === 6 || captured || reachedHome;
  return { tokens: nextTokens, captured, reachedHome, winner, extraTurn, nextPlayer: extraTurn || winner !== null ? player : (player + 1) % playerCount };
}
