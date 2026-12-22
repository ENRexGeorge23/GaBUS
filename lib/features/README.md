# Features

All new application work should be added under `lib/features/`.

Every feature follows the same layer split:

- `0_data`
- `1_domain`
- `2_presentation`

Current legacy folders such as `lib/screens/`, `lib/widgets/`, `lib/providers/`,
`lib/admin/`, and `lib/bus/` remain as migration sources only.

High-level target feature ownership:

- `auth`
- `passenger/booking`
- `passenger/wallet`
- `passenger/profile`
- `passenger/tracking`
- `driver/trip_management`
- `driver/earnings`
- `admin/verification`
- `admin/earnings`
- `admin/fleet_tracking`
- `shared/schedules`
