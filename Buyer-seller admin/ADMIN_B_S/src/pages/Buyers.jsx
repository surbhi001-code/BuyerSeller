import React, { useEffect, useState } from "react";
import {
  Users,
  UserCheck,
  Clock,
  UserX,
  Search,
  CheckCircle2,
  XCircle,
  MoreVertical,
  Ban,
  ChevronLeft,
  ChevronRight,
} from "lucide-react";
import { api } from "../utils/api";

const Buyers = () => {
  const [searchTerm, setSearchTerm] = useState("");
  const [statusFilter, setStatusFilter] = useState("All Status");
  const [dateFilter, setDateFilter] = useState("All Time");
  const [currentPage, setCurrentPage] = useState(1);
  const itemsPerPage = 8;
  const [totalItems, setTotalItems] = useState(0);

  const [openMenuId, setOpenMenuId] = useState(null);
  const [buyersData, setBuyersData] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");

  const [metrics, setMetrics] = useState({
    total: 0,
    active: 0,
    pending: 0,
    rejected: 0
  });

  const loadBuyers = async () => {
    try {
      setLoading(true);
      let statusQuery = "";
      if (statusFilter === "Active") statusQuery = "active";
      if (statusFilter === "Pending") statusQuery = "suspended";
      if (statusFilter === "Rejected") statusQuery = "blocked";

      const res = await api.get(`/customers?type=buyer&search=${encodeURIComponent(searchTerm)}&status=${statusQuery}&page=${currentPage}&limit=${itemsPerPage}`);
      
      if (res.success) {
        const colors = [
          { bg: "bg-purple-100", text: "text-purple-600" },
          { bg: "bg-blue-100", text: "text-blue-600" },
          { bg: "bg-red-100", text: "text-red-600" },
          { bg: "bg-orange-100", text: "text-orange-600" },
          { bg: "bg-green-100", text: "text-green-600" },
        ];

        const items = res.data?.items || res.data || [];
        const pagination = res.data?.pagination || res.pagination;

        const mapped = items.map((item, idx) => {
          const color = colors[idx % colors.length];
          const initials = item.full_name
            ? item.full_name.split(" ").map(w => w[0]).join("").slice(0, 2).toUpperCase()
            : "B";
          
          return {
            id: item.id,
            name: item.full_name || "Unnamed Buyer",
            handle: `@buyer_${item.id}`,
            initials,
            phone: item.phone || "N/A",
            joinedDate: new Date(item.created_at).toLocaleDateString('en-IN', {
              day: 'numeric',
              month: 'short',
              year: 'numeric'
            }),
            joinedTime: new Date(item.created_at).toLocaleTimeString('en-IN', {
              hour: '2-digit',
              minute: '2-digit'
            }),
            status: item.account_status === "active" ? "Active" : item.account_status === "suspended" ? "Pending" : "Rejected",
            avatarBg: color.bg,
            avatarText: color.text,
          };
        });

        setBuyersData(mapped);
        setTotalItems(pagination?.totalItems || items.length || 0);

        // Fetch counts from dashboard summary
        const summaryRes = await api.get('/dashboard/summary').catch(() => null);
        if (summaryRes && summaryRes.success) {
          setMetrics({
            total: summaryRes.data.counters.totalBuyers,
            active: summaryRes.data.counters.totalBuyers - summaryRes.data.counters.blockedUsers, // Estimation or approximation
            pending: 0,
            rejected: summaryRes.data.counters.blockedUsers
          });
        } else {
          setMetrics({
            total: pagination?.totalItems || mapped.length,
            active: mapped.filter(b => b.status === "Active").length,
            pending: mapped.filter(b => b.status === "Pending").length,
            rejected: mapped.filter(b => b.status === "Rejected").length
          });
        }
      }
    } catch (err) {
      console.error(err);
      setError("Failed to load buyers list.");
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    loadBuyers();
  }, [searchTerm, statusFilter, currentPage]);

  useEffect(() => {
    const closeMenu = () => {
      setOpenMenuId(null);
    };

    window.addEventListener("click", closeMenu);

    return () => {
      window.removeEventListener(
        "click",
        closeMenu
      );
    };
  }, []);

  const stats = [
    {
      id: 1,
      title: "Total Buyers",
      value: metrics.total,
      icon: <Users size={22} className="text-[#4f6bff]" />,
      cardBg: "bg-gradient-to-br from-[#f5f7ff] via-[#eef2ff] to-[#e0e7ff]",
      iconBg: "bg-gradient-to-br from-[#dbe5ff] to-[#eef2ff]",
    },
    {
      id: 2,
      title: "Active Buyers",
      value: metrics.active,
      icon: <UserCheck size={22} className="text-green-600" />,
      cardBg: "bg-gradient-to-br from-[#f1fff7] via-[#e8fff1] to-[#dff7e8]",
      iconBg: "bg-gradient-to-br from-[#ccf5db] to-[#e9fff1]",
    },
    {
      id: 3,
      title: "Pending Approval",
      value: metrics.pending,
      icon: <Clock size={22} className="text-orange-500" />,
      cardBg: "bg-gradient-to-br from-[#fffaf0] via-[#fff4df] to-[#ffe8bf]",
      iconBg: "bg-gradient-to-br from-[#ffe3ad] to-[#fff1d1]",
    },
    {
      id: 4,
      title: "Rejected Buyers",
      value: metrics.rejected,
      icon: <UserX size={22} className="text-red-600" />,
      cardBg: "bg-gradient-to-br from-[#fff5f5] via-[#ffeded] to-[#ffe4e4]",
      iconBg: "bg-gradient-to-br from-[#ffd6d6] to-[#ffeded]",
    },
  ];

  const paginatedBuyers = buyersData;
  const totalPages = Math.ceil(totalItems / itemsPerPage);
  const startIndex = (currentPage - 1) * itemsPerPage;
  const endIndex = startIndex + paginatedBuyers.length;

  const getPageNumbers = () => {
    const pages = [];
    if (totalPages <= 3) {
      for (let i = 1; i <= totalPages; i++) {
        pages.push(i);
      }
    } else {
      if (currentPage <= 2) {
        pages.push(1, 2, "...", totalPages);
      } else if (currentPage >= totalPages - 1) {
        pages.push(1, "...", totalPages - 1, totalPages);
      } else {
        pages.push(1, "...", currentPage, "...", totalPages);
      }
    }
    return pages;
  };

  const handleReset = () => {
    setSearchTerm("");
    setStatusFilter("All Status");
    setDateFilter("All Time");
    setCurrentPage(1);
  };

  const updateBuyerStatus = async (id, newStatus) => {
    try {
      let backendStatus = "active";
      if (newStatus === "Rejected") backendStatus = "blocked";
      if (newStatus === "Pending") backendStatus = "suspended";

      await api.patch(`/customers/${id}/status`, { status: backendStatus });

      setBuyersData((prev) =>
        prev.map((buyer) =>
          buyer.id === id
            ? {
                ...buyer,
                status: newStatus,
              }
            : buyer
        )
      );
    } catch (err) {
      alert(err.message || "Failed to update buyer status");
    }

    setOpenMenuId(null);
  };

  const deleteBuyer = async (id) => {
    try {
      if (window.confirm("Are you sure you want to delete this buyer account?")) {
        await api.delete(`/customers/${id}`);
        setBuyersData((prev) => prev.filter((buyer) => buyer.id !== id));
        setTotalItems(prev => Math.max(0, prev - 1));
      }
    } catch (err) {
      alert(err.message || "Failed to delete buyer");
    }
    setOpenMenuId(null);
  };

  const getStatusStyle = (status) => {
    switch (status) {
      case "Pending":
        return "bg-orange-100 text-orange-500";

      case "Active":
        return "bg-green-100 text-green-600";

      case "Rejected":
        return "bg-red-100 text-red-600";

      default:
        return "";
    }
  };

  return (
    <div className="space-y-5">

      {/* Stats Cards */}
      <div className="grid grid-cols-2 md:grid-cols-2 lg:grid-cols-4 gap-4 lg:gap-5">

        {stats.map((item) => (
          <div
            key={item.id}
            className={`
              ${item.cardBg}
              rounded-lg
              border
              border-white/60
              p-2
            `}
          >

            <div className="flex items-start justify-between">

              <div>

                <h3 className="text-[14px] text-gray-600">
                  {item.title}
                </h3>

                <h1 className="text-[30px] leading-none font-bold mt-2 text-black">
                  {item.value}
                </h1>

              </div>

              <div
                className={`
                  w-[54px]
                  h-[54px]
                  rounded-xl
                  flex
                  items-center
                  justify-center
                  ${item.iconBg}
                `}
              >
                {item.icon}
              </div>

            </div>

          </div>
        ))}

      </div>

      {/* Table Section */}
      <div className="bg-white border border-gray-200 shadow-sm w-full max-w-full overflow-hidden">

        {/* Header */}
        <div className="flex flex-col lg:flex-row lg:items-center justify-between p-3 sm:p-4 md:px-5 md:py-3 border-b border-gray-100 gap-3">

          <h2 className="text-[18px] font-semibold text-[#111827]">
            Buyers
          </h2>

          <div className="w-full lg:w-auto">

            <div className="relative w-full sm:w-[260px]">

              <Search
                size={16}
                className="absolute left-3 top-1/2 -translate-y-1/2 text-gray-400"
              />

              <input
                type="text"
                placeholder="Search buyers..."
                value={searchTerm}
                onChange={(e) =>
                  setSearchTerm(
                    e.target.value
                  )
                }
                className="
                  w-full
                  pl-9 pr-4 py-2
                  text-sm
                  border border-gray-300
                  focus:outline-none
                  focus:ring-1
                  focus:ring-blue-500
                "
              />

            </div>

          </div>

        </div>

        {/* Filters */}
        <div className="flex flex-wrap items-end gap-3 p-3 sm:p-4 md:px-5 md:py-3 border-b border-gray-100">

          <div className="flex flex-col gap-1.5 w-full sm:w-[170px]">

            <label className="text-sm text-gray-700 font-medium">
              Status
            </label>

            <select
              value={statusFilter}
              onChange={(e) =>
                setStatusFilter(
                  e.target.value
                )
              }
              className="
                px-3 py-2
                text-sm
                border border-gray-300
                bg-white
                outline-none
                focus:ring-1
                focus:ring-blue-700
                text-gray-700
              "
            >
              <option value="All Status">
                All Status
              </option>

              <option value="Active">
                Active
              </option>

              <option value="Pending">
                Pending
              </option>

              <option value="Rejected">
                Rejected
              </option>

            </select>

          </div>

          <div className="flex flex-col gap-1.5 w-full sm:w-[170px]">

            <label className="text-sm text-gray-700 font-medium">
              Joined Date
            </label>

            <select
              value={dateFilter}
              onChange={(e) =>
                setDateFilter(
                  e.target.value
                )
              }
              className="
                px-3 py-2
                text-sm
                border border-gray-300
                bg-white
                outline-none
                focus:ring-1
                focus:ring-blue-500
                text-gray-700
              "
            >
              <option value="All Time">
                All Time
              </option>

              {[
                ...new Set(
                  buyersData.map(
                    (b) => b.joinedDate
                  )
                ),
              ].map((date) => (
                <option
                  key={date}
                  value={date}
                >
                  {date}
                </option>
              ))}

            </select>

          </div>

          <div className="w-full sm:w-auto">

            <button
              onClick={handleReset}
              className="
                px-4 py-2
                text-sm
                border border-gray-300
                bg-white
                hover:bg-gray-50
                text-gray-600
                transition
                font-medium
              "
            >
              Reset
            </button>

          </div>

        </div>

        {/* Table */}
        <div className="w-full max-w-full overflow-x-auto [&::-webkit-scrollbar]:hidden [-ms-overflow-style:'none'] [scrollbar-width:'none']">

          <table className="min-w-[980px] w-full whitespace-nowrap">

            <thead>

              <tr className="border-b border-gray-100 bg-gray-50/50">

                <th className="text-left py-3 px-5 text-sm text-black font-medium">
                  Buyer
                </th>

                <th className="text-left py-3 px-5 text-sm text-black font-medium">
                  Phone
                </th>

                <th className="text-left py-3 px-5 text-sm text-black font-medium">
                  Joined On
                </th>

                <th className="text-left py-3 px-5 text-sm text-black font-medium">
                  Status
                </th>

                <th className="text-left py-3 px-5 text-sm text-black font-medium">
                  Action
                </th>

              </tr>

            </thead>

            <tbody>

              {paginatedBuyers.length > 0 ? (
                paginatedBuyers.map(
                  (buyer) => (
                    <tr
                      key={buyer.id}
                      className="border-b border-gray-100 hover:bg-gray-50/50"
                    >

                      <td className="py-3 px-5">

                        <div className="flex items-center gap-3">

                          <div
                            className={`
                              w-9 h-9 rounded-full
                              flex items-center justify-center
                              text-sm font-semibold
                              ${buyer.avatarBg}
                              ${buyer.avatarText}
                            `}
                          >
                            {buyer.initials}
                          </div>

                          <div className="flex flex-col">

                            <span className="text-sm font-medium text-gray-800">
                              {buyer.name}
                            </span>

                            <span className="text-[12px] text-gray-500">
                              {buyer.handle}
                            </span>

                          </div>

                        </div>

                      </td>

                      <td className="py-3 px-5 text-sm text-gray-600">
                        {buyer.phone}
                      </td>

                      <td className="py-3 px-5">

                        <div className="flex flex-col">

                          <span className="text-sm text-gray-800">
                            {buyer.joinedDate}
                          </span>

                          <span className="text-[12px] text-gray-500">
                            {buyer.joinedTime}
                          </span>

                        </div>

                      </td>

                      <td className="py-3 px-5">

                        <span
                          className={`
                            px-2.5 py-1
                            rounded-sm
                            text-xs font-medium
                            ${getStatusStyle(
                            buyer.status
                          )}
                          `}
                        >
                          {buyer.status}
                        </span>

                      </td>

                      <td className="py-3 px-5">

                        <div className="flex items-center gap-2 relative">

                          {buyer.status ===
                            "Pending" && (
                              <>
                                <button
                                  onClick={() =>
                                    updateBuyerStatus(
                                      buyer.id,
                                      "Active"
                                    )
                                  }
                                  className="
                                    flex items-center gap-1.5
                                    px-2 py-1
                                    text-xs
                                    text-green-600
                                    bg-green-100
                                    border border-green-200
                                    hover:bg-green-200
                                    transition
                                  "
                                >
                                  <CheckCircle2
                                    size={14}
                                    className="text-green-500"
                                  />
                                  Approve
                                </button>

                                <button
                                  onClick={() =>
                                    updateBuyerStatus(
                                      buyer.id,
                                      "Rejected"
                                    )
                                  }
                                  className="
                                    flex items-center gap-1.5
                                    px-2 py-1
                                    text-xs
                                    text-red-500
                                    bg-red-100
                                    border border-red-200
                                    hover:bg-red-200
                                    transition
                                  "
                                >
                                  <XCircle
                                    size={14}
                                    className="text-red-400"
                                  />
                                  Reject
                                </button>
                              </>
                            )}

                          {buyer.status ===
                            "Active" && (
                              <button
                                onClick={() =>
                                  updateBuyerStatus(
                                    buyer.id,
                                    "Rejected"
                                  )
                                }
                                className="
                                  flex items-center gap-1.5
                                  px-2 py-1
                                  text-xs
                                  text-[#4f6bff]
                                  bg-blue-50
                                  border border-[#dbe5ff]
                                  hover:bg-blue-100
                                  transition
                                "
                              >
                                <Ban
                                  size={14}
                                  className="text-[#4f6bff]"
                                />
                                Deactivate
                              </button>
                            )}

                          {buyer.status ===
                            "Rejected" && (
                              <button
                                onClick={() =>
                                  updateBuyerStatus(
                                    buyer.id,
                                    "Active"
                                  )
                                }
                                className="
                                  flex items-center gap-1.5
                                  px-2 py-1
                                  text-xs
                                  text-green-600
                                  bg-green-100
                                  border border-green-200
                                  hover:bg-green-200
                                  transition
                                "
                              >
                                <CheckCircle2
                                  size={14}
                                  className="text-green-500"
                                />
                                Activate
                              </button>
                            )}

                          {/* MENU */}
                          <div className="relative">

                            <button
                              onClick={(e) => {
                                e.stopPropagation();

                                setOpenMenuId(
                                  openMenuId ===
                                    buyer.id
                                    ? null
                                    : buyer.id
                                );
                              }}
                              className="
                                p-1.5
                                text-gray-400
                                border border-gray-200
                                rounded
                                hover:bg-gray-50
                                transition
                              "
                            >
                              <MoreVertical
                                size={14}
                              />
                            </button>

                            {openMenuId ===
                              buyer.id && (
                                <div
                                  onClick={(e) =>
                                    e.stopPropagation()
                                  }
                                  className="
                                    absolute right-0 top-10
                                    w-44
                                    bg-white
                                    border border-gray-200
                                    shadow-lg
                                    rounded-md
                                    overflow-hidden
                                    z-50
                                  "
                                >

                                  {buyer.status !==
                                    "Active" && (
                                      <button
                                        onClick={() =>
                                          updateBuyerStatus(
                                            buyer.id,
                                            "Active"
                                          )
                                        }
                                        className="
                                          w-full text-left
                                          px-4 py-2.5
                                          text-sm
                                          hover:bg-gray-50
                                          text-green-600
                                        "
                                      >
                                        Activate Buyer
                                      </button>
                                    )}

                                  {buyer.status !==
                                    "Rejected" && (
                                      <button
                                        onClick={() =>
                                          updateBuyerStatus(
                                            buyer.id,
                                            "Rejected"
                                          )
                                        }
                                        className="
                                          w-full text-left
                                          px-4 py-2.5
                                          text-sm
                                          hover:bg-gray-50
                                          text-orange-500
                                        "
                                      >
                                        Reject Buyer
                                      </button>
                                    )}

                                  <button
                                    onClick={() =>
                                      deleteBuyer(
                                        buyer.id
                                      )
                                    }
                                    className="
                                      w-full text-left
                                      px-4 py-2.5
                                      text-sm
                                      hover:bg-red-50
                                      text-red-500
                                    "
                                  >
                                    Delete Buyer
                                  </button>

                                </div>
                              )}

                          </div>

                        </div>

                      </td>

                    </tr>
                  )
                )
              ) : (
                <tr>

                  <td
                    colSpan="7"
                    className="py-8 text-center text-gray-500 text-sm"
                  >
                    No buyers found matching
                    your criteria.
                  </td>

                </tr>
              )}

            </tbody>

          </table>

        </div>

        {/* Pagination */}
        <div className="flex flex-col sm:flex-row items-center justify-between gap-4 p-4 border-t border-gray-100">

          <span className="text-[13px] text-gray-500 text-center sm:text-left">
            Showing{" "}
            {buyersData.length > 0
              ? startIndex + 1
              : 0}{" "}
            to{" "}
            {Math.min(
              endIndex,
              totalItems
            )}{" "}
            of {totalItems} buyers
          </span>

          <div className="flex items-center gap-3">

            <div className="flex items-center gap-1.5">

              <button
                onClick={() =>
                  setCurrentPage((prev) =>
                    Math.max(prev - 1, 1)
                  )
                }
                disabled={currentPage === 1}
                className={`w-6 h-6 flex items-center justify-center border border-gray-300 ${currentPage === 1
                    ? "text-gray-300 cursor-not-allowed"
                    : "text-gray-600 hover:bg-gray-50 cursor-pointer"
                  }`}
              >
                <ChevronLeft size={16} />
              </button>

              {getPageNumbers().map(
                (page, index) =>
                  page === "..." ? (
                    <span
                      key={`dots-${index}`}
                      className="w-6 h-6 flex items-center justify-center text-gray-400"
                    >
                      ...
                    </span>
                  ) : (
                    <button
                      key={page}
                      onClick={() =>
                        setCurrentPage(page)
                      }
                      className={`w-6 h-6 flex items-center justify-center text-xs font-medium ${currentPage === page
                          ? "border border-transparent bg-[#4f6bff] text-white"
                          : "border border-gray-300 text-gray-600 hover:bg-gray-50 cursor-pointer"
                        }`}
                    >
                      {page}
                    </button>
                  )
              )}

              <button
                onClick={() =>
                  setCurrentPage((prev) =>
                    Math.min(
                      prev + 1,
                      totalPages
                    )
                  )
                }
                disabled={
                  currentPage === totalPages ||
                  totalPages === 0
                }
                className={`w-6 h-6 flex items-center justify-center border border-gray-300 ${currentPage === totalPages ||
                    totalPages === 0
                    ? "text-gray-300 cursor-not-allowed"
                    : "text-gray-600 hover:bg-gray-50 cursor-pointer"
                  }`}
              >
                <ChevronRight size={16} />
              </button>

            </div>

            <span className="text-[13px] text-gray-500 font-medium whitespace-nowrap">
              Page {currentPage} of{" "}
              {totalPages || 1}
            </span>

          </div>

        </div>

      </div>

    </div>
  );
};

export default Buyers;
