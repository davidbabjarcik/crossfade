// Gives the player real files on the Mac. It stands in for the browser's file pickers and file
// handles, so index.html works the same way here as in Chrome. A handle is only a path, which can
// be saved with the library: the music is there again after the app is reopened.
(() => {
  const call = msg => window.webkit.messageHandlers.mac.postMessage(msg);
  const TYPES = { mp3: 'audio/mpeg', m4a: 'audio/mp4', aac: 'audio/aac', wav: 'audio/wav', flac: 'audio/flac', ogg: 'audio/ogg', opus: 'audio/ogg', aif: 'audio/aiff', aiff: 'audio/aiff', webm: 'audio/webm' };
  const aborted = () => new DOMException('Nothing was chosen', 'AbortError');

  class MacFile {
    constructor(name, path, size) { this.name = name; this.path = path; this.size = size; this.type = TYPES[name.split('.').pop().toLowerCase()] || ''; }
    async arrayBuffer() {
      const r = await fetch('/file?' + encodeURIComponent(this.path));
      if (!r.ok) throw new DOMException('The file cannot be read', 'NotFoundError');
      return r.arrayBuffer();
    }
  }
  const base64 = async data => {
    const b = typeof data === 'string' ? new TextEncoder().encode(data) : data instanceof Uint8Array ? data : new Uint8Array(await new Response(data).arrayBuffer());
    let s = '';
    for (let i = 0; i < b.length; i += 32768) s += String.fromCharCode.apply(null, b.subarray(i, i + 32768));
    return btoa(s);
  };
  class MacHandle {
    constructor({ kind, name, path }) { this.kind = kind; this.name = name; this.path = path; }
    async queryPermission() { return 'granted'; }
    async requestPermission() { return 'granted'; }
    async getFile() {
      const size = await call({ do: 'size', path: this.path });
      if (size == null) throw new DOMException('The file is gone', 'NotFoundError');
      return new MacFile(this.name, this.path, size);
    }
    async *values() { for (const h of await call({ do: 'list', path: this.path })) yield new MacHandle(h); }
    async getFileHandle(name) { return new MacHandle({ kind: 'file', name, path: this.path + '/' + name }); }
    async createWritable() {
      const id = await call({ do: 'create', path: this.path });
      return {
        write: async data => { await call({ do: 'write', id, data: await base64(data) }); },
        close: async () => { await call({ do: 'close', id }); },
      };
    }
  }
  // handles come out of the saved library as plain objects
  window.reviveHandle = h => (h && h.path ? new MacHandle(h) : null);

  window.showOpenFilePicker = async () => {
    const list = await call({ do: 'pickFiles' });
    if (!list.length) throw aborted();
    return list.map(h => new MacHandle(h));
  };
  window.showDirectoryPicker = async opt => {
    const h = await call({ do: 'pickFolder', write: !!opt && opt.mode === 'readwrite' });
    if (!h) throw aborted();
    return new MacHandle(h);
  };

  // Dropped files: the app hands over the paths, in the order in which the page sees the items.
  let dropped = null, at = 0;
  window.addEventListener('drop', () => { dropped = call({ do: 'dropped' }); at = 0; }, true);
  DataTransferItem.prototype.getAsFileSystemHandle = async function () {
    const i = at++, h = (await dropped)[i];
    if (!h) throw new DOMException('No path for this item', 'NotFoundError');   // the page then reads the dropped file itself
    return new MacHandle(h);
  };

  // Media keys and the Now Playing panel
  const actions = {};
  let meta = null, state = 'none';
  const tell = () => call({ do: 'nowPlaying', title: meta ? meta.title : '', artist: meta ? meta.artist : '', playing: state === 'playing' });
  window.MediaMetadata = class { constructor(m) { Object.assign(this, m); } };
  Object.defineProperty(navigator, 'mediaSession', { configurable: true, value: {
    setActionHandler(name, fn) { actions[name] = fn; },
    get metadata() { return meta; }, set metadata(m) { meta = m; tell(); },
    get playbackState() { return state; }, set playbackState(s) { if (s !== state) { state = s; tell(); } },
  } });
  window.macAction = name => {
    if (name === 'play' && state === 'playing' || name === 'pause' && state !== 'playing') return;
    if (actions[name]) actions[name]();
  };
})();
