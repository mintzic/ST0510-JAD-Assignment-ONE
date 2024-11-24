<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Admin Console</title>
    <!-- CDN -->
    <script src="https://cdn.tailwindcss.com"></script>
    <script src="https://unpkg.com/lucide@latest/dist/umd/lucide.js"></script>
    <link rel="stylesheet" href="./assets/css/dashboard.css" />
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
          <!-- Content loaded dynamically via JavaScript -->
        </div>
      </div>
    </div>

    <script>
      // Initialize Lucide icons
      lucide.createIcons();

      // Mobile menu toggle
      const menuToggle = document.getElementById("menu-toggle");
      const sidebar = document.querySelector("nav");
      menuToggle?.addEventListener("click", () => {
        sidebar.classList.toggle("-translate-x-full");
      });

      // Content loading function
      async function loadContent(url, updateUrl = true) {
        try {
          const response = await fetch(url);
          if (!response.ok) throw new Error("Failed to load content");

          const data = await response.json();

          // Update content
          document.getElementById("content-area").innerHTML = data.html;

          // Update page title
          if (data.title) {
            document.title = data.title + " - Admin Console";
          }

          // Update URL if needed
          if (updateUrl) {
            history.pushState(null, "", url);
          }

          // Reinitialize components
          lucide.createIcons();
          initializePageScripts(data.page);
        } catch (error) {
          console.error("Error:", error);
          document.getElementById("content-area").innerHTML =
            '<div class="bg-red-100 p-4 rounded"><p class="text-red-700">Error loading content</p></div>';
        }
      }

      // Initialize page-specific scripts
      function initializePageScripts(page) {
        switch (page) {
          case "sessions":
            initializeSessionPage();
            break;
          case "members":
            initializeMembersPage();
            break;
        }
      }

      // Session handling
      function setupSessionPing() {
        setInterval(async () => {
          if (document.visibilityState === "visible") {
            try {
              const response = await fetch("${pageContext.request.contextPath}/auth-admin/ping");
              if (!response.ok) {
                window.location.href = "${pageContext.request.contextPath}/admin/login.jsp";
              }
            } catch {
              window.location.href = "${pageContext.request.contextPath}/admin/login.jsp";
            }
          }
        }, 29 * 60 * 1000); // 29 minutes
      }

      // Handle browser navigation
      window.addEventListener("popstate", () => {
        loadContent(window.location.href, false);
      });

      // Initial setup
      setupSessionPing();
      document.addEventListener("visibilitychange", () => {
        if (document.visibilityState === "visible") {
          loadContent(window.location.href, false);
        }
      });

      // Load initial content
      loadContent("${pageContext.request.contextPath}/admin-dashboard/home");
    </script>
  </body>
</html>
