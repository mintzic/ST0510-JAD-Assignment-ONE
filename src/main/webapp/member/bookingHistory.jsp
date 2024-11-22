<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="models.BookingModel"%>
<%@ page import="java.util.*"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Bookings - JanitorPro</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/tailwindcss/2.2.19/tailwind.min.css" rel="stylesheet">
    <script src="https://cdnjs.cloudflare.com/ajax/libs/alpinejs/2.3.0/alpine.js"></script>
</head>
<body class="bg-gray-50">
    <%@ include file="../common/navigation_public.jsp" %>

    <%
        // Check if user is logged in
        if (session.getAttribute("userId") == null) {
            response.sendRedirect("login.jsp");
            return;
        }
        
        int userId = (int) session.getAttribute("userId");
        
        // Get bookings
        List<Map<String, Object>> upcomingBookings = BookingModel.getUpcomingBookings(userId);
        List<Map<String, Object>> pastBookings = BookingModel.getPastBookings(userId);
    %>

    <main class="container mx-auto px-4 py-8" x-data="{ activeTab: 'upcoming' }">
        <h1 class="text-3xl font-bold mb-8">My Bookings</h1>

        <!-- Booking Tabs -->
        <div class="mb-8">
            <div class="border-b border-gray-200">
                <nav class="flex -mb-px">
                    <button @click="activeTab = 'upcoming'"
                            :class="{'border-yellow-500 text-yellow-600': activeTab === 'upcoming',
                                    'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300': activeTab !== 'upcoming'}"
                            class="w-1/2 py-4 px-1 text-center border-b-2 font-medium text-sm">
                        Upcoming Bookings
                        <span class="ml-2 bg-gray-100 text-gray-700 py-1 px-2 rounded-full">
                            <%= upcomingBookings.size() %>
                        </span>
                    </button>
                    <button @click="activeTab = 'past'"
                            :class="{'border-yellow-500 text-yellow-600': activeTab === 'past',
                                    'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300': activeTab !== 'past'}"
                            class="w-1/2 py-4 px-1 text-center border-b-2 font-medium text-sm">
                        Past Bookings
                        <span class="ml-2 bg-gray-100 text-gray-700 py-1 px-2 rounded-full">
                            <%= pastBookings.size() %>
                        </span>
                    </button>
                </nav>
            </div>
        </div>

        <!-- Upcoming Bookings -->
        <div x-show="activeTab === 'upcoming'">
            <% if (upcomingBookings.isEmpty()) { %>
                <div class="text-center py-12">
                    <h3 class="text-xl font-medium text-gray-900 mb-2">No upcoming bookings</h3>
                    <p class="text-gray-500 mb-6">Book a service to get started!</p>
                    <a href="services.jsp" 
                       class="inline-block px-6 py-3 bg-yellow-400 text-black font-bold rounded-full hover:bg-yellow-500 transition-colors">
                        Browse Services
                    </a>
                </div>
            <% } else { %>
                <div class="space-y-6">
                    <% for (Map<String, Object> booking : upcomingBookings) { %>
                        <div class="bg-white rounded-lg shadow-sm p-6">
                            <div class="flex items-start justify-between mb-4">
                                <div>
                                    <h3 class="text-lg font-bold"><%= booking.get("service_name") %></h3>
                                    <p class="text-gray-500"><%= booking.get("property_type") %></p>
                                </div>
                                <div class="text-right">
                                    <span class="inline-block px-3 py-1 bg-yellow-100 text-yellow-800 rounded-full text-sm">
                                        <%= booking.get("status_name") %>
                                    </span>
                                </div>
                            </div>
                            
                            <div class="grid md:grid-cols-3 gap-4 mb-4">
                                <div>
                                    <p class="text-sm text-gray-500">Date & Time</p>
                                    <p class="font-medium">
                                        <%= booking.get("booking_date") %><br>
                                        <%= booking.get("booking_time") %>
                                    </p>
                                </div>
                                <div>
                                    <p class="text-sm text-gray-500">Duration</p>
                                    <p class="font-medium"><%= booking.get("hours") %> hours</p>
                                </div>
                                <div>
                                    <p class="text-sm text-gray-500">Total Amount</p>
                                    <p class="font-medium">$<%= booking.get("total_price") %></p>
                                </div>
                            </div>

                            <div class="flex gap-4">
                                <button onclick="rescheduleBooking(<%= booking.get("booking_id") %>)"
                                        class="text-blue-600 hover:text-blue-800 text-sm font-medium">
                                    Reschedule
                                </button>
                                <button onclick="cancelBooking(<%= booking.get("booking_id") %>)"
                                        class="text-red-600 hover:text-red-800 text-sm font-medium">
                                    Cancel Booking
                                </button>
                            </div>
                        </div>
                    <% } %>
                </div>
            <% } %>
        </div>

        <!-- Past Bookings -->
        <div x-show="activeTab === 'past'">
            <% if (pastBookings.isEmpty()) { %>
                <div class="text-center py-12">
                    <h3 class="text-xl font-medium text-gray-900">No past bookings</h3>
                </div>
            <% } else { %>
                <div class="space-y-6">
                    <% for (Map<String, Object> booking : pastBookings) { %>
                        <div class="bg-white rounded-lg shadow-sm p-6">
                            <div class="flex items-start justify-between mb-4">
                                <div>
                                    <h3 class="text-lg font-bold"><%= booking.get("service_name") %></h3>
                                    <p class="text-gray-500"><%= booking.get("property_type") %></p>
                                </div>
                                <span class="inline-block px-3 py-1 bg-gray-100 text-gray-800 rounded-full text-sm">
                                    <%= booking.get("status_name") %>
                                </span>
                            </div>
                            
                            <div class="grid md:grid-cols-3 gap-4 mb-4">
                                <div>
                                    <p class="text-sm text-gray-500">Date & Time</p>
                                    <p class="font-medium">
                                        <%= booking.get("booking_date") %><br>
                                        <%= booking.get("booking_time") %>
                                    </p>
                                </div>
                                <div>
                                    <p class="text-sm text-gray-500">Duration</p>
                                    <p class="font-medium"><%= booking.get("hours") %> hours</p>
                                </div>
                                <div>
                                    <p class="text-sm text-gray-500">Total Amount</p>
                                    <p class="font-medium">$<%= booking.get("total_price") %></p>
                                </div>
                            </div>

                            <div class="flex gap-4">
                                <a href="feedback.jsp?bookingId=<%= booking.get("booking_id") %>" 
                                   class="text-yellow-600 hover:text-yellow-800 text-sm font-medium">
                                    Leave Feedback
                                </a>
                                <button onclick="bookAgain(<%= booking.get("service_id") %>)"
                                        class="text-green-600 hover:text-green-800 text-sm font-medium">
                                    Book Again
                                </button>
                            </div>
                        </div>
                    <% } %>
                </div>
            <% } %>
        </div>
    </main>

    <script>
        function rescheduleBooking(bookingId) {
            if (confirm('Do you want to reschedule this booking?')) {
                window.location.href = `rescheduleBooking.jsp?bookingId=${bookingId}`;
            }
        }

        function cancelBooking(bookingId) {
            if (confirm('Are you sure you want to cancel this booking?')) {
                const form = document.createElement('form');
                form.method = 'POST';
                form.action = 'cancelBooking.jsp';
                
                const input = document.createElement('input');
                input.type = 'hidden';
                input.name = 'bookingId';
                input.value = bookingId;
                
                form.appendChild(input);
                document.body.appendChild(form);
                form.submit();
            }
        }

        function bookAgain(serviceId) {
            window.location.href = `booking.jsp?serviceId=${serviceId}`;
        }
    </script>
</body>
</html>