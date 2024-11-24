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
                    <img class="h-12 w-auto" src="${pageContext.request.contextPath}/assets/images/logo.png" alt="JanitorPro">
                </div>
                <div class="hidden md:block">
                    <div class="ml-10 flex items-center space-x-8">
                        <a href="${pageContext.request.contextPath}/public/index.jsp" class="text-gray-900 font-medium">Home</a>
                        <a href="${pageContext.request.contextPath}/public/services.jsp" class="text-gray-600 hover:text-gray-900">Services</a>
                        <a href="${pageContext.request.contextPath}/member/feedback.jsp" class="text-gray-600 hover:text-gray-900">Feedback</a>
                        <a href="${pageContext.request.contextPath}/public/aboutMe.jsp" class="text-gray-600 hover:text-gray-900">About Us</a>
                    </div>
                </div>
                <div>
<%--                 <%
                	String username = (String) session.getAttribute("username");
                	if(username == null){
                %>                	
                    <a href="${pageContext.request.contextPath}/public/login.jsp" class="inline-flex items-center px-6 py-2 border border-gray-300 rounded-full text-gray-700 hover:bg-gray-50">
                        Profile
                    </a>                
                <%	
                	} else {
                %>
                	<a href="${pageContext.request.contextPath}/member/profile.jsp" class="inline-flex items-center px-6 py-2 border border-gray-300 rounded-full text-gray-700 hover:bg-gray-50">
                        Login
                    </a>  
                <%
                	}
                %> --%>
                </div>
            </div>
        </div>
    </nav>
</body>
</html>