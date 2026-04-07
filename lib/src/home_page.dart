import 'package:flutter/material.dart';

import 'app_state.dart';
import 'bootstrap/app_bootstrap.dart';

enum AppRole { owner, driver }

typedef VehicleSubmitCallback =
    void Function(
      String brand,
      String model,
      TransmissionType transmission,
      VehicleCategory category,
    );

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.appState,
    required this.bootstrap,
    this.lockedRole,
    this.sessionLabel,
    this.onSignOut,
  });

  final AppState appState;
  final AppBootstrapResult bootstrap;
  final AppRole? lockedRole;
  final String? sessionLabel;
  final VoidCallback? onSignOut;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _pickupController = TextEditingController(
    text: 'Indiranagar Club, Bengaluru',
  );
  final TextEditingController _destinationController = TextEditingController(
    text: 'Kempegowda Airport, Bengaluru',
  );

  AppRole _role = AppRole.owner;
  BookingMode _mode = BookingMode.trip;
  String _hourlyPackage = '4 hours';

  @override
  void dispose() {
    _pickupController.dispose();
    _destinationController.dispose();
    super.dispose();
  }

  void _submitRequest() {
    final pickup = _pickupController.text.trim();
    final destination = _destinationController.text.trim();

    if (pickup.isEmpty || destination.isEmpty) {
      _showMessage('Add pickup and destination details first.');
      return;
    }

    if (widget.appState.ownerMatches.isEmpty) {
      _showMessage('No verified nearby drivers match this vehicle right now.');
      return;
    }

    widget.appState.requestDriver(
      pickup: pickup,
      destination: destination,
      mode: _mode,
      hourlyPackage: _mode == BookingMode.hourly ? _hourlyPackage : null,
    );
    _showMessage(
      'Request sent to ${widget.appState.bookingFanoutCount} nearby drivers.',
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _showVehicleSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return _VehicleFormSheet(
          onSubmit: (brand, model, transmission, category) {
            widget.appState.addVehicle(
              brand: brand,
              model: model,
              transmission: transmission,
              category: category,
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeRole = widget.lockedRole ?? _role;

    return AnimatedBuilder(
      animation: widget.appState,
      builder: (context, _) {
        return Scaffold(
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFF8EFE1),
                  Color(0xFFF4EBDD),
                  Color(0xFFE9E0D1),
                ],
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                    child: _Header(
                      role: activeRole,
                      readyDrivers: widget.appState.verifiedReadyDriversCount,
                      vehicles: widget.appState.owner.vehicles.length,
                      nextEta: widget.appState.ownerMatches.isEmpty
                          ? null
                          : widget.appState.ownerMatches.first.etaMinutes,
                      sessionLabel: widget.sessionLabel,
                      allowRoleSwitch: widget.lockedRole == null,
                      onSignOut: widget.onSignOut,
                      onRoleChanged: (role) {
                        if (widget.lockedRole != null) {
                          return;
                        }
                        setState(() {
                          _role = role;
                        });
                      },
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1160),
                          child: Column(
                            children: [
                              _RealtimeStatusCard(bootstrap: widget.bootstrap),
                              const SizedBox(height: 24),
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 250),
                                child: activeRole == AppRole.owner
                                    ? _OwnerView(
                                        key: const ValueKey('owner-view'),
                                        appState: widget.appState,
                                        pickupController: _pickupController,
                                        destinationController:
                                            _destinationController,
                                        bookingMode: _mode,
                                        hourlyPackage: _hourlyPackage,
                                        onModeChanged: (mode) {
                                          setState(() {
                                            _mode = mode;
                                          });
                                        },
                                        onPackageChanged: (value) {
                                          setState(() {
                                            _hourlyPackage = value;
                                          });
                                        },
                                        onAddVehicle: _showVehicleSheet,
                                        onSubmitRequest: _submitRequest,
                                      )
                                    : _DriverView(
                                        key: const ValueKey('driver-view'),
                                        appState: widget.appState,
                                      ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RealtimeStatusCard extends StatelessWidget {
  const _RealtimeStatusCard({required this.bootstrap});

  final AppBootstrapResult bootstrap;

  @override
  Widget build(BuildContext context) {
    final cardColor = switch (bootstrap.mode) {
      RealtimeBootstrapMode.demo => const Color(0xFFF6E0CF),
      RealtimeBootstrapMode.firebaseConnected => const Color(0xFFDDEAE5),
      RealtimeBootstrapMode.firebaseError => const Color(0xFFF2D6D3),
    };

    final icon = switch (bootstrap.mode) {
      RealtimeBootstrapMode.demo => Icons.cloud_off_rounded,
      RealtimeBootstrapMode.firebaseConnected => Icons.cloud_done_rounded,
      RealtimeBootstrapMode.firebaseError => Icons.warning_rounded,
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFF1F2A37)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  bootstrap.headline,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(bootstrap.detail, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 14),
          for (final step in bootstrap.setupSteps) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 3),
                  child: Icon(Icons.check_circle_outline_rounded, size: 16),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    step,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
            if (step != bootstrap.setupSteps.last) const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.role,
    required this.readyDrivers,
    required this.vehicles,
    required this.nextEta,
    required this.allowRoleSwitch,
    required this.onRoleChanged,
    this.sessionLabel,
    this.onSignOut,
  });

  final AppRole role;
  final int readyDrivers;
  final int vehicles;
  final int? nextEta;
  final bool allowRoleSwitch;
  final ValueChanged<AppRole> onRoleChanged;
  final String? sessionLabel;
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) {
    final ownerMode = role == AppRole.owner;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          colors: [Color(0xFF1F2A37), Color(0xFF304254), Color(0xFFBB5C37)],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x331F2A37),
            blurRadius: 28,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              SizedBox(
                width: 620,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'DriveMate',
                      style: Theme.of(
                        context,
                      ).textTheme.displayMedium?.copyWith(color: Colors.white),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      ownerMode
                          ? 'Book a professional driver for your own vehicle and track the entire trip.'
                          : 'Verify your license, go ready, and manage owner trips from acceptance to completion.',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Colors.white.withAlpha(209),
                      ),
                    ),
                  ],
                ),
              ),
              allowRoleSwitch
                  ? Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(31),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _RoleTab(
                            key: const Key('role-owner'),
                            title: 'Owner',
                            subtitle: 'Book drivers',
                            selected: ownerMode,
                            onTap: () => onRoleChanged(AppRole.owner),
                          ),
                          _RoleTab(
                            key: const Key('role-driver'),
                            title: 'Driver',
                            subtitle: 'Take gigs',
                            selected: !ownerMode,
                            onTap: () => onRoleChanged(AppRole.driver),
                          ),
                        ],
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (sessionLabel != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(31),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              sessionLabel!,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: Colors.white),
                            ),
                          ),
                        if (onSignOut != null) ...[
                          const SizedBox(height: 10),
                          OutlinedButton.icon(
                            onPressed: onSignOut,
                            icon: const Icon(Icons.logout_rounded),
                            label: const Text('Sign Out'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: const BorderSide(color: Colors.white54),
                            ),
                          ),
                        ],
                      ],
                    ),
            ],
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _MetricChip(label: 'Ready Drivers', value: '$readyDrivers'),
              _MetricChip(label: 'Vehicles', value: '$vehicles'),
              _MetricChip(
                label: 'Fastest ETA',
                value: nextEta == null ? 'Waiting' : '$nextEta min',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OwnerView extends StatelessWidget {
  const _OwnerView({
    super.key,
    required this.appState,
    required this.pickupController,
    required this.destinationController,
    required this.bookingMode,
    required this.hourlyPackage,
    required this.onModeChanged,
    required this.onPackageChanged,
    required this.onAddVehicle,
    required this.onSubmitRequest,
  });

  final AppState appState;
  final TextEditingController pickupController;
  final TextEditingController destinationController;
  final BookingMode bookingMode;
  final String hourlyPackage;
  final ValueChanged<BookingMode> onModeChanged;
  final ValueChanged<String> onPackageChanged;
  final VoidCallback onAddVehicle;
  final VoidCallback onSubmitRequest;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth > 920;
        final leftWidth = wide
            ? (constraints.maxWidth - 24) * 0.58
            : constraints.maxWidth;
        final rightWidth = wide
            ? (constraints.maxWidth - 24) * 0.42
            : constraints.maxWidth;

        return Wrap(
          spacing: 24,
          runSpacing: 24,
          children: [
            SizedBox(
              width: leftWidth,
              child: _GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _CardTitle(
                      eyebrow: 'Owner Console',
                      title:
                          'Book a driver for the exact car they will handle.',
                      description:
                          'Multiple vehicles are supported, and one preferred vehicle stays ready by default.',
                    ),
                    const SizedBox(height: 18),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        for (final mode in BookingMode.values)
                          ChoiceChip(
                            label: Text(mode.label),
                            selected: bookingMode == mode,
                            onSelected: (_) => onModeChanged(mode),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: pickupController,
                      decoration: const InputDecoration(
                        labelText: 'Pickup',
                        prefixIcon: Icon(Icons.my_location_rounded),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: destinationController,
                      decoration: const InputDecoration(
                        labelText: 'Destination',
                        prefixIcon: Icon(Icons.flag_rounded),
                      ),
                    ),
                    if (bookingMode == BookingMode.hourly) ...[
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          for (final label in const [
                            '2 hours',
                            '4 hours',
                            '8 hours',
                          ])
                            ChoiceChip(
                              label: Text(label),
                              selected: hourlyPackage == label,
                              onSelected: (_) => onPackageChanged(label),
                            ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 20),
                    Text(
                      'Choose the vehicle the driver will operate',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        for (final vehicle in appState.owner.vehicles)
                          _VehiclePickCard(
                            vehicle: vehicle,
                            selected: appState.selectedVehicle.id == vehicle.id,
                            onTap: () =>
                                appState.setSelectedVehicle(vehicle.id),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      key: const Key('owner-request-button'),
                      onPressed: onSubmitRequest,
                      icon: const Icon(Icons.radar_rounded),
                      label: const Text('Find Nearby Drivers'),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Best matches for ${appState.selectedVehicle.displayName}',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    if (appState.ownerMatches.isEmpty)
                      const _EmptyCard(
                        title: 'No live matches right now',
                        description:
                            'Switch vehicles or wait for more verified drivers to toggle ready.',
                      )
                    else
                      Column(
                        children: [
                          for (final driver in appState.ownerMatches) ...[
                            _DriverMatchTile(
                              driver: driver,
                              assigned:
                                  appState.assignedDriver?.id == driver.id,
                              notified:
                                  appState.incomingRequestForDriver(
                                    driver.id,
                                  ) !=
                                  null,
                            ),
                            if (driver != appState.ownerMatches.last)
                              const SizedBox(height: 12),
                          ],
                        ],
                      ),
                  ],
                ),
              ),
            ),
            SizedBox(
              width: rightWidth,
              child: Column(
                children: [
                  _GlassCard(child: _OwnerStatusCard(appState: appState)),
                  const SizedBox(height: 24),
                  _GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Expanded(
                              child: _CardTitle(
                                eyebrow: 'Vehicle Garage',
                                title: 'Keep more than one car on standby.',
                                description:
                                    'Mark one preferred vehicle, but switch per booking whenever needed.',
                              ),
                            ),
                            FilledButton.tonalIcon(
                              onPressed: onAddVehicle,
                              icon: const Icon(Icons.add_rounded),
                              label: const Text('Add'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Column(
                          children: [
                            for (final vehicle in appState.owner.vehicles) ...[
                              _GarageTile(
                                vehicle: vehicle,
                                selected:
                                    appState.selectedVehicle.id == vehicle.id,
                                onSelect: () =>
                                    appState.setSelectedVehicle(vehicle.id),
                                onMakePreferred: () =>
                                    appState.setPreferredVehicle(vehicle.id),
                              ),
                              if (vehicle != appState.owner.vehicles.last)
                                const SizedBox(height: 12),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _DriverView extends StatelessWidget {
  const _DriverView({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    final driver = appState.activeDriver;
    final incoming = appState.incomingRequestForDriver(driver.id);
    final activeTrip = appState.booking?.driverId == driver.id
        ? appState.booking
        : null;

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth > 920;
        final halfWidth = wide
            ? (constraints.maxWidth - 24) / 2
            : constraints.maxWidth;

        return Wrap(
          spacing: 24,
          runSpacing: 24,
          children: [
            SizedBox(
              width: halfWidth,
              child: _GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _CardTitle(
                      eyebrow: 'Driver Console',
                      title:
                          'Go ready, review owner vehicle details, and manage the live gig.',
                      description:
                          'This side simulates KYC, availability, incoming jobs, and trip progression.',
                    ),
                    const SizedBox(height: 18),
                    DropdownButtonFormField<String>(
                      key: ValueKey(driver.id),
                      initialValue: driver.id,
                      decoration: const InputDecoration(
                        labelText: 'Active driver profile',
                        prefixIcon: Icon(Icons.person_pin_circle_rounded),
                      ),
                      items: [
                        for (final option in appState.drivers)
                          DropdownMenuItem<String>(
                            value: option.id,
                            child: Text(option.name),
                          ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          appState.setActiveDriver(value);
                        }
                      },
                    ),
                    const SizedBox(height: 18),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      value: driver.isReadyToWork,
                      onChanged: (value) =>
                          appState.toggleDriverReady(driver.id, value),
                      title: const Text('Ready to work'),
                      subtitle: Text(
                        driver.isReadyToWork
                            ? 'Your live location is available for matching.'
                            : 'Owners cannot discover you while this is off.',
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        _Pill(
                          text: driver.verificationStatus.label,
                          color:
                              driver.verificationStatus ==
                                  VerificationStatus.verified
                              ? const Color(0xFFDDEAE5)
                              : const Color(0xFFF6E0CF),
                        ),
                        _Pill(
                          text:
                              '${driver.averageRating.toStringAsFixed(1)} rating / ${driver.completedTrips} trips',
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _Band(
                      icon: Icons.badge_rounded,
                      color: const Color(0xFFE7D8F4),
                      text:
                          'License No. ${driver.licenseDetails.licenseNumber}',
                    ),
                    const SizedBox(height: 12),
                    _Band(
                      icon: Icons.event_available_rounded,
                      color: const Color(0xFFDDEAE5),
                      text:
                          'Expiry ${driver.licenseDetails.expiryDate.day}/${driver.licenseDetails.expiryDate.month}/${driver.licenseDetails.expiryDate.year}',
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _UploadToggle(
                            title: 'Front',
                            uploaded: driver.licenseDetails.hasFrontImage,
                            onTap: () => appState.toggleLicenseImage(
                              driver.id,
                              isFront: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _UploadToggle(
                            title: 'Back',
                            uploaded: driver.licenseDetails.hasBackImage,
                            onTap: () => appState.toggleLicenseImage(
                              driver.id,
                              isFront: false,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(
              width: halfWidth,
              child: _GlassCard(
                child: incoming == null
                    ? const _EmptyCard(
                        title: 'No incoming request for this driver',
                        description:
                            'Flip to the Owner side to create a booking, or switch to a driver inside the active match set.',
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _CardTitle(
                            eyebrow: 'Incoming Request',
                            title: 'A nearby owner is waiting for a driver.',
                            description:
                                'The driver sees the route and vehicle details before accepting.',
                          ),
                          const SizedBox(height: 16),
                          _Band(
                            icon: Icons.person_rounded,
                            color: const Color(0xFFF4E6D7),
                            text: '${appState.owner.name} needs a driver now',
                          ),
                          const SizedBox(height: 12),
                          _Band(
                            icon: Icons.directions_car_rounded,
                            color: const Color(0xFFDDEAE5),
                            text:
                                '${incoming.vehicle.displayName} / ${incoming.vehicle.transmission.label} / ${incoming.vehicle.category.label}',
                          ),
                          const SizedBox(height: 12),
                          _Band(
                            icon: Icons.alt_route_rounded,
                            color: const Color(0xFFEED8C8),
                            text:
                                '${incoming.pickup} -> ${incoming.destination}',
                          ),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            key: const Key('driver-accept-button'),
                            onPressed: () => appState.acceptBooking(driver.id),
                            icon: const Icon(Icons.check_circle_rounded),
                            label: const Text('Accept Job'),
                          ),
                        ],
                      ),
              ),
            ),
            SizedBox(
              width: halfWidth,
              child: _GlassCard(
                child: activeTrip == null
                    ? const _EmptyCard(
                        title: 'No active trip for this driver',
                        description:
                            'Once a request is accepted, the controls here move through arrival, start, and completion.',
                      )
                    : _DriverTripCard(
                        driverName: driver.name,
                        booking: activeTrip,
                        onAdvance: (stage) => appState.moveBookingTo(stage),
                      ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _OwnerStatusCard extends StatelessWidget {
  const _OwnerStatusCard({required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    final booking = appState.booking;
    final assigned = appState.assignedDriver;

    if (booking == null) {
      return const _EmptyCard(
        title: 'No active booking yet',
        description:
            'Create a request to broadcast pickup details and the selected vehicle profile.',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _CardTitle(
          eyebrow: 'Trip Liveboard',
          title: booking.stage.label,
          description: booking.stage == BookingStage.requested
              ? 'Request broadcast to ${appState.bookingFanoutCount} nearby drivers.'
              : assigned == null
              ? 'Waiting for a driver assignment.'
              : '${assigned.name} is now attached to this booking.',
        ),
        const SizedBox(height: 16),
        _StageList(currentStage: booking.stage),
        const SizedBox(height: 16),
        _Band(
          icon: Icons.local_taxi_rounded,
          color: const Color(0xFFDDEAE5),
          text:
              '${booking.vehicle.displayName} / ${booking.vehicle.transmission.label} / ${booking.vehicle.category.label}',
        ),
        const SizedBox(height: 12),
        _Band(
          icon: Icons.route_rounded,
          color: const Color(0xFFF4E6D7),
          text:
              '${booking.pickup} -> ${booking.destination}${booking.mode == BookingMode.hourly ? ' / ${booking.hourlyPackage}' : ''}',
        ),
        if (assigned != null) ...[
          const SizedBox(height: 16),
          _Pill(
            text:
                '${assigned.averageRating.toStringAsFixed(1)} rating / ${assigned.etaMinutes} min ETA / ${assigned.completedTrips} trips',
          ),
        ],
        if (booking.stage == BookingStage.completed) ...[
          const SizedBox(height: 16),
          FilledButton.tonalIcon(
            onPressed: appState.clearBooking,
            icon: const Icon(Icons.replay_rounded),
            label: const Text('Book Another Driver'),
          ),
        ],
      ],
    );
  }
}

class _DriverTripCard extends StatelessWidget {
  const _DriverTripCard({
    required this.driverName,
    required this.booking,
    required this.onAdvance,
  });

  final String driverName;
  final Booking booking;
  final ValueChanged<BookingStage> onAdvance;

  @override
  Widget build(BuildContext context) {
    final nextStage = switch (booking.stage) {
      BookingStage.driverAssigned => BookingStage.reachedOwner,
      BookingStage.reachedOwner => BookingStage.tripStarted,
      BookingStage.tripStarted => BookingStage.completed,
      _ => null,
    };

    final actionLabel = switch (booking.stage) {
      BookingStage.driverAssigned => 'Mark Reached',
      BookingStage.reachedOwner => 'Start Trip',
      BookingStage.tripStarted => 'Complete Trip',
      _ => 'Trip Complete',
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _CardTitle(
          eyebrow: 'Trip Management',
          title: booking.stage.label,
          description:
              '$driverName is managing ${booking.vehicle.displayName} for this owner request.',
        ),
        const SizedBox(height: 16),
        _StageList(currentStage: booking.stage),
        const SizedBox(height: 16),
        _Band(
          icon: Icons.route_rounded,
          color: const Color(0xFFF4E6D7),
          text: '${booking.pickup} -> ${booking.destination}',
        ),
        const SizedBox(height: 12),
        _Band(
          icon: Icons.directions_car_rounded,
          color: const Color(0xFFDDEAE5),
          text:
              '${booking.vehicle.displayName} / ${booking.vehicle.transmission.label} / ${booking.vehicle.category.label}',
        ),
        const SizedBox(height: 16),
        if (nextStage != null)
          FilledButton.icon(
            onPressed: () => onAdvance(nextStage),
            icon: const Icon(Icons.play_circle_fill_rounded),
            label: Text(actionLabel),
          )
        else
          Text(
            'This trip is complete. The owner can start a new booking now.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
      ],
    );
  }
}

class _GlassCard extends StatelessWidget {
  const _GlassCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(163),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A1F2A37),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _CardTitle extends StatelessWidget {
  const _CardTitle({
    required this.eyebrow,
    required this.title,
    required this.description,
  });

  final String eyebrow;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          eyebrow.toUpperCase(),
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: const Color(0xFFBB5C37),
            letterSpacing: 1.2,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(title, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(description, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }
}

class _RoleTab extends StatelessWidget {
  const _RoleTab({
    super.key,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 160,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: selected ? const Color(0xFF1F2A37) : Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: selected
                    ? const Color(0xFF576371)
                    : Colors.white.withAlpha(199),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 150,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(31),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: Colors.white70),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _VehiclePickCard extends StatelessWidget {
  const _VehiclePickCard({
    required this.vehicle,
    required this.selected,
    required this.onTap,
  });

  final Vehicle vehicle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 210,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFF1F2A37)
              : Colors.white.withAlpha(184),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              vehicle.displayName,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: selected ? Colors.white : null,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${vehicle.transmission.label} / ${vehicle.category.label}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: selected ? Colors.white70 : null,
              ),
            ),
            if (vehicle.isPreferred) ...[
              const SizedBox(height: 10),
              _Pill(
                text: 'Preferred',
                color: selected
                    ? const Color(0x33FFFFFF)
                    : const Color(0xFFF6E0CF),
                foreground: selected ? Colors.white : null,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _GarageTile extends StatelessWidget {
  const _GarageTile({
    required this.vehicle,
    required this.selected,
    required this.onSelect,
    required this.onMakePreferred,
  });

  final Vehicle vehicle;
  final bool selected;
  final VoidCallback onSelect;
  final VoidCallback onMakePreferred;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(189),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: selected
              ? const Color(0xFFBB5C37)
              : Theme.of(context).colorScheme.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  vehicle.displayName,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              if (vehicle.isPreferred)
                const _Pill(text: 'Default', color: Color(0xFFDDEAE5)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${vehicle.transmission.label} / ${vehicle.category.label}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              OutlinedButton(
                onPressed: onSelect,
                child: Text(selected ? 'Selected' : 'Use This Car'),
              ),
              if (!vehicle.isPreferred)
                TextButton(
                  onPressed: onMakePreferred,
                  child: const Text('Make Preferred'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DriverMatchTile extends StatelessWidget {
  const _DriverMatchTile({
    required this.driver,
    required this.assigned,
    required this.notified,
  });

  final DriverProfile driver;
  final bool assigned;
  final bool notified;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: assigned ? const Color(0xFF1F2A37) : Colors.white.withAlpha(199),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: assigned
                ? const Color(0xFFBB5C37)
                : const Color(0xFFE7D8F4),
            foregroundColor: assigned ? Colors.white : const Color(0xFF1F2A37),
            child: Text(driver.initials),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  driver.name,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: assigned ? Colors.white : null,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${driver.distanceKm.toStringAsFixed(1)} km / ${driver.etaMinutes} min / ${driver.averageRating.toStringAsFixed(1)} rating',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: assigned ? Colors.white70 : null,
                  ),
                ),
              ],
            ),
          ),
          if (assigned || notified)
            _Pill(
              text: assigned ? 'Assigned' : 'Notified',
              color: assigned
                  ? const Color(0x33FFFFFF)
                  : const Color(0xFFF6E0CF),
              foreground: assigned ? Colors.white : null,
            ),
        ],
      ),
    );
  }
}

class _StageList extends StatelessWidget {
  const _StageList({required this.currentStage});

  final BookingStage currentStage;

  @override
  Widget build(BuildContext context) {
    final currentIndex = BookingStage.values.indexOf(currentStage);

    return Column(
      children: [
        for (var i = 0; i < BookingStage.values.length; i++) ...[
          Row(
            children: [
              Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i <= currentIndex
                      ? const Color(0xFFBB5C37)
                      : const Color(0xFFE5D7C7),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  BookingStage.values[i].label,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            ],
          ),
          if (i != BookingStage.values.length - 1)
            Container(
              margin: const EdgeInsets.only(left: 7, top: 6, bottom: 6),
              width: 2,
              height: 16,
              color: i < currentIndex
                  ? const Color(0xFFBB5C37)
                  : const Color(0xFFE5D7C7),
            ),
        ],
      ],
    );
  }
}

class _Band extends StatelessWidget {
  const _Band({required this.icon, required this.color, required this.text});

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: const Color(0xFF1F2A37)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.text,
    this.color = const Color(0xFFEFE3D4),
    this.foreground,
  });

  final String text;
  final Color color;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: foreground,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _UploadToggle extends StatelessWidget {
  const _UploadToggle({
    required this.title,
    required this.uploaded,
    required this.onTap,
  });

  final String title;
  final bool uploaded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: uploaded
              ? const Color(0xFFDDEAE5)
              : Colors.white.withAlpha(194),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: uploaded
                ? const Color(0xFF3F6B5E)
                : Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              uploaded ? Icons.check_circle_rounded : Icons.upload_file_rounded,
              color: uploaded
                  ? const Color(0xFF3F6B5E)
                  : const Color(0xFF1F2A37),
            ),
            const SizedBox(height: 10),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              uploaded ? 'Uploaded' : 'Tap to simulate upload',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.title, required this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(184),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(description, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _VehicleFormSheet extends StatefulWidget {
  const _VehicleFormSheet({required this.onSubmit});

  final VehicleSubmitCallback onSubmit;

  @override
  State<_VehicleFormSheet> createState() => _VehicleFormSheetState();
}

class _VehicleFormSheetState extends State<_VehicleFormSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _brandController = TextEditingController();
  final TextEditingController _modelController = TextEditingController();
  TransmissionType _transmission = TransmissionType.automatic;
  VehicleCategory _category = VehicleCategory.suv;

  @override
  void dispose() {
    _brandController.dispose();
    _modelController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + inset),
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF9F2),
          borderRadius: BorderRadius.circular(28),
        ),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const _CardTitle(
                  eyebrow: 'Add Vehicle',
                  title: 'Store another car on the owner profile.',
                  description:
                      'Owners can keep several cars and choose the right one for each booking.',
                ),
                const SizedBox(height: 18),
                TextFormField(
                  controller: _brandController,
                  decoration: const InputDecoration(labelText: 'Brand'),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Enter the car brand'
                      : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _modelController,
                  decoration: const InputDecoration(labelText: 'Model'),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Enter the model'
                      : null,
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<TransmissionType>(
                  initialValue: _transmission,
                  decoration: const InputDecoration(labelText: 'Transmission'),
                  items: [
                    for (final transmission in TransmissionType.values)
                      DropdownMenuItem(
                        value: transmission,
                        child: Text(transmission.label),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _transmission = value;
                      });
                    }
                  },
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<VehicleCategory>(
                  initialValue: _category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: [
                    for (final category in VehicleCategory.values)
                      DropdownMenuItem(
                        value: category,
                        child: Text(category.label),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _category = value;
                      });
                    }
                  },
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: () {
                    if (!_formKey.currentState!.validate()) {
                      return;
                    }
                    widget.onSubmit(
                      _brandController.text.trim(),
                      _modelController.text.trim(),
                      _transmission,
                      _category,
                    );
                    Navigator.of(context).pop();
                  },
                  icon: const Icon(Icons.add_circle_rounded),
                  label: const Text('Add Vehicle'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
