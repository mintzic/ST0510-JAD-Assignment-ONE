<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Insert title here</title>
</head>
<body>
    <nav class="bg-white shadow-sm">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
            <div class="flex justify-between items-center h-16">
                <div class="flex-shrink-0">
                    <img class="h-12 w-auto" src="../assets/images_public/logo.png" alt="JanitorPro">
                </div>
                <div class="hidden md:block">
                    <div class="ml-10 flex items-center space-x-8">
                        <a href="${pageContext.request.contextPath}/public/index.jsp" 
                           class="text-gray-600 hover:text-gray-900 font-medium">
                            Home
                        </a>
                        <a href="${pageContext.request.contextPath}/public/services.jsp" 
                           class="text-gray-600 hover:text-gray-900">
                            Services
                        </a>
                        <a href="${pageContext.request.contextPath}/member/feedback.jsp" 
                           class="text-gray-600 hover:text-gray-900">
                            Feedback
                        </a>
                        <a href="${pageContext.request.contextPath}/public/aboutMe.jsp" 
                           class="text-gray-600 hover:text-gray-900">
                            About Us
                        </a>
                    </div>
                </div>
                <div class="flex items-center space-x-4">
                    <%
                        // Get session attributes
                        Integer userId = (Integer) session.getAttribute("userId");
                    	System.out.print("Hello" + userId);                      
                        // Show cart only if user is logged in
                        if(userId != null) {
                    %>
                        <a href="${pageContext.request.contextPath}/member/shoppingCart.jsp" 
                           class="flex items-center text-gray-600 hover:text-gray-900">
                            <svg class="h-6 w-6 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" 
                                      d="M3 3h2l.4 2M7 13h10l4-8H5.4M7 13L5.4 5M7 13l-2.293 2.293c-.63.63-.184 1.707.707 1.707H17m0 0a2 2 0 100 4 2 2 0 000-4zm-8 2a2 2 0 11-4 0 2 2 0 014 0z"/>
                            </svg>
                            Cart
                        </a>
                        <a href="${pageContext.request.contextPath}/member/profile.jsp" 
                           class="inline-flex items-center px-6 py-2 border border-gray-300 rounded-full text-gray-700 hover:bg-gray-50">
                            Profile
                        </a>
                    <%
                        } else {
                    %>
                        <a href="${pageContext.request.contextPath}/public/login.jsp" 
                           class="inline-flex items-center px-6 py-2 border border-gray-300 rounded-full text-gray-700 hover:bg-gray-50">
                            Login
                        </a>
                    <%
                        }
                    %>
                </div>
            </div>
        </div>
    </nav>
</body>
</html>