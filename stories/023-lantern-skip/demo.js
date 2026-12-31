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

list.insert(20, 2);
list.insert(10, 1);
list.insert(30, 4);

console.log("after three inserts");
for (let lane = 0; lane < list.maxLevel; lane += 1) {
  const ids = [];
  let node = list.head.forward[lane];
  while (node !== null) {
    ids.push(node.id);
    node = node.forward[lane];
  }
  console.log(`lane ${lane}: ${ids.length === 0 ? "(empty)" : ids.join(" -> ")}`);
}
