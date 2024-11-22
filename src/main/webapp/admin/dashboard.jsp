<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page import="models.UserModel"%>
<%@ page import="models.SessionModel"%>
<%
String contextPath = request.getContextPath();
// Security Check
if (session.getAttribute("adminAuthenticated") == null || !(boolean)session.getAttribute("adminAuthenticated")) {
    response.sendRedirect(contextPath + "/auth-admin?page=dashboard");
    return;
}
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8" />
<meta name="viewport" content="width=device-width, initial-scale=1.0" />
<!-- CDN -->
<script src="https://cdn.tailwindcss.com"></script>
<script src="https://unpkg.com/lucide@latest/dist/umd/lucide.js"></script>
<script src="https://unpkg.com/lucide@latest"></script>
<link rel="stylesheet" href="./assets/css/dashboard.css">
<title>Admin Console</title>
</head>
<body class="bg-gray-100 h-screen overflow-hidden">
	<!-- Header - Fixed -->
	<jsp:include page="./components/header.jsp"/>

	<!-- Main Layout -->
	<div class="flex main-content">
		<!-- Sidebar -->
		<%
		request.setAttribute("activePage", "dashboard");
		%>
		<jsp:include page="./components/sidebar.jsp" />

		<!-- Main Content - Scrollable -->
		<div class="flex-1 overflow-auto custom-scrollbar">
			<div class="p-8 md:p-10">
				<h1 class="text-2xl font-semibold text-gray-800 mb-6">Welcome
					to Admin Console</h1>

				<!-- Example content to show scrolling -->
				<div class="space-y-4">
					<!-- Add your main content here -->
					<div class="bg-white rounded-lg shadow p-6">
						<h2 class="text-lg font-semibold mb-4">Section 1</h2>
						<p>Your content goes here...</p>
					</div>

					<div class="bg-white rounded-lg shadow p-6">
						<h2 class="text-lg font-semibold mb-4">Section 2</h2>
						<p>More content...</p>
					</div>

					<!-- Add more sections as needed -->

				</div>
			</div>
		</div>
	</div>

	<script>
        // Initialize Lucide icons
        lucide.createIcons();

        // Mobile menu toggle functionality
        const menuToggle = document.getElementById('menu-toggle');
        const sidebar = document.querySelector('nav');

        menuToggle.addEventListener('click', () => {
            sidebar.classList.toggle('-translate-x-full');
        });

        function setupSessionTimeout() {
            const baseUrl = window.location.href.split('?')[0];
            
            // Refresh the page every 29 minutes
            setInterval(() => {
                if (document.visibilityState === 'visible') {
                    // Only refresh if the page is visible
                    fetch(baseUrl).then(response => {
                        if (!response.ok) {
                            window.location.href = '${pageContext.request.contextPath}/admin/login.jsp';
                        }
                    }).catch(() => {
                        window.location.href = '${pageContext.request.contextPath}/admin/login.jsp';
                    });
                }
            }, 29 * 60 * 1000); // 29 minutes in milliseconds
        }

        setupSessionTimeout();

        document.addEventListener('visibilitychange', () => {
            if (document.visibilityState === 'visible') {
                // When page becomes visible, check session status
                fetch(window.location.href.split('?')[0])
                    .then(response => {
                        if (!response.ok) {
                            window.location.href = '${pageContext.request.contextPath}/admin/login.jsp';
                        }
                    })
                    .catch(() => {
                        window.location.href = '${pageContext.request.contextPath}/admin/login.jsp';
                    });
            }
        });
    </script>
</body>
</html>