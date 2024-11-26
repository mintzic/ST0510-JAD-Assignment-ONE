<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="models.BookingModel"%>
<%@ page import="models.UserModel" %>
<%@ page import="java.util.*"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Bookings - JanitorPro</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/tailwindcss/2.2.19/tailwind.min.css" rel="stylesheet">
</head>
<body class="bg-gray-50">
    <%@ include file="../common/navigation_public.jsp" %>

    <%
        List<Map<String, Object>> allBookings = BookingModel.getAllBookings(userId);
        List<Map<String, Object>> upcomingBookings = new ArrayList<>();
        List<Map<String, Object>> completedBookings = new ArrayList<>();
	    // Handle form submission
	    String successMessage = request.getParameter("success");
	    String errorMessage = request.getParameter("error");
        
        for (Map<String, Object> booking : allBookings) {
            String statusName = (String) booking.get("status_name");
            if (BookingModel.isCompletedBooking(statusName)) {
                completedBookings.add(booking);
            } else {
                upcomingBookings.add(booking);
            }
        }
    %>

    <main class="container mx-auto px-4 py-8">
            <% if (errorMessage != null && !errorMessage.isEmpty()) { %>
                <div class="mb-6 p-4 rounded-lg bg-red-50 border border-red-200 text-red-600">
                    <%= errorMessage %>
                </div>
            <% } %>
            <% if (successMessage != null && !successMessage.isEmpty()) { %>
                <div class="mb-6 p-4 rounded-lg bg-green-50 border border-emerald-200 text-emerald-600">
                    <%= successMessage %>
                </div>
            <% } %>
        <h1 class="text-3xl font-bold mb-8">My Bookings</h1>

        <!-- Upcoming Bookings Section -->
        <details open class="mb-8">
            <summary class="cursor-pointer p-4 bg-white rounded-lg shadow-sm border-b-2 border-yellow-500 text-lg font-medium">
                Upcoming Bookings (<%= upcomingBookings.size() %>)
            </summary>
            
            <div class="mt-4 space-y-6">
                <% if (upcomingBookings.isEmpty()) { %>
                    <div class="text-center py-12">
                        <h3 class="text-xl font-medium text-gray-900 mb-2">No upcoming bookings</h3>
                        <p class="text-gray-500 mb-6">Book a service to get started!</p>
                        <a href="services.jsp" 
                           class="inline-block px-6 py-3 bg-yellow-400 text-black font-bold rounded-full hover:bg-yellow-500 transition-colors">
                            Browse Services
                        </a>
                    </div>
                <% } else { 
                    for (Map<String, Object> booking : upcomingBookings) { %>
                        <div class="bg-white rounded-lg shadow-sm p-6">
                            <div class="flex items-start justify-between mb-4">
                                <div>
                                    <h3 class="text-lg font-bold"><%= booking.get("name") %></h3>
                                    <p class="text-gray-500">
                                        <%= booking.get("booking_reference") %> - 
                                        <%= booking.get("plan_name") %>
                                    </p>
                                </div>
                                <span class="inline-block px-3 py-1 bg-yellow-100 text-yellow-800 rounded-full text-sm">
                                    <%= booking.get("status_name") %>
                                </span>
                            </div>
                            
                            <div class="grid md:grid-cols-3 gap-4 mb-4">
                                <div>
                                    <p class="text-sm text-gray-500">Service Date</p>
                                    <p class="font-medium"><%= booking.get("service_date") %></p>
                                </div>
                                <div>
                                    <p class="text-sm text-gray-500">Duration</p>
                                    <p class="font-medium"><%= booking.get("hour") %> hours</p>
                                </div>
                                <div>
                                    <p class="text-sm text-gray-500">Total Amount</p>
                                    <p class="font-medium">$<%= String.format("%.2f", booking.get("total_price")) %></p>
                                </div>
                            </div>

                            <div class="flex gap-4">
                                <form action="cancelBooking.jsp" method="POST" class="inline">
                                    <input type="hidden" name="bookingId" value="<%= booking.get("booking_id") %>">
                                    <button type="submit" 
                                            class="text-red-600 hover:text-red-800 text-sm font-medium"
                                            onclick="return confirm('Are you sure you want to cancel this booking?')">
                                        Cancel Booking
                                    </button>
                                </form>
                            </div>
                        </div>
                    <% }
                } %>
            </div>
        </details>

        <!-- Completed Bookings Section -->
        <details class="mb-8">
            <summary class="cursor-pointer p-4 bg-white rounded-lg shadow-sm border-b-2 border-gray-200 text-lg font-medium hover:border-gray-300">
                Completed Bookings (<%= completedBookings.size() %>)
            </summary>
            
            <div class="mt-4 space-y-6">
                <% if (completedBookings.isEmpty()) { %>
                    <div class="text-center py-12">
                        <h3 class="text-xl font-medium text-gray-900">No completed bookings yet</h3>
                    </div>
                <% } else { 
                    for (Map<String, Object> booking : completedBookings) { %>
                        <div class="bg-white rounded-lg shadow-sm p-6">
                            <!-- Similar booking card structure as above -->
                            <div class="flex items-start justify-between mb-4">
                                <div>
                                    <h3 class="text-lg font-bold"><%= booking.get("name") %></h3>
                                    <p class="text-gray-500">
                                        <%= booking.get("booking_reference") %> - 
                                        <%= booking.get("plan_name") %>
                                    </p>
                                </div>
                                <span class="inline-block px-3 py-1 bg-green-100 text-green-800 rounded-full text-sm">
                                    <%= booking.get("status_name") %>
                                </span>
                            </div>
                            
                            <div class="grid md:grid-cols-3 gap-4">
                                <div>
                                    <p class="text-sm text-gray-500">Service Date</p>
                                    <p class="font-medium"><%= booking.get("service_date") %></p>
                                </div>
                                <div>
                                    <p class="text-sm text-gray-500">Duration</p>
                                    <p class="font-medium"><%= booking.get("hour") %> hours</p>
                                </div>
                                <div>
                                    <p class="text-sm text-gray-500">Total Amount</p>
                                    <p class="font-medium">$<%= String.format("%.2f", booking.get("total_price")) %></p>
                                </div>
                            </div>
                        </div>
                    <% }
                } %>
            </div>
        </details>
    </main>
</body>
</html>