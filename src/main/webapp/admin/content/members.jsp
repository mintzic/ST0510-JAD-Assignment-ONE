<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page import="java.util.*"%>
<%@ page import="java.sql.Timestamp"%>
<%@ page import="services.Database"%>
<%@ page import="java.text.SimpleDateFormat"%>
<%@ page import="java.time.format.DateTimeFormatter"%>
<%@ page import="java.time.LocalDateTime"%>

<%!
private String formatDateTime(Object dateTime) {
    if (dateTime == null) return "";
    
    if (dateTime instanceof LocalDateTime) {
        LocalDateTime localDateTime = (LocalDateTime) dateTime;
        return localDateTime.format(DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss"));
    }
    return dateTime.toString();
}
%>

<%
// Get pagination parameters
int currentPage = 1;
String searchTerm = "";
String statusFilter = "";
String sortBy = "created_at";
String sortOrder = "DESC";
int pageSize = 10;

try {
	if (request.getParameter("p") != null) {
		currentPage = Integer.parseInt(request.getParameter("p"));
	}
	if (request.getParameter("search") != null) {
		searchTerm = request.getParameter("search").trim();
	}
	if (request.getParameter("status") != null) {
		statusFilter = request.getParameter("status");
	}
	if (request.getParameter("sort") != null) {
		sortBy = request.getParameter("sort");
	}
	if (request.getParameter("order") != null) {
		sortOrder = request.getParameter("order").toUpperCase();
	}

	// Build the SQL query with filters and sorting
	StringBuilder sqlBuilder = new StringBuilder();
	sqlBuilder.append("SELECT u.*, s.status_name FROM users u ").append("JOIN status s ON u.status_id = s.status_id ")
	.append("WHERE (u.email LIKE ? OR u.username LIKE ?) ");

	if (!statusFilter.isEmpty()) {
		sqlBuilder.append("AND s.status_name = ? ");
	}

	sqlBuilder.append("ORDER BY u.").append(sortBy).append(" ").append(sortOrder).append(" LIMIT ? OFFSET ?");

	// Create parameter list
	List<Object> params = new ArrayList<>();
	params.add("%" + searchTerm + "%");
	params.add("%" + searchTerm + "%");
	if (!statusFilter.isEmpty()) {
		params.add(statusFilter);
	}
	params.add(pageSize);
	params.add((currentPage - 1) * pageSize);

	// Execute query
	List<Map<String, Object>> members = Database.query(sqlBuilder.toString(), params.toArray());

	// Get total count for pagination
	StringBuilder countSql = new StringBuilder();
	countSql.append("SELECT COUNT(*) as total FROM users u ").append("JOIN status s ON u.status_id = s.status_id ")
	.append("WHERE (u.email LIKE ? OR u.username LIKE ?) ");

	if (!statusFilter.isEmpty()) {
		countSql.append("AND s.status_name = ?");
	}

	params = new ArrayList<>();
	params.add("%" + searchTerm + "%");
	params.add("%" + searchTerm + "%");
	if (!statusFilter.isEmpty()) {
		params.add(statusFilter);
	}

	Map<String, Object> countResult = Database.queryOne(countSql.toString(), params.toArray());

	int totalRecords = ((Number) countResult.get("total")).intValue();
	int totalPages = (int) Math.ceil(totalRecords * 1.0 / pageSize);

	// Get status list for filter
	List<Map<String, Object>> statusList = Database
	.query("SELECT st.* FROM status st JOIN users u ON u.status_id = st.status_id " + 
			"JOIN user_roles_permissions urp ON urp.user_id = u.user_id " +
			"JOIN roles r ON r.role_id = urp.role_id " +
			"WHERE role_name = 'Customer' ORDER BY status_id");
			
	String message = request.getParameter("message");
	String error = request.getParameter("error");
%>

<!-- Messages -->
<%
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
%>

<!-- Search and Filter Section -->
<div class="bg-white p-4 rounded-lg shadow mb-6">
	<form method="GET" action="" class="space-y-4">
		<input type="hidden" name="page" value="members">
		<div class="flex gap-4">
			<div class="flex-1 relative">
				<span
					class="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
					<i data-lucide="search" class="h-5 w-5 text-gray-400"></i>
				</span> <input type="text" name="search" value="<%=searchTerm%>"
					class="block w-full pl-10 pr-12 py-2 rounded-lg border border-gray-300 focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent"
					placeholder="Search by email or username...">
			</div>
			<select name="status"
				class="rounded-lg border border-gray-300 focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent">
				<option value="">All Status</option>
				<%
				for (Map<String, Object> status : statusList) {
				%>
				<option value="<%=status.get("status_name")%>"
					<%=status.get("status_name").equals(statusFilter) ? "selected" : ""%>>
					<%=status.get("status_name")%>
				</option>
				<%
				}
				%>
			</select>
			<button type="submit"
				class="bg-blue-600 text-white px-6 py-2 rounded-lg hover:bg-blue-700 transition-colors flex items-center gap-2">
				<i data-lucide="filter" class="h-4 w-4"></i> <span>Search</span>
			</button>
		</div>
	</form>
</div>

<!-- Members Table -->
<div class="bg-white rounded-lg shadow overflow-hidden">
	<div class="overflow-x-auto">
		<table class="min-w-full">
			<thead class="bg-gray-50 border-b border-gray-200">
				<tr>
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
							<i data-lucide="calendar" class="h-4 w-4"></i> Joined Date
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
				if (members.isEmpty()) {
				%>
				<tr>
					<td colspan="5" class="px-6 py-4 text-center text-gray-500">
						No members found <%
					if (!searchTerm.isEmpty() || !statusFilter.isEmpty()) {
					%>
						with the current filters <%
					}
					%>
					</td>
				</tr>
				<%
				} else {
				for (Map<String, Object> member : members) {
					String statusName = (String) member.get("status_name");
					boolean isActive = "active".equalsIgnoreCase(statusName);
				%>
				<tr class="hover:bg-gray-50">
					<td class="px-6 py-4 whitespace-nowrap">
						<div class="flex items-center">
							<div
								class="h-8 w-8 rounded-full bg-gray-100 flex items-center justify-center">
								<span class="text-sm font-medium text-gray-600"> <%
 String username = (String) member.get("username");
 if (username != null && !username.isEmpty()) {
 	out.print(username.substring(0, Math.min(2, username.length())).toUpperCase());
 }
 %>
								</span>
							</div>
							<span class="ml-3 text-sm text-gray-900"><%=member.get("username")%></span>
						</div>
					</td>
					<td class="px-6 py-4 whitespace-nowrap text-sm text-gray-600">
						<%=member.get("email")%>
					</td>
					<td class="px-6 py-4 whitespace-nowrap text-sm text-gray-600">
						<%=formatDateTime(member.get("created_at"))%>
					</td>
					<td class="px-6 py-4 whitespace-nowrap"><span
						class="inline-flex px-2.5 py-0.5 rounded-full text-xs font-medium
                                <%=isActive ? "bg-green-100 text-green-800" : "bg-red-100 text-red-800"%>">
							<%=statusName%>
					</span></td>
					<td class="px-6 py-4 whitespace-nowrap">
						<div class="flex items-center gap-2">
							<button onclick="showEditModal(<%=member.get("user_id")%>)"
								class="inline-flex items-center p-1 text-blue-600 hover:text-blue-800 rounded-lg"
								title="Edit">
								<i data-lucide="edit" class="h-4 w-4"></i>
							</button>
							<%
							if (isActive) {
							%>
							<button onclick="confirmBanMember(<%=member.get("user_id")%>)"
								class="inline-flex items-center p-1 text-yellow-600 hover:text-yellow-800 rounded-lg"
								title="Ban">
								<i data-lucide="ban" class="h-4 w-4"></i>
							</button>
							<%
							}
							%>
							<button onclick="confirmDeleteMember(<%=member.get("user_id")%>)"
								class="inline-flex items-center p-1 text-red-600 hover:text-red-800 rounded-lg"
								title="Delete">
								<i data-lucide="trash-2" class="h-4 w-4"></i>
							</button>
						</div>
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
		<!-- Your pagination code from sessions.jsp -->
	</div>
	<%
	}
	%>
</div>

<!-- Edit Member Modal -->
<div id="editModal" class="<%=request.getParameter("action") != null && 
    request.getParameter("action").equals("edit") ? "" : "hidden"%> fixed inset-0 bg-black bg-opacity-30 backdrop-blur-sm flex items-center justify-center">
    <div class="bg-white rounded-lg shadow-xl p-6 w-full max-w-md mx-4">
        <h3 class="text-lg font-medium text-gray-900 mb-4">Edit Member</h3>
        <%
        Map<String, Object> editMember = (Map<String, Object>)request.getAttribute("editMember");
        if (editMember != null) {
        %>
        <form id="editForm" method="POST" 
            action="${pageContext.request.contextPath}/MemberServlet" class="space-y-4">
            <input type="hidden" name="action" value="update">
            <input type="hidden" name="userId" value="<%=editMember.get("user_id")%>">

            <div>
                <label class="block text-sm font-medium text-gray-700">Username</label>
                <input type="text" name="username" 
                    value="<%=editMember.get("username")%>"
                    class="mt-1 block w-full rounded-md border border-gray-300 px-3 py-2 focus:border-blue-500 focus:ring-blue-500">
            </div>

            <div>
                <label class="block text-sm font-medium text-gray-700">Email</label>
                <input type="email" name="email" 
                    value="<%=editMember.get("email")%>"
                    class="mt-1 block w-full rounded-md border border-gray-300 px-3 py-2 focus:border-blue-500 focus:ring-blue-500">
            </div>

            <div>
                <label class="block text-sm font-medium text-gray-700">Status</label>
                <select name="status"
                    class="mt-1 block w-full rounded-md border border-gray-300 px-3 py-2 focus:border-blue-500 focus:ring-blue-500">
                    <% for (Map<String, Object> status : statusList) { %>
                    <option value="<%=status.get("status_name")%>" 
                        <%=status.get("status_name").equals(editMember.get("status_name")) ? "selected" : ""%>>
                        <%=status.get("status_name")%>
                    </option>
                    <% } %>
                </select>
            </div>

            <div class="mt-5 flex justify-end gap-2">
                <button type="submit"
                    class="inline-flex justify-center items-center px-4 py-2 bg-blue-600 text-white text-sm font-medium rounded-md hover:bg-blue-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-blue-500">
                    Update
                </button>
                <a href="${pageContext.request.contextPath}/admin/dashboard.jsp?page=members"
                    class="inline-flex justify-center items-center px-4 py-2 bg-gray-100 text-gray-700 text-sm font-medium rounded-md hover:bg-gray-200 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-gray-500">
                    Cancel
                </a>
            </div>
        </form>
        <% } %>
    </div>
</div>

<!-- Confirmation Modal -->
<jsp:include page="../components/confirmModal.jsp" />

<script>
document.addEventListener('DOMContentLoaded', function() {
	let pageContext = '<%=request.getContextPath()%>';
	
    // Initialize Lucide icons
    lucide.createIcons();
    
    // Show edit modal function
    window.showEditModal = function(userId) {
        window.location.href = '../MemberServlet?action=get&userId=' + userId;
    }
    
 	// Modal elements
    const modal = document.getElementById('confirmModal');
    const modalTitle = document.getElementById('modalTitle');
    const modalMessage = document.getElementById('modalMessage');
    const modalConfirmBtn = document.getElementById('modalConfirmBtn');
    const modalCancelBtn = document.getElementById('modalCancelBtn');
    
    // Modal functions
    window.showModal = function(title, message, confirmCallback) {
        modalTitle.textContent = title;
        modalMessage.textContent = message;
        modal.classList.remove('hidden');
        
        modalConfirmBtn.onclick = () => {
            confirmCallback();
            modal.classList.add('hidden');
        };
        
        modalCancelBtn.onclick = () => modal.classList.add('hidden');
    };

    // Handle clicking outside modals to close them
    window.onclick = function(event) {
        if (event.target.classList.contains('fixed')) {
            window.location.href = pageContext + '/admin/dashboard.jsp?page=members';
        }
    }
});

// Member action functions remain the same
function confirmBanMember(userId) {
    showModal(
        'Ban Member',
        'Are you sure you want to ban this member?',
        () => {
            window.location.href = '../MemberServlet?action=ban&userId=' + userId;
        }
    );
}

function confirmDeleteMember(userId) {
    showModal(
        'Delete Member',
        'Are you sure you want to delete this member? This action cannot be undone.',
        () => {
            window.location.href = '../MemberServlet?action=delete&userId=' + userId;
        }
    );
}
</script>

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
				Error loading members:
				<%=e.getMessage()%>
			</p>
		</div>
	</div>
</div>
<%
}
%>