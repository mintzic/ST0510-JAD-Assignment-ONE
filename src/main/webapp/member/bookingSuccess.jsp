<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Booking Confirmed - JanitorPro</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/tailwindcss/2.2.19/tailwind.min.css" rel="stylesheet">
</head>
<body class="bg-gray-50">
    <%@ include file="../common/navigation_public.jsp" %>

    <main class="container mx-auto px-4 py-20">
        <div class="max-w-lg mx-auto text-center">
            <div class="bg-white rounded-lg p-8 shadow-sm">
                <div class="w-16 h-16 bg-green-100 rounded-full flex items-center justify-center mx-auto mb-6">
                    <svg class="w-8 h-8 text-green-500" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"></path>
                    </svg>
                </div>
                
                <h1 class="text-3xl font-bold mb-4">Booking Confirmed!</h1>
                <p class="text-gray-600 mb-8">
                    Thank you for choosing JanitorPro. Your booking has been confirmed and you will receive a confirmation email shortly.
                </p>
                
                <div class="space-y-4">
                    <a href="bookingHistory.jsp" 
                       class="block px-8 py-3 bg-yellow-400 text-black font-bold rounded-full hover:bg-yellow-500 transition-colors">
                        View My Bookings
                    </a>
                    
                    <a href="${pageContext.request.contextPath}/public/index.jsp"
                       class="block px-8 py-3 bg-gray-200 text-gray-800 font-bold rounded-full hover:bg-gray-300 transition-colors">
                        Back to Home
                    </a>
                </div>
            </div>
        </div>
    </main>
</body>
</html>