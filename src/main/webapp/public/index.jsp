<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>JanitorPro - Professional Cleaning Services</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/tailwindcss/2.2.19/tailwind.min.css" rel="stylesheet">
</head>
<body class="bg-yellow-50">
    <%@ include file="../common/navigation_public.jsp" %>
    
    <!-- Hero Section -->
    <main>
        <div class="grid grid-cols-1 lg:grid-cols-4 min-h-screen">
            <!-- Content Section - Removed dark background -->
            <section class="lg:col-span-2 flex items-center p-8">
                <div class="max-w-2xl mx-auto space-y-8">
                    <div class="space-y-6">
                        <h1 class="text-4xl md:text-5xl lg:text-6xl font-bold">
                            <span class="text-green-600">Professional</span><br/>
                            Cleaning service<br/>
                            for your home
                        </h1>
                        <p class="text-gray-600 text-lg">
                            Experience top-quality cleaning services tailored to your needs. 
                            Our professional team ensures your space is spotless and sanitized.
                        </p>
                        <a href="${pageContext.request.contextPath}/public/services.jsp" 
                           class="inline-block px-8 py-3 bg-yellow-400 hover:bg-yellow-500 text-black font-semibold rounded-full transition-colors">
                            Book Now
                        </a>
                    </div>

                    <!-- Stats Grid -->
                    <div class="grid grid-cols-1 md:grid-cols-3 gap-8 pt-12">
                        <div class="text-center">
                            <h3 class="text-3xl md:text-4xl font-bold text-gray-800 mb-2">5000+</h3>
                            <p class="text-gray-600">Total Customers</p>
                        </div>
                        <div class="text-center">
                            <h3 class="text-3xl md:text-4xl font-bold text-gray-800 mb-2">10+</h3>
                            <p class="text-gray-600">Years Experience</p>
                        </div>
                        <div class="text-center">
                            <h3 class="text-3xl md:text-4xl font-bold text-gray-800 mb-2">50+</h3>
                            <p class="text-gray-600">Team Members</p>
                        </div>
                    </div>
                </div>
            </section>

            <!-- Image Section -->
            <div class="lg:col-span-2 relative">
                <img src="../assets/images_public/cleaner.png" 
                     alt="Professional Cleaner" 
                     class="w-full h-full object-cover">
            </div>
        </div>
    </main>
</body>
</html>