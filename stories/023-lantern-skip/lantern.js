"use strict";

class SkipNode {
  constructor(id, flicker, height) {
    this.id = id;
    this.flicker = flicker;
    this.forward = new Array(height).fill(null);
  }
}

class SkipList {
  constructor() {
    this.maxLevel = 4;
    this.head = new SkipNode(null, 0, this.maxLevel);
  }

  insert(id, flicker) {
    const height = flicker % 5;
    const node = new SkipNode(id, flicker, height);
    const update = new Array(this.maxLevel);
    let current = this.head;

    for (let level = this.maxLevel - 1; level >= 0; level -= 1) {
      while (
        current.forward[level] !== null &&
        current.forward[level].id < id
      ) {
        current = current.forward[level];
      }
      update[level] = current;
    }

    for (let level = 0; level < height; level += 1) {
      node.forward[level] = update[level].forward[level];
      update[level].forward[level] = node;
    }

    return node;
  }
}

module.exports = { SkipNode, SkipList };
