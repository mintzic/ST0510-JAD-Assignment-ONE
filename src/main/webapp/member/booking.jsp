<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="models.ServiceModel"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Book Service - JanitorPro</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/tailwindcss/2.2.19/tailwind.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/flatpickr/4.6.13/flatpickr.min.css">
</head>
<body class="bg-gray-50">
    <%@ include file="../common/navigation_public.jsp" %>

    <%
	    if (session.getAttribute("userId") == null) {
	        response.sendRedirect("../public/login.jsp");
	        return;
	    }
        // Get service details from request
        String serviceId = request.getParameter("serviceId");
        ServiceModel service = null;
        if (serviceId != null) {
            service = ServiceModel.getServiceById(Integer.parseInt(serviceId));
        }
        
        if (service == null) {
            response.sendRedirect("services.jsp");
            return;
        }

        // Get any error messages
        String error = (String) request.getAttribute("error");
    %>

       <main class="container mx-auto px-4 py-8">
        <!-- Service Details Header -->
        <div class="bg-white rounded-lg shadow-sm p-6 mb-8">
            <h1 class="text-3xl font-bold text-gray-800 mb-4"><%=service.getName()%></h1>
            <p class="text-gray-600 mb-4"><%=service.getDescription()%></p>
            <p class="text-xl font-bold text-emerald-600">$<%=service.getRate()%>/hr</p>
        </div>

        <% if (error != null && !error.isEmpty()) { %>
            <div class="mb-6 p-4 rounded-lg bg-red-50 border border-red-200 text-red-600">
                <%= error %>
            </div>
        <% } %>

        <div class="grid grid-cols-1 lg:grid-cols-2 gap-8">
            <!-- Left Column - Booking Form -->
            <div class="space-y-6">
                <form method="POST" id="bookingForm" class="space-y-6">
                    <input type="hidden" name="serviceId" value="<%=serviceId%>">
                    <input type="hidden" name="categoryId" value="<%=service.getCategoryId()%>">
                    
                    <!-- Plan Selection -->
                    <div class="bg-white rounded-lg shadow-sm p-6">
                        <h2 class="text-xl font-bold text-gray-800 mb-6">Select your cleaning plan</h2>
                        <div class="space-y-4">
                            <label class="block p-4 border rounded-lg hover:border-yellow-400 cursor-pointer transition-colors">
                                <div class="flex items-center">
                                    <input type="radio" name="service_type" value="oneoff" required 
                                           class="w-4 h-4 text-yellow-400 border-gray-300 focus:ring-yellow-500">
                                    <div class="ml-4">
                                        <span class="font-semibold text-gray-800 block">One-off Clean</span>
                                        <span class="text-gray-600 text-sm">Single cleaning service</span>
                                    </div>
                                </div>
                            </label>

                            <label class="block p-4 border rounded-lg hover:border-yellow-400 cursor-pointer transition-colors">
                                <div class="flex items-center">
                                    <input type="radio" name="service_type" value="weekly" required 
                                           class="w-4 h-4 text-yellow-400 border-gray-300 focus:ring-yellow-500">
                                    <div class="ml-4">
                                        <span class="font-semibold text-gray-800 block">Weekly</span>
                                        <span class="text-gray-600 text-sm">Scheduled cleaning service</span>
                                    </div>
                                </div>
                            </label>
                            
                            <label class="block p-4 border rounded-lg hover:border-yellow-400 cursor-pointer transition-colors">
                                <div class="flex items-center">
                                    <input type="radio" name="service_type" value="biweekly" required 
                                           class="w-4 h-4 text-yellow-400 border-gray-300 focus:ring-yellow-500">
                                    <div class="ml-4">
                                        <span class="font-semibold text-gray-800 block">Bi-Weekly</span>
                                        <span class="text-gray-600 text-sm">Scheduled cleaning service</span>
                                    </div>
                                </div>
                            </label>
                        </div>
                    </div>

                    <!-- Date and Time Selection -->
                    <div class="bg-white rounded-lg shadow-sm p-6">
                        <h2 class="text-xl font-bold text-gray-800 mb-6">Schedule Service</h2>
                        <div class="space-y-4">
                            <div>
                                <label class="block text-gray-700 font-medium mb-2">Select Date</label>
                                <input type="date" name="date" required min="<%= java.time.LocalDate.now() %>"
                                       class="w-full px-4 py-3 rounded-lg border border-gray-200 focus:ring-2 focus:ring-yellow-200 focus:border-yellow-400">
                            </div>

                            <div>
                                <label class="block text-gray-700 font-medium mb-2">Select Time</label>
                                <select name="time" required 
                                        class="w-full px-4 py-3 rounded-lg border border-gray-200 focus:ring-2 focus:ring-yellow-200 focus:border-yellow-400">
                                    <option value="">Choose a time</option>
                                    <option value="09:00">9:00 AM</option>
                                    <option value="10:00">10:00 AM</option>
                                    <option value="11:00">11:00 AM</option>
                                    <option value="13:00">1:00 PM</option>
                                    <option value="14:00">2:00 PM</option>
                                    <option value="15:00">3:00 PM</option>
                                </select>
                            </div>

                            <div>
                                <label class="block text-gray-700 font-medium mb-2">Duration</label>
                                <select name="hours" required 
                                        class="w-full px-4 py-3 rounded-lg border border-gray-200 focus:ring-2 focus:ring-yellow-200 focus:border-yellow-400">
                                    <option value="">Select duration</option>
                                    <option value="2">2 hours</option>
                                    <option value="3">3 hours</option>
                                    <option value="4">4 hours</option>
                                    <option value="5">5 hours</option>
                                </select>
                            </div>
                        </div>
                    </div>
                </form>
            </div>

            <!-- Right Column - Summary -->
            <div class="lg:sticky lg:top-8">
                <div class="bg-white rounded-lg shadow-sm p-6">
                    <h2 class="text-xl font-bold text-gray-800 mb-6">Booking Summary</h2>
                    <div class="space-y-4">
                        <div class="flex justify-between py-2 border-b">
                            <span class="text-gray-600">Service</span>
                            <span class="font-medium"><%=service.getName()%></span>
                        </div>
                        <div class="flex justify-between py-2 border-b">
                            <span class="text-gray-600">Rate per hour</span>
                            <span class="font-medium">$<%=service.getRate()%></span>
                        </div>

                        <div class="pt-4 text-sm text-gray-500 space-y-2">
                            <p>* Final price will be calculated based on duration</p>
                            <p>* Minimum booking duration is 2 hours</p>
                            <p>* Additional charges may apply for specific requirements</p>
                        </div>

                        <div class="pt-6 space-y-4">
                            <button type="submit" form="bookingForm" formaction="${pageContext.request.contextPath}/BookingUser"
                                    class="w-full py-3 bg-yellow-400 hover:bg-yellow-500 rounded-lg text-gray-800 font-semibold transition-colors">
                                Book Now
                            </button>
                            
                            <button type="submit" form="bookingForm" formaction="${pageContext.request.contextPath}/CartUser?userId=${userId}"
                                    class="w-full py-3 bg-gray-100 hover:bg-gray-200 rounded-lg text-gray-800 font-semibold transition-colors">
                                Add to Cart
                            </button>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </main>
</body>
</html>