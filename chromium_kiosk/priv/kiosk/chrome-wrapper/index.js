const os = require("os");
const puppeteer = require("puppeteer-core");
const commandLineArgs = require("command-line-args");
const options = commandLineArgs([
  { name: "verbose", alias: "v", type: Boolean },
  { name: "url", type: String, defaultOption: true },
  { name: "class", alias: "c", type: String },
  { name: "data-dir", alias: "d", type: String },
  { name: "remote-debugging-port", type: Number },
  { name: "executable", type: String },
  { name: "flags", type: String },
]);

// TODO: start multiple browsers for each screen, move this script up in the chain

let browser;
const features = [
  // only enable skia on linux, as mac os has a white screen :O
  ...(os.type() === "Linux" && os.arch() === "x64" ? ["VaapiVideoDecoder"] : []),
  "WebRTC-H264WithOpenH264FFmpeg"
];
const launchOptions = {
  headless: false,
  defaultViewport: null,
  executablePath: options.executable ? options.executable : undefined,
  ignoreDefaultArgs: ["--enable-automation"],
  args: [
    "--new-window",
    "--disable-dev-shm-usage", // needed, as docker has only 50 MB /dev/shm and chrome will fail
    `--class=${options.class}`, // needed for auto assigning window
    `--user-data-dir=${options["data-dir"]}`,
    "--start-fullscreen",
    // disable stuff we don't want in a kiosk
    "--no-first-run",
    "--no-default-browser-check",
    "--disable-plugins-discovery",
    "--disable-translate",
    "--disable-hang-monitor",
    "--disable-session-crashed-bubble",
    "--disable-infobars",
    "--disable-save-password-bubble",
    "--disable-quic",
    // enable stuff we want in a kiosk
    "--default-background-color=00000000", // transparent
    "--enable-offline-auto-reload",
    "--enable-auto-reload",
    "--enable-smooth-scrolling",
    "--force-gpu-rasterization",
    "--enable-gpu-rasterization",
    "--enable-zero-copy",
    `--enable-features=${features.join(",")}`,
    "--ignore-gpu-blacklist",
    "--ignore-gpu-blocklist",
    `--use-gl=${process.env.CHROMIUM_GL || "angle"}`,
    `--remote-debugging-port=${options["remote-debugging-port"]}`,
    "--allow-running-insecure-content",
    // autoplay media
    "--autoplay-policy=no-user-gesture-required",
    "--no-user-gesture-required",
    // bug fixes
    "--disable-site-isolation-trials", // needed for https://bugs.chromium.org/p/chromium/issues/detail?id=1050351
    "--test-type", // needed for hiding warning about disabling site isolation
    // ungoogled flags
    `--hide-crashed-bubble`,
    // url
    ...(process.env.CHROMIUM_DISABLE_KIOSK == "1" ? [`--app=${options.url}`] : ["--kiosk", options.url]),
    // other flags
    ...(typeof options.flags === "string" ? options.flags.split(",") : []),
  ]
};

const start = async () => {
  if (browser) {
    console.log("browser crashed, restarting!");
    browser.close().catch(e => { }).finally(() => {
      browser.process().kill();
    });
  }
  browser = await puppeteer.launch(launchOptions);
  // restart on error
  browser.on("disconnected", start);
  const [page] = await browser.pages()
  // const page = await browser.newPage();

  page.on("error", err => {
    console.log("error on page", err);
    browser.close().catch(e => { }).finally(() => {
      browser.process().kill();
    });
  });

  page.on("pageerror", (err) => {
    console.log("pageerror: ", err);
  });

  await page.goto(options.url);
};

const loop = async () => {
  await start().catch(err => {
    console.log("Browser crashed!", err);
    setTimeout(() => {
      loop();
    }, 5000);
  });
};

loop().catch(err => {
  console.log("err in loop", err);
  process.exit(1);
});
