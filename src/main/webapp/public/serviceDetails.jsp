<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>House Cleaning - JanitorPro</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/tailwindcss/2.2.19/tailwind.min.css" rel="stylesheet">
</head>
<body class="bg-gray-50 ">
	<%@ include file="../common/navigation_public.jsp" %>


    <main class="container mx-auto px-4 py-20">
        <!-- Service Title Section -->
        <section class="text-center mb-16">
            <h1 class="text-6xl font-bold mb-6">
                <span class="text-green-500">HOUSE CLEANING</span>
            </h1>
            <p class="text-gray-600 max-w-3xl mx-auto">
                Lorem ipsum Lorem ipsum Lorem ipsumLorem ipsumLorem 
                ipsumLorem ipsumLorem ipsumLorem ipsumLorem ipsumLorem ipsumLorem 
                ipsumLorem ipsumLorem ipsumLorem ipsumLorem ipsum
            </p>
        </section>

        <!-- Service Steps Section -->
        <section class="mb-16">
            <div class="grid grid-cols-1 md:grid-cols-3 gap-8">
                <!-- Step 1 -->
                <div class="text-center">
                    <h3 class="text-green-500 font-bold mb-4">STEP 1</h3>
                    <h4 class="text-2xl font-bold mb-4 text-green-500">Choose a cleaning plan<br/>that suits your schedule</h4>
                    <p class="text-gray-600">
                        Lorem ipsum Lorem ipsum Lorem ipsumLorem ipsumLorem ipsumLorem 
                        ipsumLorem ipsumLorem ipsumLorem ipsumLorem ipsumLorem ipsumLorem 
                        ipsumLorem ipsum
                    </p>
                </div>

                <!-- Step 2 -->
                <div class="text-center">
                    <h3 class="text-green-500 font-bold mb-4">STEP 2</h3>
                    <h4 class="text-2xl font-bold mb-4 text-green-500">Manage your cleaner<br/>booking online at the<br/>touch of your fingertips</h4>
                    <p class="text-gray-600">
                        Lorem ipsum Lorem ipsum Lorem ipsumLorem ipsumLorem ipsumLorem 
                        ipsumLorem ipsumLorem ipsumLorem ipsumLorem ipsumLorem ipsumLorem 
                        ipsumLorem ipsum
                    </p>
                </div>

                <!-- Step 3 -->
                <div class="text-center">
                    <h3 class="text-green-500 font-bold mb-4">STEP 3</h3>
                    <h4 class="text-2xl font-bold mb-4 text-green-500">Let our cleaners take<br/>care of your home the<br/>way you would</h4>
                    <p class="text-gray-600">
                        Lorem ipsum Lorem ipsum Lorem ipsumLorem ipsumLorem ipsumLorem 
                        ipsumLorem ipsumLorem ipsumLorem ipsumLorem ipsumLorem ipsumLorem 
                        ipsumLorem ipsum
                    </p>
                </div>
            </div>
        </section>

        <!-- Reviews Section -->
        <section>
            <h2 class="text-4xl font-bold mb-8">Our Best Reviews</h2>
            <div class="grid grid-cols-1 md:grid-cols-3 gap-8">
                <%
                    String[] reviews = {"Review 1", "Review 2", "Review 3"};
                    for(String review : reviews) {
                %>
                <div class="bg-white rounded-lg p-6 shadow-sm">
                    <div class="flex justify-between items-start mb-4">
                        <h3 class="text-xl font-bold"><%=review%></h3>
                        <div class="w-10 h-10 bg-gray-100 rounded-full flex items-center justify-center">
                            <svg class="w-6 h-6" viewBox="0 0 24 24" fill="none" stroke="currentColor">
                                <path d="M12 2L15 8L21 9L16.5 14L18 20L12 17L6 20L7.5 14L3 9L9 8L12 2Z" 
                                      stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
                            </svg>
                        </div>
                    </div>
                    <p class="text-gray-600">Lorem ipsum dolor sit amet, consectetur adipiscing elit, 
                    sed do eiusmod tempor incididun...</p>
                </div>
                <%
                    }
                %>
            </div>

            <!-- Bottom Book Now Button -->
            <div class="text-center mt-12">
                <a href="<%=request.getContextPath()%>/member/booking.jsp" 
                   class="inline-block px-8 py-3 bg-yellow-400 text-black font-bold rounded-full hover:bg-yellow-500 transition-colors">
                    Book Now
                </a>
            </div>
        </section>
    </main>
    <script>
        // Add any JavaScript functionality here if needed
        document.addEventListener('DOMContentLoaded', function() {
            // Initialize any necessary JavaScript
        });
    </script>
</body>
</html>