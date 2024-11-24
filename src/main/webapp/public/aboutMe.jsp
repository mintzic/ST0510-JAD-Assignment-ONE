<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>About Us - JanitorPro</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/tailwindcss/2.2.19/tailwind.min.css" rel="stylesheet">
    <style>
        .stat-card {
            @apply bg-white rounded-lg p-8 text-center;
        }
        .value-card {
            @apply bg-white rounded-lg p-8 text-center hover:shadow-lg transition-shadow;
        }
        .team-card {
            @apply bg-white rounded-lg p-6 text-center hover:shadow-lg transition-all;
        }
        .team-card img {
            @apply w-32 h-32 rounded-full mx-auto mb-4 object-cover;
        }
    </style>
</head>
<body class="bg-[#FFF5F5]">
<%@ include file="../common/navigation_public.jsp" %>


    <main class="container mx-auto px-4 py-20">
        <!-- Hero Section -->
        <section class="text-center mb-20">
            <h1 class="text-5xl font-bold mb-6">We Are JanitorPro</h1>
            <p class="text-xl text-gray-600 max-w-3xl mx-auto">
                Your trusted partner in maintaining clean, healthy, and comfortable spaces. 
                We bring professional cleaning expertise right to your doorstep.
            </p>
        </section>

        <!-- Stats Section -->
        <section class="grid grid-cols-1 md:grid-cols-3 gap-8 mb-20">
            <div class="stat-card">
                <h3 class="text-4xl font-bold text-green-500 mb-2">10+</h3>
                <p class="text-gray-600">Years of Experience</p>
            </div>
            <div class="stat-card">
                <h3 class="text-4xl font-bold text-green-500 mb-2">5000+</h3>
                <p class="text-gray-600">Happy Customers</p>
            </div>
            <div class="stat-card">
                <h3 class="text-4xl font-bold text-green-500 mb-2">50+</h3>
                <p class="text-gray-600">Professional Cleaners</p>
            </div>
        </section>

        <!-- Our Story Section -->
        <section class="mb-20">
            <div class="max-w-4xl mx-auto">
                <h2 class="text-3xl font-bold text-center mb-8">Our Story</h2>
                <div class="bg-white rounded-lg p-8">
                    <p class="text-gray-600 mb-6">
                        Founded in 2014, JanitorPro began with a simple mission: to provide 
                        professional cleaning services that exceed expectations. What started 
                        as a small team of dedicated cleaners has grown into a full-service 
                        cleaning company serving thousands of satisfied customers.
                    </p>
                    <p class="text-gray-600">
                        We understand that every space is unique, and every client has different 
                        needs. That's why we've developed a range of customizable cleaning 
                        services that can be tailored to your specific requirements.
                    </p>
                </div>
            </div>
        </section>

        <!-- Our Values Section -->
        <section class="mb-20">
            <h2 class="text-3xl font-bold text-center mb-8">Our Values</h2>
            <div class="grid grid-cols-1 md:grid-cols-3 gap-8">
                <div class="value-card">
                    <div class="w-16 h-16 bg-green-100 rounded-full flex items-center justify-center mx-auto mb-4">
                        <svg class="w-8 h-8 text-green-500" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" 
                                  d="M9 12l2 2 4-4m5.618-4.016A11.955 11.955 0 0112 2.944a11.955 11.955 0 01-8.618 3.04A12.02 12.02 0 003 9c0 5.591 3.824 10.29 9 11.622 5.176-1.332 9-6.03 9-11.622 0-1.042-.133-2.052-.382-3.016z" />
                        </svg>
                    </div>
                    <h3 class="text-xl font-bold mb-2">Quality Assurance</h3>
                    <p class="text-gray-600">We maintain the highest standards in cleaning and customer service</p>
                </div>
                <div class="value-card">
                    <div class="w-16 h-16 bg-green-100 rounded-full flex items-center justify-center mx-auto mb-4">
                        <svg class="w-8 h-8 text-green-500" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" 
                                  d="M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z" />
                        </svg>
                    </div>
                    <h3 class="text-xl font-bold mb-2">Reliability</h3>
                    <p class="text-gray-600">Punctual, consistent, and dependable service every time</p>
                </div>
                <div class="value-card">
                    <div class="w-16 h-16 bg-green-100 rounded-full flex items-center justify-center mx-auto mb-4">
                        <svg class="w-8 h-8 text-green-500" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" 
                                  d="M14.828 14.828a4 4 0 01-5.656 0M9 10h.01M15 10h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z" />
                        </svg>
                    </div>
                    <h3 class="text-xl font-bold mb-2">Customer Satisfaction</h3>
                    <p class="text-gray-600">Your happiness is our top priority</p>
                </div>
            </div>
        </section>

        <!-- Our Team Section -->
        <section class="mb-20">
            <h2 class="text-3xl font-bold text-center mb-8">Our Leadership Team</h2>
            <div class="grid grid-cols-1 md:grid-cols-4 gap-8">
                <div class="team-card">
                    <img src="/assets/images/team/placeholder.jpg" alt="Team Member">
                    <h3 class="text-xl font-bold mb-1">Swan Yee Htet</h3>
                    <p class="text-gray-600 mb-2">CEO & Founder</p>
                    <p class="text-sm text-gray-500">10+ years in cleaning industry</p>
                </div>
                <div class="team-card">
                    <img src="/assets/images/team/placeholder.jpg" alt="Team Member">
                    <h3 class="text-xl font-bold mb-1">Min Thit Khine</h3>
                    <p class="text-gray-600 mb-2">Operations Manager</p>
                    <p class="text-sm text-gray-500">8+ years experience</p>
                </div>
                <div class="team-card">
                    <img src="/assets/images/team/placeholder.jpg" alt="Team Member">
                    <h3 class="text-xl font-bold mb-1">Pham Hanni</h3>
                    <p class="text-gray-600 mb-2">Customer Service Head</p>
                    <p class="text-sm text-gray-500">5+ years experience</p>
                </div>
                <div class="team-card">
                    <img src="/assets/images/team/placeholder.jpg" alt="Team Member">
                    <h3 class="text-xl font-bold mb-1">Hwang Yeji</h3>
                    <p class="text-gray-600 mb-2">Quality Assurance</p>
                    <p class="text-sm text-gray-500">7+ years experience</p>
                </div>
            </div>
        </section>

        <!-- Call to Action -->
        <section class="text-center">
            <h2 class="text-3xl font-bold mb-6">Ready to Experience Our Service?</h2>
            <a href="<%=request.getContextPath()%>/public/services.jsp" 
               class="inline-block px-8 py-3 bg-yellow-400 text-black font-bold rounded-full hover:bg-yellow-500 transition-colors">
                Book Now
            </a>
        </section>
    </main>

</body>
</html>