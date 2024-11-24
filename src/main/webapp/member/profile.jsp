<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="models.UserModel"%>
<%@ page import="java.util.Map"%>
<%@ page import="java.util.HashMap"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Profile - JanitorPro</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/tailwindcss/2.2.19/tailwind.min.css" rel="stylesheet">
</head>
<body class="bg-gray-50"> 
    <%@ include file="../common/navigation_public.jsp" %>

    <%  
	    if (session.getAttribute("userId") == null) {
	        response.sendRedirect("login.jsp");
	        return;
	    }
        // Check if we're in edit mode
        boolean isEditMode = "true".equals(request.getParameter("edit"));
        
        // Handle form submission
	    String successMessage = request.getParameter("success");
	    String errorMessage = request.getParameter("error");
	        
        // Fetch profile data
        Map<String, Object> profile = UserModel.getProfileById(userId);
        // Get values with null safety
        
        String username = (String) profile.get("username");
        String email = (String) profile.get("email");
        String firstName = (String) profile.get("first_name");
        String lastName = (String) profile.get("last_name");
        String phone = (String) profile.get("contact_value");
        String addressLine1 = (String) profile.get("address_line1");
        String addressLine2 = (String) profile.get("address_line2");
        String postalCode = (String) profile.get("postal_code");
        String city = (String) profile.get("city");
        String country = (String) profile.get("country");
    %>
    <main class="container mx-auto px-4 py-8">
        <div class="max-w-3xl mx-auto">
            <!-- Messages -->
            <% if (errorMessage != null && !errorMessage.isEmpty()) { %>
                <div class="bg-red-100 border border-red-400 text-red-700 px-4 py-3 rounded relative mb-4">
                    <%= errorMessage %>
                </div>
            <% } %>
            <% if (successMessage != null && !successMessage.isEmpty()) { %>
                <div class="bg-green-100 border border-green-400 text-green-700 px-4 py-3 rounded relative mb-4">
                    <%= successMessage %>
                </div>
            <% } %>

            <div class="bg-white shadow rounded-lg p-6">
                <!-- Header -->
                <div class="flex justify-between items-center mb-6">
                    <h1 class="text-2xl font-bold">Profile Information</h1>
                    <% if (!isEditMode) { %>
                        <a href="?edit=true" 
                           class="px-4 py-2 bg-blue-500 text-white rounded hover:bg-blue-600 transition">
                            Edit Profile
                        </a>
                    <% } %>
                </div>

                <!-- Profile Form -->
                <form method="post" action="${pageContext.request.contextPath}/Profile" class="space-y-6">
                    <!-- Basic Info -->
                    <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
                        <div>
                            <label class="block text-gray-700 font-medium mb-2">Username</label>
                            <input type="text" value="<%= username %>" 
                                   class="w-full px-4 py-2 border rounded bg-gray-50" disabled>
                        </div>
                        <div>
                            <label class="block text-gray-700 font-medium mb-2">Email</label>
                            <input type="email" value="<%= email %>" 
                                   class="w-full px-4 py-2 border rounded bg-gray-50" disabled>
                        </div>
                    </div>

                    <!-- Personal Info -->
                    <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
                        <div>
                            <label class="block text-gray-700 font-medium mb-2">First Name</label>
                            <input type="text" name="firstName" value="<%= firstName %>" 
                                   class="w-full px-4 py-2 border rounded <%= isEditMode ? "" : "bg-gray-50" %>" 
                                   <%= isEditMode ? "" : "disabled" %>>
                        </div>
                        <div>
                            <label class="block text-gray-700 font-medium mb-2">Last Name</label>
                            <input type="text" name="lastName" value="<%= lastName %>" 
                                   class="w-full px-4 py-2 border rounded <%= isEditMode ? "" : "bg-gray-50" %>" 
                                   <%= isEditMode ? "" : "disabled" %>>
                        </div>
                        <div>
                            <label class="block text-gray-700 font-medium mb-2">Phone</label>
                            <input type="tel" name="phone" value="<%= phone %>" 
                                   class="w-full px-4 py-2 border rounded <%= isEditMode ? "" : "bg-gray-50" %>" 
                                   <%= isEditMode ? "" : "disabled" %>>
                        </div>
                    </div>

                    <!-- Address -->
                    <div class="space-y-4">
                        <h2 class="text-xl font-bold">Address Information</h2>
                        <div>
                            <label class="block text-gray-700 font-medium mb-2">Address Line 1</label>
                            <input type="text" name="address1" value="<%= addressLine1 %>" 
                                   class="w-full px-4 py-2 border rounded <%= isEditMode ? "" : "bg-gray-50" %>" 
                                   <%= isEditMode ? "" : "disabled" %>>
                        </div>
                        <div>
                            <label class="block text-gray-700 font-medium mb-2">Address Line 2</label>
                            <input type="text" name="address2" value="<%= addressLine2 %>" 
                                   class="w-full px-4 py-2 border rounded <%= isEditMode ? "" : "bg-gray-50" %>" 
                                   <%= isEditMode ? "" : "disabled" %>>
                        </div>
                        <div class="grid grid-cols-1 md:grid-cols-3 gap-4">
                            <div>
                                <label class="block text-gray-700 font-medium mb-2">Postal Code</label>
                                <input type="text" name="postalCode" value="<%= postalCode %>" 
                                       class="w-full px-4 py-2 border rounded <%= isEditMode ? "" : "bg-gray-50" %>" 
                                       <%= isEditMode ? "" : "disabled" %>>
                            </div>
                            <div>
                                <label class="block text-gray-700 font-medium mb-2">City</label>
                                <input type="text" name="city" value="<%= city %>" 
                                       class="w-full px-4 py-2 border rounded <%= isEditMode ? "" : "bg-gray-50" %>" 
                                       <%= isEditMode ? "" : "disabled" %>>
                            </div>
                            <div>
                                <label class="block text-gray-700 font-medium mb-2">Country</label>
                                <input type="text" name="country" value="<%= country %>" 
                                       class="w-full px-4 py-2 border rounded <%= isEditMode ? "" : "bg-gray-50" %>" 
                                       <%= isEditMode ? "" : "disabled" %>>
                            </div>
                        </div>
                    </div>
                    <div class="flex justify-end space-x-4">
                        <button type="submit" 
                                class="px-6 py-2 bg-red-500 text-white rounded hover:bg-red-800 transition">
                            Delete
                        </button>
                     </div>
                    <!-- Form Buttons -->
                    <% if (isEditMode) { %>
                        <div class="flex justify-end space-x-4">
                            <a href="profile.jsp" 
                               class="px-6 py-2 border border-gray-300 rounded hover:bg-gray-50 transition">
                                Cancel
                            </a>
                            <button type="submit" 
                                    class="px-6 py-2 bg-blue-500 text-white rounded hover:bg-blue-600 transition">
                                Save Changes
                            </button>
                        </div>
                    <% } %>
                </form>
            </div>
        </div>
    </main>

    <%@ include file="../common/footer.jsp" %>
</body>
</html>