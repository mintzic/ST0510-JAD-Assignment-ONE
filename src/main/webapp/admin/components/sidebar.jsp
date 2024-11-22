<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%
String activePage = (String) request.getAttribute("activePage");
if (activePage == null)
	activePage = "dashboard";

// Check if submenu should be expanded
boolean expandUserMenu = activePage.equals("members");
boolean expandProductMenu = activePage.equals("services") || activePage.equals("categories");
boolean expandOrderMenu = activePage.equals("pending") || activePage.equals("processing")
		|| activePage.equals("completed");
%>

<nav
	class="bg-gray-800 text-white w-64 absolute inset-y-0 left-0 transform -translate-x-full md:relative md:translate-x-0 transition duration-200 ease-in-out flex flex-col h-90">
	<!-- Logo -->
	<div class="px-6 py-7">
		<div class="flex items-center space-x-2">
			<i data-lucide="layout-dashboard" class="w-8 h-8"></i> <span
				class="text-2xl font-bold">Console</span>
		</div>
	</div>

	<!-- Navigation -->
	<div class="flex-grow overflow-y-auto px-2"
		style="scrollbar-width: thin;">
		<div class="space-y-2">
			<!-- Dashboard -->
			<a href="#"
				onclick="loadContent('${pageContext.request.contextPath}/admin-dashboard/home'); return false;"
				class="flex items-center space-x-2 py-2.5 px-4 rounded transition duration-200 <%=activePage.equals("dashboard") ? "bg-gray-700" : "hover:bg-gray-700"%>">
				<i data-lucide="layout-dashboard" class="w-5 h-5"></i> <span>Dashboard</span>
			</a>

			<!-- Users Section -->
			<div class="space-y-1">
				<button onclick="toggleUserMenu()"
					class="w-full flex items-center justify-between py-2.5 px-4 rounded transition duration-200 <%=expandUserMenu ? "bg-gray-700" : "hover:bg-gray-700"%>">
					<div class="flex items-center space-x-2">
						<i data-lucide="users" class="w-5 h-5"></i> <span>Users</span>
					</div>
					<i data-lucide="chevron-down" id="userMenuIcon"
						class="w-4 h-4 transform transition-transform duration-200 <%=expandUserMenu ? "rotate-180" : ""%>"></i>
				</button>
				<div id="userSubmenu"
					class="<%=expandUserMenu ? "" : "hidden"%> pl-4 space-y-1">
					<a href="#"
						onclick="loadContent('${pageContext.request.contextPath}/admin-dashboard/members'); return false;"
						class="flex items-center space-x-2 py-2 px-4 rounded transition duration-200 <%=activePage.equals("members") ? "bg-gray-700" : "hover:bg-gray-700"%>">
						<i data-lucide="user" class="w-4 h-4"></i> <span>Members</span>
					</a>
				</div>
			</div>

			<!-- Sessions -->
			<a href="#"
				onclick="loadContent('${pageContext.request.contextPath}/admin-dashboard/sessions'); return false;"
				class="flex items-center space-x-2 py-2 px-4 rounded transition duration-200 <%=activePage.equals("sessions") ? "bg-gray-700" : "hover:bg-gray-700"%>">
				<i data-lucide="laptop" class="w-4 h-4"></i> <span>Sessions</span>
			</a>
		</div>
	</div>

	<!-- Bottom Navigation -->
	<div class="border-t border-gray-700 mt-2">
		<div class="px-6 py-4 space-y-2">
			<a href="#"
				onclick="loadContent('${pageContext.request.contextPath}/admin-dashboard/settings'); return false;"
				class="flex items-center space-x-2 py-2.5 px-4 rounded transition duration-200 <%=activePage.equals("settings") ? "bg-gray-700" : "hover:bg-gray-700"%>">
				<i data-lucide="settings" class="w-5 h-5"></i> <span>Settings</span>
			</a> <a href="${pageContext.request.contextPath}/auth-admin/logout"
				class="flex items-center space-x-2 py-2.5 px-4 rounded transition duration-200 hover:bg-gray-700 text-red-500">
				<i data-lucide="log-out" class="w-5 h-5"></i> <span>Logout</span>
			</a>
		</div>
	</div>
</nav>

<style>
.overflow-y-auto {
	scrollbar-width: thin;
	scrollbar-color: #4b5563 transparent;
}

.overflow-y-auto::-webkit-scrollbar {
	width: 6px;
}

.overflow-y-auto::-webkit-scrollbar-track {
	background: transparent;
}

.overflow-y-auto::-webkit-scrollbar-thumb {
	background-color: #4b5563;
	border-radius: 3px;
}

.overflow-y-auto::-webkit-scrollbar-thumb:hover {
	background-color: #6b7280;
}
</style>

<script>
	function toggleUserMenu() {
		const submenu = document.getElementById('userSubmenu');
		const icon = document.getElementById('userMenuIcon');
		submenu.classList.toggle('hidden');
		icon.classList.toggle('rotate-180');
	}

	lucide.createIcons();
</script>