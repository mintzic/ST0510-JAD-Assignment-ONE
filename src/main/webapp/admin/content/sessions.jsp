<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page import="java.util.*"%>
<%@ page import="services.Database"%>
<%@ page import="java.time.format.DateTimeFormatter"%>
<%@ page import="java.time.LocalDateTime"%>

<%
String message = request.getParameter("message");
String error = request.getParameter("error");
if (message != null || error != null) {
%>
<div class="mb-4">
	<%
	if (message != null) {
	%>
	<div class="bg-green-100 border-l-4 border-green-500 p-4">
		<div class="flex">
			<div class="flex-shrink-0">
				<i data-lucide="check-circle" class="h-5 w-5 text-green-500"></i>
			</div>
			<div class="ml-3">
				<p class="text-sm text-green-700"><%=message%></p>
			</div>
		</div>
	</div>
	<%
	}
	%>
	<%
	if (error != null) {
	%>
	<div class="bg-red-100 border-l-4 border-red-500 p-4">
		<div class="flex">
			<div class="flex-shrink-0">
				<i data-lucide="alert-circle" class="h-5 w-5 text-red-500"></i>
			</div>
			<div class="ml-3">
				<p class="text-sm text-red-700"><%=error%></p>
			</div>
		</div>
	</div>
	<%
	}
	%>
</div>
<%
}

// Get pagination parameters
int currentPage = 1;
String searchTerm = "";
int pageSize = 10;

try {
if (request.getParameter("p") != null) {
	currentPage = Integer.parseInt(request.getParameter("p"));
}
if (request.getParameter("search") != null) {
	searchTerm = request.getParameter("search").trim();
}

// Get sessions data with pagination
String sql = "SELECT s.*, u.username, u.email, st.status_name " + "FROM sessions s "
		+ "JOIN users u ON s.user_id = u.user_id " + "JOIN status st ON s.status_id = st.status_id "
		+ "WHERE u.email LIKE ? OR u.username LIKE ? " + "ORDER BY s.created_at DESC " + "LIMIT ? OFFSET ?";

List<Map<String, Object>> sessions = Database.query(sql, "%" + searchTerm + "%", "%" + searchTerm + "%", pageSize,
		(currentPage - 1) * pageSize);

// Get total count for pagination
Map<String, Object> countResult = Database.queryOne("SELECT COUNT(*) as total FROM sessions s "
		+ "JOIN users u ON s.user_id = u.user_id " + "WHERE u.email LIKE ? OR u.username LIKE ?",
		"%" + searchTerm + "%", "%" + searchTerm + "%");

int totalRecords = ((Number) countResult.get("total")).intValue();
int totalPages = (int) Math.ceil(totalRecords * 1.0 / pageSize);

// Get stats
Map<String, Object> stats = Database.queryOne("SELECT " + "COUNT(*) as total_sessions, "
		+ "SUM(CASE WHEN status_id = 1 THEN 1 ELSE 0 END) as active_sessions, "
		+ "COUNT(DISTINCT user_id) as unique_users " + "FROM sessions");
%>

<!-- Stats Cards -->
<div class="grid grid-cols-1 md:grid-cols-3 gap-6 mb-6">
	<div class="bg-white rounded-lg shadow p-6">
		<div class="flex items-center justify-between">
			<h3 class="text-lg font-medium text-gray-700">Total Sessions</h3>
			<i data-lucide="users" class="h-6 w-6 text-gray-400"></i>
		</div>
		<p class="text-3xl font-bold text-gray-900 mt-2"><%=stats.get("total_sessions")%></p>
	</div>
	<div class="bg-white rounded-lg shadow p-6">
		<div class="flex items-center justify-between">
			<h3 class="text-lg font-medium text-gray-700">Active Sessions</h3>
			<i data-lucide="activity" class="h-6 w-6 text-green-400"></i>
		</div>
		<p class="text-3xl font-bold text-green-600 mt-2"><%=stats.get("active_sessions")%></p>
	</div>
	<div class="bg-white rounded-lg shadow p-6">
		<div class="flex items-center justify-between">
			<h3 class="text-lg font-medium text-gray-700">Unique Users</h3>
			<i data-lucide="user-check" class="h-6 w-6 text-blue-400"></i>
		</div>
		<p class="text-3xl font-bold text-blue-600 mt-2"><%=stats.get("unique_users")%></p>
	</div>
</div>

<!-- Search Section -->
<div class="bg-white p-4 rounded-lg shadow mb-6">
	<form method="GET" action="" class="flex gap-4">
		<div class="flex-1 relative">
			<span
				class="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
				<i data-lucide="search" class="h-5 w-5 text-gray-400"></i>
			</span> <input type="hidden" name="page" value="sessions"> <input
				type="text" name="search" value="<%=searchTerm%>"
				class="block w-full pl-10 pr-12 py-2 rounded-lg border border-gray-300 focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent"
				placeholder="Search by email or username...">
		</div>
		<button type="submit"
			class="bg-blue-600 text-white px-6 py-2 rounded-lg hover:bg-blue-700 transition-colors flex items-center gap-2">
			<i data-lucide="filter" class="h-4 w-4"></i> <span>Search</span>
		</button>
	</form>
</div>

<!-- Table Section -->
<div class="bg-white rounded-lg shadow overflow-hidden">
	<div class="overflow-x-auto">
		<table class="min-w-full">
			<thead class="bg-gray-50 border-b border-gray-200">
				<tr>
					<th class="px-6 py-3 text-left">
						<div
							class="flex items-center gap-2 text-xs font-medium text-gray-500 uppercase tracking-wider">
							<i data-lucide="clock" class="h-4 w-4"></i> Time
						</div>
					</th>
					<th class="px-6 py-3 text-left">
						<div
							class="flex items-center gap-2 text-xs font-medium text-gray-500 uppercase tracking-wider">
							<i data-lucide="user" class="h-4 w-4"></i> User
						</div>
					</th>
					<th class="px-6 py-3 text-left">
						<div
							class="flex items-center gap-2 text-xs font-medium text-gray-500 uppercase tracking-wider">
							<i data-lucide="mail" class="h-4 w-4"></i> Email
						</div>
					</th>
					<th class="px-6 py-3 text-left">
						<div
							class="flex items-center gap-2 text-xs font-medium text-gray-500 uppercase tracking-wider">
							<i data-lucide="activity" class="h-4 w-4"></i> Status
						</div>
					</th>
					<th class="px-6 py-3 text-left">
						<div
							class="flex items-center gap-2 text-xs font-medium text-gray-500 uppercase tracking-wider">
							<i data-lucide="settings" class="h-4 w-4"></i> Actions
						</div>
					</th>
				</tr>
			</thead>
			<tbody class="divide-y divide-gray-200">
				<%
				if (sessions.isEmpty()) {
				%>
				<tr>
					<td colspan="5" class="px-6 py-4 text-center text-gray-500">
						No sessions found <%
					if (!searchTerm.isEmpty()) {
					%> for search term "<%=searchTerm%>" <%
					}
					%>
					</td>
				</tr>
				<%
				} else {
				for (Map<String, Object> sess : sessions) {
					String formattedDate = "";
					Object createdAt = sess.get("created_at");
					// System.out.println("createdAt: " + createdAt); // Log createdAt to verify

					if (createdAt != null) {
						if (createdAt instanceof LocalDateTime) {
					LocalDateTime localDateTime = (LocalDateTime) createdAt;
					DateTimeFormatter formatter = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss");
					formattedDate = localDateTime.format(formatter);
						} else {
					System.out.println("Unknown type for created_at: " + createdAt.getClass().getName());
						}
					}

					String statusName = (String) sess.get("status_name");
					boolean isActive = "active".equalsIgnoreCase(statusName);
				%>
				<tr class="hover:bg-gray-50">
					<td class="px-6 py-4 whitespace-nowrap text-sm text-gray-600">
						<%=formattedDate%>
					</td>
					<td class="px-6 py-4 whitespace-nowrap">
						<div class="flex items-center">
							<div
								class="h-8 w-8 rounded-full bg-gray-100 flex items-center justify-center">
								<span class="text-sm font-medium text-gray-600"> <%
 String username = (String) sess.get("username");
 if (username != null && !username.isEmpty()) {
 	out.print(username.substring(0, Math.min(2, username.length())).toUpperCase());
 }
 %>
								</span>
							</div>
							<span class="ml-3 text-sm text-gray-900"><%=sess.get("username")%></span>
						</div>
					</td>
					<td class="px-6 py-4 whitespace-nowrap text-sm text-gray-600">
						<%=sess.get("email")%>
					</td>
					<td class="px-6 py-4 whitespace-nowrap"><span
						class="inline-flex px-2.5 py-0.5 rounded-full text-xs font-medium
                                <%=isActive ? "bg-green-100 text-green-800" : "bg-red-100 text-red-800"%>">
							<%=statusName%>
					</span></td>
					<td class="px-6 py-4 whitespace-nowrap">
						<%
						if (isActive) {
						%>
						<button
							onclick="confirmTerminateSession(<%=sess.get("session_id")%>)"
							class="inline-flex items-center px-3 py-1 bg-red-50 text-red-700 rounded-full hover:bg-red-100 transition-colors text-sm">
							<i data-lucide="power" class="h-4 w-4 mr-1.5"></i> Terminate
						</button> <%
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
	if (totalPages > 1) {
	%>
	<div
		class="border-t border-gray-200 px-4 py-3 flex items-center justify-between">
		<div class="flex-1 flex justify-between sm:hidden">
			<!-- Mobile pagination -->
			<%
			if (currentPage > 1) {
			%>
			<a
				href="?page=sessions&p=<%=currentPage - 1%>&search=<%=searchTerm%>"
				class="relative inline-flex items-center px-4 py-2 border border-gray-300 text-sm font-medium rounded-md text-gray-700 bg-white hover:bg-gray-50">
				<i data-lucide="chevron-left" class="h-4 w-4 mr-2"></i> Previous
			</a>
			<%
			}
			%>
			<%
			if (currentPage < totalPages) {
			%>
			<a
				href="?page=sessions&p=<%=currentPage + 1%>&search=<%=searchTerm%>"
				class="relative inline-flex items-center px-4 py-2 border border-gray-300 text-sm font-medium rounded-md text-gray-700 bg-white hover:bg-gray-50">
				Next <i data-lucide="chevron-right" class="h-4 w-4 ml-2"></i>
			</a>
			<%
			}
			%>
		</div>

		<!-- Desktop pagination -->
		<div
			class="hidden sm:flex-1 sm:flex sm:items-center sm:justify-between">
			<div>
				<p class="text-sm text-gray-700">
					<span class="flex items-center gap-2"> <i data-lucide="list"
						class="h-4 w-4 text-gray-400"></i> Showing <span
						class="font-medium"><%=(currentPage - 1) * pageSize + 1%></span>
						to <span class="font-medium"><%=Math.min(currentPage * pageSize, totalRecords)%></span>
						of <span class="font-medium"><%=totalRecords%></span> results
					</span>
				</p>
			</div>
			<div>
				<nav
					class="relative z-0 inline-flex rounded-md shadow-sm -space-x-px"
					aria-label="Pagination">
					<!-- Previous page -->
					<%
					if (currentPage > 1) {
					%>
					<a
						href="?page=sessions&p=<%=currentPage - 1%>&search=<%=searchTerm%>"
						class="relative inline-flex items-center px-2 py-2 rounded-l-md border border-gray-300 bg-white text-sm font-medium text-gray-500 hover:bg-gray-50">
						<span class="sr-only">Previous</span> <i
						data-lucide="chevron-left" class="h-5 w-5"></i>
					</a>
					<%
					}
					%>

					<!-- Page numbers -->
					<%
					int startPage = Math.max(1, currentPage - 2);
					int endPage = Math.min(totalPages, startPage + 4);
					if (startPage > 1) {
					%>
					<a href="?page=sessions&p=1&search=<%=searchTerm%>"
						class="relative inline-flex items-center px-4 py-2 border border-gray-300 bg-white text-sm font-medium text-gray-700 hover:bg-gray-50">
						1 </a>
					<%
					if (startPage > 2) {
					%>
					<span
						class="relative inline-flex items-center px-4 py-2 border border-gray-300 bg-white text-sm font-medium text-gray-700">
						... </span>
					<%
					}
					%>
					<%
					}
					%>

					<%
					for (int i = startPage; i <= endPage; i++) {
					%>
					<a href="?page=sessions&p=<%=i%>&search=<%=searchTerm%>"
						class="relative inline-flex items-center px-4 py-2 border border-gray-300 bg-white text-sm font-medium
                                  <%=i == currentPage ? "z-10 bg-blue-50 border-blue-500 text-blue-600" : "text-gray-700 hover:bg-gray-50"%>">
						<%=i%>
					</a>
					<%
					}
					%>

					<%
					if (endPage < totalPages) {
					%>
					<%
					if (endPage < totalPages - 1) {
					%>
					<span
						class="relative inline-flex items-center px-4 py-2 border border-gray-300 bg-white text-sm font-medium text-gray-700">
						... </span>
					<%
					}
					%>
					<a href="?page=sessions&p=<%=totalPages%>&search=<%=searchTerm%>"
						class="relative inline-flex items-center px-4 py-2 border border-gray-300 bg-white text-sm font-medium text-gray-700 hover:bg-gray-50">
						<%=totalPages%>
					</a>
					<%
					}
					%>

					<!-- Next page -->
					<%
					if (currentPage < totalPages) {
					%>
					<a
						href="?page=sessions&p=<%=currentPage + 1%>&search=<%=searchTerm%>"
						class="relative inline-flex items-center px-2 py-2 rounded-r-md border border-gray-300 bg-white text-sm font-medium text-gray-500 hover:bg-gray-50">
						<span class="sr-only">Next</span> <i data-lucide="chevron-right"
						class="h-5 w-5"></i>
					</a>
					<%
					}
					%>
				</nav>
			</div>
		</div>
	</div>
	<%
	}
	%>

</div>

<!-- Clear Expired Sessions button -->
<div class="mt-6 flex justify-end">
	<button
		onclick="confirmClearExpiredSessions()"
		class="inline-flex items-center px-4 py-2 bg-yellow-600 text-white rounded-lg hover:bg-yellow-700 transition-colors">
		<i data-lucide="trash-2" class="h-4 w-4 mr-2"></i> Clear Expired
		Sessions
	</button>
</div>

<!-- Confirmation Modal -->
<div id="confirmModal"
	class="hidden fixed inset-0 bg-black bg-opacity-30 backdrop-blur-sm flex items-center justify-center">
	<div class="bg-white rounded-lg shadow-xl p-6 w-full max-w-md mx-4">
		<div class="text-center">
			<div
				class="mx-auto flex items-center justify-center h-12 w-12 rounded-full bg-yellow-100">
				<i data-lucide="alert-triangle" class="h-6 w-6 text-yellow-600"></i>
			</div>
			<h3 class="mt-4 text-lg font-medium text-gray-900" id="modalTitle">Confirmation</h3>
			<p class="mt-2 text-sm text-gray-500" id="modalMessage">Are you
				sure you want to perform this action?</p>
			<div class="mt-4 flex flex-col gap-2">
				<button id="modalConfirmBtn"
					class="w-full inline-flex justify-center items-center px-4 py-2 bg-red-600 text-white text-sm font-medium rounded-md hover:bg-red-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-red-500">
					Confirm</button>
				<button id="modalCancelBtn"
					class="w-full inline-flex justify-center items-center px-4 py-2 bg-gray-100 text-gray-700 text-sm font-medium rounded-md hover:bg-gray-200 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-gray-500">
					Cancel</button>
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
				Error loading sessions:
				<%=e.getMessage()%>
			</p>
		</div>
	</div>
</div>
<%
}
%>

<script>
document.addEventListener('DOMContentLoaded', function() {
    // Initialize Lucide icons
    lucide.createIcons();

    // Modal elements
    const modal = document.getElementById('confirmModal');
    const modalTitle = document.getElementById('modalTitle');
    const modalMessage = document.getElementById('modalMessage');
    const modalConfirmBtn = document.getElementById('modalConfirmBtn');
    const modalCancelBtn = document.getElementById('modalCancelBtn');
    
    // Hide modal function
    function hideModal() {
        modal.classList.add('hidden');
    }

    // Show modal function
    window.showModal = function(title, message, confirmCallback) {
        modalTitle.textContent = title;
        modalMessage.textContent = message;
        modal.classList.remove('hidden');
        
        modalConfirmBtn.onclick = () => {
            confirmCallback();
            hideModal();
        };
        
        modalCancelBtn.onclick = hideModal;
    };

    // Handle outside click
    window.onclick = function(event) {
        if (event.target == modal) {
            hideModal();
        }
    };
});

function confirmTerminateSession(sessionId) {
    showModal(
        'Terminate Session',
        'Are you sure you want to terminate this session?',
        () => {
            window.location.href = '../TerminateSession?action=terminate&sessionId=' + sessionId;
        }
    );
}

function confirmClearExpiredSessions() {
    showModal(
        'Clear Expired Sessions',
        'Are you sure you want to clear all expired sessions? This action cannot be undone.',
        () => {
            window.location.href = '../TerminateSession?action=clearExpired';
        }
    );
}
</script>
