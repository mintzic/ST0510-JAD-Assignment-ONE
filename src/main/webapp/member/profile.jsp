<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Profile - JanitorPro</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/tailwindcss/2.2.19/tailwind.min.css" rel="stylesheet">
</head>
<body class="bg-gray-50">
    <%@ include file="../common/header.jsp" %>

    <%
        // TODO: Replace with actual user data from database
        String firstName = "Alexa";
        String lastName = "Rawles";
        String email = "alexarawles@gmail.com";
        String contact = "+65 9123 4567";
        String address = "123 Main Street";
        String postalCode = "123456";
        String profileImage = "/assets/images/profile-default.jpg";
        
        // Handle form submission
        String errorMessage = "";
        String successMessage = "";
        boolean isEditMode = false;
        
        if ("POST".equalsIgnoreCase(request.getMethod())) {
            try {
                // Get updated profile data
                String updatedFirstName = request.getParameter("firstName");
                String updatedLastName = request.getParameter("lastName");
                String updatedContact = request.getParameter("contact");
                String updatedAddress = request.getParameter("address");
                String updatedPostalCode = request.getParameter("postalCode");
                
                // Validate inputs
                if (updatedFirstName == null || updatedFirstName.trim().isEmpty()) {
                    errorMessage = "First name is required";
                } else {
                    // TODO: Update user profile in database
                    // Update local variables with new values
                    firstName = updatedFirstName;
                    lastName = updatedLastName;
                    contact = updatedContact;
                    address = updatedAddress;
                    postalCode = updatedPostalCode;
                    
                    successMessage = "Profile updated successfully!";
                }
            } catch (Exception e) {
                errorMessage = "An error occurred while updating profile";
            }
        }
        
        // Check if edit mode is requested
        if ("true".equals(request.getParameter("edit"))) {
            isEditMode = true;
        }
    %>

    <main class="container mx-auto px-4 py-20">
        <div class="max-w-3xl mx-auto">
            <!-- Messages -->
            <% if (!errorMessage.isEmpty()) { %>
                <div class="bg-red-100 border border-red-400 text-red-700 px-4 py-3 rounded relative mb-4">
                    <span class="block sm:inline"><%=errorMessage%></span>
                </div>
            <% } %>
            
            <% if (!successMessage.isEmpty()) { %>
                <div class="bg-green-100 border border-green-400 text-green-700 px-4 py-3 rounded relative mb-4">
                    <span class="block sm:inline"><%=successMessage%></span>
                </div>
            <% } %>

            <!-- Profile Header -->
            <div class="flex justify-between items-start mb-12">
                <div class="flex items-center gap-6">
                    <div class="relative">
                        <img src="<%=profileImage%>" 
                             alt="Profile" 
                             class="w-32 h-32 rounded-full object-cover">
                    </div>
                    <div>
                        <h1 class="text-2xl font-bold mb-2"><%=firstName%> <%=lastName%></h1>
                        <p class="text-gray-600"><%=email%></p>
                    </div>
                </div>
                <form action="profile.jsp" method="get">
                    <input type="hidden" name="edit" value="true">
                    <button type="submit" 
                            class="px-6 py-2 bg-blue-500 text-white rounded-full hover:bg-blue-600 transition-colors"
                            <%= isEditMode ? "disabled" : "" %>>
                        Edit
                    </button>
                </form>
            </div>

            <!-- Profile Form -->
            <form id="profileForm" action="profile.jsp" method="post" class="space-y-8">
                <!-- Name Fields -->
                <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
                    <div>
                        <label class="block text-gray-700 mb-2">First Name</label>
                        <input type="text" name="firstName" value="<%=firstName%>"
                               class="w-full px-4 py-3 rounded-lg <%= isEditMode ? "border border-gray-300" : "bg-white" %>"
                               <%= isEditMode ? "" : "disabled" %>>
                    </div>
                    <div>
                        <label class="block text-gray-700 mb-2">Last Name</label>
                        <input type="text" name="lastName" value="<%=lastName%>"
                               class="w-full px-4 py-3 rounded-lg <%= isEditMode ? "border border-gray-300" : "bg-white" %>"
                               <%= isEditMode ? "" : "disabled" %>>
                    </div>
                </div>

                <!-- Contact Info -->
                <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
                    <div>
                        <label class="block text-gray-700 mb-2">Contact Number</label>
                        <input type="tel" name="contact" value="<%=contact%>"
                               class="w-full px-4 py-3 rounded-lg <%= isEditMode ? "border border-gray-300" : "bg-white" %>"
                               <%= isEditMode ? "" : "disabled" %>>
                    </div>
                    <div>
                        <label class="block text-gray-700 mb-2">Address</label>
                        <input type="text" name="address" value="<%=address%>"
                               class="w-full px-4 py-3 rounded-lg <%= isEditMode ? "border border-gray-300" : "bg-white" %>"
                               <%= isEditMode ? "" : "disabled" %>>
                    </div>
                </div>

                <!-- Postal Code -->
                <div>
                    <label class="block text-gray-700 mb-2">Postal Code</label>
                    <input type="text" name="postalCode" value="<%=postalCode%>"
                           class="w-full px-4 py-3 rounded-lg <%= isEditMode ? "border border-gray-300" : "bg-white" %>"
                           <%= isEditMode ? "" : "disabled" %>>
                </div>

                <!-- Email -->
                <div class="space-y-2">
                    <label class="block text-gray-700">My Email Address</label>
                    <div class="flex items-center gap-4 bg-gray-50 p-4 rounded-lg">
                        <div class="w-10 h-10 bg-blue-100 rounded-full flex items-center justify-center">
                            <svg class="w-6 h-6 text-blue-500" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" 
                                      d="M3 8l7.89 5.26a2 2 0 002.22 0L21 8M5 19h14a2 2 0 002-2V7a2 2 0 00-2-2H5a2 2 0 00-2 2v10a2 2 0 002 2z" />
                            </svg>
                        </div>
                        <div>
                            <p class="font-medium"><%=email%></p>
                            <p class="text-sm text-gray-500">1 month ago</p>
                        </div>
                    </div>
                </div>

                <!-- Booking History Link -->
                <div>
                    <a href="${pageContext.request.contextPath}/member/bookingHistory.jsp" 
                       class="inline-block text-blue-500 hover:text-blue-700 font-medium">
                        Check Booking History
                    </a>
                </div>

                <!-- Update Button -->
                <% if (isEditMode) { %>
                    <div class="text-center">
                        <button type="submit" 
                                class="px-8 py-3 bg-green-500 text-white rounded-full hover:bg-green-600 transition-colors">
                            Update Profile
                        </button>
                    </div>
                <% } %>
            </form>
        </div>
    </main>

    <%@ include file="../common/footer.jsp" %>
</body>
</html>