"use strict";

const browser = document.querySelector("#browser");
const picker = document.querySelector("#browser-picker");
const supportedBrowsers = new Set(["Edge", "Chrome", "Firefox", "Brave"]);
const actions = new Set(["Doctor", "Install", "Launch", "Revert"]);
const extras = new Set(["-WhatIf", "-SoftwareRendering"]);
const commands = document.querySelectorAll("code[data-action]");
const softwareRow = document.querySelector("#software-row");
const softwareUnavailable = document.querySelector("#software-unavailable");
const status = document.querySelector("#copy-status");

function updateCommands() {
  const selected = supportedBrowsers.has(browser.value) ? browser.value : "Edge";
  for (const node of commands) {
    const { action, extra } = node.dataset;
    if (!actions.has(action)) continue;
    if (selected === "Firefox" && node.hasAttribute("data-chromium-only")) continue;
    const suffix = extras.has(extra) ? " " + extra : "";
    node.textContent = "powershell -NoProfile -File .\\antiagent.ps1 -Action " +
      action + " -Browser " + selected + suffix;
  }
  softwareRow.hidden = selected === "Firefox";
  softwareUnavailable.hidden = selected !== "Firefox";
}

async function copyCommand(button) {
  const command = document.getElementById(button.dataset.copy);
  if (!command) return;
  try {
    if (!navigator.clipboard) throw new Error("Clipboard unavailable");
    await navigator.clipboard.writeText(command.textContent);
    button.textContent = "Copied";
    status.textContent = button.getAttribute("aria-label").replace(/^Copy /, "Copied ") + ".";
  } catch {
    const range = document.createRange();
    range.selectNodeContents(command);
    const selection = window.getSelection();
    if (selection) {
      selection.removeAllRanges();
      selection.addRange(range);
    }
    button.textContent = "Selected";
    status.textContent = "Command selected. Press Control+C to copy.";
  }
  window.clearTimeout(button.feedbackTimer);
  button.feedbackTimer = window.setTimeout(() => { button.textContent = "Copy"; }, 2200);
}

picker.hidden = false;
browser.addEventListener("change", updateCommands);
for (const button of document.querySelectorAll("button[data-copy]")) {
  button.hidden = false;
  button.addEventListener("click", () => copyCommand(button));
}
updateCommands();
