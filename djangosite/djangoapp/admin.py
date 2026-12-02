from django.contrib import admin
from .models  import(CustomerProfile, Movie, Showtime, SeatTier, Seat, TicketReservation, ReservationSeat) 



@admin.register(CustomerProfile)
class CustomerProfileAdmin(admin.ModelAdmin):
    list_display = ('id', 'user', 'phone', 'role', 'id_proof')
    list_filter = ('role',)
    search_fields = ('user__username', 'phone')

@admin.register(Movie)
class MovieAdmin(admin.ModelAdmin):
    list_display = ('id', 'title', 'genre', 'duration_mins', 'language')
    list_filter = ('genre', 'language')
    search_fields = ('title',)

@admin.register(Showtime)
class ShowtimeAdmin(admin.ModelAdmin):
    list_display = ('id', 'movie', 'screen_name', 'show_date', 'show_time')
    list_filter = ('screen_name', 'show_date')
    search_fields = ('movie__title',)

@admin.register(SeatTier)
class SeatTierAdmin(admin.ModelAdmin):
    list_display = ('id', 'tier_name', 'base_price', 'description')
    search_fields = ('tier_name',)

@admin.register(Seat)
class SeatAdmin(admin.ModelAdmin):
    list_display = ('id', 'row_label', 'seat_number', 'tier', 'is_active')
    list_filter = ('tier', 'is_active')
    search_fields = ('row_label',)

@admin.register(TicketReservation)
class TicketReservationAdmin(admin.ModelAdmin):
    list_display = ('id', 'customer', 'showtime', 'total_amount', 'booking_status', 'booked_at')
    list_filter = ('booking_status', 'showtime__show_date')
    search_fields = ('customer__user__username', 'showtime__movie__title')

@admin.register(ReservationSeat)
class ReservationSeatAdmin(admin.ModelAdmin):
    list_display = ('id', 'reservation', 'showtime', 'seat')
    list_filter = ('showtime',)