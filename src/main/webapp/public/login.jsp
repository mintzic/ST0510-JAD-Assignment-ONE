<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sign In - JanitorPro</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/tailwindcss/2.2.19/tailwind.min.css" rel="stylesheet">
</head>
<body class="bg-gray-50 ">
<%@ include file="../common/navigation_public.jsp" %>

    <div class="min-h-screen flex">
        <!-- Left side with image -->
        <div class="hidden lg:flex lg:w-1/2 relative">
            <div class="absolute inset-0 bg-black/40"></div>
            <img src="${pageContext.request.contextPath}/assets/images/design-bg.jpg" 
                 alt="Design Background" 
                 class="object-cover w-full h-full">
            <div class="absolute inset-0 flex flex-col justify-center px-12 text-white">
                <h1 class="text-6xl font-bold mb-4">Design with us</h1>
                <p class="text-lg">Lorem ipsum dolor sit amet, consectetur adipiscing elit. Morbi lobortis maximus nunc, ac rhoncus odio congue quis. Sed ac semper orci, eu porttitor lacus.</p>
            </div>
        </div>

        <!-- Right side with form -->
        <div class="w-full lg:w-1/2 flex items-center justify-center px-8">
            <div class="w-full max-w-md">
                <h2 class="text-4xl font-bold mb-8">Sign in</h2>
                
                <form action="${pageContext.request.contextPath}/AuthUserLogin" method="post" class="space-y-6">
                    <div>
                        <label class="block text-gray-700 mb-2">User name or email address</label>
                        <input type="text" name="username" required
                               class="w-full px-4 py-3 rounded-lg border border-gray-300 focus:border-green-500 focus:ring-2 focus:ring-green-200 outline-none transition-all">
                    </div>

                    <div class="relative">
                        <label class="block text-gray-700 mb-2">Your password</label>
                        <input type="password" name="password" required
                               class="w-full px-4 py-3 rounded-lg border border-gray-300 focus:border-green-500 focus:ring-2 focus:ring-green-200 outline-none transition-all">
                        <button type="button" class="absolute right-3 top-10 text-gray-500 hover:text-gray-700">
                            Hide
                        </button>
                    </div>

                    <div class="text-right">
                        <a href="forgot-password.jsp" class="text-gray-600 hover:text-gray-800">Forget your password</a>
                    </div>

                    <button type="submit" 
                            class="w-full py-3 bg-gray-300 hover:bg-gray-400 rounded-lg text-gray-800 font-semibold transition-colors">
                        Sign in
                    </button>

                    <p class="text-center">
                        Don't have an account? 
                        <a href="${pageContext.request.contextPath}/public/register.jsp" class="text-gray-800 hover:underline">Sign up</a>
                    </p>
                </form>
            </div>
        </div>
    </div>
</body>
</html>