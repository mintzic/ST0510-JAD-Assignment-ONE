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

    <main class="container mx-auto px-4 py-20">
        <div class="max-w-2xl mx-auto">
            <h1 class="text-3xl font-bold mb-8 text-center">Booking Confirmation</h1>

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
                            <p class="text-lg"><%=request.getParameter("plan")%></p>
                        </div>
                    </div>

                    <!-- Schedule Info -->
                    <div class="flex justify-between border-b pb-4">
                        <div>
                            <h3 class="font-semibold text-gray-600">Date & Time</h3>
                            <p class="text-lg"><%=request.getParameter("date")%></p>
                            <p class="text-lg"><%=request.getParameter("time")%></p>
                        </div>
                        <div class="text-right">
                            <h3 class="font-semibold text-gray-600">Frequency</h3>
                            <p class="text-lg"><%=request.getParameter("frequency")%></p>
                        </div>
                    </div>

                    <!-- Property Info -->
                    <div class="flex justify-between border-b pb-4">
                        <div>
                            <h3 class="font-semibold text-gray-600">Property Type</h3>
                            <p class="text-lg"><%=request.getParameter("propertyType")%></p>
                        </div>
                        <div class="text-right">
                            <h3 class="font-semibold text-gray-600">Duration</h3>
                            <p class="text-lg"><%=request.getParameter("hours")%> hours</p>
                        </div>
                    </div>

                    <!-- Price Breakdown -->
                    <div class="space-y-2">
                        <div class="flex justify-between">
                            <span class="text-gray-600">Base Price</span>
                            <span>$<%=request.getParameter("basePrice")%></span>
                        </div>
                        <div class="flex justify-between">
                            <span class="text-gray-600">Additional Hours</span>
                            <span>$<%=request.getParameter("additionalPrice")%></span>
                        </div>
                        <div class="flex justify-between border-t pt-4">
                            <span class="font-bold text-xl">Total</span>
                            <span class="font-bold text-xl text-green-500">$<%=request.getParameter("totalPrice")%></span>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Terms and Conditions -->
            <div class="bg-white rounded-lg p-8 shadow-sm mb-8">
                <h2 class="text-xl font-bold mb-4">Terms & Conditions</h2>
                <div class="space-y-4 text-gray-600">
                    <div class="flex items-start gap-2">
                        <input type="checkbox" id="terms" class="mt-1">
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
                <button onclick="history.back()" 
                        class="px-8 py-3 bg-gray-200 text-gray-800 font-bold rounded-full hover:bg-gray-300 transition-colors">
                    Edit Booking
                </button>
                <button onclick="confirmBooking()" 
                        class="px-8 py-3 bg-yellow-400 text-black font-bold rounded-full hover:bg-yellow-500 transition-colors">
                    Confirm & Pay
                </button>
            </div>
        </div>
    </main>

    <script>
        function confirmBooking() {
            const termsChecked = document.getElementById('terms').checked;
            if (!termsChecked) {
                alert('Please agree to the terms and conditions to proceed.');
                return;
            }
            
            // Submit the form to process payment and finalize booking
            document.getElementById('bookingForm').submit();
        }
    </script>
</body>
</html>