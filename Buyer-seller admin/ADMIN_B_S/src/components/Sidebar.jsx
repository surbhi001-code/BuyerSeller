import {
  LayoutDashboard,
  Users,
  UserRound,
  List,
  CheckCircle2,
  Settings,
  ShoppingBag,
  Contact,
  Landmark,
  LogOut,
  Folder,
  FileText,
  BarChart3
} from "lucide-react";

import { NavLink } from "react-router-dom";
import { api } from "../utils/api";

const Sidebar = ({ isExpanded, setIsExpanded }) => {

  const menuItems = [
    {
      title: "Dashboard",
      icon: LayoutDashboard,
      path: "/",
    },

    {
      title: "Buyers",
      icon: Users,
      path: "/buyers",
    },

    {
      title: "Sellers",
      icon: UserRound,
      path: "/sellers",
    },

    {
      title: "Customers",
      icon: Contact,
      path: "/customers",
    },

    {
      title: "Categories",
      icon: Folder,
      path: "/categories",
    },

    {
      title: "Forms",
      icon: FileText,
      path: "/forms",
    },

    {
      title: "Approvals",
      icon: CheckCircle2,
      path: "/approvals",
    },

    {
      title: "All Listings",
      icon: List,
      path: "/all-listings",
    },

    {
      title: "Schemes",
      icon: Landmark,
      path: "/schemes",
    },

    {
      title: "Product Insights",
      icon: BarChart3,
      path: "/orders",
    },

    {
      title: "Settings",
      icon: Settings,
      path: "/settings",
    },
  ];

  return (
    <aside
      onMouseEnter={() => setIsExpanded(true)}
      onMouseLeave={() => setIsExpanded(false)}
      className={`
        fixed
        left-0
        top-0
        h-screen
        bg-gradient-to-b
        from-[#081028]
        to-[#0b1739]
        text-white
        flex
        flex-col
        justify-between
        border-r
        border-[#1f2b4d]
        transition-all
        duration-300
        z-50
        ${isExpanded ? "w-[260px]" : "w-[86px]"}
      `}
    >

      {/* Top */}
      <div>

        {/* Logo */}
        <div
          className={`
            h-[74px]
            flex
            items-center
            border-b
            border-[#1f2b4d]
            transition-all
            duration-300
            ${isExpanded ? "px-6" : "justify-center"}
          `}
        >

          <div className="flex items-center gap-3">

            <div
              className="
                w-10
                h-10
                rounded-xl
                bg-blue-600/20
                flex
                items-center
                justify-center
                shrink-0
              "
            >
              <ShoppingBag size={24} className="text-blue-500" />
            </div>

            <div
              className={`
                overflow-hidden
                transition-all
                duration-300
                ${isExpanded ? "w-[130px] opacity-100" : "w-0 opacity-0"}
              `}
            >
              <h1 className="text-[15px] font-semibold leading-5 whitespace-nowrap">
                Buyer & Seller
              </h1>

              <p className="text-[15px] font-semibold whitespace-nowrap">
                Platform
              </p>
            </div>

          </div>

        </div>

        {/* Menu */}
        <div className="px-3 py-2 space-y-2">

          {menuItems.map((item, index) => {

            if (item.section) {
              return (
                <div
                  key={index}
                  className={`
                    overflow-hidden
                    transition-all
                    duration-300
                    ${isExpanded ? "h-auto opacity-100" : "h-0 opacity-0"}
                  `}
                >
                  <h3
                    className="
                      text-[11px]
                      text-gray-400
                      uppercase
                      px-3
                      pt-4
                      pb-2
                      tracking-wide
                      font-semibold
                    "
                  >
                    {item.section}
                  </h3>
                </div>
              );
            }

            return (
              <NavLink
                key={index}
                to={item.path}
                end={item.path === "/"}
                className={({ isActive }) =>
                  `
                  flex
                  items-center
                  ${isExpanded ? "justify-between px-4" : "justify-center px-0"}
                  py-3
                  rounded-xl
                  transition-all
                  duration-300
                  group
                  ${
                    isActive
                      ? "bg-[#4f6bff] text-white shadow-lg"
                      : "hover:bg-[#162044] text-gray-200"
                  }
                `
                }
              >

                <div
                  className={`
                    flex
                    items-center
                    ${isExpanded ? "gap-3" : "gap-0"}
                  `}
                >

                  <item.icon size={20} className="shrink-0" />

                  <div
                    className={`
                      overflow-hidden
                      transition-all
                      duration-300
                      ${isExpanded ? "w-[150px] opacity-100" : "w-0 opacity-0"}
                    `}
                  >
                    <span className="text-[15px] font-medium whitespace-nowrap">
                      {item.title}
                    </span>
                  </div>

                </div>
              </NavLink>
            );
          })}
        </div>

      </div>

      {/* Bottom Logout */}
      <div
        className="
          border-t
          border-[#1f2b4d]
          px-2 py-2
        "
      >

        <button
          onClick={() => api.logout()}
          className={`
            w-full
            flex
            items-center
            rounded-xl
            bg-[#162044]
            hover:bg-red-500/20
            hover:text-red-400
            transition-all
            duration-300
            py-2
            ${
              isExpanded
                ? "justify-between px-4"
                : "justify-center px-0"
            }
          `}
        >

          <div
            className={`
              flex
              items-center
              ${isExpanded ? "gap-3" : "gap-0"}
            `}
          >

            <div
              className="
                w-8
                h-8
                rounded-xl
                bg-red-500/10
                flex
                items-center
                justify-center
                shrink-0
              "
            >
              <LogOut size={18} className="text-red-400" />
            </div>

            <div
              className={`
                overflow-hidden
                transition-all
                duration-300
                ${isExpanded ? "w-[120px] opacity-100" : "w-0 opacity-0"}
              `}
            >
              <h3 className="text-sm font-semibold whitespace-nowrap">
                Logout
              </h3>

              <p className="text-xs text-gray-400 whitespace-nowrap">
                Sign out account
              </p>
            </div>

          </div>

        </button>

      </div>

    </aside>
  );
};

export default Sidebar;
