const imgGroup17 = "./assets/3a36bee3-5fa2-4826-862d-a8ec7f4cc09a.svg";
const imgBell = "./assets/35e48d90-564b-428d-890e-a3f1aa77a4f0.svg";

export default function ClassesArchived() {
  return (
    <div className="screen-264-1948-classes-archived" data-node-id="264:1948" data-name="Classes · Archived">
      <div className="screen-264-1948-main-content" data-node-id="264:1949" data-name="Main Content">
        <div className="screen-264-1948-header" data-node-id="264:1950" data-name="Header">
          <div className="screen-264-1948-name-n-header" data-node-id="264:1954" data-name="name n header">
            <p className="screen-264-1948-p-2" data-node-id="264:1955">
              Student Portal
            </p>
            <p className="screen-264-1948-p-3" data-node-id="264:1956">
              Classes
            </p>
          </div>
          <div className="screen-264-1948-dark-simplified-w-bg" data-node-id="264:1957" data-name="dark simplified w/ bg">
            <div aria-hidden className="screen-264-1948-div-5" />
            <div className="screen-264-1948-emerald-surface" data-node-id="264:1958" data-name="Emerald surface">
              <div aria-hidden className="screen-264-1948-div-6" />
              <div className="screen-264-1948-div-7" />
            </div>
            <div className="screen-264-1948-div-8" data-node-id="264:1959">
              <img alt="" className="screen-264-1948-img-2" src={imgGroup17} />
            </div>
            <div className="screen-264-1948-div-9" />
          </div>
          <a className="screen-264-1948-notification-button" data-node-id="264:1967" data-name="Notification Button">
            <div aria-hidden className="screen-264-1948-div-10" />
            <div className="screen-264-1948-bell" data-node-id="264:1968" data-name="bell">
              <img alt="" className="screen-264-1948-img-2" src={imgBell} />
            </div>
            <div className="screen-264-1948-div-4" />
          </a>
        </div>
        <div className="screen-264-1948-container-2" data-node-id="264:1970" data-name="Container">
          <div className="screen-264-1948-join-class-card" data-node-id="264:1971" data-name="Join Class Card">
            <div className="screen-264-1948-title" data-node-id="264:1972" data-name="title">
              <div className="screen-264-1948-header-n-caption" data-node-id="264:1973" data-name="header n caption">
                <div className="screen-264-1948-caption" data-node-id="264:1974" data-name="caption">
                  <ul className="screen-264-1948-ul" data-node-id="264:1975">
                    <li className="screen-264-1948-li">
                      <span className="screen-264-1948-span">CLASS CODE</span>
                    </li>
                  </ul>
                </div>
                <p className="screen-264-1948-p-4" data-node-id="264:1976">
                  Join Class
                </p>
              </div>
            </div>
            <div className="screen-264-1948-class" data-node-id="264:1977" data-name="class">
              <p className="screen-264-1948-p-5" data-node-id="264:1978">
                Enter the code shared by your teacher.
              </p>
              <div className="screen-264-1948-form" data-node-id="264:1979" data-name="Form">
                <div className="screen-264-1948-text-input" data-node-id="264:1980" data-name="Text Input">
                  <div aria-hidden className="screen-264-1948-div-11" />
                  <p className="screen-264-1948-p-6" data-node-id="264:1981">
                    Enter class code
                  </p>
                  <div className="screen-264-1948-div-12" />
                </div>
                <a className="screen-264-1948-button" data-node-id="264:1982" data-name="Button">
                  <p className="screen-264-1948-p-7" data-node-id="264:1983">
                    Join class
                  </p>
                </a>
              </div>
            </div>
          </div>
          <div className="screen-264-1948-my-subjects-card" data-node-id="264:1984" data-name="My Subjects Card">
            <div className="screen-264-1948-title" data-node-id="264:1985" data-name="title">
              <div className="screen-264-1948-header-n-caption" data-node-id="264:1986" data-name="header n caption">
                <div className="screen-264-1948-caption" data-node-id="264:1987" data-name="caption">
                  <p className="portal-eyebrow" data-node-id="264:1988">1 ARCHIVED</p>
                </div>
                <p className="screen-264-1948-p-4" data-node-id="264:1989">
                  Archived classes
                </p>
              </div>
            </div>
            <div className="screen-264-1948-class-list" data-node-id="264:1990" data-name="class list" />
          </div>
        </div>
      </div>
      <nav className="student-mobile-nav" aria-label="Portal navigation" data-node-id="264:2002" data-name="Navigation">
        <a className="mobile-tab" data-node-id="264:2003" data-name="Button">
          <span><img alt="" src="/assets/paez-nav-home.svg"/></span>
          Home
        </a>
        <div className="mobile-tab" data-node-id="264:2009" aria-current="page">
          <span><img alt="" src="/assets/paez-nav-classes.svg"/></span>
          Classes
        </div>
        <a className="mobile-tab" data-node-id="264:2016" data-name="Button">
          <span><img alt="" src="/assets/paez-nav-tasks.svg"/></span>
          Tasks
        </a>
        <a className="mobile-tab" data-node-id="264:2022" data-name="Button">
          <span><img alt="" src="/assets/paez-nav-profile.svg"/></span>
          Profile
        </a>
      </nav>
    </div>
  );
}
