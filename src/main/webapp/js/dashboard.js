// Theme Toggle
const darkModeToggle = document.getElementById('darkModeToggle');
const html = document.documentElement;

// Check for saved theme preference or respect OS preference
const savedTheme = localStorage.getItem('theme');
const osPrefersDark = window.matchMedia('(prefers-color-scheme: dark)').matches;

if (savedTheme === 'dark' || (!savedTheme && osPrefersDark)) {
    html.setAttribute('data-theme', 'dark');
}

darkModeToggle.addEventListener('click', () => {
    const currentTheme = html.getAttribute('data-theme') || 'light';
    const newTheme = currentTheme === 'light' ? 'dark' : 'light';

    html.setAttribute('data-theme', newTheme);
    localStorage.setItem('theme', newTheme);
});

// Add mouse move depth effect
document.addEventListener('mousemove', (e) => {
    const xAxis = (window.innerWidth / 2 - e.pageX) / 25;
    const yAxis = (window.innerHeight / 2 - e.pageY) / 25;

    document.querySelectorAll('.metric-card, .booking-item, .fleet-card').forEach(card => {
        card.style.transform = `rotateY(${xAxis}deg) rotateX(${yAxis}deg)`;
    });
});

// Reset card position when mouse leaves
document.addEventListener('mouseleave', () => {
    document.querySelectorAll('.metric-card, .booking-item, .fleet-card').forEach(card => {
        card.style.transform = 'rotateY(0deg) rotateX(0deg)';
    });
});

// Initialize animations
document.addEventListener('DOMContentLoaded', () => {
    // Add staggered fade-in effect
    const sections = document.querySelectorAll('.section');
    sections.forEach((section, index) => {
        section.style.transitionDelay = `${index * 0.1}s`;
        section.style.opacity = '0';
        section.style.transform = 'translateY(20px)';
    });

    setTimeout(() => {
        sections.forEach(section => {
            section.style.opacity = '1';
            section.style.transform = 'translateY(0)';
        });
    }, 300);
});