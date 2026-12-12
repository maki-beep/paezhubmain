const DialogLayoutContext = React.createContext(null);
const DialogFormContext = React.createContext(null);

function PortalDialog({dialogRef, title, onDismiss, className="", size="settings", children, ...props}) {
  const labelId=React.useId();
  const [heading,setHeading]=React.useState(null);
  const [actions,setActions]=React.useState(null);
  const layout=React.useMemo(()=>({heading,actions}),[heading,actions]);

  return <dialog {...props} ref={dialogRef} className={`ui-dialog ui-dialog--${size} ${className}`}
    aria-labelledby={labelId} onCancel={event=>{
      event.preventDefault();
      onDismiss();
    }}>
    <DialogLayoutContext.Provider value={layout}>
      <div className="ui-dialog-layout">
        <header className="ui-dialog-header">
          <div className="ui-dialog-heading" id={labelId} ref={setHeading}>
            <h2 className="ui-dialog-fallback">{title || "Details"}</h2>
          </div>
          <button type="button" className="ui-dialog-close" aria-label="Close dialog" onClick={onDismiss}>
            <svg viewBox="0 0 24 24" width="20" height="20" fill="none" stroke="currentColor" strokeWidth="1.75" aria-hidden="true">
              <path d="m6 6 12 12M18 6 6 18"/>
            </svg>
          </button>
        </header>
        <div className="ui-dialog-body">{children}</div>
        <footer className="ui-dialog-footer" ref={setActions}/>
      </div>
    </DialogLayoutContext.Provider>
  </dialog>;
}

function DialogTitle({children,className="",...props}) {
  const layout=React.useContext(DialogLayoutContext);
  const title=<h2 {...props} className={`ui-dialog-title ${className}`}>{children}</h2>;
  return layout ? layout.heading && ReactDOM.createPortal(title,layout.heading) : title;
}

function DialogActions({children,className=""}) {
  const layout=React.useContext(DialogLayoutContext);
  const actions=<div className={`admin-buttons ui-dialog-actions ${className}`}>{children}</div>;
  return layout ? layout.actions && ReactDOM.createPortal(actions,layout.actions) : actions;
}

function DialogForm({id,children,...props}) {
  const generatedId=React.useId();
  const formId=id || generatedId;
  return <DialogFormContext.Provider value={formId}>
    <form {...props} id={formId}>{children}</form>
  </DialogFormContext.Provider>;
}

function ExpandableContent({text, children, preview, className="", label}) {
  const id=React.useId();
  const isText=typeof text==="string";
  const limit=150;
  const shortText=isText && text.length>limit ? text.slice(0,limit+1).replace(/\s+\S*$/u,"").trimEnd() : null;
  const [expanded,setExpanded]=React.useState(false);
  const [overflows,setOverflows]=React.useState(false);
  const content=React.useRef(null);
  const measurement=React.useRef(null);
  const previousHeight=React.useRef(null);
  const animation=React.useRef(null);
  const canExpand=Boolean(isText ? (shortText !== null || overflows) : preview!=null);

  React.useLayoutEffect(()=>{
    if (!measurement.current) return;
    const element=measurement.current;
    const check=()=>{
      if (element.clientWidth===0) return;
      const lineHeight=Number.parseFloat(getComputedStyle(element).lineHeight);
      setOverflows(element.scrollHeight>lineHeight*3+1);
    };
    check();
    const observer=new ResizeObserver(check);
    observer.observe(element);
    return ()=>observer.disconnect();
  },[text]);

  React.useLayoutEffect(()=>{
    const start=previousHeight.current;
    previousHeight.current=null;
    if (start===null || matchMedia("(prefers-reduced-motion: reduce)").matches) return;
    const end=content.current.getBoundingClientRect().height;
    if (Math.abs(end-start)<1) return;
    animation.current=content.current.animate([
      {height:start+"px",overflow:"clip"},
      {height:end+"px",overflow:"clip"},
    ],{duration:180,easing:"ease-out"});
    return ()=>animation.current?.cancel();
  },[expanded]);

  const showingAll=expanded || !canExpand;
  const copy=isText ? (showingAll || shortText===null ? text : (shortText || text.slice(0,limit))+"…") : showingAll ? children : preview;
  return <div className={`expandable-content ${isText ? "expandable-text" : ""} ${className}`}>
    <div className="expandable-body" id={id} ref={content}>
      <div className={`expandable-copy ${isText && !showingAll ? "expandable-clamp" : ""}`}>{copy}</div>
    </div>
    {isText && shortText===null && <div className="expandable-measure" ref={measurement} aria-hidden="true">{text}</div>}
    {canExpand && <button type="button" className="expandable-trigger portal-text-action"
      aria-expanded={expanded} aria-controls={id}
      aria-label={label ? (expanded ? "Show less " : "View more ") + label : undefined}
      onClick={()=>{
        previousHeight.current=content.current.getBoundingClientRect().height;
        setExpanded(value=>!value);
      }}>
      {expanded ? "Show less" : "View more"}
      <svg viewBox="0 0 16 16" width="14" height="14" fill="none" stroke="currentColor" strokeWidth="1.6" aria-hidden="true">
        <path d="m4 6 4 4 4-4"/>
      </svg>
    </button>}
  </div>;
}
