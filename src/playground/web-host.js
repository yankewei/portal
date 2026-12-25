// Browser-only host for the standalone builds. No Douyin SDK, account, or cloud requests.
const params = new URLSearchParams(location.search);
let scene =
  params.get("mode") === "detail" || location.pathname.includes("/twin-cats/")
    ? "detail"
    : "feed";
const lifecycleListeners = new Set();
const storageKey =
  "portal-playground:" +
  (location.pathname.includes("/twin-cats/") ? "twin-cats:v1" : "hotpot:v1");
const snapshot = () => ({
  safeArea: {
    left: 8,
    top: 10,
    right: Math.max(8, innerWidth - 8),
    bottom: Math.max(10, innerHeight - 10),
  },
  avoidAreas: [],
});
const currentState = type => ({ type, scene, visible: !document.hidden });
const emit = type => {
  for (const listener of lifecycleListeners) listener(currentState(type));
};
document.addEventListener("visibilitychange", () =>
  emit(document.hidden ? "hide" : "show")
);
function createAudio() {
  const audio = new Audio();
  audio.preload = "auto";
  return {
    get src() {
      return audio.src;
    },
    set src(value) {
      audio.src = value;
    },
    get volume() {
      return audio.volume;
    },
    set volume(value) {
      audio.volume = value;
    },
    get loop() {
      return audio.loop;
    },
    set loop(value) {
      audio.loop = value;
    },
    play() {
      void audio.play().catch(() => {});
    },
    pause() {
      audio.pause();
    },
    stop() {
      audio.pause();
      try {
        audio.currentTime = 0;
      } catch {}
    },
    seek(value) {
      try {
        audio.currentTime = value;
      } catch {}
    },
  };
}
export const dy = {
  deferFeedReady: () => () => {
    document.documentElement.dataset.gameReady = "true";
  },
  getSafeArea: snapshot,
  refreshSafeArea: snapshot,
  watchSafeArea(listener) {
    const update = () => listener(snapshot());
    window.addEventListener("resize", update);
    update();
    return {
      supportsChanges: true,
      unsubscribe() {
        window.removeEventListener("resize", update);
      },
    };
  },
  onLifecycleChange(listener) {
    lifecycleListeners.add(listener);
    listener(currentState("init"));
    return () => lifecycleListeners.delete(listener);
  },
  async enterDetail() {
    if (scene === "detail") return;
    scene = "detail";
    emit("sceneChange");
  },
  createInnerAudioContext: createAudio,
  async loadArchive() {
    try {
      const archive = localStorage.getItem(storageKey);
      return { ok: true, exist: archive !== null, archive };
    } catch {
      return { ok: true, exist: false, archive: null };
    }
  },
  async saveArchive(archive) {
    try {
      localStorage.setItem(storageKey, archive);
    } catch {
      /* Private browsing may disable storage. */
    }
    return { ok: true };
  },
};
