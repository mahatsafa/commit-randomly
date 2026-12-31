"use strict";

const { SkipList } = require("./lantern");

const list = new SkipList();
const head = list.head;

console.log("empty skip list");
console.log(`sentinel id=${head.id} flicker=${head.flicker} lanes=${head.forward.length}`);
for (let lane = 0; lane < head.forward.length; lane += 1) {
  const next = head.forward[lane];
  console.log(`lane ${lane}: ${next === null ? "(empty)" : next.id}`);
}
