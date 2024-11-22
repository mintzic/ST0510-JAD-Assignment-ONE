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

    <main class="container mx-auto px-4 py-7">
        <!-- Service Details Header -->
        <div class="bg-white rounded-lg p-6 mb-8">
            <h1 class="text-3xl font-bold mb-4"><%=service.getName()%></h1>
            <p class="text-gray-600 mb-4"><%=service.getDescription()%></p>
            <p class="text-xl font-bold text-green-500">$<%=service.getRate()%>/hr</p>
        </div>

        <% if (error != null && !error.isEmpty()) { %>
            <div class="bg-red-100 border border-red-400 text-red-700 px-4 py-3 rounded relative mb-4">
                <%= error %>
            </div>
        <% } %>

        <!-- Single form that handles both booking and cart actions -->
        <form method="POST" class="grid grid-cols-1 md:grid-cols-2 gap-8">
            <input type="hidden" name="serviceId" value="<%=serviceId%>">
            
            <!-- Left Column - Booking Options -->
            <div class="space-y-8">
                <!-- Plan Selection -->
                <div>
                    <h2 class="text-2xl font-bold mb-4">Select your cleaning plan</h2>
                    <div class="space-y-4">
                        <label class="block bg-white rounded-lg p-6 cursor-pointer hover:shadow-lg transition-all">
                            <input type="radio" name="plan" value="subscription" class="hidden" required>
                            <div class="flex items-center justify-between">
                                <div>
                                    <h3 class="text-xl font-bold">Subscription</h3>
                                    <p class="text-gray-600">Regular cleaning service at a discounted rate</p>
                                </div>
                                <div class="w-6 h-6 border-2 rounded-full flex items-center justify-center group-hover:border-green-500"></div>
                            </div>
                        </label>

                        <label class="block bg-white rounded-lg p-6 cursor-pointer hover:shadow-lg transition-all">
                            <input type="radio" name="plan" value="oneoff" class="hidden" required>
                            <div class="flex items-center justify-between">
                                <div>
                                    <h3 class="text-xl font-bold">One-off</h3>
                                    <p class="text-gray-600">Single cleaning service, no commitment</p>
                                </div>
                                <div class="w-6 h-6 border-2 rounded-full flex items-center justify-center group-hover:border-green-500"></div>
                            </div>
                        </label>
                    </div>
                </div>

                <!-- Frequency Selection -->
                <div>
                    <h2 class="text-2xl font-bold mb-4">How often do you need a cleaner?</h2>
                    <div class="grid grid-cols-2 gap-4">
                        <label class="block bg-white rounded-lg p-4 cursor-pointer hover:shadow-lg transition-all text-center">
                            <input type="radio" name="frequency" value="weekly" class="hidden" required>
                            <span class="text-xl font-medium">Weekly</span>
                        </label>
                        <label class="block bg-white rounded-lg p-4 cursor-pointer hover:shadow-lg transition-all text-center">
                            <input type="radio" name="frequency" value="biweekly" class="hidden" required>
                            <span class="text-xl font-medium">Bi-weekly</span>
                        </label>
                    </div>
                </div>

                <!-- Booking Details -->
                <div class="grid grid-cols-1 gap-6">
                    <div>
                        <h2 class="text-2xl font-bold mb-4">Booking Details</h2>
                        <div class="space-y-4">
                            <!-- Date Selection -->
                            <div>
                                <label class="block text-sm font-medium text-gray-700 mb-2">Select Date</label>
                                <input type="date" name="date" required
                                       min="<%= java.time.LocalDate.now() %>"
                                       class="w-full bg-white rounded-lg py-4 px-6">
                            </div>

                            <!-- Time Selection -->
                            <div>
                                <label class="block text-sm font-medium text-gray-700 mb-2">Select Time</label>
                                <select name="time" required class="w-full bg-white rounded-lg py-4 px-6">
                                    <option value="">Choose a time</option>
                                    <option value="09:00">9:00 AM</option>
                                    <option value="10:00">10:00 AM</option>
                                    <option value="11:00">11:00 AM</option>
                                    <option value="13:00">1:00 PM</option>
                                    <option value="14:00">2:00 PM</option>
                                    <option value="15:00">3:00 PM</option>
                                </select>
                            </div>

                            <!-- Property Type -->
                            <div>
                                <label class="block text-sm font-medium text-gray-700 mb-2">Property Type</label>
                                <select name="propertyType" required class="w-full bg-white rounded-lg py-4 px-6">
                                    <option value="">Select property type</option>
                                    <option value="house">House</option>
                                    <option value="apartment">Apartment</option>
                                    <option value="office">Office</option>
                                </select>
                            </div>

                            <!-- Cleaning Hours -->
                            <div>
                                <label class="block text-sm font-medium text-gray-700 mb-2">Duration</label>
                                <select name="hours" required class="w-full bg-white rounded-lg py-4 px-6">
                                    <option value="">Select duration</option>
                                    <option value="2">2 hours</option>
                                    <option value="3">3 hours</option>
                                    <option value="4">4 hours</option>
                                    <option value="5">5 hours</option>
                                </select>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Right Column - Booking Summary -->
            <div class="space-y-8">
                <div class="bg-white rounded-lg p-6 sticky top-4">
                    <h2 class="text-2xl font-bold mb-6">Booking Summary</h2>
                    <div class="space-y-4">
                        <div class="flex justify-between items-center py-2">
                            <span class="font-medium text-gray-600">Service:</span>
                            <span class="font-bold"><%=service.getName()%></span>
                        </div>
                        <div class="flex justify-between items-center py-2">
                            <span class="font-medium text-gray-600">Rate per hour:</span>
                            <span class="font-bold">$<%=service.getRate()%></span>
                        </div>
                        <div class="border-t pt-4 mt-4">
                            <p class="text-sm text-gray-500 mb-4">
                                * Final price will be calculated based on the duration selected<br>
                                * Additional charges may apply for specific requirements<br>
                                * Minimum booking duration is 2 hours
                            </p>
                        </div>

                        <!-- Modified Action Buttons -->
                        <div class="flex flex-col gap-4 pt-4">
                            <!-- Book Now button -->
                            <button type="submit" name="action" value="book" 
                                    formaction="${pageContext.request.contextPath}/BookingUser"
                                    class="w-full px-8 py-3 bg-yellow-400 text-black font-bold rounded-full hover:bg-yellow-500 transition-colors">
                                Book Now
                            </button>
                            
                            <!-- Add to Cart button -->
                            <button type="submit" name="action" value="cart"
                                    formaction="${pageContext.request.contextPath}/CartUser"
                                    class="w-full px-8 py-3 bg-gray-200 text-gray-800 font-bold rounded-full hover:bg-gray-300 transition-colors">
                                Add to Cart
                            </button>
                        </div>
                    </div>
                </div>
            </div>
        </form>
    </main>
</body>
</html>