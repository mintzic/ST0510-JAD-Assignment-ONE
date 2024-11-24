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
	        response.sendRedirect("../public/login.jsp");
	        return;
	    }
        // Check if we're in edit mode
        boolean isEditMode = "true".equals(request.getParameter("edit"));
        
        // Handle form submission
	    String successMessage = request.getParameter("success");
	    String errorMessage = request.getParameter("error");
	        
	 // Fetch profile data
	    Map<String, Object> profile = UserModel.getProfileById(userId);
	    
	    // Get values (they'll never be null now thanks to our UserModel changes)
	    String username = (String) profile.get("username");
	    String email = (String) profile.get("email");
	    String firstName = (String) profile.get("first_name");
	    String lastName = (String) profile.get("last_name");
	    String phone = (String) profile.get("contact_value");
	    if(phone == null){
	    	phone = "Not provided";
	    }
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
                <div class="mb-6 p-4 rounded-lg bg-red-50 border border-red-200 text-red-600">
                    <%= errorMessage %>
                </div>
            <% } %>
            <% if (successMessage != null && !successMessage.isEmpty()) { %>
                <div class="mb-6 p-4 rounded-lg bg-emerald-50 border border-emerald-200 text-emerald-600">
                    <%= successMessage %>
                </div>
            <% } %>

            <div class="bg-white rounded-lg shadow-sm p-6">
                <!-- Header -->
                <div class="flex justify-between items-center mb-8 border-b pb-4">
                    <h1 class="text-2xl font-bold text-gray-800">Profile Information</h1>
                    <% if (!isEditMode) { %>
                        <a href="${pageContext.request.contextPath}/member/bookingHistory.jsp" 
                           class="px-4 py-2 bg-yellow-400 text-black rounded-lg hover:bg-yellow-500 transition-colors">
                            Booking History
                        </a>
                        <a href="?edit=true" 
                           class="px-4 py-2 bg-yellow-400 text-black rounded-lg hover:bg-yellow-500 transition-colors">
                            Edit Profile
                        </a>
                    <% } %>
                </div>

                <form method="post" action="${pageContext.request.contextPath}/Profile" class="space-y-6">
                    <!-- Basic Info Section -->
                    <div class="space-y-6">
                        <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
                            <div>
                                <label class="block text-gray-700 font-medium mb-2">Username</label>
                                <input type="text" value="<%= username %>" 
                                       class="w-full px-4 py-3 rounded-lg border border-gray-200 bg-gray-50" disabled>
                            </div>
                            <div>
                                <label class="block text-gray-700 font-medium mb-2">Email</label>
                                <input type="email" value="<%= email %>" 
                                       class="w-full px-4 py-3 rounded-lg border border-gray-200 bg-gray-50" disabled>
                            </div>
                        </div>
                    </div>

                    <!-- Personal Info Section -->
                    <div class="space-y-6 pt-6 border-t">
                        <h2 class="text-xl font-bold text-gray-800">Personal Information</h2>
                        <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
                            <div>
                                <label class="block text-gray-700 font-medium mb-2">First Name</label>
                                <input type="text" name="firstName" value="<%= firstName %>" 
                                       class="w-full px-4 py-3 rounded-lg border border-gray-200 <%= isEditMode ? "" : "bg-gray-50" %>" 
                                       <%= isEditMode ? "" : "disabled" %>>
                            </div>
                            <div>
                                <label class="block text-gray-700 font-medium mb-2">Last Name</label>
                                <input type="text" name="lastName" value="<%= lastName %>" 
                                       class="w-full px-4 py-3 rounded-lg border border-gray-200 <%= isEditMode ? "" : "bg-gray-50" %>" 
                                       <%= isEditMode ? "" : "disabled" %>>
                            </div>
                            <div>
                                <label class="block text-gray-700 font-medium mb-2">Phone Number</label>
                                <input type="tel" name="phone" value="<%= phone %>" 
                                       class="w-full px-4 py-3 rounded-lg border border-gray-200 <%= isEditMode ? "" : "bg-gray-50" %>" 
                                       <%= isEditMode ? "" : "disabled" %>>
                            </div>
                        </div>
                    </div>

                    <!-- Address Section -->
                    <div class="space-y-6 pt-6 border-t">
                        <h2 class="text-xl font-bold text-gray-800">Address Information</h2>
                        <div class="space-y-6">
                            <div>
                                <label class="block text-gray-700 font-medium mb-2">Address Line 1</label>
                                <input type="text" name="address1" value="<%= addressLine1 %>" 
                                       class="w-full px-4 py-3 rounded-lg border border-gray-200 <%= isEditMode ? "" : "bg-gray-50" %>" 
                                       <%= isEditMode ? "" : "disabled" %>>
                            </div>
                            <div>
                                <label class="block text-gray-700 font-medium mb-2">Address Line 2</label>
                                <input type="text" name="address2" value="<%= addressLine2 %>" 
                                       class="w-full px-4 py-3 rounded-lg border border-gray-200 <%= isEditMode ? "" : "bg-gray-50" %>" 
                                       <%= isEditMode ? "" : "disabled" %>>
                            </div>
                            <div class="grid grid-cols-1 md:grid-cols-3 gap-6">
                                <div>
                                    <label class="block text-gray-700 font-medium mb-2">Postal Code</label>
                                    <input type="text" name="postalCode" value="<%= postalCode %>" 
                                           class="w-full px-4 py-3 rounded-lg border border-gray-200 <%= isEditMode ? "" : "bg-gray-50" %>" 
                                           <%= isEditMode ? "" : "disabled" %>>
                                </div>
                                <div>
                                    <label class="block text-gray-700 font-medium mb-2">City</label>
                                    <input type="text" name="city" value="<%= city %>" 
                                           class="w-full px-4 py-3 rounded-lg border border-gray-200 <%= isEditMode ? "" : "bg-gray-50" %>" 
                                           <%= isEditMode ? "" : "disabled" %>>
                                </div>
                                <div>
                                    <label class="block text-gray-700 font-medium mb-2">Country</label>
                                    <input type="text" name="country" value="<%= country %>" 
                                           class="w-full px-4 py-3 rounded-lg border border-gray-200 <%= isEditMode ? "" : "bg-gray-50" %>" 
                                           <%= isEditMode ? "" : "disabled" %>>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Form Actions -->
                    <% if (isEditMode) { %>
                        <div class="flex justify-end gap-4 pt-6 border-t">
                            <a href="profile.jsp" 
                               class="px-6 py-2 border border-gray-300 rounded-lg hover:bg-gray-50 transition-colors">
                                Cancel
                            </a>
                            <button type="submit" 
                                    class="px-6 py-2 bg-yellow-400 hover:bg-yellow-500 rounded-lg text-gray-800 font-semibold transition-colors">
                                Save Changes
                            </button>
                        </div>
                    <% } %>
                </form>

                <!-- Delete Account -->
                <div class="mt-12 pt-6 border-t">
                    <h2 class="text-xl font-bold text-gray-800 mb-4">Delete Account</h2>
                    <p class="text-gray-600 mb-4">Once you delete your account, there is no going back. Please be certain.</p>
						<form action="${pageContext.request.contextPath}/DeleteProfile?action=delete" method="post" onsubmit="return confirmDelete()">
						    <input type="hidden" name="action" value="delete">
						    <button type="submit" 
						            class="px-6 py-2 bg-red-600 text-white rounded-lg hover:bg-red-700 transition-colors">
						        Delete Account
						    </button>
						</form>
                </div>
            </div>
        </div>
    </main>
    <%@ include file="../common/footer.jsp" %>
    <script>
    function confirmDelete() {
        return confirm('Are you sure you want to delete your account? This action cannot be undone.');
    }
    </script>
</body>
</html>