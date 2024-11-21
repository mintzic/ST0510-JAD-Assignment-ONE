<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8" />
<meta name="viewport" content="width=device-width, initial-scale=1.0" />
<title>Admin Login | JanitorPro</title>
<!-- CDN -->
<script src="https://cdn.tailwindcss.com"></script>
<script src="https://unpkg.com/lucide@latest/dist/umd/lucide.js"></script>
<script src="https://unpkg.com/lucide@latest"></script>
<style>
.login-background {
	background-image:
		url('data:image/svg+xml,%3Csvg width="100" height="100" viewBox="0 0 100 100" xmlns="http://www.w3.org/2000/svg"%3E%3Cpath d="M11 18c3.866 0 7-3.134 7-7s-3.134-7-7-7-7 3.134-7 7 3.134 7 7 7zm48 25c3.866 0 7-3.134 7-7s-3.134-7-7-7-7 3.134-7 7 3.134 7 7 7zm-43-7c1.657 0 3-1.343 3-3s-1.343-3-3-3-3 1.343-3 3 1.343 3 3 3zm63 31c1.657 0 3-1.343 3-3s-1.343-3-3-3-3 1.343-3 3 1.343 3 3 3zM34 90c1.657 0 3-1.343 3-3s-1.343-3-3-3-3 1.343-3 3 1.343 3 3 3zm56-76c1.657 0 3-1.343 3-3s-1.343-3-3-3-3 1.343-3 3 1.343 3 3 3zM12 86c2.21 0 4-1.79 4-4s-1.79-4-4-4-4 1.79-4 4 1.79 4 4 4zm28-65c2.21 0 4-1.79 4-4s-1.79-4-4-4-4 1.79-4 4 1.79 4 4 4zm23-11c2.76 0 5-2.24 5-5s-2.24-5-5-5-5 2.24-5 5 2.24 5 5 5zm-6 60c2.21 0 4-1.79 4-4s-1.79-4-4-4-4 1.79-4 4 1.79 4 4 4zm29 22c2.76 0 5-2.24 5-5s-2.24-5-5-5-5 2.24-5 5 2.24 5 5 5zM32 63c2.76 0 5-2.24 5-5s-2.24-5-5-5-5 2.24-5 5 2.24 5 5 5zm57-13c2.76 0 5-2.24 5-5s-2.24-5-5-5-5 2.24-5 5 2.24 5 5 5zm-9-21c1.105 0 2-.895 2-2s-.895-2-2-2-2 .895-2 2 .895 2 2 2zM60 91c1.105 0 2-.895 2-2s-.895-2-2-2-2 .895-2 2 .895 2 2 2zM35 41c1.105 0 2-.895 2-2s-.895-2-2-2-2 .895-2 2 .895 2 2 2zM12 60c1.105 0 2-.895 2-2s-.895-2-2-2-2 .895-2 2 .895 2 2 2z" fill="%23000000" fill-opacity="0.03" fill-rule="evenodd"/%3E%3C/svg%3E');
}
</style>
</head>
<body class="bg-gray-50 min-h-screen login-background">
	<!-- Main Container -->
	<div class="min-h-screen flex items-center justify-center p-4">
		<!-- Login Card -->
		<div
			class="max-w-md w-full space-y-8 bg-white p-8 rounded-lg shadow-lg">
			<!-- Logo and Title -->
			<div class="text-center">
				<div class="flex justify-center">
					<i data-lucide="layout-dashboard" class="w-12 h-12 text-blue-600"></i>
				</div>
				<h2 class="mt-4 text-3xl font-bold text-gray-900">
					Janitor<span class="text-red-600">Pro</span>
				</h2>
				<p class="mt-2 text-sm text-gray-600">Enter your credentials to
					access the admin panel</p>
			</div>

			<!-- Error Message (if any) -->
			<%
			if (request.getAttribute("error") != null) {
			%>
			<div class="bg-red-50 border-l-4 border-red-500 p-4">
				<div class="flex">
					<div class="flex-shrink-0">
						<i data-lucide="alert-circle" class="h-5 w-5 text-red-500"></i>
					</div>
					<div class="ml-3">
						<p class="text-sm text-red-700">
							<%=request.getAttribute("error")%>
						</p>
					</div>
				</div>
			</div>
			<%
			}
			%>

			<!-- Login Form -->
			<form class="mt-8 space-y-6" action="${pageContext.request.contextPath}/auth-admin" method="POST">
				<!-- Username Field -->
				<div>
					<label for="username"
						class="block text-sm font-medium text-gray-700">Username</label>
					<div class="mt-1 relative">
						<div
							class="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
							<i data-lucide="user" class="h-5 w-5 text-gray-400"></i>
						</div>
						<input id="username" name="username" type="text" required
							class="block w-full pl-10 pr-3 py-2 border border-gray-300 rounded-md leading-5 bg-white placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-blue-500 sm:text-sm"
							placeholder="Enter your username">
					</div>
				</div>

				<!-- Password Field -->
				<div>
					<label for="password"
						class="block text-sm font-medium text-gray-700">Password</label>
					<div class="mt-1 relative">
						<div
							class="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
							<i data-lucide="lock" class="h-5 w-5 text-gray-400"></i>
						</div>
						<input id="password" name="password" type="password" required
							class="block w-full pl-10 pr-3 py-2 border border-gray-300 rounded-md leading-5 bg-white placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-blue-500 sm:text-sm"
							placeholder="Enter your password">
						<div class="absolute inset-y-0 right-0 pr-3 flex items-center">
							<button type="button" onclick="togglePassword()"
								class="text-gray-400 hover:text-gray-500 focus:outline-none">
								<i data-lucide="eye" class="h-5 w-5" id="passwordToggleIcon"></i>
							</button>
						</div>
					</div>
				</div>

				<!-- Remember Me & Forgot Password -->
				<div class="flex items-center justify-between">
					<div class="flex items-center">
						<input id="remember_me" name="remember_me" type="checkbox"
							class="h-4 w-4 text-blue-600 focus:ring-blue-500 border-gray-300 rounded">
						<label for="remember_me" class="ml-2 block text-sm text-gray-900">Remember
							me</label>
					</div>

					<div class="text-sm">
						<a href="#" class="font-medium text-blue-600 hover:text-blue-500">Forgot
							your password?</a>
					</div>
				</div>

				<!-- Submit Button -->
				<div>
					<button type="submit"
						class="group relative w-full flex justify-center py-2 px-4 border border-transparent text-sm font-medium rounded-md text-white bg-blue-600 hover:bg-blue-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-blue-500">
						<span class="absolute left-0 inset-y-0 flex items-center pl-3">
							<i data-lucide="log-in"
							class="h-5 w-5 text-blue-500 group-hover:text-blue-400"></i>
						</span> Sign in
					</button>
				</div>
			</form>

			<!-- Footer Links -->
			<div class="text-center text-sm text-gray-600 mt-8">
				<a href="../public/index.jsp" class="font-medium text-blue-600 hover:text-blue-500">Return
					to Website</a> <span class="mx-2">•</span> <a href="#"
					class="font-medium text-blue-600 hover:text-blue-500">Contact
					Support</a>
			</div>
		</div>
	</div>

	<script>
        lucide.createIcons();

        // Toggle password visibility
        function togglePassword() {
            const passwordInput = document.getElementById('password');
            const passwordToggleIcon = document.getElementById('passwordToggleIcon');

            if (passwordInput.type === 'password') {
                passwordInput.type = 'text';
                passwordToggleIcon.setAttribute('data-lucide', 'eye-off');
            } else {
                passwordInput.type = 'password';
                passwordToggleIcon.setAttribute('data-lucide', 'eye');
            }
            lucide.createIcons();
        }

        // Optional: Add loading state to form submission
        document.querySelector('form').addEventListener('submit', function(e) {
            const button = this.querySelector('button[type="submit"]');
            button.disabled = true;
            button.innerHTML = `
                <svg class="animate-spin h-5 w-5 text-white" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24">
                    <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                    <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
                </svg>
                Signing in...
            `;
        });
    </script>
</body>
</html>