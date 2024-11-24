<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>JanitorPro - Professional Cleaning Services</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/tailwindcss/2.2.19/tailwind.min.css" rel="stylesheet">
</head>
<body class="bg-gray-50 text-gray-800">
<%@ include file="../common/navigation_public.jsp" %>
    <main>
    <div class="grid grid-cols-4 h-screen">
        <!-- Content Section (75%) -->
        <section class="hero-section bg-zinc-950 flex items-center col-span-2">
            <div class="container mx-auto px-6 py-12">
                <div class="grid grid-cols-1 gap-8 p-10">
                    <div>
                        <h1 class="text-5xl font-bold mb-6 text-black">
                            <span class="text-green-600">Professional</span> Cleaning<br>
                            service for your home
                        </h1>
                        <p class="text-gray-400 mb-8">
                            Experience top-quality cleaning services tailored to your needs. 
                            Our professional team ensures your space is spotless and sanitized.
                        </p>
                        <a href="${pageContext.request.contextPath}/public/services.jsp" class="bg-yellow-400 hover:bg-yellow-500 text-gray-800 font-semibold py-3 px-8 rounded-full">
                            Book Now
                        </a>
                    </div>
                </div>
                <div class="mt-20 p-8 grid grid-cols-1 md:grid-cols-3 gap-8">
                    <div class="text-center">
                        <h3 class="text-4xl font-bold mb-2">5000+</h3>
                        <p class="text-gray-400">Total Customers</p>
                    </div>
                    <div class="text-center">
                        <h3 class="text-4xl font-bold mb-2">10+</h3>
                        <p class="text-gray-400">Years Experience</p>
                    </div>
                    <div class="text-center">
                        <h3 class="text-4xl font-bold mb-2">50+</h3>
                        <p class="text-gray-400">Team Members</p>
                    </div>
                </div>
            </div>
        </section>
        <div class="col-span-2">
            <img src="../assets/images_public/cleaner.png" alt="Professional Cleaner" class="w-full h-full object-cover">
        </div>
    </div>
</main>
    

    <script>
        // Add any JavaScript functionality here
        document.addEventListener('DOMContentLoaded', function() {
            // Initialize any necessary JavaScript
        });
    </script>
</body>
</html>
