<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Registration - JanitorPro</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/tailwindcss/2.2.19/tailwind.min.css" rel="stylesheet">
</head>
<body class="bg-yellow-50"> 
    <%@ include file="../common/navigation_public.jsp" %>

    <div class="min-h-screen flex">
        <!-- Left side with image -->
        <div class="hidden lg:flex lg:w-1/2 relative">
            <div class="absolute inset-0 bg-black/30"></div>
            <img src="${pageContext.request.contextPath}/assets/images/design-bg.jpg" 
                 alt="Design Background" 
                 class="object-cover w-full h-full">
            <div class="absolute inset-0 flex flex-col justify-center px-12">
                <h1 class="text-5xl md:text-6xl font-bold text-white mb-4">Join our community</h1>
                <p class="text-lg text-white/90">Experience professional cleaning services tailored to your needs.</p>
            </div>
        </div>

        <!-- Right side with form -->
        <div class="w-full lg:w-1/2 flex items-center justify-center p-8">
            <div class="w-full max-w-md">
                <h2 class="text-4xl font-bold text-gray-800 mb-8">Create Account</h2>
                
                <!-- Error Message Display -->
                <% String error = request.getParameter("error");
                   if (error != null && !error.trim().isEmpty()) { %>
                    <div class="mb-6 p-4 rounded-lg bg-red-50 border border-red-200 text-red-600">
                        <%= error %>
                    </div>
                <% } %>
                
                <form action="${pageContext.request.contextPath}/AuthUserRegister" method="post" class="space-y-6" onsubmit="return validateForm()">
                    <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
                        <div>
                            <label class="block text-gray-700 font-medium mb-2">First name *</label>
                            <input type="text" name="firstName" required minlength="2"
                                   class="w-full px-4 py-3 rounded-lg border border-gray-200 focus:border-emerald-500 focus:ring-2 focus:ring-emerald-200 outline-none transition-all">
                        </div>
                        <div>
                            <label class="block text-gray-700 font-medium mb-2">Last name *</label>
                            <input type="text" name="lastName" required minlength="2"
                                   class="w-full px-4 py-3 rounded-lg border border-gray-200 focus:border-emerald-500 focus:ring-2 focus:ring-emerald-200 outline-none transition-all">
                        </div>
                    </div>

                    <div>
                        <label class="block text-gray-700 font-medium mb-2">Username *</label>
                        <input type="text" name="userName" required minlength="3"
                               class="w-full px-4 py-3 rounded-lg border border-gray-200 focus:border-emerald-500 focus:ring-2 focus:ring-emerald-200 outline-none transition-all">
                    </div>

                    <div>
                        <label class="block text-gray-700 font-medium mb-2">Email *</label>
                        <input type="email" name="email" required
                               class="w-full px-4 py-3 rounded-lg border border-gray-200 focus:border-emerald-500 focus:ring-2 focus:ring-emerald-200 outline-none transition-all">
                    </div>

                    <div>
                        <label class="block text-gray-700 font-medium mb-2">Password *</label>
                        <input type="password" name="password" required minlength="6"
                               class="w-full px-4 py-3 rounded-lg border border-gray-200 focus:border-emerald-500 focus:ring-2 focus:ring-emerald-200 outline-none transition-all">
                        <p class="text-sm text-gray-500 mt-1">Minimum 6 characters</p>
                    </div>

                    <div>
                        <label class="block text-gray-700 font-medium mb-2">Confirm Password *</label>
                        <input type="password" name="confirmPassword" required minlength="6"
                               class="w-full px-4 py-3 rounded-lg border border-gray-200 focus:border-emerald-500 focus:ring-2 focus:ring-emerald-200 outline-none transition-all">
                    </div>

                    <div class="flex items-start space-x-2">
                        <input type="checkbox" required id="terms" class="mt-1 rounded border-gray-300 text-emerald-600">
                        <label for="terms" class="text-gray-600 text-sm">
                            I agree to the <a href="#" class="text-emerald-600 hover:text-emerald-700">Terms of Service</a> and 
                            <a href="#" class="text-emerald-600 hover:text-emerald-700">Privacy Policy</a>
                        </label>
                    </div>

                    <button type="submit" 
                            class="w-full py-3 bg-yellow-400 hover:bg-yellow-500 rounded-lg text-gray-800 font-semibold transition-colors">
                        Create Account
                    </button>

                    <p class="text-center text-gray-600">
                        Already have an account? 
                        <a href="${pageContext.request.contextPath}/public/login.jsp" 
                           class="text-emerald-600 hover:text-emerald-700">Sign in</a>
                    </p>
                </form>
            </div>
        </div>
    </div>

    <script>
    function validateForm() {
        const password = document.querySelector('input[name="password"]').value;
        const confirmPassword = document.querySelector('input[name="confirmPassword"]').value;
        
        if (password !== confirmPassword) {
            alert('Passwords do not match!');
            return false;
        }
        return true;
    }
    </script>
</body>
</html>