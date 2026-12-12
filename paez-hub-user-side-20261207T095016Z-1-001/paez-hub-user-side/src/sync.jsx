const SyncContext = React.createContext(null);

async function portalPost(path, payload, options = {}) {
  const multipart = payload instanceof FormData;
  const response = await fetch(path, {
    ...options,
    method: "POST",
    headers: {
      ...(multipart ? {} : {"Content-Type": "application/json"}),
      ...options.headers,
    },
    body: multipart ? payload : JSON.stringify(payload),
  });
  const data = await response.json().catch(() => ({}));
  if (!response.ok) {
    throw Object.assign(new Error(data.error || "The hub could not complete the request."), {
      status: response.status,
      code: data.code,
    });
  }
  return data;
}

function syncDatabase() {
  return new Promise((resolve, reject) => {
    const request = indexedDB.open("paez-hub-sync", 1);
    request.onupgradeneeded = () => {
      request.result.createObjectStore("actions", {keyPath: "id"}).createIndex("owner", "owner");
    };
    request.onsuccess = () => resolve(request.result);
    request.onerror = () => reject(request.error);
  });
}

async function syncStorage(mode, operation) {
  const database = await syncDatabase();
  try {
    return await new Promise((resolve, reject) => {
      const transaction = database.transaction("actions", mode);
      const request = operation(transaction.objectStore("actions"));
      transaction.oncomplete = () => resolve(request.result);
      transaction.onabort = () => reject(transaction.error);
    });
  } finally {
    database.close();
  }
}

function notifySyncChange() {
  window.dispatchEvent(new Event("paez-sync-changed"));
}

function usePortalSync(owner) {
  const [entries, setEntries] = React.useState([]);
  const [online, setOnline] = React.useState(navigator.onLine);
  const [busy, setBusy] = React.useState(false);
  const [lastSyncedAt, setLastSyncedAt] = React.useState(null);
  const [error, setError] = React.useState("");
  const [revision, setRevision] = React.useState(0);
  const syncingOwner = React.useRef(null);
  const ownerRef = React.useRef(owner);
  ownerRef.current = owner;

  const refresh = React.useCallback(async () => {
    if (!owner) return [];
    const saved = await syncStorage("readonly", store => store.index("owner").getAll(owner));
    saved.sort((left, right) => left.createdAt - right.createdAt);
    if (ownerRef.current === owner) setEntries(saved);
    return saved;
  }, [owner]);

  const syncNow = React.useCallback(async ({retryFailed=false} = {}) => {
    if (!owner || !navigator.onLine || syncingOwner.current === owner) return;
    syncingOwner.current = owner;
    async function deliver() {
      const actions = await refresh();
      if (!actions.some(action=>retryFailed || !action.error)) { setError(""); return; }
      setBusy(true);
      setError("");
      const blockedScopes = new Set();
      for (const action of actions) {
        if (ownerRef.current !== owner) break;
        if ((!retryFailed && action.error) || blockedScopes.has(action.scope)) continue;
        const options = {
          headers: {"X-Paez-User": owner},
          signal: AbortSignal.timeout(12000),
        };
        try {
          if (action.file) {
            const form = new FormData();
            Object.entries(action.payload).forEach(([name, value]) => form.set(name, value));
            form.set("file", action.file, action.file.name);
            try {
              await portalPost(action.path, form, options);
            } catch (failure) {
              if (failure.status !== 409) throw failure;
              form.set("recovery", "1");
              await portalPost(action.path, form, options);
            }
          } else {
            await portalPost(action.path, action.payload, options);
          }
          await syncStorage("readwrite", store => store.delete(action.id));
          setLastSyncedAt(new Date());
        } catch (failure) {
          if (failure.code === "ALREADY_ENROLLED") {
            await syncStorage("readwrite", store => store.delete(action.id));
            setLastSyncedAt(new Date());
            continue;
          }
          if (failure.status === 423) {
            blockedScopes.add(action.scope);
            continue;
          }
          if (!failure.status || failure.status >= 500 || [401, 408, 425, 429].includes(failure.status)) {
            throw failure;
          }
          await syncStorage("readwrite", store => store.put({...action, error: failure.message}));
          blockedScopes.add(action.scope);
        }
      }
    }
    try {
      if (navigator.locks) await navigator.locks.request("paez-sync-" + owner, deliver);
      else await deliver();
    } catch (failure) {
      if (ownerRef.current === owner) {
        setError(failure.status === 401 ? "Sign in again to sync saved changes." : "Waiting for the hub. Saved changes will retry automatically.");
      }
    } finally {
      if (syncingOwner.current === owner) syncingOwner.current = null;
      if (ownerRef.current === owner) {
        setBusy(false);
        refresh().catch(() => setError("Could not read this device’s sync queue."));
        setRevision(value => value + 1);
      }
    }
  }, [owner, refresh]);

  const enqueue = React.useCallback(async (path, payload, {file, scope = path} = {}) => {
    if (!owner) throw new Error("Sign in before saving changes.");
    const action = {id: payload.id || crypto.randomUUID(), owner, path, payload, file, scope, createdAt: Date.now()};
    await syncStorage("readwrite", store => store.add(action));
    await refresh();
    notifySyncChange();
    void syncNow();
  }, [owner, refresh, syncNow]);

  const discard = async action => {
    if (action.owner !== owner) return;
    await syncStorage("readwrite", store => store.delete(action.id));
    await refresh();
    notifySyncChange();
  };

  React.useEffect(() => {
    setEntries([]);
    setLastSyncedAt(null);
    setError("");
    setBusy(false);
    if (!owner) return;
    const refreshStatus = () => {
      setOnline(navigator.onLine);
      refresh().catch(() => setError("Could not read this device’s sync queue."));
      setRevision(value => value + 1);
    };
    function reconnect() {
      refreshStatus();
      void syncNow();
    }
    const timer = setInterval(syncNow, 10000);
    window.addEventListener("online", reconnect);
    window.addEventListener("offline", refreshStatus);
    window.addEventListener("storage", refreshStatus);
    window.addEventListener("paez-sync-changed", refreshStatus);
    reconnect();
    return () => {
      clearInterval(timer);
      window.removeEventListener("online", reconnect);
      window.removeEventListener("offline", refreshStatus);
      window.removeEventListener("storage", refreshStatus);
      window.removeEventListener("paez-sync-changed", refreshStatus);
    };
  }, [owner, refresh, syncNow]);

  return {owner, entries, online, busy, error, lastSyncedAt, revision, enqueue, discard, syncNow, refresh};
}

function SyncIndicator() {
  const sync = React.useContext(SyncContext);
  const [details, setDetails] = React.useState(false);
  const [error, setError] = React.useState("");
  if (!sync?.owner) return null;
  const failed = sync.entries.filter(entry => entry.error);
  const summary = !sync.online ? "Offline" : sync.busy ? "Syncing…" : sync.failed ? "Sync needs attention" : sync.pending ? "Waiting to sync" : sync.error ? "Hub unavailable" : "Online";
  return <div className="portal-sync-indicator">
    <button type="button" className="portal-text-action" aria-expanded={details} onClick={()=>setDetails(!details)}>
      {summary}{sync.pending ? " · " + sync.pending : ""}
    </button>
    {details && <div className="portal-sync-panel">
      <p role="status">{sync.pending} changes waiting{sync.failed ? " · " + sync.failed + " need attention" : ""}</p>
      {sync.lastSyncedAt && <p>Last synced {timestamp(sync.lastSyncedAt)} PHT</p>}
      {sync.error && <p role="status">{sync.error}</p>}
      {error && <p role="alert">{error}</p>}
      {sync.failed>failed.length && <p>Some assessment monitoring events need teacher attention.</p>}
      {failed.map(entry=><div key={entry.id} className="portal-sync-failed">
        <p>{entry.file?.name || (entry.path.includes("discussion") ? "Module post" : "Class join request")} · {entry.error}</p>
        <AdminButton tone="plain" onClick={async()=>{try {await sync.discard(entry);setError("");} catch {setError("Could not remove the saved action.");}}}>Discard saved change</AdminButton>
      </div>)}
      <AdminButton tone="primary" disabled={!sync.online || sync.busy} onClick={sync.onSync}>Sync now</AdminButton>
    </div>}
  </div>;
}

function pendingVisibilityEvents(email) {
  try {
    const events = JSON.parse(localStorage.getItem("paez-visibility-v1-" + email) || "[]");
    return Array.isArray(events) ? events : [];
  } catch { return []; }
}

function pendingAssessmentChanges(owner) {
  if (!owner) return 0;
  try {
    const prefix = "paez-answer-owner:" + owner + ":";
    return Object.keys(localStorage).filter(key=>key.startsWith(prefix)).reduce((count,key)=>{
      const attemptId = key.slice(prefix.length);
      const answers = JSON.parse(localStorage.getItem("paez-pending-v1-" + attemptId) || "{}");
      return count + Object.keys(answers).length + Number(Boolean(localStorage.getItem("paez-submit-v1-" + attemptId)));
    },0);
  } catch { return 0; }
}
