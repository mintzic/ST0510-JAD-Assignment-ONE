<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%
Map<String, Object> stats = (Map<String, Object>)request.getAttribute("stats");
List<Map<String, Object>> sessions = (List<Map<String, Object>>)request.getAttribute("sessions");
String searchTerm = (String)request.getAttribute("searchTerm");
int currentPage = (Integer)request.getAttribute("currentPage");
int totalPages = (Integer)request.getAttribute("totalPages");
int totalRecords = (Integer)request.getAttribute("totalRecords");
SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
%>

<div class="space-y-6">
    <!-- Header Section -->
    <div class="flex justify-between items-center mb-6">
        <h1 class="text-2xl font-semibold text-gray-800">Session Management</h1>
        <div class="flex space-x-3">
            <form id="searchForm" class="flex space-x-3" onsubmit="handleSearch(event)">
                <input type="text" name="search" value="<%=searchTerm != null ? searchTerm : ""%>"
                    placeholder="Search sessions..."
                    class="px-4 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500">
                <button type="submit"
                    class="px-4 py-2 bg-blue-600 text-white rounded-lg hover:bg-blue-700 transition-colors">
                    Search
                </button>
            </form>
            <button onclick="handleCleanup()"
                class="px-4 py-2 bg-yellow-600 text-white rounded-lg hover:bg-yellow-700 transition-colors">
                Cleanup Old Sessions
            </button>
        </div>
    </div>

    <!-- Stats Cards -->
    <div class="grid grid-cols-1 md:grid-cols-3 gap-6 mb-6">
        <div class="bg-white rounded-lg shadow p-6">
            <h3 class="text-lg font-medium text-gray-700">Total Sessions</h3>
            <p class="text-3xl font-bold text-gray-900 mt-2">${stats.total_sessions}</p>
        </div>
        <div class="bg-white rounded-lg shadow p-6">
            <h3 class="text-lg font-medium text-gray-700">Active Sessions</h3>
            <p class="text-3xl font-bold text-green-600 mt-2">${stats.active_sessions}</p>
        </div>
        <div class="bg-white rounded-lg shadow p-6">
            <h3 class="text-lg font-medium text-gray-700">Unique Users</h3>
            <p class="text-3xl font-bold text-blue-600 mt-2">${stats.unique_users}</p>
        </div>
    </div>

    <!-- Sessions Table -->
    <div class="bg-white rounded-lg shadow overflow-hidden">
        <div class="overflow-x-auto">
            <table class="min-w-full divide-y divide-gray-200">
                <thead class="bg-gray-50">
                    <tr>
                        <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                            Session ID</th>
                        <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                            User</th>
                        <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                            Created At</th>
                        <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                            Status</th>
                        <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                            Actions</th>
                    </tr>
                </thead>
                <tbody class="bg-white divide-y divide-gray-200">
                    <% if (sessions != null) { 
                        for (Map<String, Object> session : sessions) { %>
                        <tr>
                            <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-900">
                                <%= session.get("session_name") %>
                            </td>
                            <td class="px-6 py-4 whitespace-nowrap">
                                <div class="flex items-center">
                                    <div class="h-8 w-8 rounded-full bg-gray-200 flex items-center justify-center">
                                        <span class="text-sm font-medium text-gray-600">
                                            <%= ((String)session.get("username")).substring(0, 2).toUpperCase() %>
                                        </span>
                                    </div>
                                    <div class="ml-4">
                                        <div class="text-sm font-medium text-gray-900"><%= session.get("username") %></div>
                                        <div class="text-sm text-gray-500"><%= session.get("email") %></div>
                                    </div>
                                </div>
                            </td>
                            <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500">
                                <%= dateFormat.format(session.get("created_at")) %>
                            </td>
                            <td class="px-6 py-4 whitespace-nowrap">
                                <span class="px-2 inline-flex text-xs leading-5 font-semibold rounded-full 
                                    <%= "active".equals(session.get("status_name")) ? 
                                        "bg-green-100 text-green-800" : "bg-red-100 text-red-800" %>">
                                    <%= session.get("status_name") %>
                                </span>
                            </td>
                            <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500">
                                <% if ("active".equals(session.get("status_name"))) { %>
                                    <button onclick="handleTerminate(<%= session.get("session_id") %>)"
                                        class="text-red-600 hover:text-red-900">
                                        Terminate
                                    </button>
                                <% } %>
                            </td>
                        </tr>
                    <% } 
                    } %>
                </tbody>
            </table>
        </div>

        <!-- Pagination -->
        <div class="bg-white px-4 py-3 flex items-center justify-between border-t border-gray-200 sm:px-6">
            <div class="flex-1 flex justify-between sm:hidden">
                <button onclick="handlePageChange(<%= currentPage - 1 %>)"
                    <%= currentPage == 1 ? "disabled" : "" %>
                    class="relative inline-flex items-center px-4 py-2 border border-gray-300 text-sm font-medium rounded-md text-gray-700 bg-white hover:bg-gray-50 
                        <%= currentPage == 1 ? "opacity-50 cursor-not-allowed" : "" %>">
                    Previous
                </button>
                <button onclick="handlePageChange(<%= currentPage + 1 %>)"
                    <%= currentPage == totalPages ? "disabled" : "" %>
                    class="ml-3 relative inline-flex items-center px-4 py-2 border border-gray-300 text-sm font-medium rounded-md text-gray-700 bg-white hover:bg-gray-50
                        <%= currentPage == totalPages ? "opacity-50 cursor-not-allowed" : "" %>">
                    Next
                </button>
            </div>
            <div class="hidden sm:flex-1 sm:flex sm:items-center sm:justify-between">
                <div>
                    <p class="text-sm text-gray-700">
                        Showing page <span class="font-medium"><%= currentPage %></span> of
                        <span class="font-medium"><%= totalPages %></span> pages
                        (Total records: <%= totalRecords %>)
                    </p>
                </div>
            </div>
        </div>
    </div>
</div>

<script>
    function handleSearch(event) {
        event.preventDefault();
        const searchTerm = event.target.search.value.trim();
        loadContent('${pageContext.request.contextPath}/admin-dashboard/sessions?search=' + encodeURIComponent(searchTerm));
    }

    function handleTerminate(sessionId) {
        if (!confirm('Are you sure you want to terminate this session?')) {
            return;
        }

        fetch('${pageContext.request.contextPath}/admin-dashboard/sessions', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/x-www-form-urlencoded',
            },
            body: `action=terminate&sessionId=${sessionId}`
        })
        .then(response => response.json())
        .then(result => {
            if (result.success) {
                loadContent(window.location.href);
            } else {
                alert(result.message || 'Failed to terminate session');
            }
        })
        .catch(error => {
            console.error('Error:', error);
            alert('An error occurred while terminating the session');
        });
    }

    function handleCleanup() {
        if (!confirm('Are you sure you want to clean up old sessions?')) {
            return;
        }

        fetch('${pageContext.request.contextPath}/admin-dashboard/sessions', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/x-www-form-urlencoded',
            },
            body: 'action=cleanup&hours=24'
        })
        .then(response => response.json())
        .then(result => {
            if (result.success) {
                loadContent(window.location.href);
            } else {
                alert(result.message || 'Failed to clean up sessions');
            }
        })
        .catch(error => {
            console.error('Error:', error);
            alert('An error occurred while cleaning up sessions');
        });
    }

    function handlePageChange(page) {
        if (page < 1 || page > <%= totalPages %>) return;
        
        const searchParam = '<%= searchTerm != null ? "&search=" + searchTerm : "" %>';
        loadContent('${pageContext.request.contextPath}/admin-dashboard/sessions?page=' + page + searchParam);
    }
</script>