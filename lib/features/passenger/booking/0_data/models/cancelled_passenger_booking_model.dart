import 'package:gabus_build/features/passenger/booking/0_data/models/passenger_booking_record_model.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/entities/cancelled_passenger_booking.dart';

class CancelledPassengerBookingModel extends CancelledPassengerBooking {
  const CancelledPassengerBookingModel({
    required super.booking,
    required super.originalBooking,
    required super.refundAmount,
  });

  @override
  PassengerBookingRecordModel get booking =>
      super.booking as PassengerBookingRecordModel;

  @override
  PassengerBookingRecordModel get originalBooking =>
      super.originalBooking as PassengerBookingRecordModel;
}
