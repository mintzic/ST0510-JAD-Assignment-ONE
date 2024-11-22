<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page import="java.util.List"%>
<%@ page import="java.util.Map"%>
<%@ page import="java.util.HashMap"%>
<%@ page import="java.text.SimpleDateFormat"%>
<%@ page import="models.SessionModel"%>
<%@ page import="models.UserModel"%>
<%
String contextPath = request.getContextPath();
// Security Check
if (session.getAttribute("adminAuthenticated") == null || !(boolean)session.getAttribute("adminAuthenticated")) {
    response.sendRedirect(contextPath + "/auth-admin?page=sessions");
    return;
}
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8" />
<meta name="viewport" content="width=device-width, initial-scale=1.0" />
<script src="https://cdn.tailwindcss.com"></script>
<script src="https://unpkg.com/lucide@latest/dist/umd/lucide.js"></script>
<link rel="stylesheet" href="./assets/css/dashboard.css">
<title>Session Management - Admin Console</title>
</head>
<body class="bg-gray-100 h-screen overflow-hidden">
	<!-- Header -->
	<jsp:include page="./components/header.jsp" />

	<!-- Main Layout -->
	<div class="flex main-content">
		<!-- Sidebar -->
		<%
		request.setAttribute("activePage", "sessions");
		%>
		<jsp:include page="./components/sidebar.jsp" />

		<!-- Main Content -->
		<div class="flex-1 overflow-auto custom-scrollbar">
			<div class="p-8 md:p-10">
				<!-- Header Section -->
				<div class="flex justify-between items-center mb-6">
					<h1 class="text-2xl font-semibold text-gray-800">Session
						Management</h1>
					<div class="flex space-x-3">
						<form id="searchForm" class="flex space-x-3">
							<input type="text" name="search"
								value="<%=request.getAttribute("searchTerm")%>"
								placeholder="Search sessions..."
								class="px-4 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500">
							<button type="submit"
								class="px-4 py-2 bg-blue-600 text-white rounded-lg hover:bg-blue-700 transition-colors">
								Search</button>
						</form>
						<button onclick="cleanupSessions()"
							class="px-4 py-2 bg-yellow-600 text-white rounded-lg hover:bg-yellow-700 transition-colors">
							Cleanup Old Sessions</button>
					</div>
				</div>

				<!-- Statistics Cards -->
				<%
				Map<String, Object> stats = (Map<String, Object>) request.getAttribute("sessionStats");
				if (stats == null) {
					stats = new HashMap<String, Object>();
					stats.put("total_sessions", 0);
					stats.put("active_sessions", 0);
					stats.put("unique_users", 0);
				}
				%>
				<div class="grid grid-cols-1 md:grid-cols-3 gap-6 mb-6">
					<div class="bg-white rounded-lg shadow p-6">
						<h3 class="text-lg font-medium text-gray-700">Total Sessions</h3>
						<p class="text-3xl font-bold text-gray-900 mt-2"><%=stats.get("total_sessions")%></p>
					</div>
					<div class="bg-white rounded-lg shadow p-6">
						<h3 class="text-lg font-medium text-gray-700">Active Sessions</h3>
						<p class="text-3xl font-bold text-green-600 mt-2"><%=stats.get("active_sessions")%></p>
					</div>
					<div class="bg-white rounded-lg shadow p-6">
						<h3 class="text-lg font-medium text-gray-700">Unique Users</h3>
						<p class="text-3xl font-bold text-blue-600 mt-2"><%=stats.get("unique_users")%></p>
					</div>
				</div>

				<!-- Sessions Table -->
				<div class="bg-white rounded-lg shadow overflow-hidden">
					<div class="overflow-x-auto">
						<table class="min-w-full divide-y divide-gray-200">
							<thead class="bg-gray-50">
								<tr>
									<th
										class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
										Session ID</th>
									<th
										class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
										User</th>
									<th
										class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
										Created At</th>
									<th
										class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
										Last Activity</th>
									<th
										class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
										Status</th>
									<th
										class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
										Actions</th>
								</tr>
							</thead>
							<tbody class="bg-white divide-y divide-gray-200">
								<%
								List<SessionModel> sessions = (List<SessionModel>) request.getAttribute("sessions");
								SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");

								if (sessions != null) {
									for (SessionModel sessionItem : sessions) { // Changed 'session' to 'sessionItem'
								%>
								<tr>
									<td class="px-6 py-4 whitespace-nowrap text-sm text-gray-900">
										<%=sessionItem.getSessionName()%>
									</td>
									<td class="px-6 py-4 whitespace-nowrap">
										<div class="flex items-center">
											<div
												class="h-8 w-8 rounded-full bg-gray-200 flex items-center justify-center">
												<span class="text-sm font-medium text-gray-600"> <%=sessionItem.getUsername().substring(0, 2).toUpperCase()%>
												</span>
											</div>
											<div class="ml-4">
												<div class="text-sm font-medium text-gray-900"><%=sessionItem.getUsername()%></div>
												<div class="text-sm text-gray-500"><%=sessionItem.getEmail()%></div>
											</div>
										</div>
									</td>
									<td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500">
										<%=dateFormat.format(sessionItem.getCreatedAt())%>
									</td>
									<td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500">
										<%=dateFormat.format(sessionItem.getUpdatedAt())%>
									</td>
									<td class="px-6 py-4 whitespace-nowrap"><span
										class="px-2 inline-flex text-xs leading-5 font-semibold rounded-full 
                <%=sessionItem.getStatusName().equals("active") ? "bg-green-100 text-green-800" : "bg-red-100 text-red-800"%>">
											<%=sessionItem.getStatusName()%>
									</span></td>
									<td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500">
										<%
										if (sessionItem.getStatusName().equals("active")) {
										%>
										<button
											onclick="terminateSession(<%=sessionItem.getSessionId()%>)"
											class="text-red-600 hover:text-red-900">Terminate</button> <%
 }
 %>
									</td>
								</tr>
								<%
								}
								}
								%>
							</tbody>
						</table>
					</div>

					<!-- Pagination -->
					<%
					// Set default values if attributes are null
					int currentPage = 1;
					int totalPages = 1;
					String searchTerm = "";
					int totalRecords = 0;

					// Get values from request attributes with null checks
					if (request.getAttribute("currentPage") != null) {
						currentPage = (Integer) request.getAttribute("currentPage");
					}
					if (request.getAttribute("totalPages") != null) {
						totalPages = (Integer) request.getAttribute("totalPages");
					}
					if (request.getAttribute("searchTerm") != null) {
						searchTerm = (String) request.getAttribute("searchTerm");
					}
					if (request.getAttribute("totalRecords") != null) {
						totalRecords = (Integer) request.getAttribute("totalRecords");
					}
					%>
					<div
						class="bg-white px-4 py-3 flex items-center justify-between border-t border-gray-200 sm:px-6">
						<div class="flex-1 flex justify-between sm:hidden">
							<a
								href="<%=contextPath%>/admin-sessions?page=<%=currentPage - 1%>&search=<%=searchTerm%>"
								class="<%=currentPage == 1 ? "pointer-events-none opacity-50" : ""%> relative inline-flex items-center px-4 py-2 border border-gray-300 text-sm font-medium rounded-md text-gray-700 bg-white hover:bg-gray-50">
								Previous </a> <a
								href="<%=contextPath%>/admin-sessions?page=<%=currentPage + 1%>&search=<%=searchTerm%>"
								class="<%=currentPage == totalPages ? "pointer-events-none opacity-50" : ""%> ml-3 relative inline-flex items-center px-4 py-2 border border-gray-300 text-sm font-medium rounded-md text-gray-700 bg-white hover:bg-gray-50">
								Next </a>
						</div>
						<div
							class="hidden sm:flex-1 sm:flex sm:items-center sm:justify-between">
							<div>
								<p class="text-sm text-gray-700">
									Showing page <span class="font-medium"><%=currentPage%></span>
									of <span class="font-medium"><%=totalPages%></span> pages
									(Total records:
									<%=totalRecords%>)
								</p>
							</div>
						</div>
					</div>
				</div>
			</div>
		</div>
	</div>

	<script>
    const contextPath = '<%=request.getContextPath()%>';
    
    lucide.createIcons();

    // Mobile menu toggle
    const menuToggle = document.getElementById('menu-toggle');
    const sidebar = document.querySelector('nav');
    
    menuToggle?.addEventListener('click', () => {
        sidebar.classList.toggle('-translate-x-full');
    });

    // Session management functions
    async function terminateSession(sessionId) {
        if (!confirm('Are you sure you want to terminate this session?')) {
            return;
        }

        try {
            const response = await fetch(contextPath + '/admin-sessions', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded',
                },
                body: `action=terminate&sessionId=${sessionId}`
            });

            const result = await response.json();

            if (result.success) {
                window.location.reload();
            } else {
                alert(result.message || 'Failed to terminate session');
            }
        } catch (error) {
            console.error('Error:', error);
            alert('An error occurred while terminating the session');
        }
    }

    async function cleanupSessions() {
        if (!confirm('Are you sure you want to clean up old sessions?')) {
            return;
        }

        try {
            const response = await fetch(contextPath + '/admin-sessions', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded',
                },
                body: 'action=cleanup&hours=24'
            });

            const result = await response.json();

            if (result.success) {
                window.location.reload();
            } else {
                alert(result.message || 'Failed to clean up sessions');
            }
        } catch (error) {
            console.error('Error:', error);
            alert('An error occurred while cleaning up sessions');
        }
    }

    // Search form handling
    document.getElementById('searchForm')?.addEventListener('submit', (e) => {
        e.preventDefault();
        const searchTerm = e.target.search.value.trim();
        window.location.href = contextPath + '/admin-sessions?page=1&search=' + encodeURIComponent(searchTerm);
    });
	</script>
</body>
</html>