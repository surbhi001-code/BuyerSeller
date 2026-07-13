import { Outlet } from "react-router-dom";
import Sidebar from "../components/Sidebar";
import Header from "../components/Header";
import { useState } from "react";

const AdminLayout = () => {
  const [isSidebarExpanded, setIsSidebarExpanded] = useState(false);

  return (
    <div className="w-full min-h-screen flex bg-[#f5f7fb]">
      
      {/* Sidebar */}
      <Sidebar 
        isExpanded={isSidebarExpanded} 
        setIsExpanded={setIsSidebarExpanded} 
      />

      {/* Main Area */}
      <div 
        className={`flex-1 min-w-0 transition-all duration-300 ${
          isSidebarExpanded ? "ml-[260px]" : "ml-[86px]"
        }`}
      >
        <Header />

        <main className="p-2">
          <Outlet />
        </main>
      </div>

    </div>
  );
};

export default AdminLayout;