<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%
List<Map<String, Object>> members = (List<Map<String, Object>>)request.getAttribute("members");
String searchTerm = (String)request.getAttribute("searchTerm");
int currentPage = (Integer)request.getAttribute("currentPage");
int totalPages = (Integer)request.getAttribute("totalPages");
int totalRecords = (Integer)request.getAttribute("totalRecords");
SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd");
%>

<div class="space-y-6">
    <!-- Header Section -->
    <div class="flex justify-between items-center mb-6">
        <h1 class="text-2xl font-semibold text-gray-800">Member Management</h1>
        <div class="flex space-x-3">
            <form id="searchForm" class="flex space-x-3" onsubmit="handleSearch(event)">
                <input type="text" name="search" value="<%=searchTerm != null ? searchTerm : ""%>"
                    placeholder="Search members..."
                    class="px-4 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500">
                <button type="submit"
                    class="px-4 py-2 bg-blue-600 text-white rounded-lg hover:bg-blue-700 transition-colors">
                    Search
                </button>
            </form>
            <button onclick="showAddMemberModal()"
                class="px-4 py-2 bg-green-600 text-white rounded-lg hover:bg-green-700 transition-colors flex items-center">
                <i data-lucide="plus" class="w-4 h-4 mr-2"></i>
                Add Member
            </button>
        </div>
    </div>

    <!-- Members Table -->
    <div class="bg-white rounded-lg shadow overflow-hidden">
        <div class="overflow-x-auto">
            <table class="min-w-full divide-y divide-gray-200">
                <thead class="bg-gray-50">
                    <tr>
                        <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                            Name</th>
                        <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                            Email</th>
                        <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                            Status</th>
                        <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                            Joined Date</th>
                        <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                            Actions</th>
                    </tr>
                </thead>
                <tbody class="bg-white divide-y divide-gray-200">
                    <% if (members != null) {
                        for (Map<String, Object> member : members) { %>
                        <tr>
                            <td class="px-6 py-4 whitespace-nowrap">
                                <div class="flex items-center">
                                    <div class="h-8 w-8 rounded-full bg-gray-200 flex items-center justify-center">
                                        <span class="text-sm font-medium text-gray-600">
                                            <%= ((String)member.get("username")).substring(0, 2).toUpperCase() %>
                                        </span>
                                    </div>
                                    <div class="ml-4">
                                        <div class="text-sm font-medium text-gray-900">
                                            <%= member.get("username") %>
                                        </div>
                                    </div>
                                </div>
                            </td>
                            <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500">
                                <%= member.get("email") %>
                            </td>
                            <td class="px-6 py-4 whitespace-nowrap">
                                <span class="px-2 inline-flex text-xs leading-5 font-semibold rounded-full 
                                    <%= "active".equals(member.get("status_name")) ? 
                                        "bg-green-100 text-green-800" : "bg-red-100 text-red-800" %>">
                                    <%= member.get("status_name") %>
                                </span>
                            </td>
                            <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500">
                                <%= dateFormat.format(member.get("created_at")) %>
                            </td>
                            <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500 space-x-2">
                                <button onclick="showEditMemberModal(<%= member.get("user_id") %>)"
                                    class="text-blue-600 hover:text-blue-900">
                                    <i data-lucide="edit" class="w-4 h-4"></i>
                                </button>
                                <button onclick="handleDeleteMember(<%= member.get("user_id") %>)"
                                    class="text-red-600 hover:text-red-900">
                                    <i data-lucide="trash-2" class="w-4 h-4"></i>
                                </button>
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

<!-- Member Modal -->
<div id="memberModal" 
    class="hidden fixed inset-0 bg-gray-600 bg-opacity-50 overflow-y-auto h-full w-full z-50">
    <div class="relative top-20 mx-auto p-5 border w-96 shadow-lg rounded-md bg-white">
        <div class="flex justify-between items-center mb-4">
            <h3 class="text-lg font-medium text-gray-900" id="modalTitle">Add New Member</h3>
            <button onclick="closeMemberModal()" class="text-gray-400 hover:text-gray-500">
                <i data-lucide="x" class="w-6 h-6"></i>
            </button>
        </div>
        <form id="memberForm" onsubmit="handleMemberSubmit(event)">
            <input type="hidden" id="memberId" name="memberId">
            <div class="space-y-4">
                <div>
                    <label for="username" class="block text-sm font-medium text-gray-700">Username</label>
                    <input type="text" id="username" name="username" required
                        class="mt-1 block w-full rounded-md border-gray-300 shadow-sm focus:border-blue-500 focus:ring-blue-500">
                </div>
                <div>
                    <label for="email" class="block text-sm font-medium text-gray-700">Email</label>
                    <input type="email" id="email" name="email" required
                        class="mt-1 block w-full rounded-md border-gray-300 shadow-sm focus:border-blue-500 focus:ring-blue-500">
                </div>
                <div>
                    <label for="password" class="block text-sm font-medium text-gray-700">Password</label>
                    <input type="password" id="password" name="password"
                        class="mt-1 block w-full rounded-md border-gray-300 shadow-sm focus:border-blue-500 focus:ring-blue-500">
                    <p class="mt-1 text-sm text-gray-500" id="passwordHint">
                        Leave blank to keep existing password when editing
                    </p>
                </div>
            </div>
            <div class="mt-6 flex justify-end space-x-3">
                <button type="button" onclick="closeMemberModal()"
                    class="px-4 py-2 border border-gray-300 rounded-md text-sm font-medium text-gray-700 hover:bg-gray-50">
                    Cancel
                </button>
                <button type="submit"
                    class="px-4 py-2 border border-transparent rounded-md shadow-sm text-sm font-medium text-white bg-blue-600 hover:bg-blue-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-blue-500">
                    Save
                </button>
            </div>
        </form>
    </div>
</div>

<script>
    // Initialize Lucide icons
    lucide.createIcons();

    function showAddMemberModal() {
        document.getElementById('modalTitle').textContent = 'Add New Member';
        document.getElementById('memberForm').reset();
        document.getElementById('memberId').value = '';
        document.getElementById('passwordHint').style.display = 'none';
        document.getElementById('memberModal').classList.remove('hidden');
    }

    function showEditMemberModal(memberId) {
        document.getElementById('modalTitle').textContent = 'Edit Member';
        document.getElementById('memberId').value = memberId;
        document.getElementById('passwordHint').style.display = 'block';
        
        // Fetch member data and populate form
        fetch('${pageContext.request.contextPath}/admin-dashboard/members?action=get&id=' + memberId)
            .then(response => response.json())
            .then(data => {
                document.getElementById('username').value = data.username;
                document.getElementById('email').value = data.email;
                document.getElementById('memberModal').classList.remove('hidden');
            });
    }

    function closeMemberModal() {
        document.getElementById('memberModal').classList.add('hidden');
    }

    function handleSearch(event) {
        event.preventDefault();
        const searchTerm = event.target.search.value.trim();
        loadContent('${pageContext.request.contextPath}/admin-dashboard/members?search=' + encodeURIComponent(searchTerm));
    }

    function handlePageChange(page) {
        if (page < 1 || page > <%= totalPages %>) return;
        
        const searchParam = '<%= searchTerm != null ? "&search=" + searchTerm : "" %>';
        loadContent('${pageContext.request.contextPath}/admin-dashboard/members?page=' + page + searchParam);
    }

    function handleMemberSubmit(event) {
        event.preventDefault();
        const formData = new FormData(event.target);
        const memberId = formData.get('memberId');
        const action = memberId ? 'edit' : 'add';

        fetch('${pageContext.request.contextPath}/admin-dashboard/members', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/x-www-form-urlencoded',
            },
            body: new URLSearchParams(formData)
        })
        .then(response => response.json())
        .then(result => {
            if (result.success) {
                closeMemberModal();
                loadContent(window.location.href);
            } else {
                alert(result.message || 'Operation failed');
            }
        })
        .catch(error => {
            console.error('Error:', error);
            alert('An error occurred');
        });
    }

    function handleDeleteMember(memberId) {
        if (!confirm('Are you sure you want to delete this member?')) {
            return;
        }

        fetch('${pageContext.request.contextPath}/admin-dashboard/members', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/x-www-form-urlencoded',
            },
            body: `action=delete&memberId=${memberId}`
        })
        .then(response => response.json())
        .then(result => {
            if (result.success) {
                loadContent(window.location.href);
            } else {
                alert(result.message || 'Failed to delete member');
            }
        })
        .catch(error => {
            console.error('Error:', error);
            alert('An error occurred');
        });
    }

    // Close modal when clicking outside
    document.getElementById('memberModal').addEventListener('click', function(e) {
        if (e.target === this) {
            closeMemberModal();
        }
    });
</script>