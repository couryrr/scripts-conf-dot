// A small tmux-style prefix for the bindings in ~/.config/tmux/tmux.conf.
import { View, div } from "gpui-kit";
import { checking, closeOverlay, focused, props, run, terminals, theme } from "herdr";

export default class TmuxFamiliar extends View {
  init(_props, cx) {
    this.terminal = focused()?.terminal;
    this.copyMode = false;
    this.handle = cx.focus_handle();
    this.handle.focus();
    this.hadFocus = false;
    this.closed = false;
    if (checking()) return;
    // Dismiss the hint if another view takes focus while the prefix is active.
    cx.timer.every(250, () => {
      if (this.handle.is_focused()) this.hadFocus = true;
      else if (this.hadFocus) this.close();
    });
  }

  close() {
    if (this.closed) return;
    this.closed = true;
    closeOverlay(props().overlay);
    if (this.copyMode) run("terminal.clear_selection", { terminal: this.terminal });
  }

  copyKey(key) {
    const terminal = this.terminal;
    const direction = ({ h: "left", j: "down", k: "up", l: "right",
      left: "left", down: "down", up: "up", right: "right",
      pageup: "page_up", pagedown: "page_down", "0": "line_start", "$": "line_end" })[key];
    if (direction) run("terminal.adjust_selection", { terminal, direction });
    else if (key === "v") {
      const at = terminals().find(t => t.address === terminal)?.selection?.end;
      if (at) run("terminal.select", { terminal, at });
    } else if (key === "y" || key === "enter") {
      run("terminal.copy");
      this.close();
    } else if (key === "q" || key === "escape") this.close();
  }

  press(event, cx) {
    const { key, key_char, modifiers } = event;
    if (modifiers.control || modifiers.alt || modifiers.platform) {
      this.close();
      return;
    }
    const char = key_char || (key === "space" ? " " : key);
    if (this.copyMode) { this.copyKey(char === " " ? key : char); return; }
    if (char === "q" && this.terminal) {
      run("terminal.select", { terminal: this.terminal, at: "cursor" });
      this.copyMode = true;
      cx.notify();
      return;
    }
    let command = null;
    let args = {};
    if (char === "|" || (key === "\\" && modifiers.shift)) {
      command = "pane.split"; args = { direction: "right" };
    } else if (char === "-" && !modifiers.shift) {
      command = "pane.split"; args = { direction: "down" };
    } else if (char === " " || key === "space") {
      command = "terminal.send_key"; args = { keys: "ctrl-space" };
    } else if (char === "p") {
      command = "terminal.paste";
    } else if (char === "j") {
      command = "mod.open"; args = { name: "picker" };
    } else if (char === "c") {
      command = "tab.new";
    } else if (char === "n") {
      command = "tab.next";
    } else if (char === "z") {
      command = "pane.zoom";
    } else if (/^[1-9]$/.test(char)) {
      command = "tab.select"; args = { index: Number(char) };
    }
    this.close();
    if (command) run(command, args);
  }

  render() {
    const t = theme();
    return div()
      .id("tmux-familiar")
      .track_focus(this.handle)
      .on_key_down((event, cx) => { cx.stop_propagation(); if (!this.closed) this.press(event, cx); })
      .on_mouse_down("left", () => this.close())
      .p(10)
      .rounded(6)
      .bg(t.popover)
      .text_color(t.foreground)
      .child(this.copyMode ? "Copy: h/j/k/l move · v re-anchor · y copy · Esc cancel"
        : "tmux prefix: | / - split · q copy · p paste · j picker · Esc cancel");
  }
}
