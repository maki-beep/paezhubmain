const imgGroup17 = "./assets/2e60aad7-7064-4ef3-95a9-669facedd2ff.svg";
const imgBell = "./assets/89de79c7-2c27-491d-9914-2d5f2e1891b6.svg";

export default function TasksPagePolished() {
  const {taskBoard}=React.useContext(State);
  return (
    <div className="screen-264-644-tasks-page-polished" data-node-id="264:644" data-name="tasks page · Polished">
      <div className="screen-264-644-main-content" data-node-id="264:645" data-name="Main Content">
        <div className="screen-264-644-header" data-node-id="264:646" data-name="Header">
          <div className="screen-264-644-name-n-header" data-node-id="264:650" data-name="name n header">
            <p className="screen-264-644-p-2" data-node-id="264:651">
              Student Portal
            </p>
            <p className="screen-264-644-p-3" data-node-id="264:652">
              Assessments
            </p>
          </div>
          <div className="screen-264-644-dark-simplified-w-bg" data-node-id="264:653" data-name="dark simplified w/ bg">
            <div aria-hidden className="screen-264-644-div-5" />
            <div className="screen-264-644-emerald-surface" data-node-id="264:654" data-name="Emerald surface">
              <div aria-hidden className="screen-264-644-div-6" />
              <div className="screen-264-644-div-7" />
            </div>
            <div className="screen-264-644-div-8" data-node-id="264:655">
              <img alt="" className="screen-264-644-img-2" src={imgGroup17} />
            </div>
            <div className="screen-264-644-div-9" />
          </div>
          <a className="screen-264-644-notification-button" data-node-id="264:663" data-name="Notification Button">
            <div aria-hidden className="screen-264-644-div-10" />
            <div className="screen-264-644-bell" data-node-id="264:664" data-name="bell">
              <img alt="" className="screen-264-644-img-2" src={imgBell} />
            </div>
            <div className="screen-264-644-div-4" />
          </a>
        </div>
        <div className="screen-264-644-container-2" data-node-id="264:666" data-name="Container">
          <div className="student-revision-stack">{taskBoard}</div>
        </div>
      </div>
      <nav className="student-mobile-nav" aria-label="Portal navigation" data-node-id="264:738" data-name="Navigation">
        <a className="mobile-tab" data-node-id="264:739" data-name="Button">
          <span><img alt="" src="/assets/paez-nav-home.svg"/></span>
          Home
        </a>
        <a className="mobile-tab" data-node-id="264:745" data-name="Button">
          <span><img alt="" src="/assets/paez-nav-classes.svg"/></span>
          Classes
        </a>
        <div className="mobile-tab" data-node-id="264:751" aria-current="page">
          <span><img alt="" src="/assets/paez-nav-tasks.svg"/></span>
          Tasks
        </div>
        <a className="mobile-tab" data-node-id="264:758" data-name="Button">
          <span><img alt="" src="/assets/paez-nav-profile.svg"/></span>
          Profile
        </a>
      </nav>
    </div>
  );
}
