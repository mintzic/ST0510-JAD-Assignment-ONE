<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%
// Security Check
if (session.getAttribute("adminAuthenticated") == null || !(boolean)session.getAttribute("adminAuthenticated")) {
    response.sendRedirect(request.getContextPath() + "/admin/login.jsp");
    return;
}

// Get the page parameter to determine which content to load
String contentPage = request.getParameter("page");
if (contentPage == null) {
    contentPage = "home"; // Default page
}

// Set active page for sidebar
request.setAttribute("activePage", contentPage);
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8" />
<meta name="viewport" content="width=device-width, initial-scale=1.0" />
<title>Admin Console</title>
<!-- CDN -->
<script src="https://cdn.tailwindcss.com"></script>
<script src="https://unpkg.com/lucide@latest/dist/umd/lucide.js"></script>
<link rel="stylesheet" href="<%= request.getContextPath() %>/admin/assets/css/dashboard.css" />
</head>
<body class="bg-gray-100 h-screen overflow-hidden">
	<!-- Header -->
	<jsp:include page="./components/header.jsp" />

	<!-- Main Layout -->
	<div class="flex main-content">
		<!-- Sidebar -->
		<jsp:include page="./components/sidebar.jsp" />

		<!-- Main Content - Dynamic Area -->
		<div id="main-content" class="flex-1 overflow-auto custom-scrollbar">
			<div class="p-8 md:p-10" id="content-area">
				<%
				// Load the appropriate content based on the page parameter
				String contentPath = "/admin/content/" + contentPage + ".jsp";
				%>
				<jsp:include page="<%=contentPath%>" />
			</div>
		</div>
	</div>

	<script src="<%= request.getContextPath() %>/admin/assets/js/serviceForm.js"></script>
	<script>
		// Dashboard script
      // Initialize Lucide icons
      lucide.createIcons();

      // Mobile menu toggle
      const menuToggle = document.getElementById("menu-toggle");
      const sidebar = document.querySelector("nav");
      menuToggle?.addEventListener("click", () => {
        sidebar.classList.toggle("-translate-x-full");
      });
    </script>
</body>
</html>
