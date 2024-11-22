<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>

<%
String activePage = (String) request.getAttribute("activePage");
if (activePage == null)
	activePage = "dashboard"; // Default value
%>


<nav
	class="bg-gray-800 text-white w-64 absolute inset-y-0 left-0 transform -translate-x-full md:relative md:translate-x-0 transition duration-200 ease-in-out flex flex-col h-90">
	<!-- Logo or Top Section if needed -->
	<div class="px-6 py-7">
		<div class="flex items-center space-x-2">
			<i data-lucide="layout-dashboard" class="w-8 h-8"></i> <span
				class="text-2xl font-bold">Console</span>
		</div>
	</div>

	<!-- Scrollable Navigation Area -->
	<div class="flex-grow overflow-y-auto px-2"
		style="scrollbar-width: thin;">
		<div class="space-y-2">
			<a href="${pageContext.request.contextPath}/admin/dashboard.jsp"
				class="flex items-center space-x-2 py-2.5 px-4 rounded transition duration-200 <%=activePage.equals("dashboard") ? "bg-gray-700" : "hover:bg-gray-700"%>">
				<i data-lucide="layout-dashboard" class="w-5 h-5"></i> <span>Dashboard</span>
			</a>

			<!-- Users Section -->
			<div class="space-y-1">
				<button onclick="toggleUserMenu()"
					class="w-full flex items-center justify-between py-2.5 px-4 rounded transition duration-200 <%=(activePage.equals("members") || activePage.equals("staff")) ? "bg-gray-700" : "hover:bg-gray-700"%>">
					<div class="flex items-center space-x-2">
						<i data-lucide="users" class="w-5 h-5"></i> <span>Users</span>
					</div>
					<i data-lucide="chevron-down" id="userMenuIcon"
						class="w-4 h-4 transform transition-transform duration-200"></i>
				</button>

				<div id="userSubmenu" class="hidden pl-4 space-y-1">
					<a href="../members.jsp"
						class="flex items-center space-x-2 py-2 px-4 rounded transition duration-200 <%=activePage.equals("members") ? "bg-gray-700" : "hover:bg-gray-700"%>">
						<i data-lucide="user" class="w-4 h-4"></i> <span>Members</span>
					</a> <a href="../staff.jsp"
						class="flex items-center space-x-2 py-2 px-4 rounded transition duration-200 <%=activePage.equals("staff") ? "bg-gray-700" : "hover:bg-gray-700"%>">
						<i data-lucide="shield" class="w-4 h-4"></i> <span>Staff</span>
					</a>
				</div>
			</div>

			<!-- Products Section -->
			<div class="space-y-1">
				<button onclick="toggleProductMenu()"
					class="w-full flex items-center justify-between py-2.5 px-4 rounded transition duration-200 <%=(activePage.equals("products") || activePage.equals("categories")) ? "bg-gray-700" : "hover:bg-gray-700"%>">
					<div class="flex items-center space-x-2">
						<i data-lucide="shopping-bag" class="w-5 h-5"></i> <span>Products</span>
					</div>
					<i data-lucide="chevron-down" id="productMenuIcon"
						class="w-4 h-4 transform transition-transform duration-200"></i>
				</button>

				<div id="productSubmenu" class="hidden pl-4 space-y-1">
					<a href="../services.jsp"
						class="flex items-center space-x-2 py-2 px-4 rounded transition duration-200 <%=activePage.equals("products") ? "bg-gray-700" : "hover:bg-gray-700"%>">
						<i data-lucide="list" class="w-4 h-4"></i> <span>All
							Products</span>
					</a> <a href="../services.jsp"
						class="flex items-center space-x-2 py-2 px-4 rounded transition duration-200 <%=activePage.equals("categories") ? "bg-gray-700" : "hover:bg-gray-700"%>">
						<i data-lucide="tag" class="w-4 h-4"></i> <span>Categories</span>
					</a>
				</div>
			</div>

			<!-- Orders Section -->
			<div class="space-y-1">
				<button onclick="toggleOrderMenu()"
					class="w-full flex items-center justify-between py-2.5 px-4 rounded transition duration-200 <%=(activePage.equals("pending") || activePage.equals("processing") || activePage.equals("completed"))
		? "bg-gray-700"
		: "hover:bg-gray-700"%>">
					<div class="flex items-center space-x-2">
						<i data-lucide="package" class="w-5 h-5"></i> <span>Orders</span>
					</div>
					<i data-lucide="chevron-down" id="orderMenuIcon"
						class="w-4 h-4 transform transition-transform duration-200"></i>
				</button>

				<div id="orderSubmenu" class="hidden pl-4 space-y-1">
					<a href="../services.jsp"
						class="flex items-center space-x-2 py-2 px-4 rounded transition duration-200 <%=activePage.equals("pending") ? "bg-gray-700" : "hover:bg-gray-700"%>">
						<i data-lucide="clock" class="w-4 h-4"></i> <span>Pending</span>
					</a> <a href="../services.jsp"
						class="flex items-center space-x-2 py-2 px-4 rounded transition duration-200 <%=activePage.equals("processing") ? "bg-gray-700" : "hover:bg-gray-700"%>">
						<i data-lucide="loader" class="w-4 h-4"></i> <span>Processing</span>
					</a> <a href="../services.jsp"
						class="flex items-center space-x-2 py-2 px-4 rounded transition duration-200 <%=activePage.equals("completed") ? "bg-gray-700" : "hover:bg-gray-700"%>">
						<i data-lucide="check-circle" class="w-4 h-4"></i> <span>Completed</span>
					</a>
				</div>
			</div>

			<!-- Session Management -->
			<a href="${pageContext.request.contextPath}/admin/sessions.jsp"
				class="flex items-center space-x-2 py-2 px-4 rounded transition duration-200 <%=activePage.equals("sessions") ? "bg-gray-700" : "hover:bg-gray-700"%>">
				<i data-lucide="laptop-minimal" class="w-4 h-4"></i> <span>Sessions</span>
			</a>
		</div>
	</div>

	<!-- Bottom Fixed Navigation -->
	<div class="border-t border-gray-700 mt-2">
		<div class="px-6 py-4 space-y-2">
			<a href="admin/setting.jsp"
				class="flex items-center space-x-2 py-2.5 px-4 rounded transition duration-200 <%=activePage.equals("settings") ? "bg-gray-700" : "hover:bg-gray-700"%>">
				<i data-lucide="settings" class="w-5 h-5"></i> <span>Setting</span>
			</a> <a href="${pageContext.request.contextPath}/auth-admin?action=logout"
				class="flex items-center space-x-2 py-2.5 px-4 rounded transition duration-200 hover:bg-gray-700 text-red-500">
				<i data-lucide="log-out" class="w-5 h-5"></i> <span>Logout</span>
			</a>
		</div>
	</div>
</nav>

<style>
/* Custom scrollbar styles */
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
    // Initialize Lucide icons
    lucide.createIcons();

    // Toggle menu functions
    function toggleUserMenu() {
        const submenu = document.getElementById('userSubmenu');
        const icon = document.getElementById('userMenuIcon');
        submenu.classList.toggle('hidden');
        icon.classList.toggle('rotate-180');
    }

    function toggleProductMenu() {
        const submenu = document.getElementById('productSubmenu');
        const icon = document.getElementById('productMenuIcon');
        submenu.classList.toggle('hidden');
        icon.classList.toggle('rotate-180');
    }

    function toggleOrderMenu() {
        const submenu = document.getElementById('orderSubmenu');
        const icon = document.getElementById('orderMenuIcon');
        submenu.classList.toggle('hidden');
        icon.classList.toggle('rotate-180');
    }

    // Auto-expand the relevant submenu if a child page is active
    document.addEventListener('DOMContentLoaded', function() {
        const activePage = '<%=activePage%>
	';
		if ([ 'members', 'staff' ].includes(activePage)) {
			toggleUserMenu();
		} else if ([ 'products', 'categories' ].includes(activePage)) {
			toggleProductMenu();
		} else if ([ 'pending', 'processing', 'completed' ]
				.includes(activePage)) {
			toggleOrderMenu();
		}
	});
</script>