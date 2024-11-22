<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page import="java.util.*"%>
<%@ page import="java.sql.Timestamp"%>
<%@ page import="services.Database"%>
<%
// Get dashboard stats
Map<String, Object> stats = new HashMap<>();
try {
	// Get dashboard stats
	stats = Database.queryOne("SELECT " + "COUNT(*) as total_users, "
	+ "(SELECT COUNT(*) FROM sessions WHERE status_id = 1) as active_sessions, "
	+ "(SELECT COUNT(DISTINCT user_id) FROM sessions) as unique_users " + "FROM users");

	// Get recent activities
	List<Map<String, Object>> recentActivities = Database.query("SELECT s.created_at, u.username, st.status_name "
	+ "FROM sessions s " + "JOIN users u ON s.user_id = u.user_id "
	+ "JOIN status st ON s.status_id = st.status_id " + "ORDER BY s.created_at DESC " + "LIMIT 5");
%>

<div class="space-y-6">
	<div class="flex justify-between items-center mb-6">
		<h1 class="text-2xl font-semibold text-gray-800">Dashboard
			Overview</h1>
	</div>

	<!-- Stats Cards -->
	<div class="grid grid-cols-1 md:grid-cols-3 gap-6">
		<div class="bg-white rounded-lg shadow p-6">
			<h3 class="text-lg font-medium text-gray-700">Total Users</h3>
			<p class="text-3xl font-bold text-gray-900 mt-2">
				<%=stats.get("total_users")%>
			</p>
		</div>
		<div class="bg-white rounded-lg shadow p-6">
			<h3 class="text-lg font-medium text-gray-700">Active Sessions</h3>
			<p class="text-3xl font-bold text-green-600 mt-2">
				<%=stats.get("active_sessions")%>
			</p>
		</div>
		<div class="bg-white rounded-lg shadow p-6">
			<h3 class="text-lg font-medium text-gray-700">Unique Users</h3>
			<p class="text-3xl font-bold text-blue-600 mt-2">
				<%=stats.get("unique_users")%>
			</p>
		</div>
	</div>

	<!-- Recent Activity -->
	<div class="bg-white rounded-lg shadow p-6">
		<div class="flex justify-between items-center mb-4">
			<h2 class="text-lg font-semibold">Recent Activity</h2>
			<a href="?page=sessions"
				class="text-blue-600 hover:text-blue-800 text-sm">View All</a>
		</div>
		<div class="space-y-4">
			<div class="overflow-x-auto">
				<table class="min-w-full divide-y divide-gray-200">
					<thead class="bg-gray-50">
						<tr>
							<th
								class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
								Time</th>
							<th
								class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
								User</th>
							<th
								class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
								Status</th>
						</tr>
					</thead>
					<tbody class="bg-white divide-y divide-gray-200">
						<%
						java.text.SimpleDateFormat dateFormat = new java.text.SimpleDateFormat("MMM dd, yyyy HH:mm:ss");
						for (Map<String, Object> activity : recentActivities) {
							// Safely handle date conversion
							String formattedDate = "";
							Object createdAt = activity.get("created_at");
							if (createdAt instanceof java.sql.Timestamp) {
								formattedDate = dateFormat.format(new Date(((Timestamp) createdAt).getTime()));
							} else if (createdAt instanceof Date) {
								formattedDate = dateFormat.format((Date) createdAt);
							}
						%>
						<tr>
							<td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500">
								<%=formattedDate%>
							</td>
							<td class="px-6 py-4 whitespace-nowrap">
								<div class="flex items-center">
									<div
										class="h-8 w-8 rounded-full bg-gray-200 flex items-center justify-center">
										<span class="text-sm font-medium text-gray-600"> <%=((String) activity.get("username")).substring(0, 2).toUpperCase()%>
										</span>
									</div>
									<div class="ml-4">
										<div class="text-sm font-medium text-gray-900">
											<%=activity.get("username")%>
										</div>
									</div>
								</div>
							</td>
							<td class="px-6 py-4 whitespace-nowrap"><span
								class="px-2 inline-flex text-xs leading-5 font-semibold rounded-full 
                                        <%="active".equals(activity.get("status_name")) ? "bg-green-100 text-green-800" : "bg-red-100 text-red-800"%>">
									<%=activity.get("status_name")%>
							</span></td>
						</tr>
						<%
						}
						%>
					</tbody>
				</table>
			</div>
		</div>
	</div>
</div>

<%
} catch (Exception e) {
e.printStackTrace();
%>
<div class="bg-red-100 border-l-4 border-red-500 p-4">
	<div class="flex">
		<div class="flex-shrink-0">
			<i data-lucide="alert-circle" class="h-5 w-5 text-red-500"></i>
		</div>
		<div class="ml-3">
			<p class="text-sm text-red-700">
				Error loading dashboard data:
				<%=e.getMessage()%>
			</p>
		</div>
	</div>
</div>
<%
}
%>

<script>
	// Reinitialize Lucide icons
	lucide.createIcons();
</script>