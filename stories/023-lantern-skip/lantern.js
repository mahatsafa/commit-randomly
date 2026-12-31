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

  find(id) {
    let current = this.head;

    for (let level = this.maxLevel - 1; level >= 0; level -= 1) {
      while (true) {
        const next = current.forward[level];
        if (next === null || next.id === id || next.id > id) {
          break;
        }
        current = next;
      }
    }

    const candidate = current.forward[0];
    if (candidate !== null && candidate.id === id) {
      return candidate;
    }
    return null;
  }

  remove(id) {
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

    const target = current.forward[0];
    if (target === null || target.id !== id) {
      return false;
    }

    for (let level = 0; level < target.forward.length; level += 1) {
      if (update[level].forward[level] === target) {
        update[level].forward[level] = target.forward[level];
      }
    }

    return true;
  }
}

module.exports = { SkipNode, SkipList };
