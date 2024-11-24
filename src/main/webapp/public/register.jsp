<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Registration - JanitorPro</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/tailwindcss/2.2.19/tailwind.min.css" rel="stylesheet">
</head>
<body class="bg-gray-50 ">
<%@ include file="../common/navigation_public.jsp" %>
    <div class="flex mt-5 mb-7">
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
                <h2 class="text-4xl font-bold mb-8">Registration</h2>
                
		<!-- Modify the form to include required attributes and basic validation -->
		<form action="${pageContext.request.contextPath}/AuthUserRegister" method="post" class="space-y-6" onsubmit="return validateForm()">
		    <div>
		        <label class="block text-gray-700 mb-2">First name *</label>
		        <input type="text" name="firstName" required minlength="2"
		               class="w-full px-4 py-3 rounded-lg border border-gray-300 focus:border-green-500 focus:ring-2 focus:ring-green-200 outline-none transition-all">
		    </div>
		
		    <div>
		        <label class="block text-gray-700 mb-2">Last name *</label>
		        <input type="text" name="lastName" required minlength="2"
		               class="w-full px-4 py-3 rounded-lg border border-gray-300 focus:border-green-500 focus:ring-2 focus:ring-green-200 outline-none transition-all">
		    </div>
		    
		    <div>
		        <label class="block text-gray-700 mb-2">Username *</label>
		        <input type="text" name="userName" required minlength="3"
		               class="w-full px-4 py-3 rounded-lg border border-gray-300 focus:border-green-500 focus:ring-2 focus:ring-green-200 outline-none transition-all">
		    </div>
		
		    <div>
		        <label class="block text-gray-700 mb-2">Email *</label>
		        <input type="email" name="email" required
		               class="w-full px-4 py-3 rounded-lg border border-gray-300 focus:border-green-500 focus:ring-2 focus:ring-green-200 outline-none transition-all">
		    </div>
		
		    <div>
		        <label class="block text-gray-700 mb-2">Password *</label>
		        <input type="password" name="password" required minlength="6"
		               class="w-full px-4 py-3 rounded-lg border border-gray-300 focus:border-green-500 focus:ring-2 focus:ring-green-200 outline-none transition-all">
		    </div>
		
		    <div>
		        <label class="block text-gray-700 mb-2">Confirm Password *</label>
		        <input type="password" name="confirmPassword" required minlength="6"
		               class="w-full px-4 py-3 rounded-lg border border-gray-300 focus:border-green-500 focus:ring-2 focus:ring-green-200 outline-none transition-all">
		    </div>
		
		    <button type="submit" 
		            class="w-full py-3 bg-gray-300 hover:bg-gray-400 rounded-lg text-gray-800 font-semibold transition-colors">
		        Sign up
		    </button>
		</form>
		
		<!-- Add minimal JavaScript validation -->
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
            </div>
        </div>
    </div>
</body>
</html>