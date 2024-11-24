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
    <title>Shopping Cart - JanitorPro</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/tailwindcss/2.2.19/tailwind.min.css" rel="stylesheet">
</head>
<body class="bg-yellow-50">
    <%@ include file="../common/navigation_public.jsp" %>
    
    <%
        // Check if user is logged in
        if (session.getAttribute("userId") == null) {
            response.sendRedirect("login.jsp");
            return;
        }
    
	    // Handle form submission
	    String successMessage = request.getParameter("success");
	    String errorMessage = request.getParameter("error");
	    
        List<Map<String, Object>> cartItems = BookingModel.getCartItems(userId);
        
        // Calculate totals
        double subtotal = 0;
        for (Map<String, Object> item : cartItems) {
            subtotal += ((Number) item.get("total_price")).doubleValue();
        }
        double discount = BookingModel.calculateDiscount(cartItems);
        double discountAmount = subtotal * discount;
        double total = subtotal - discountAmount;
    %>

    <main class="container mx-auto px-4 py-20">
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
        <!-- Header -->
        <div class="text-center mb-12">
            <h1 class="text-4xl font-bold text-gray-800 mb-4">Your Cart</h1>
            <p class="text-lg text-gray-600">Review your selected services</p>
        </div>

        <div class="grid grid-cols-1 lg:grid-cols-3 gap-8">
            <!-- Cart Items Column -->
            <div class="lg:col-span-2">
                <% if (cartItems.isEmpty()) { %>
                    <div class="bg-white rounded-lg p-12 text-center shadow-sm">
                        <div class="w-16 h-16 bg-yellow-100 rounded-full flex items-center justify-center mx-auto mb-6">
                            <svg class="w-8 h-8 text-yellow-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" 
                                      d="M3 3h2l.4 2M7 13h10l4-8H5.4M7 13L5.4 5M7 13l-2.293 2.293c-.63.63-.184 1.707.707 1.707H17m0 0a2 2 0 100 4 2 2 0 000-4zm-8 2a2 2 0 11-4 0 2 2 0 014 0z" />
                            </svg>
                        </div>
                        <h2 class="text-2xl font-bold text-gray-800 mb-4">Your cart is empty</h2>
                        <p class="text-gray-600 mb-8">Browse our services and add some to your cart!</p>
                        <a href="${pageContext.request.contextPath}/public/services.jsp" 
                           class="inline-block px-8 py-3 bg-yellow-400 text-black font-bold rounded-full hover:bg-yellow-500 transition-colors">
                            View Services
                        </a>
                    </div>
                <% } else { %>
                    <div class="space-y-6">
                        <% for (Map<String, Object> item : cartItems) { 
                            String serviceDate = null;
                            java.time.LocalDateTime dateTime = java.time.LocalDateTime.parse(item.get("service_date").toString());
                            java.time.format.DateTimeFormatter formatter = java.time.format.DateTimeFormatter.ofPattern("MMMM d, yyyy h:mm a");
                            serviceDate = dateTime.format(formatter);
                        %>
                            <div class="bg-white rounded-lg p-6 shadow-sm hover:shadow-md transition-shadow">
                                <div class="flex justify-between items-start mb-6">
                                    <div>
                                        <h3 class="text-xl font-bold text-gray-800 mb-2"><%=item.get("name")%></h3>
                                        <p class="text-gray-600"><%=item.get("description")%></p>
                                    </div>
                                    <form action="${pageContext.request.contextPath}/RemoveFromCart" method="post" class="inline">
                                        <input type="hidden" name="bookingId" value="<%=item.get("booking_id")%>">
                                        <button type="submit" class="text-red-600 hover:text-red-800 transition-colors"
                                                onclick="return confirm('Are you sure you want to remove this item?')">
                                            <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12" />
                                            </svg>
                                        </button>
                                    </form>
                                </div>
                                
                                <div class="grid grid-cols-2 md:grid-cols-3 gap-4 mb-4">
                                    <div>
                                        <p class="text-sm text-gray-500 mb-1">Date & Time</p>
                                        <p class="font-medium text-gray-800"><%=serviceDate%></p>
                                    </div>
                                    <div>
                                        <p class="text-sm text-gray-500 mb-1">Duration</p>
                                        <p class="font-medium text-gray-800"><%=item.get("hour")%> hours</p>
                                    </div>
                                    <div>
                                        <p class="text-sm text-gray-500 mb-1">Service Plan</p>
                                        <p class="font-medium text-gray-800"><%=item.get("plan_name")%></p>
                                    </div>
                                </div>

                                <div class="flex justify-between items-end pt-4 border-t">
                                    <div>
                                        <p class="text-sm text-gray-500">
                                            Rate: $<%=item.get("rate")%>/hr
                                            <% if (!((Number) item.get("rate_modifier")).equals(1.0)) { %>
                                                <span class="text-green-600 ml-2">
                                                    <%=String.format("%.0f", (1 - ((Number) item.get("rate_modifier")).doubleValue()) * 100)%>% off
                                                </span>
                                            <% } %>
                                        </p>
                                    </div>
                                    <p class="text-xl font-bold text-gray-800">
                                        $<%=String.format("%.2f", item.get("total_price"))%>
                                    </p>
                                </div>
                            </div>
                        <% } %>
                    </div>
                <% } %>
            </div>

            <!-- Order Summary Column -->
            <div class="lg:col-span-1">
                <div class="bg-white rounded-lg shadow-sm sticky top-8">
                    <div class="p-6 border-b">
                        <h2 class="text-2xl font-bold text-gray-800">Order Summary</h2>
                    </div>
                    
                    <div class="p-6 space-y-4">
                        <div class="flex justify-between text-gray-600">
                            <span>Subtotal</span>
                            <span>$<%=String.format("%.2f", subtotal)%></span>
                        </div>
                        
                        <% if (discount > 0) { %>
                            <div class="flex justify-between text-green-600">
                                <span>Discount (<%=String.format("%.0f", discount * 100)%>%)</span>
                                <span>-$<%=String.format("%.2f", discountAmount)%></span>
                            </div>
                        <% } %>
                        
                        <div class="flex justify-between text-xl font-bold text-gray-800 pt-4 border-t">
                            <span>Total</span>
                            <span>$<%=String.format("%.2f", total)%></span>
                        </div>

                        <% if (!cartItems.isEmpty()) { %>
                            <form action="${pageContext.request.contextPath}/member/bookingSuccess.jsp" class="pt-6">
                                <button onclick="checkout()" 
                                        class="w-full px-8 py-4 bg-yellow-400 text-black font-bold rounded-full hover:bg-yellow-500 transition-colors">
                                    Proceed to Checkout
                                </button>
                            </form>
                            
                            <a href="${pageContext.request.contextPath}/public/services.jsp" 
                               class="block text-center mt-4 text-gray-600 hover:text-gray-800 transition-colors">
                                Continue Shopping
                            </a>
                        <% } %>
                    </div>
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