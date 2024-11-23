<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*"%>
<%@ page import="services.Database"%>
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

private String getStatusBadgeClasses(boolean isActive) {
    return isActive 
        ? "bg-green-100 text-green-800" 
        : "bg-red-100 text-red-800";
}
%>

<%
// Initialize parameters
int currentPage = 1;
String searchTerm = "";
int pageSize = 10;

try {
    // Get request parameters
    if (request.getParameter("p") != null) {
        currentPage = Integer.parseInt(request.getParameter("p"));
    }
    if (request.getParameter("search") != null) {
        searchTerm = request.getParameter("search").trim();
    }

    // Fetch sessions data with pagination
    String sql = "SELECT s.*, u.username, u.email, st.status_name " +
                "FROM sessions s " +
                "JOIN users u ON s.user_id = u.user_id " +
                "JOIN status st ON s.status_id = st.status_id " +
                "WHERE u.email LIKE ? OR u.username LIKE ? " +
                "ORDER BY st.status_name ASC " +
                "LIMIT ? OFFSET ?";

    List<Map<String, Object>> sessions = Database.query(
        sql, 
        "%" + searchTerm + "%", 
        "%" + searchTerm + "%", 
        pageSize, 
        (currentPage - 1) * pageSize
    );

    // Get total count for pagination
    Map<String, Object> countResult = Database.queryOne(
        "SELECT COUNT(*) as total FROM sessions s " +
        "JOIN users u ON s.user_id = u.user_id " +
        "WHERE u.email LIKE ? OR u.username LIKE ?",
        "%" + searchTerm + "%", 
        "%" + searchTerm + "%"
    );

    int totalRecords = ((Number) countResult.get("total")).intValue();
    int totalPages = (int) Math.ceil(totalRecords * 1.0 / pageSize);

    // Get dashboard stats
    Map<String, Object> stats = Database.queryOne(
        "SELECT " +
        "COUNT(*) as total_sessions, " +
        "SUM(CASE WHEN status_id = 1 THEN 1 ELSE 0 END) as active_sessions, " +
        "COUNT(DISTINCT user_id) as unique_users " +
        "FROM sessions"
    );

    // Get messages
    request.setAttribute("message", request.getParameter("message"));
	request.setAttribute("error", request.getParameter("error"));
%>

<!-- Messages Section -->
<jsp:include page="../components/messages.jsp" />

<!-- Stats Cards -->
<div class="grid grid-cols-1 md:grid-cols-3 gap-6 mb-6">
    <!-- Total Sessions Card -->
    <div class="bg-white rounded-lg shadow p-6">
        <div class="flex items-center justify-between">
            <h3 class="text-lg font-medium text-gray-700">Total Sessions</h3>
            <i data-lucide="users" class="h-6 w-6 text-gray-400"></i>
        </div>
        <p class="text-3xl font-bold text-gray-900 mt-2"><%=stats.get("total_sessions")%></p>
    </div>

    <!-- Active Sessions Card -->
    <div class="bg-white rounded-lg shadow p-6">
        <div class="flex items-center justify-between">
            <h3 class="text-lg font-medium text-gray-700">Active Sessions</h3>
            <i data-lucide="activity" class="h-6 w-6 text-green-400"></i>
        </div>
        <p class="text-3xl font-bold text-green-600 mt-2"><%=stats.get("active_sessions")%></p>
    </div>

    <!-- Unique Users Card -->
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
            <span class="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
                <i data-lucide="search" class="h-5 w-5 text-gray-400"></i>
            </span>
            <input type="hidden" name="page" value="sessions">
            <input type="text" 
                   name="search" 
                   value="<%=searchTerm%>"
                   class="block w-full pl-10 pr-12 py-2 rounded-lg border border-gray-300 focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent"
                   placeholder="Search by email or username...">
        </div>
        <button type="submit"
                class="bg-blue-600 text-white px-6 py-2 rounded-lg hover:bg-blue-700 transition-colors flex items-center gap-2">
            <i data-lucide="filter" class="h-4 w-4"></i>
            <span>Search</span>
        </button>
    </form>
</div>

<!-- Sessions Table -->
<div class="bg-white rounded-lg shadow overflow-hidden">
    <div class="overflow-x-auto">
        <table class="min-w-full">
            <thead class="bg-gray-50 border-b border-gray-200">
                <tr>
                    <th class="px-6 py-3 text-left">
                        <div class="flex items-center gap-2 text-xs font-medium text-gray-500 uppercase tracking-wider">
                            <i data-lucide="clock" class="h-4 w-4"></i> Time
                        </div>
                    </th>
                    <th class="px-6 py-3 text-left">
                        <div class="flex items-center gap-2 text-xs font-medium text-gray-500 uppercase tracking-wider">
                            <i data-lucide="user" class="h-4 w-4"></i> User
                        </div>
                    </th>
                    <th class="px-6 py-3 text-left">
                        <div class="flex items-center gap-2 text-xs font-medium text-gray-500 uppercase tracking-wider">
                            <i data-lucide="mail" class="h-4 w-4"></i> Email
                        </div>
                    </th>
                    <th class="px-6 py-3 text-left">
                        <div class="flex items-center gap-2 text-xs font-medium text-gray-500 uppercase tracking-wider">
                            <i data-lucide="activity" class="h-4 w-4"></i> Status
                        </div>
                    </th>
                    <th class="px-6 py-3 text-left">
                        <div class="flex items-center gap-2 text-xs font-medium text-gray-500 uppercase tracking-wider">
                            <i data-lucide="settings" class="h-4 w-4"></i> Actions
                        </div>
                    </th>
                </tr>
            </thead>
            <tbody class="divide-y divide-gray-200">
                <% if (sessions.isEmpty()) { %>
                    <tr>
                        <td colspan="5" class="px-6 py-4 text-center text-gray-500">
                            No sessions found 
                            <% if (!searchTerm.isEmpty()) { %>
                                for search term "<%=searchTerm%>"
                            <% } %>
                        </td>
                    </tr>
                <% } else { %>
                    <% for (Map<String, Object> sess : sessions) {
                        String statusName = (String) sess.get("status_name");
                        boolean isActive = "active".equalsIgnoreCase(statusName);
                        String username = (String) sess.get("username");
                        String userInitials = username != null && !username.isEmpty() 
                            ? username.substring(0, Math.min(2, username.length())).toUpperCase() 
                            : "";
                    %>
                        <tr class="hover:bg-gray-50">
                            <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-600">
                                <%=formatDateTime(sess.get("updated_at"))%>
                            </td>
                            <td class="px-6 py-4 whitespace-nowrap">
                                <div class="flex items-center">
                                    <div class="h-8 w-8 rounded-full bg-gray-100 flex items-center justify-center">
                                        <span class="text-sm font-medium text-gray-600"><%=userInitials%></span>
                                    </div>
                                    <span class="ml-3 text-sm text-gray-900"><%=username%></span>
                                </div>
                            </td>
                            <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-600">
                                <%=sess.get("email")%>
                            </td>
                            <td class="px-6 py-4 whitespace-nowrap">
                                <span class="inline-flex px-2.5 py-0.5 rounded-full text-xs font-medium <%=getStatusBadgeClasses(isActive)%>">
                                    <%=statusName%>
                                </span>
                            </td>
                            <td class="px-6 py-4 whitespace-nowrap">
                                <% if (isActive) { %>
                                    <button onclick="confirmTerminateSession(<%=sess.get("session_id")%>)"
                                            class="inline-flex items-center px-3 py-1 bg-red-50 text-red-700 rounded-full hover:bg-red-100 transition-colors text-sm">
                                        <i data-lucide="power" class="h-4 w-4 mr-1.5"></i>
                                        Terminate
                                    </button>
                                <% } %>
                            </td>
                        </tr>
                    <% } %>
                <% } %>
            </tbody>
        </table>
    </div>

    <!-- Pagination -->
    <% if (totalPages > 1) { %>
        <jsp:include page="../components/pagination.jsp">
            <jsp:param name="currentPage" value="<%=currentPage%>"/>
            <jsp:param name="totalPages" value="<%=totalPages%>"/>
            <jsp:param name="totalRecords" value="<%=totalRecords%>"/>
            <jsp:param name="pageSize" value="<%=pageSize%>"/>
            <jsp:param name="searchTerm" value="<%=searchTerm%>"/>
        </jsp:include>
    <% } %>
</div>

<!-- Clear Expired Sessions Button -->
<div class="mt-6 flex justify-end">
    <button onclick="confirmClearExpiredSessions()"
            class="inline-flex items-center px-4 py-2 bg-yellow-600 text-white rounded-lg hover:bg-yellow-700 transition-colors">
        <i data-lucide="trash-2" class="h-4 w-4 mr-2"></i>
        Clear Expired Sessions
    </button>
</div>

<!-- Confirmation Modal -->
<jsp:include page="../components/confirmModal.jsp" />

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

    // Handle outside click
    window.onclick = function(event) {
        if (event.target === modal) {
            modal.classList.add('hidden');
        }
    };
});

// Session management functions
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

<% } catch (Exception e) {
    e.printStackTrace();
%>
    <div class="bg-red-100 border-l-4 border-red-500 p-4">
        <div class="flex">
            <div class="flex-shrink-0">
                <i data-lucide="alert-circle" class="h-5 w-5 text-red-500"></i>
            </div>
            <div class="ml-3">
                <p class="text-sm text-red-700">
                    Error loading sessions: <%=e.getMessage()%>
                </p>
            </div>
        </div>
    </div>
<% } %>