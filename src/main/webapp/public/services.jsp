<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Services - JanitorPro</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/tailwindcss/2.2.19/tailwind.min.css" rel="stylesheet">
</head>
<body class="bg-gray-50">
	<%@ include file="../common/navigation_public.jsp" %>
    <!-- Category Section -->
    <section class="container mx-auto px-4 py-7">
        <div class="text-center mb-12">
            <div class="inline-block px-6 py-2 bg-[#FCD34D] rounded-full text-black mb-4">
                Category
            </div>
            <h2 class="text-4xl font-bold">Our Service Category</h2>
        </div>

        <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-8">
            <% for (int i = 1; i <= 6; i++) { %>
                <div class="bg-white rounded-lg p-6 shadow-sm hover:shadow-md transition-shadow">
                    <div class="flex justify-between items-start mb-4">
                        <h3 class="text-2xl font-bold">House Cleaning</h3>
                        <div class="w-10 h-10 bg-gray-100 rounded-full flex items-center justify-center">
                            <svg class="w-6 h-6" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
                                <path d="M12 2L15 8L21 9L16.5 14L18 20L12 17L6 20L7.5 14L3 9L9 8L12 2Z" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
                            </svg>
                        </div>
                    </div>
                    <p class="text-gray-600">Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididun...</p>
                </div>
            <% } %>
        </div>
    </section>

    <!-- Best Services Section -->
    <section class="container mx-auto px-4 pb-20 py-10">
        <div class="text-center mb-12">
            <div class="inline-block px-6 py-2 bg-[#FCD34D] rounded-full text-black mb-4">
                Services
            </div>
            <h2 class="text-4xl font-bold">Our Best Services</h2>
        </div>

        <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-8">
            <% for (int i = 1; i <= 5; i++) { %>
                <div class="bg-white rounded-lg p-6 shadow-sm hover:shadow-md transition-shadow">
                    <div class="flex justify-between items-start mb-4">
                        <h3 class="text-2xl font-bold">House Cleaning</h3>
                        <div class="w-10 h-10 bg-gray-100 rounded-full flex items-center justify-center">
                            <svg class="w-6 h-6" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
                                <path d="M12 2L15 8L21 9L16.5 14L18 20L12 17L6 20L7.5 14L3 9L9 8L12 2Z" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
                            </svg>
                        </div>
                    </div>
                    <p class="text-gray-600">Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididun...</p>
                </div>
            <% } %>

            <!-- See All Services Card -->
            <div class="bg-orange-400 rounded-lg p-6 flex items-center justify-center cursor-pointer hover:bg-amber-300 transition-colors"
                 onclick="window.location.href='allServices.jsp'">
                <span class="text-2xl font-bold text-black">See all services</span>
            </div>
        </div>
    </section>
</body>
</html>
