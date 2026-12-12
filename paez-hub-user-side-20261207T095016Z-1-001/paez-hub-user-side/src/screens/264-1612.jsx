const imgBell = "./assets/ebcbd3d0-495a-4a88-8bba-860518bba408.svg";
const imgGroup17 = "./assets/591f5991-8e9e-41c0-8a64-967d62ad65e9.svg";

export default function NotificationsPagePolished() {
  return (
    <div className="screen-264-1612-notifications-page-polished" data-node-id="264:1612" data-name="Notifications page · Polished">
      <div className="screen-264-1612-header" data-node-id="264:1613" data-name="Header">
        <div data-node-id="264:1614" data-name="Report"/>
        <div className="screen-264-1612-notifications-button" data-node-id="264:1617" data-name="Notification Button" role="img">
          <div className="screen-264-1612-bell" data-node-id="264:1618" data-name="Bell">
            <img alt="" className="screen-264-1612-img" src={imgBell} />
          </div>
          <p className="screen-264-1612-p-2" data-node-id="264:1619">
            3
          </p>
        </div>
        <div className="screen-264-1612-page-identity" data-node-id="264:1620" data-name="Page identity">
          <p className="screen-264-1612-p-3" data-node-id="264:1621">
            Student Portal
          </p>
          <p className="screen-264-1612-p-4" data-node-id="264:1622">
            Notifications
          </p>
        </div>
        <div className="screen-264-1612-dark-simplified-w-bg" data-node-id="264:1623" data-name="dark simplified w/ bg">
          <div aria-hidden className="screen-264-1612-div-5" />
          <div className="screen-264-1612-emerald-surface" data-node-id="264:1624" data-name="Emerald surface">
            <div aria-hidden className="screen-264-1612-div-6" />
            <div className="screen-264-1612-div-7" />
          </div>
          <div className="screen-264-1612-div-8" data-node-id="264:1625">
            <img alt="" className="screen-264-1612-img-2" src={imgGroup17} />
          </div>
          <div className="screen-264-1612-div-9" />
        </div>
      </div>
      <div className="screen-264-1612-notification-content" data-node-id="264:1633" data-name="Notification content" />
      <nav className="student-mobile-nav" aria-label="Portal navigation" data-node-id="264:1736" data-name="Bottom navigation">
        <a className="mobile-tab" data-node-id="264:1737" data-name="Navigation item">
          <span><img alt="" src="/assets/paez-nav-home.svg"/></span>
          Home
        </a>
        <a className="mobile-tab" data-node-id="264:1742" data-name="Navigation item">
          <span><img alt="" src="/assets/paez-nav-classes.svg"/></span>
          Classes
        </a>
        <a className="mobile-tab" data-node-id="264:1747" data-name="Navigation item">
          <span><img alt="" src="/assets/paez-nav-tasks.svg"/></span>
          Tasks
        </a>
        <a className="mobile-tab" data-node-id="264:1752" data-name="Navigation item">
          <span><img alt="" src="/assets/paez-nav-profile.svg"/></span>
          Profile
        </a>
      </nav>
    </div>
  );
}
