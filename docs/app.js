"use strict";

const browser = document.querySelector("#browser");
const language = document.querySelector("#language");
const picker = document.querySelector("#browser-picker");
const commands = document.querySelectorAll("code[data-action]");
const online = document.querySelector("#quick-cmd").textContent;
const templateArgs = "-Action CurrentProfile -Browser Edge";
const profilePrompt = " -ProfileDirectory (Read-Host 'Profile folder from Profile Path, e.g. Default or Profile 2')";
const copyButtons = document.querySelectorAll("button[data-copy]");
const status = document.querySelector("#copy-status");
const addresses = Object.freeze({
  Edge: ["edge://extensions", "edge://settings/system"],
  Chrome: ["chrome://extensions", "chrome://settings/system"],
  Firefox: ["about:addons", "about:preferences#general"],
  Brave: ["brave://extensions", "brave://settings/system"]
});
const actions = new Set(["CurrentProfile", "Session", "Doctor", "Install", "Launch", "Revert"]);
const extras = new Set(["-WhatIf", "-SoftwareRendering", '-ProfileDirectory "Profile 2"']);
let currentCopy = TRANSLATIONS.en;
const buttonCopy = button => currentCopy[button.dataset.copyText] || currentCopy.copy;

function updateCommands() {
  const selected = Object.hasOwn(addresses, browser.value) ? browser.value : "Edge";
  const firefox = selected === "Firefox";
  for (const node of commands) {
    const { action, extra } = node.dataset;
    if (!actions.has(action) || (firefox && node.hasAttribute("data-chromium-only"))) continue;
    const suffix = node.hasAttribute("data-profile-prompt") ? profilePrompt : extras.has(extra) ? " " + extra : "";
    node.textContent = online.replace(templateArgs, "-Action " + action + " -Browser " + selected + suffix);
  }
  const [extensions, settings] = addresses[selected];
  document.querySelector("#ext-address").textContent = extensions;
  document.querySelector("#settings-address").textContent = settings;
  for (const id of ["session", "software"]) {
    document.getElementById(id + "-intro").hidden = firefox;
    document.getElementById(id + "-row").hidden = firefox;
    document.getElementById(id + "-unavailable").hidden = !firefox;
  }
}

function setLanguage(locale, syncUrl = false) {
  const selected = Object.hasOwn(TRANSLATIONS, locale) ? locale : "en";
  currentCopy = TRANSLATIONS[selected];
  document.documentElement.lang = selected;
  document.title = currentCopy.title;
  document.querySelector('meta[name="description"]').content = currentCopy.meta;
  language.value = selected;
  for (const node of document.querySelectorAll("[data-text]")) {
    const key = node.dataset.text;
    if (Object.hasOwn(currentCopy, key)) node.textContent = currentCopy[key];
  }
  for (const button of copyButtons) {
    window.clearTimeout(button.feedbackTimer);
    button.textContent = buttonCopy(button);
    button.setAttribute("aria-label", button.dataset.copyText ? buttonCopy(button) : currentCopy.copyAria + " " + currentCopy[button.dataset.copyLabel]);
  }
  status.textContent = "";
  if (syncUrl && /^https?:$/.test(location.protocol)) {
    const url = new URL(location.href);
    url.searchParams.set("lang", selected);
    history.replaceState(null, "", url);
  }
}

async function copyCommand(button) {
  const command = document.getElementById(button.dataset.copy);
  if (!command) return;
  try {
    if (!navigator.clipboard) throw new Error("Clipboard unavailable");
    await navigator.clipboard.writeText(command.textContent);
    button.textContent = currentCopy.copied;
    status.textContent = currentCopy.copiedStatus;
  } catch {
    const disclosure = command.closest("details");
    if (disclosure) disclosure.open = true;
    const range = document.createRange();
    range.selectNodeContents(command);
    const selection = window.getSelection();
    if (selection) {
      selection.removeAllRanges();
      selection.addRange(range);
    }
    button.textContent = currentCopy.selected;
    status.textContent = currentCopy.selectedStatus;
  }
  window.clearTimeout(button.feedbackTimer);
  button.feedbackTimer = window.setTimeout(() => { button.textContent = buttonCopy(button); }, 2200);
}

setLanguage(new URLSearchParams(location.search).get("lang"));
picker.hidden = false;
document.querySelector("#language-picker").hidden = false;
browser.addEventListener("change", updateCommands);
language.addEventListener("change", () => setLanguage(language.value, true));
for (const button of copyButtons) {
  button.hidden = false;
  button.addEventListener("click", () => copyCommand(button));
}
updateCommands();
