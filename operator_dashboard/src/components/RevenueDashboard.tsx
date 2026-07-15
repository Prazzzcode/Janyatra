interface RevenueCardProps {
  title: string;
  value: string | number;
  change?: string;
  icon: React.ReactNode;
  color: string;
  bgColor: string;
}

export const RevenueCard: React.FC<RevenueCardProps> = ({ title, value, change, icon, color, bgColor }) => {
  return (
    <div className="bg-white rounded-xl p-6 border border-gray-100">
      <div className="flex items-center justify-between">
        <div>
          <p className="text-sm font-medium text-gray-500">{title}</p>
          <p className="text-3xl font-bold text-gray-900 mt-1">{value}</p>
          {change && (
            <p className="text-sm text-green-600 mt-1 flex items-center gap-1">
              <svg className="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M5 10l7-7m0 0l7 7m-7-7v18" />
              </svg>
              {change}
            </p>
          )}
        </div>
        <div className={`p-3 rounded-xl ${bgColor} ${color}`}>
          {icon}
        </div>
      </div>
    </div>
  );
};

interface RevenueDashboardProps {
  revenue: {
    totalToday: number;
    totalWeek: number;
    totalMonth: number;
    tripsToday: number;
    activeBuses: number;
    activeTrips: number;
  };
}

export const RevenueDashboard: React.FC<RevenueDashboardProps> = ({ revenue }) => {
  return (
    <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 xl:grid-cols-6 gap-4">
      <RevenueCard
        title="Today's Revenue"
        value={`रु ${revenue.totalToday.toLocaleString()}`}
        icon={<svg className="w-8 h-8 text-blue-600" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M12 8c-1.657 0-3 .895-3 2s1.343 2 3 2 3 .895 3 2-1.343 2-3 2m0-8c1.11 0 2.08.402 2.599 1M12 8V7m0 1v8m0 0v1m0-1c-1.11 0-2.08-.402-2.599-1M21 12a9 9 0 11-18 0 9 9 0 0118 0z" /></svg>}
        color="text-blue-600"
        bgColor="bg-blue-50"
      />
      <RevenueCard
        title="This Week"
        value={`रु ${revenue.totalWeek.toLocaleString()}`}
        icon={<svg className="w-8 h-8 text-green-600" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M9 19v-6a2 2 0 00-2-2H5a2 2 0 00-2 2v6a2 2 0 002 2h2a2 2 0 002-2zm0 0V9a2 2 0 012-2h2a2 2 0 012 2v10m-6 0a2 2 0 002 2h2a2 2 0 002-2m0 0V5a2 2 0 012-2h2a2 2 0 012 2v14a2 2 0 01-2 2h-2a2 2 0 01-2-2z" /></svg>}
        color="text-green-600"
        bgColor="bg-green-50"
      />
      <RevenueCard
        title="This Month"
        value={`रु ${revenue.totalMonth.toLocaleString()}`}
        icon={<svg className="w-8 h-8 text-purple-600" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M8 7V3m8 4V3m-9 8h10M5 21h14a2 2 0 002-2V7a2 2 0 00-2-2H5a2 2 0 00-2 2v12a2 2 0 002 2z" /></svg>}
        color="text-purple-600"
        bgColor="bg-purple-50"
      />
      <RevenueCard
        title="Trips Today"
        value={revenue.tripsToday.toLocaleString()}
        icon={<svg className="w-8 h-8 text-orange-600" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M9 5H7a2 2 0 00-2 2v12a2 2 0 002 2h10a2 2 0 002-2V7a2 2 0 00-2-2h-2M9 5a2 2 0 002 2h2a2 2 0 002-2M9 5a2 2 0 012-2h2a2 2 0 012 2m-6 9l2 2 4-4" /></svg>}
        color="text-orange-600"
        bgColor="bg-orange-50"
      />
      <RevenueCard
        title="Active Buses"
        value={revenue.activeBuses}
        icon={<svg className="w-8 h-8 text-red-600" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M8 7h12m0 0l-4-4m4 4l4 4m-4-4v12m-12 0l4-4m-4 4l-4-4m0 16H7a2 2 0 01-2-2V5a2 2 0 012-2h12a2 2 0 012 2v12a2 2 0 01-2 2h-2" /></svg>}
        color="text-red-600"
        bgColor="bg-red-50"
      />
      <RevenueCard
        title="Active Trips"
        value={revenue.activeTrips}
        icon={<svg className="w-8 h-8 text-indigo-600" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M17.657 18.657A8 8 0 016.343 7.343S7 9 9 10c0-2 .5-5 2.986-7C14 5 16.09 5.777 17.656 7.343A7.975 7.975 0 0120 13a7.975 7.975 0 01-2.343 5.657z" /></svg>}
        color="text-indigo-600"
        bgColor="bg-indigo-50"
      />
    </div>
  );
};