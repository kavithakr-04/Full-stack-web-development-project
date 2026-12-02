from django import forms
from .models import Movie, Showtime, SeatTier, Seat, TicketReservation

class MovieForm(forms.ModelForm):
    class Meta:
        model = Movie
        fields = ['title', 'genre', 'duration_mins', 'language', 'poster','poster_path','is_active']

class ShowtimeForm(forms.ModelForm):
    class Meta:
        model = Showtime
        fields = ['movie', 'screen_name', 'show_time']
        widgets = {
            'show_date': forms.DateInput(attrs={'type': 'date'}),
            'show_time': forms.TimeInput(attrs={'type': 'time'}),
        }

class SeatTierForm(forms.ModelForm):
    class Meta:
        model = SeatTier
        fields = ['tier_name', 'base_price', 'description']

class SeatForm(forms.ModelForm):
    class Meta:
        model = Seat
        fields = ['tier', 'row_label', 'seat_number', 'is_active']

class TicketReservationForm(forms.ModelForm):
    class Meta:
        model = TicketReservation
        fields = ['showtime']