<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <!-- CDN -->
    <script src="https://cdn.tailwindcss.com"></script>
    <script src="https://unpkg.com/lucide@latest"></script>
    <title>Admin Console</title>
</head>
<body class="bg-gray-100">
    <!-- Header -->
    <header class="bg-white shadow fixed w-full top-0 z-10">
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
                <span class="text-2xl font-bold">Console</span>
            </div>

            <!-- Right side - Profile -->
            <div class="flex items-center space-x-4">
                <div class="hidden md:flex items-center space-x-2">
                    <span class="text-gray-700">Akira</span>
                </div>
                <div class="relative group">
                    <button class="flex items-center space-x-2">
                        <div class="w-10 h-10 rounded-full bg-gray-200 flex items-center justify-center">
                            <i data-lucide="user" class="w-6 h-6 text-gray-600"></i>
                        </div>
                    </button>
                </div>
            </div>
        </div>
    </header>

    <div class="min-h-screen flex pt-16">
        <!-- Sidebar -->
        <%@ include file="../common/sidebar.html" %>

        <!-- Main Content -->
        <div class="flex-1 p-8 md:p-10 mx-auto">
            <h1 class="text-2xl font-semibold text-gray-800">Welcome to Admin Console</h1>
            <!-- Add your main content here -->
        </div>
    </div>

    <script>
        lucide.createIcons();

        // Mobile menu toggle functionality
        const menuToggle = document.getElementById('menu-toggle');
        const sidebar = document.querySelector('nav');

        menuToggle.addEventListener('click', () => {
            sidebar.classList.toggle('-translate-x-full');
        });
    </script>
</body>
</html>