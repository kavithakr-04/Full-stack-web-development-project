
from django.urls import path
from . import views

urlpatterns = [
    path('', views.Page1, name='Page1'),
    path('Page2/', views.Page2, name='Page2'),
    path('Page3/', views.Page3, name='Page3'),
    path('clear-preferences/', views.clear_preferences, name='clear_preferences'),
    path('get-booked-seats/', views.get_booked_seats, name='get_booked_seats'),

    path('show_bookings/', views.show_bookings, name='show_bookings'),
    path('AddBooking/', views.AddBooking, name='AddBooking'),
    path('readbooking/', views.readbooking, name='readbooking'),

    path('update_booking/<int:id>/', views.update_booking, name='update_booking'),
    path('delete_booking/<int:id>/', views.delete_booking, name='delete_booking'),
    
    #authentication URLs
    path('signup/', views.signup, name='signup'),
    path('login/', views.user_login, name='login'),
    path('logout/', views.user_logout, name='logout'),

    path('admin-dashboard/', views.admin_dashboard, name='admin_dashboard'),
    path('user-dashboard/', views.user_dashboard, name='user_dashboard'),
    path('readbooking/', views.readbooking, name='readbooking'),
    path('payment/', views.payment, name='payment'),
    path('manage-catalog/', views.manage_catalog, name='manage_catalog'),
    path('manage-catalog/edit-movie/<int:movie_id>/', views.edit_movie, name='edit_movie'),
    path('manage-catalog/delete-movie/<int:movie_id>/', views.delete_movie, name='delete_movie'),
    path('user-dashboard/update-reservation/<int:res_id>/', views.user_update_reservation, name='user_update_reservation'),
    path('user-dashboard/cancel-reservation/<int:res_id>/', views.user_cancel_reservation, name='user_cancel_reservation'),
    path('ticket/<int:reservation_id>/', views.ticket_receipt, name='ticket_receipt'),
    path('ticket/<int:reservation_id>/download/', views.download_ticket, name='download_ticket'),
]




    

