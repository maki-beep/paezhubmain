const imgGroup17 = "./assets/20c0b636-2256-4b3f-9001-f6c8df35b1a9.svg";
const imgBell = "./assets/a4cd4abf-da12-451f-9d01-378a9368a849.svg";

export default function MainPagePolished() {
  return (
    <div className="screen-264-257-main-page-polished" data-node-id="264:257" data-name="main page · Polished">
      <div className="screen-264-257-main-content" data-node-id="264:258" data-name="Main Content">
        <div className="screen-264-257-header" data-node-id="264:259" data-name="Header">
          <div className="screen-264-257-name-n-header" data-node-id="264:260" data-name="name n header">
            <p className="screen-264-257-p" data-node-id="264:261">
              Student Portal
            </p>
            <p className="screen-264-257-p-2" data-node-id="264:262">
              Welcome, Student
            </p>
          </div>
          <div className="screen-264-257-dark-simplified-w-bg" data-node-id="264:266" data-name="dark simplified w/ bg">
            <div aria-hidden className="screen-264-257-div-5" />
            <div className="screen-264-257-emerald-surface" data-node-id="264:267" data-name="Emerald surface">
              <div aria-hidden className="screen-264-257-div-6" />
              <div className="screen-264-257-div-7" />
            </div>
            <div className="screen-264-257-div-8" data-node-id="264:268">
              <img alt="" className="screen-264-257-img-2" src={imgGroup17} />
            </div>
            <div className="screen-264-257-div-9" />
          </div>
          <a className="screen-264-257-notification-button" data-node-id="264:276" data-name="Notification Button">
            <div aria-hidden className="screen-264-257-div-10" />
            <div className="screen-264-257-bell" data-node-id="264:277" data-name="bell">
              <img alt="" className="screen-264-257-img-2" src={imgBell} />
            </div>
            <div className="screen-264-257-div-4" />
          </a>
        </div>
        <div className="home-content" data-node-id="264:279" data-name="Container">
          <section className="momentum-banner" data-node-id="264:280" data-name="Dashboard" />
          <div className="home-bento" data-node-id="264:293" data-name="Dashboard">
            <section className="home-feature" data-node-id="264:294" aria-labelledby="current-class-title">
              <header className="home-card-heading">
                <div>
                  <p className="ui-eyebrow">My learning</p>
                  <h2 id="current-class-title">Current Class</h2>
                </div>
                <a className="home-view-all" data-node-id="264:301" data-name="Button">
                  View all <span aria-hidden="true">›</span>
                </a>
              </header>
              <div className="home-class-content" data-node-id="264:305" />
            </section>
            <section className="home-reading" data-node-id="264:321" aria-labelledby="study-modules-title">
              <header className="home-card-heading">
                <div>
                  <p className="ui-eyebrow">Today’s reading</p>
                  <h2 id="study-modules-title">Study Modules</h2>
                </div>
              </header>
              <div className="home-reading-list" data-node-id="264:328" />
            </section>
            <section className="home-activity" data-node-id="264:357" aria-label="Latest result" />
          </div>
        </div>
      </div>
      <nav className="student-mobile-nav" aria-label="Portal navigation" data-node-id="264:372" data-name="Navigation">
        <button className="mobile-tab" data-node-id="264:373" data-name="Button" aria-current="page">
          <span><img alt="" src="/assets/paez-nav-home.svg"/></span>
          Home
        </button>
        <a className="mobile-tab" data-node-id="264:380" data-name="Button">
          <span><img alt="" src="/assets/paez-nav-classes.svg"/></span>
          Classes
        </a>
        <a className="mobile-tab" data-node-id="264:386" data-name="Button">
          <span><img alt="" src="/assets/paez-nav-tasks.svg"/></span>
          Tasks
        </a>
        <a className="mobile-tab" data-node-id="264:392" data-name="Button">
          <span><img alt="" src="/assets/paez-nav-profile.svg"/></span>
          Profile
        </a>
      </nav>
    </div>
  );
}
