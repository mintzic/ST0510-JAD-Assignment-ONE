<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
// Get username from session
String username = (String) session.getAttribute("adminUser");
if (username == null) {
    // Redirect to login if no session
    response.sendRedirect(request.getContextPath() + "/admin/login.jsp");
    return;
}
%>
<header class="bg-white shadow fixed w-full top-0 z-10 h-16">
    <div class="flex justify-between items-center py-4 px-8">
        <!-- Left side - Mobile menu button -->
        <div class="md:hidden">
            <button id="menu-toggle" class="text-gray-800 hover:text-gray-600">
                <i data-lucide="menu" class="w-6 h-6"></i>
            </button>
        </div>

        <!-- Logo/Brand -->
        <div class="flex items-center space-x-2 px-4">
            <i data-lucide="layout-dashboard" class="w-8 h-8"></i>
            <span class="text-2xl font-bold">Admin Console</span>
        </div>

        <!-- Right side - Profile -->
        <div class="flex items-center space-x-4">
            <div class="hidden md:flex items-`center space-x-2">
                <span class="text-gray-700"><%= username %></span>
            </div>
        </div>
    </div>
</header>

<script>
    lucide.createIcons();
</script>