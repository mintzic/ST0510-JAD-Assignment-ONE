<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Confirm Booking - JanitorPro</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/tailwindcss/2.2.19/tailwind.min.css" rel="stylesheet">
</head>
<body class="bg-gray-50">
    <%@ include file="../common/navigation_public.jsp" %>

    <%
        // Get form parameters
        String plan = request.getParameter("plan");
        String bookingDate = request.getParameter("date");
        String bookingTime = request.getParameter("time");
        String frequency = request.getParameter("frequency");
        String propertyType = request.getParameter("propertyType");
        String hours = request.getParameter("hours");
        String basePrice = request.getParameter("basePrice");
        String additionalPrice = request.getParameter("additionalPrice");
        String totalPrice = request.getParameter("totalPrice");
        
        // Handle form submission
        String errorMessage = "";
        if ("POST".equalsIgnoreCase(request.getMethod())) {
            String termsAccepted = request.getParameter("terms");
            
            if (termsAccepted == null || !termsAccepted.equals("on")) {
                errorMessage = "Please accept the terms and conditions to proceed.";
            } else {
                // TODO: Process the booking
                // Store booking details in database
                // Process payment
                // Send confirmation email
                response.sendRedirect(request.getContextPath() + "/public/index.jsp");
                return;
            }
        }
    %>

    <main class="container mx-auto px-4 py-20">
        <div class="max-w-2xl mx-auto">
            <h1 class="text-3xl font-bold mb-8 text-center">Booking Confirmation</h1>

            <!-- Error Message Display -->
            <% if (!errorMessage.isEmpty()) { %>
                <div class="bg-red-100 border border-red-400 text-red-700 px-4 py-3 rounded relative mb-4">
                    <span class="block sm:inline"><%=errorMessage%></span>
                </div>
            <% } %>

            <form action="" method="post" id="bookingForm">
                <!-- Hidden fields to maintain state -->
                <input type="hidden" name="plan" value="<%=plan%>">
                <input type="hidden" name="date" value="<%=bookingDate%>">
                <input type="hidden" name="time" value="<%=bookingTime%>">
                <input type="hidden" name="frequency" value="<%=frequency%>">
                <input type="hidden" name="propertyType" value="<%=propertyType%>">
                <input type="hidden" name="hours" value="<%=hours%>">
                <input type="hidden" name="basePrice" value="<%=basePrice%>">
                <input type="hidden" name="additionalPrice" value="<%=additionalPrice%>">
                <input type="hidden" name="totalPrice" value="<%=totalPrice%>">

                <!-- Booking Details Card -->
                <div class="bg-white rounded-lg p-8 shadow-sm mb-8">
                    <h2 class="text-2xl font-bold mb-6">Booking Details</h2>
                    
                    <div class="space-y-6">
                        <!-- Service Info -->
                        <div class="flex justify-between border-b pb-4">
                            <div>
                                <h3 class="font-semibold text-gray-600">Service</h3>
                                <p class="text-lg">House Cleaning</p>
                            </div>
                            <div class="text-right">
                                <h3 class="font-semibold text-gray-600">Plan Type</h3>
                                <p class="text-lg"><%=plan%></p>
                            </div>
                        </div>

                        <!-- Schedule Info -->
                        <div class="flex justify-between border-b pb-4">
                            <div>
                                <h3 class="font-semibold text-gray-600">Date & Time</h3>
                                <p class="text-lg"><%=bookingDate%></p>
                                <p class="text-lg"><%=bookingTime%></p>
                            </div>
                            <div class="text-right">
                                <h3 class="font-semibold text-gray-600">Frequency</h3>
                                <p class="text-lg"><%=frequency%></p>
                            </div>
                        </div>

                        <!-- Property Info -->
                        <div class="flex justify-between border-b pb-4">
                            <div>
                                <h3 class="font-semibold text-gray-600">Property Type</h3>
                                <p class="text-lg"><%=propertyType%></p>
                            </div>
                            <div class="text-right">
                                <h3 class="font-semibold text-gray-600">Duration</h3>
                                <p class="text-lg"><%=hours%> hours</p>
                            </div>
                        </div>

                        <!-- Price Breakdown -->
                        <div class="space-y-2">
                            <div class="flex justify-between">
                                <span class="text-gray-600">Base Price</span>
                                <span>$<%=basePrice%></span>
                            </div>
                            <div class="flex justify-between">
                                <span class="text-gray-600">Additional Hours</span>
                                <span>$<%=additionalPrice%></span>
                            </div>
                            <div class="flex justify-between border-t pt-4">
                                <span class="font-bold text-xl">Total</span>
                                <span class="font-bold text-xl text-green-500">$<%=totalPrice%></span>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Terms and Conditions -->
                <div class="bg-white rounded-lg p-8 shadow-sm mb-8">
                    <h2 class="text-xl font-bold mb-4">Terms & Conditions</h2>
                    <div class="space-y-4 text-gray-600">
                        <div class="flex items-start gap-2">
                            <input type="checkbox" name="terms" id="terms" class="mt-1">
                            <label for="terms">I agree to the terms and conditions, including the cancellation policy and service agreement.</label>
                        </div>
                        <p class="text-sm">
                            * Cancellations must be made at least 24 hours before the scheduled service.
                            <br>
                            * Rescheduling is available subject to cleaner availability.
                        </p>
                    </div>
                </div>

                <!-- Action Buttons -->
                <div class="flex gap-4 justify-center">
                    <button type="button" 
                            onclick="location.href='booking.jsp'"
                            class="px-8 py-3 bg-gray-200 text-gray-800 font-bold rounded-full hover:bg-gray-300 transition-colors">
                        Edit Booking
                    </button>
                    <button type="submit" 
                            class="px-8 py-3 bg-yellow-400 text-black font-bold rounded-full hover:bg-yellow-500 transition-colors">
                        Confirm & Pay
                    </button>
                </div>
            </form>
        </div>
    </main>
</body>
</html>