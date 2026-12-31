// VGrab Link. One job: when you click its button, the address of the page
// in front of you goes to VGrab on this computer, which opens and looks for
// the video. Nothing happens until you click. No page is read or changed, no
// list of pages is kept, and nothing is sent over the internet.
const api = globalThis.browser ?? globalThis.chrome;
const button = api.action ?? api.browserAction;
const HELPER = "com.vgrab.link";
const NORMAL = "Find the video on this page with VGrab";

function show(mark, color, title) {
  button.setBadgeBackgroundColor({ color });
  button.setBadgeText({ text: mark });
  button.setTitle({ title });
  setTimeout(() => { button.setBadgeText({ text: "" }); button.setTitle({ title: NORMAL }); }, mark === "OK" ? 2500 : 8000);
}

button.onClicked.addListener(async tab => {
  if (!/^https?:/i.test(tab.url || "")) { show("!", "#b3541e", "This is not a web page VGrab can look at."); return; }
  try {
    const answer = await api.runtime.sendNativeMessage(HELPER, { share: true, url: tab.url });
    if (answer && answer.ok) show("OK", "#2e7d4f", "Sent to VGrab");
    else show("!", "#b3541e", (answer && answer.why) || "VGrab did not answer.");
  } catch (e) {
    show("!", "#b3541e", "VGrab was not reached. Run install-browser-addon.sh again. (" + e.message + ")");
  }
});
