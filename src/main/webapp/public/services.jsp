<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="models.ServiceModel"%>
<%@ page import="java.util.*"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Services - JanitorPro</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/tailwindcss/2.2.19/tailwind.min.css" rel="stylesheet">
    <script src="https://cdnjs.cloudflare.com/ajax/libs/alpinejs/2.3.0/alpine.js"></script>
</head>
<body class="bg-gray-50">
    <%@ include file="../common/navigation_public.jsp" %>
    
    <!-- Main Content Section -->
    <section class="container mx-auto px-4 py-7">
        <div class="text-center mb-12">
            <div class="inline-block px-6 py-2 bg-[#FCD34D] rounded-full text-black mb-4">
                <span id="viewTitle">Categories</span>
            </div>
            <h2 class="text-4xl font-bold">Our Services</h2>
        </div>

        <!-- Categories Grid -->
        <div id="categoriesView" class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-8">
            <% 
            List<Map<String, Object>> categories = ServiceModel.getServicesCategory();
            for (Map<String, Object> category : categories) { 
            %>
                <div 
                    class="bg-white rounded-lg p-6 shadow-sm hover:shadow-md transition-shadow cursor-pointer"
                    onclick="showServices(<%= category.get("category_id") %>, '<%= category.get("name") %>')"
                >
                    <div class="flex justify-between items-start mb-4">
                        <h3 class="text-2xl font-bold"><%= category.get("name") %></h3>
                        <div class="w-10 h-10 bg-yellow-100 rounded-full flex items-center justify-center">
                            <svg class="w-6 h-6 text-yellow-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"></path>
                            </svg>
                        </div>
                    </div>
                    <p class="text-gray-600"><%= category.get("description") %></p>
                </div>
            <% } %>

            <!-- See All Services Card -->
            <div 
                class="bg-orange-400 rounded-lg p-6 flex items-center justify-center cursor-pointer hover:bg-amber-300 transition-colors"
                onclick="showAllServices()"
            >
                <span class="text-2xl font-bold text-black">See all services</span>
            </div>
        </div>

		<!-- Services Grid -->
		<div id="servicesView" class="hidden grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-8">
		    <% 
		    List<Map<String, Object>> services = ServiceModel.getAllServices();
		    for (Map<String, Object> service : services) { 
		        String assetUrl = service.get("asset_url") != null ? 
		            (String)service.get("asset_url") : 
		            request.getContextPath() + "/assets/images/default-service.jpg"; // Add a default image
		    %>
		        <div class="service-card bg-white rounded-lg overflow-hidden shadow-sm hover:shadow-md transition-shadow" 
		             data-category="<%= service.get("category_id") %>">
		            <!-- Add image section -->
		            <div class="w-full h-48 overflow-hidden">
		                <img src="<%= assetUrl %>" 
		                     alt="<%= service.get("name") %>"
		                     class="w-full h-full object-cover">
		            </div>
		            
		            <div class="p-6">
		                <div class="flex justify-between items-start mb-4">
		                    <h3 class="text-2xl font-bold"><%= service.get("name") %></h3>
		                    <div class="bg-green-100 px-3 py-1 rounded-full">
		                        <span class="text-green-800">$<%= service.get("rate") %>/hr</span>
		                    </div>
		                </div>
		                <p class="text-gray-600 mb-4"><%= service.get("description") %></p>
		                <div class="flex justify-between items-center">
		                    <form method="post" action="${pageContext.request.contextPath}/member/booking.jsp">
		                        <input type="hidden" name="serviceId" value="<%= service.get("service_id") %>">
		                        <button type="submit" class="bg-yellow-400 hover:bg-yellow-500 text-black px-4 py-2 rounded-lg transition-colors">
		                            Book Now
		                        </button>
		                    </form>
		                </div>
		            </div>
		        </div>
		    <% } %>
		</div>

        <!-- Back Button -->
        <div id="backButton" class="hidden mt-8 text-center">
            <button 
                class="bg-gray-200 hover:bg-gray-300 text-gray-800 px-6 py-2 rounded-lg transition-colors"
                onclick="showCategories()"
            >
                Back to Categories
            </button>
        </div>
    </section>

    <script>
        function showServices(categoryId, categoryName) {
            document.getElementById('categoriesView').classList.add('hidden');
            document.getElementById('servicesView').classList.remove('hidden');
            document.getElementById('backButton').classList.remove('hidden');
            document.getElementById('viewTitle').textContent = categoryName;

            // Show only services for selected category
            const services = document.getElementsByClassName('service-card');
            for (let service of services) {
                if (service.dataset.category == categoryId) {
                    service.classList.remove('hidden');
                } else {
                    service.classList.add('hidden');
                }
            }
        }

        function showAllServices() {
            document.getElementById('categoriesView').classList.add('hidden');
            document.getElementById('servicesView').classList.remove('hidden');
            document.getElementById('backButton').classList.remove('hidden');
            document.getElementById('viewTitle').textContent = 'All Services';

            // Show all services
            const services = document.getElementsByClassName('service-card');
            for (let service of services) {
                service.classList.remove('hidden');
            }
        }

        function showCategories() {
            document.getElementById('categoriesView').classList.remove('hidden');
            document.getElementById('servicesView').classList.add('hidden');
            document.getElementById('backButton').classList.add('hidden');
            document.getElementById('viewTitle').textContent = 'Categories';
        }

        function bookService(serviceId) {
            window.location.href = `bookService.jsp?serviceId=${serviceId}`;
        }
    </script>
</body>
</html>