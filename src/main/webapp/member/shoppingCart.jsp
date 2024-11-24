<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="models.BookingModel"%>
<%@ page import="models.ServiceModel"%>
<%@ page import="java.util.*"%>
<%@ page import="java.time.format.DateTimeFormatter"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Cart - JanitorPro</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/tailwindcss/2.2.19/tailwind.min.css" rel="stylesheet">
</head>
<body class="bg-gray-50">
    <%@ include file="../common/navigation_public.jsp" %>
    
    <%
        // Check if user is logged in
        //if (session.getAttribute("userId") == null) {
            //response.sendRedirect("login.jsp");
            //return;
        //}
        
        //int userId = (int) session.getAttribute("userId");
        int userId = 1;
        List<Map<String, Object>> cartItems = BookingModel.getCartItems(userId);
        //List<Map<String, Object>> recommendedServices = BookingModel.getRecommendedServices(userId);
        
        // Calculate totals
        double subtotal = 0;
        for (Map<String, Object> item : cartItems) {
            subtotal += ((Number) item.get("total_price")).doubleValue();
        }
        double discount = BookingModel.calculateDiscount(cartItems);
        double discountAmount = subtotal * discount;
        double total = subtotal - discountAmount;
    %>

    <main class="container mx-auto px-4 py-8">
        <h1 class="text-3xl font-bold mb-8">Your Cart</h1>

        <div class="grid grid-cols-1 lg:grid-cols-3 gap-8">
            <!-- Cart Items -->
            <div class="lg:col-span-2">
                <% if (cartItems.isEmpty()) { %>
                    <div class="bg-white rounded-lg p-8 text-center">
                        <h2 class="text-2xl font-bold mb-4">Your cart is empty</h2>
                        <p class="text-gray-600 mb-6">Browse our services and add some to your cart!</p>
                        <a href="services.jsp" 
                           class="inline-block px-6 py-3 bg-yellow-400 text-black font-bold rounded-full hover:bg-yellow-500 transition-colors">
                            View Services
                        </a>
                    </div>
                <% } else { %>
                    <div class="space-y-4">
                        <% for (Map<String, Object> item : cartItems) { 
                        	String serviceDate = null;
                            String dateString = item.get("service_date").toString();
                            java.time.LocalDateTime dateTime = java.time.LocalDateTime.parse(dateString);
                            java.time.format.DateTimeFormatter formatter = java.time.format.DateTimeFormatter.ofPattern("yyyy-MM-dd h a");
                            serviceDate = dateTime.format(formatter);

                        %>
                            <div class="bg-white rounded-lg p-6 shadow-sm">
                                <div class="flex justify-between items-start mb-4">
                                    <div>
                                        <h3 class="text-xl font-bold"><%=item.get("name")%></h3>
                                        <p class="text-gray-600"><%=item.get("description")%></p>
                                        <% if (item.get("special_requests") != null) { %>
                                            <p class="text-sm text-gray-500 mt-2">
                                                Special Requests: <%=item.get("special_requests")%>
                                            </p>
                                        <% } %>
                                    </div>
                                    <button onclick="removeItem(<%=item.get("booking_id")%>)" 
                                            class="text-red-500 hover:text-red-700">
                                        Remove
                                    </button>
                                </div>
                                
                                <div class="flex justify-between items-center">
                                    <div class="space-y-1">
                                        <p>Date & Time: <%=serviceDate%></p>
                                        <p>Hours: <%=item.get("hour")%></p>
                                        <p>Plan: <%=item.get("plan_name")%></p>
                                    </div>
                                    <div class="text-right">
                                        <p class="text-lg font-bold">$<%=String.format("%.2f", item.get("total_price"))%></p>
                                        <p class="text-sm text-gray-500">
                                            Rate: $<%=item.get("rate")%>/hr
                                            <% if (!((Number) item.get("rate_modifier")).equals(1.0)) { %>
                                                (<%=String.format("%.0f", (1 - ((Number) item.get("rate_modifier")).doubleValue()) * 100)%>% off)
                                            <% } %>
                                        </p>
                                    </div>
                                </div>
                            </div>
                        <% } %>
                    </div>
                <% } %>

                <!-- Recommended Services -->
<%--                 <% if (!recommendedServices.isEmpty()) { %>
                    <div class="mt-8">
                        <h2 class="text-2xl font-bold mb-4">Recommended Services</h2>
                        <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
                            <% for (Map<String, Object> service : recommendedServices) { %>
                                <div class="bg-white rounded-lg p-6 shadow-sm">
                                    <h3 class="text-lg font-bold mb-2"><%=service.get("name")%></h3>
                                    <p class="text-gray-600 mb-4"><%=service.get("description")%></p>
                                    <div class="flex justify-between items-center">
                                        <span class="text-green-500 font-bold">$<%=service.get("rate")%>/hr</span>
                                        <a href="booking.jsp?serviceId=<%=service.get("service_id")%>" 
                                           class="px-4 py-2 bg-yellow-400 text-black rounded-full hover:bg-yellow-500 transition-colors">
                                            Book Now
                                        </a>
                                    </div>
                                </div>
                            <% } %>
                        </div>
                    </div>
                <% } %>
            </div> --%>

            <!-- Order Summary -->
            <div class="lg:col-span-1">
                <div class="bg-white rounded-lg p-6 shadow-sm sticky top-4 mt-7">
                    <h2 class="text-2xl font-bold mb-6">Order Summary</h2>
                    
                    <div class="space-y-4">
                        <div class="flex justify-between">
                            <span>Subtotal</span>
                            <span>$<%=String.format("%.2f", subtotal)%></span>
                        </div>
                        
                        <% if (discount > 0) { %>
                            <div class="flex justify-between text-green-500">
                                <span>Discount (<%=String.format("%.0f", discount * 100)%>%)</span>
                                <span>-$<%=String.format("%.2f", discountAmount)%></span>
                            </div>
                        <% } %>
                        
                        <div class="flex justify-between font-bold text-lg pt-4 border-t">
                            <span>Total</span>
                            <span>$<%=String.format("%.2f", total)%></span>
                        </div>
                    </div>

                    <% if (!cartItems.isEmpty()) { %>
                    <form action="${pageContext.request.contextPath}/member/bookingSuccess.jsp">
                    	<button onclick="checkout()" 
                            class="w-full mt-6 px-6 py-3 bg-yellow-400 text-black font-bold rounded-full hover:bg-yellow-500 transition-colors">
                        	Proceed to Checkout
                        </button>
                    </form>
                    <% } %>
                </div>
            </div>
        </div>
    </main>

    <script>
        function removeItem(bookingId) {
            if (confirm('Are you sure you want to remove this item?')) {
                fetch('${pageContext.request.contextPath}/RemoveFromCart', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/x-www-form-urlencoded',
                    },
                    body: 'bookingId=' + bookingId
                })
                .then(response => {
                    if (response.ok) {
                        window.location.reload();
                    } else {
                        alert('Failed to remove item from cart');
                    }
                })
                .catch(error => {
                    console.error('Error:', error);
                    alert('An error occurred while removing the item');
                });
            }
        }

        function checkout() {
            window.location.href = '${pageContext.request.contextPath}/member/checkout.jsp';
        }
    </script>
</body>
</html>