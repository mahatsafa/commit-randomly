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
}

module.exports = { SkipNode, SkipList };
