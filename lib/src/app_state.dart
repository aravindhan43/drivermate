import 'package:flutter/foundation.dart';

T _enumByName<T extends Enum>(List<T> values, String name, T fallback) {
  for (final value in values) {
    if (value.name == name) {
      return value;
    }
  }
  return fallback;
}

String _readString(
  Map<String, dynamic> map,
  String key, [
  String fallback = '',
]) {
  final value = map[key];
  return value is String ? value : fallback;
}

bool _readBool(Map<String, dynamic> map, String key, [bool fallback = false]) {
  final value = map[key];
  return value is bool ? value : fallback;
}

double _readDouble(
  Map<String, dynamic> map,
  String key, [
  double fallback = 0,
]) {
  final value = map[key];
  if (value is num) {
    return value.toDouble();
  }
  return fallback;
}

int _readInt(Map<String, dynamic> map, String key, [int fallback = 0]) {
  final value = map[key];
  if (value is num) {
    return value.toInt();
  }
  return fallback;
}

Map<String, dynamic> _readMap(Map<String, dynamic> map, String key) {
  final value = map[key];
  if (value is Map<String, dynamic>) {
    return value;
  }
  if (value is Map) {
    return Map<String, dynamic>.from(value);
  }
  return <String, dynamic>{};
}

List<Map<String, dynamic>> _readMapList(Map<String, dynamic> map, String key) {
  final value = map[key];
  if (value is! List) {
    return const <Map<String, dynamic>>[];
  }

  return value.map((item) {
    if (item is Map<String, dynamic>) {
      return item;
    }
    if (item is Map) {
      return Map<String, dynamic>.from(item);
    }
    return <String, dynamic>{};
  }).toList();
}

DateTime _readDateTime(
  Map<String, dynamic> map,
  String key, [
  DateTime? fallback,
]) {
  final value = map[key];
  if (value is String) {
    return DateTime.tryParse(value) ?? fallback ?? DateTime.now();
  }
  return fallback ?? DateTime.now();
}

enum TransmissionType { manual, automatic }

enum VehicleCategory { hatchback, sedan, suv }

enum VerificationStatus { pending, verified, rejected }

enum BookingMode { trip, hourly }

enum BookingStage {
  requested,
  driverAssigned,
  reachedOwner,
  tripStarted,
  completed,
}

extension TransmissionTypeX on TransmissionType {
  String get label => switch (this) {
    TransmissionType.manual => 'Manual',
    TransmissionType.automatic => 'Automatic',
  };
}

extension VehicleCategoryX on VehicleCategory {
  String get label => switch (this) {
    VehicleCategory.hatchback => 'Hatchback',
    VehicleCategory.sedan => 'Sedan',
    VehicleCategory.suv => 'SUV',
  };
}

extension VerificationStatusX on VerificationStatus {
  String get label => switch (this) {
    VerificationStatus.pending => 'Pending',
    VerificationStatus.verified => 'Verified',
    VerificationStatus.rejected => 'Rejected',
  };
}

extension BookingModeX on BookingMode {
  String get label => switch (this) {
    BookingMode.trip => 'Trip',
    BookingMode.hourly => 'Hourly',
  };
}

extension BookingStageX on BookingStage {
  String get label => switch (this) {
    BookingStage.requested => 'Request Sent',
    BookingStage.driverAssigned => 'Driver On The Way',
    BookingStage.reachedOwner => 'Driver Reached',
    BookingStage.tripStarted => 'Trip Started',
    BookingStage.completed => 'Trip Completed',
  };
}

class Vehicle {
  const Vehicle({
    required this.id,
    required this.brand,
    required this.model,
    required this.transmission,
    required this.category,
    required this.isPreferred,
  });

  final String id;
  final String brand;
  final String model;
  final TransmissionType transmission;
  final VehicleCategory category;
  final bool isPreferred;

  String get displayName => '$brand $model';

  Vehicle copyWith({
    String? id,
    String? brand,
    String? model,
    TransmissionType? transmission,
    VehicleCategory? category,
    bool? isPreferred,
  }) {
    return Vehicle(
      id: id ?? this.id,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      transmission: transmission ?? this.transmission,
      category: category ?? this.category,
      isPreferred: isPreferred ?? this.isPreferred,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'brand': brand,
      'model': model,
      'transmission': transmission.name,
      'category': category.name,
      'isPreferred': isPreferred,
    };
  }

  factory Vehicle.fromMap(Map<String, dynamic> map) {
    return Vehicle(
      id: _readString(map, 'id'),
      brand: _readString(map, 'brand'),
      model: _readString(map, 'model'),
      transmission: _enumByName(
        TransmissionType.values,
        _readString(map, 'transmission'),
        TransmissionType.manual,
      ),
      category: _enumByName(
        VehicleCategory.values,
        _readString(map, 'category'),
        VehicleCategory.sedan,
      ),
      isPreferred: _readBool(map, 'isPreferred'),
    );
  }
}

class LicenseDetails {
  const LicenseDetails({
    required this.licenseNumber,
    required this.expiryDate,
    required this.hasFrontImage,
    required this.hasBackImage,
  });

  final String licenseNumber;
  final DateTime expiryDate;
  final bool hasFrontImage;
  final bool hasBackImage;

  bool get isComplete => hasFrontImage && hasBackImage;

  LicenseDetails copyWith({
    String? licenseNumber,
    DateTime? expiryDate,
    bool? hasFrontImage,
    bool? hasBackImage,
  }) {
    return LicenseDetails(
      licenseNumber: licenseNumber ?? this.licenseNumber,
      expiryDate: expiryDate ?? this.expiryDate,
      hasFrontImage: hasFrontImage ?? this.hasFrontImage,
      hasBackImage: hasBackImage ?? this.hasBackImage,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'licenseNumber': licenseNumber,
      'expiryDate': expiryDate.toIso8601String(),
      'hasFrontImage': hasFrontImage,
      'hasBackImage': hasBackImage,
    };
  }

  factory LicenseDetails.fromMap(Map<String, dynamic> map) {
    return LicenseDetails(
      licenseNumber: _readString(map, 'licenseNumber'),
      expiryDate: _readDateTime(map, 'expiryDate'),
      hasFrontImage: _readBool(map, 'hasFrontImage'),
      hasBackImage: _readBool(map, 'hasBackImage'),
    );
  }
}

class DriverProfile {
  const DriverProfile({
    required this.id,
    required this.name,
    required this.averageRating,
    required this.distanceKm,
    required this.etaMinutes,
    required this.isReadyToWork,
    required this.verificationStatus,
    required this.licenseDetails,
    required this.supportedTransmissions,
    required this.supportedCategories,
    required this.completedTrips,
  });

  final String id;
  final String name;
  final double averageRating;
  final double distanceKm;
  final int etaMinutes;
  final bool isReadyToWork;
  final VerificationStatus verificationStatus;
  final LicenseDetails licenseDetails;
  final Set<TransmissionType> supportedTransmissions;
  final Set<VehicleCategory> supportedCategories;
  final int completedTrips;

  bool canDrive(Vehicle vehicle) {
    return supportedTransmissions.contains(vehicle.transmission) &&
        supportedCategories.contains(vehicle.category);
  }

  String get initials {
    final parts = name.split(' ');
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return '${parts.first.substring(0, 1)}${parts.last.substring(0, 1)}'
        .toUpperCase();
  }

  DriverProfile copyWith({
    String? id,
    String? name,
    double? averageRating,
    double? distanceKm,
    int? etaMinutes,
    bool? isReadyToWork,
    VerificationStatus? verificationStatus,
    LicenseDetails? licenseDetails,
    Set<TransmissionType>? supportedTransmissions,
    Set<VehicleCategory>? supportedCategories,
    int? completedTrips,
  }) {
    return DriverProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      averageRating: averageRating ?? this.averageRating,
      distanceKm: distanceKm ?? this.distanceKm,
      etaMinutes: etaMinutes ?? this.etaMinutes,
      isReadyToWork: isReadyToWork ?? this.isReadyToWork,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      licenseDetails: licenseDetails ?? this.licenseDetails,
      supportedTransmissions:
          supportedTransmissions ?? this.supportedTransmissions,
      supportedCategories: supportedCategories ?? this.supportedCategories,
      completedTrips: completedTrips ?? this.completedTrips,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'averageRating': averageRating,
      'distanceKm': distanceKm,
      'etaMinutes': etaMinutes,
      'isReadyToWork': isReadyToWork,
      'verificationStatus': verificationStatus.name,
      'licenseDetails': licenseDetails.toMap(),
      'supportedTransmissions': supportedTransmissions
          .map((item) => item.name)
          .toList(),
      'supportedCategories': supportedCategories
          .map((item) => item.name)
          .toList(),
      'completedTrips': completedTrips,
    };
  }

  factory DriverProfile.fromMap(Map<String, dynamic> map) {
    Set<TransmissionType> parseTransmissions() {
      final raw = map['supportedTransmissions'];
      if (raw is! List) {
        return const {TransmissionType.manual};
      }
      return raw
          .whereType<String>()
          .map(
            (name) => _enumByName(
              TransmissionType.values,
              name,
              TransmissionType.manual,
            ),
          )
          .toSet();
    }

    Set<VehicleCategory> parseCategories() {
      final raw = map['supportedCategories'];
      if (raw is! List) {
        return const {VehicleCategory.sedan};
      }
      return raw
          .whereType<String>()
          .map(
            (name) => _enumByName(
              VehicleCategory.values,
              name,
              VehicleCategory.sedan,
            ),
          )
          .toSet();
    }

    return DriverProfile(
      id: _readString(map, 'id'),
      name: _readString(map, 'name'),
      averageRating: _readDouble(map, 'averageRating'),
      distanceKm: _readDouble(map, 'distanceKm'),
      etaMinutes: _readInt(map, 'etaMinutes'),
      isReadyToWork: _readBool(map, 'isReadyToWork'),
      verificationStatus: _enumByName(
        VerificationStatus.values,
        _readString(map, 'verificationStatus'),
        VerificationStatus.pending,
      ),
      licenseDetails: LicenseDetails.fromMap(_readMap(map, 'licenseDetails')),
      supportedTransmissions: parseTransmissions().isEmpty
          ? {TransmissionType.manual}
          : parseTransmissions(),
      supportedCategories: parseCategories().isEmpty
          ? {VehicleCategory.sedan}
          : parseCategories(),
      completedTrips: _readInt(map, 'completedTrips'),
    );
  }
}

class OwnerProfile {
  const OwnerProfile({
    required this.id,
    required this.name,
    required this.phone,
    required this.vehicles,
    required this.selectedVehicleId,
  });

  final String id;
  final String name;
  final String phone;
  final List<Vehicle> vehicles;
  final String selectedVehicleId;

  OwnerProfile copyWith({
    String? id,
    String? name,
    String? phone,
    List<Vehicle>? vehicles,
    String? selectedVehicleId,
  }) {
    return OwnerProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      vehicles: vehicles ?? this.vehicles,
      selectedVehicleId: selectedVehicleId ?? this.selectedVehicleId,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'vehicles': vehicles.map((vehicle) => vehicle.toMap()).toList(),
      'selectedVehicleId': selectedVehicleId,
    };
  }

  factory OwnerProfile.fromMap(Map<String, dynamic> map) {
    final vehicles = _readMapList(
      map,
      'vehicles',
    ).map(Vehicle.fromMap).toList();
    return OwnerProfile(
      id: _readString(map, 'id'),
      name: _readString(map, 'name'),
      phone: _readString(map, 'phone'),
      vehicles: vehicles,
      selectedVehicleId: _readString(
        map,
        'selectedVehicleId',
        vehicles.isEmpty ? '' : vehicles.first.id,
      ),
    );
  }
}

class Booking {
  const Booking({
    required this.id,
    required this.ownerId,
    required this.pickup,
    required this.destination,
    required this.mode,
    required this.vehicle,
    required this.stage,
    required this.createdAt,
    this.driverId,
    this.hourlyPackage,
  });

  final String id;
  final String ownerId;
  final String pickup;
  final String destination;
  final BookingMode mode;
  final String? hourlyPackage;
  final Vehicle vehicle;
  final String? driverId;
  final BookingStage stage;
  final DateTime createdAt;

  Booking copyWith({String? driverId, BookingStage? stage}) {
    return Booking(
      id: id,
      ownerId: ownerId,
      pickup: pickup,
      destination: destination,
      mode: mode,
      hourlyPackage: hourlyPackage,
      vehicle: vehicle,
      driverId: driverId ?? this.driverId,
      stage: stage ?? this.stage,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'ownerId': ownerId,
      'pickup': pickup,
      'destination': destination,
      'mode': mode.name,
      'hourlyPackage': hourlyPackage,
      'vehicle': vehicle.toMap(),
      'driverId': driverId,
      'stage': stage.name,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Booking.fromMap(Map<String, dynamic> map) {
    return Booking(
      id: _readString(map, 'id'),
      ownerId: _readString(map, 'ownerId'),
      pickup: _readString(map, 'pickup'),
      destination: _readString(map, 'destination'),
      mode: _enumByName(
        BookingMode.values,
        _readString(map, 'mode'),
        BookingMode.trip,
      ),
      hourlyPackage: map['hourlyPackage'] as String?,
      vehicle: Vehicle.fromMap(_readMap(map, 'vehicle')),
      driverId: map['driverId'] as String?,
      stage: _enumByName(
        BookingStage.values,
        _readString(map, 'stage'),
        BookingStage.requested,
      ),
      createdAt: _readDateTime(map, 'createdAt'),
    );
  }
}

class AppState extends ChangeNotifier {
  AppState({
    required OwnerProfile owner,
    required List<DriverProfile> drivers,
    required String activeDriverId,
    Booking? booking,
  }) : _owner = owner,
       _drivers = drivers,
       _activeDriverId = activeDriverId,
       _booking = booking;

  OwnerProfile _owner;
  List<DriverProfile> _drivers;
  String _activeDriverId;
  Booking? _booking;

  OwnerProfile get owner => _owner;
  List<DriverProfile> get drivers => List.unmodifiable(_drivers);
  Booking? get booking => _booking;
  String get activeDriverId => _activeDriverId;

  DriverProfile get activeDriver =>
      _drivers.firstWhere((driver) => driver.id == _activeDriverId);

  Vehicle get selectedVehicle => _owner.vehicles.firstWhere(
    (vehicle) => vehicle.id == _owner.selectedVehicleId,
    orElse: () => _owner.vehicles.first,
  );

  DriverProfile? get assignedDriver {
    final driverId = _booking?.driverId;
    if (driverId == null) {
      return null;
    }
    for (final driver in _drivers) {
      if (driver.id == driverId) {
        return driver;
      }
    }
    return null;
  }

  List<DriverProfile> get ownerMatches =>
      _sortedCompatibleDrivers(selectedVehicle).take(3).toList();

  int get verifiedReadyDriversCount => _drivers.where((driver) {
    return driver.isReadyToWork &&
        driver.verificationStatus == VerificationStatus.verified;
  }).length;

  Booking? incomingRequestForDriver(String driverId) {
    final currentBooking = _booking;
    if (currentBooking == null ||
        currentBooking.stage != BookingStage.requested) {
      return null;
    }

    final candidateIds = _sortedCompatibleDrivers(
      currentBooking.vehicle,
    ).take(3).map((driver) => driver.id);

    return candidateIds.contains(driverId) ? currentBooking : null;
  }

  int get bookingFanoutCount {
    final currentBooking = _booking;
    if (currentBooking == null) {
      return 0;
    }
    return _sortedCompatibleDrivers(currentBooking.vehicle).take(3).length;
  }

  Map<String, dynamic> toMap() {
    return {
      'owner': _owner.toMap(),
      'drivers': _drivers.map((driver) => driver.toMap()).toList(),
      'activeDriverId': _activeDriverId,
      'booking': _booking?.toMap(),
    };
  }

  void replaceWith(AppState nextState, {bool notify = true}) {
    _owner = nextState.owner;
    _drivers = List<DriverProfile>.from(nextState.drivers);
    _activeDriverId = nextState.activeDriverId;
    _booking = nextState.booking;

    if (notify) {
      notifyListeners();
    }
  }

  void setActiveDriver(String driverId) {
    _activeDriverId = driverId;
    notifyListeners();
  }

  void setSelectedVehicle(String vehicleId) {
    _owner = _owner.copyWith(selectedVehicleId: vehicleId);
    notifyListeners();
  }

  void setPreferredVehicle(String vehicleId) {
    final vehicles = _owner.vehicles
        .map(
          (vehicle) => vehicle.copyWith(isPreferred: vehicle.id == vehicleId),
        )
        .toList();

    _owner = _owner.copyWith(vehicles: vehicles, selectedVehicleId: vehicleId);
    notifyListeners();
  }

  void addVehicle({
    required String brand,
    required String model,
    required TransmissionType transmission,
    required VehicleCategory category,
  }) {
    final vehicle = Vehicle(
      id: 'vehicle-${_owner.vehicles.length + 1}',
      brand: brand,
      model: model,
      transmission: transmission,
      category: category,
      isPreferred: _owner.vehicles.isEmpty,
    );

    _owner = _owner.copyWith(
      vehicles: [..._owner.vehicles, vehicle],
      selectedVehicleId: _owner.vehicles.isEmpty
          ? vehicle.id
          : _owner.selectedVehicleId,
    );
    notifyListeners();
  }

  void toggleDriverReady(String driverId, bool isReady) {
    _updateDriver(
      driverId,
      (driver) => driver.copyWith(isReadyToWork: isReady),
    );
  }

  void toggleLicenseImage(String driverId, {required bool isFront}) {
    _updateDriver(driverId, (driver) {
      return driver.copyWith(
        licenseDetails: driver.licenseDetails.copyWith(
          hasFrontImage: isFront ? !driver.licenseDetails.hasFrontImage : null,
          hasBackImage: isFront ? null : !driver.licenseDetails.hasBackImage,
        ),
      );
    });
  }

  void requestDriver({
    required String pickup,
    required String destination,
    required BookingMode mode,
    String? hourlyPackage,
  }) {
    final candidates = ownerMatches;
    if (candidates.isEmpty) {
      return;
    }

    _booking = Booking(
      id: 'booking-${DateTime.now().millisecondsSinceEpoch}',
      ownerId: _owner.id,
      pickup: pickup,
      destination: destination,
      mode: mode,
      hourlyPackage: hourlyPackage,
      vehicle: selectedVehicle,
      stage: BookingStage.requested,
      createdAt: DateTime.now(),
    );
    notifyListeners();
  }

  void acceptBooking(String driverId) {
    final currentBooking = incomingRequestForDriver(driverId);
    if (currentBooking == null) {
      return;
    }

    _booking = currentBooking.copyWith(
      driverId: driverId,
      stage: BookingStage.driverAssigned,
    );
    _activeDriverId = driverId;
    notifyListeners();
  }

  void moveBookingTo(BookingStage stage) {
    final currentBooking = _booking;
    if (currentBooking == null || currentBooking.driverId == null) {
      return;
    }

    _booking = currentBooking.copyWith(stage: stage);

    if (stage == BookingStage.completed) {
      _updateDriver(
        currentBooking.driverId!,
        (driver) => driver.copyWith(completedTrips: driver.completedTrips + 1),
        notify: false,
      );
    }

    notifyListeners();
  }

  void clearBooking() {
    _booking = null;
    notifyListeners();
  }

  List<DriverProfile> _sortedCompatibleDrivers(Vehicle vehicle) {
    final compatibleDrivers = _drivers.where((driver) {
      return driver.isReadyToWork &&
          driver.verificationStatus == VerificationStatus.verified &&
          driver.canDrive(vehicle);
    }).toList();

    compatibleDrivers.sort((left, right) {
      final byDistance = left.distanceKm.compareTo(right.distanceKm);
      if (byDistance != 0) {
        return byDistance;
      }
      final byRating = right.averageRating.compareTo(left.averageRating);
      if (byRating != 0) {
        return byRating;
      }
      return right.completedTrips.compareTo(left.completedTrips);
    });

    return compatibleDrivers;
  }

  void _updateDriver(
    String driverId,
    DriverProfile Function(DriverProfile driver) update, {
    bool notify = true,
  }) {
    _drivers = _drivers.map((driver) {
      if (driver.id != driverId) {
        return driver;
      }
      return update(driver);
    }).toList();

    if (notify) {
      notifyListeners();
    }
  }

  factory AppState.fromMap(Map<String, dynamic> map) {
    final owner = OwnerProfile.fromMap(_readMap(map, 'owner'));
    final drivers = _readMapList(
      map,
      'drivers',
    ).map(DriverProfile.fromMap).toList();
    final bookingMap = map['booking'];
    final activeDriverId = _readString(
      map,
      'activeDriverId',
      drivers.isEmpty ? '' : drivers.first.id,
    );
    final resolvedActiveDriverId =
        drivers.any((driver) => driver.id == activeDriverId)
        ? activeDriverId
        : (drivers.isEmpty ? '' : drivers.first.id);

    return AppState(
      owner: owner,
      drivers: drivers,
      activeDriverId: resolvedActiveDriverId,
      booking: bookingMap is Map
          ? Booking.fromMap(Map<String, dynamic>.from(bookingMap))
          : null,
    );
  }

  factory AppState.seed() {
    return AppState(
      owner: const OwnerProfile(
        id: 'owner-1',
        name: 'Rhea Malhotra',
        phone: '+91 98765 43210',
        selectedVehicleId: 'vehicle-1',
        vehicles: [
          Vehicle(
            id: 'vehicle-1',
            brand: 'Hyundai',
            model: 'Creta',
            transmission: TransmissionType.automatic,
            category: VehicleCategory.suv,
            isPreferred: true,
          ),
          Vehicle(
            id: 'vehicle-2',
            brand: 'Honda',
            model: 'Amaze',
            transmission: TransmissionType.manual,
            category: VehicleCategory.sedan,
            isPreferred: false,
          ),
        ],
      ),
      activeDriverId: 'driver-1',
      drivers: [
        DriverProfile(
          id: 'driver-1',
          name: 'Aarav Singh',
          averageRating: 4.9,
          distanceKm: 2.2,
          etaMinutes: 6,
          isReadyToWork: true,
          verificationStatus: VerificationStatus.verified,
          completedTrips: 418,
          supportedTransmissions: const {
            TransmissionType.manual,
            TransmissionType.automatic,
          },
          supportedCategories: const {
            VehicleCategory.hatchback,
            VehicleCategory.sedan,
            VehicleCategory.suv,
          },
          licenseDetails: LicenseDetails(
            licenseNumber: 'KA01-2020-4439211',
            expiryDate: DateTime(2028, 8, 14),
            hasFrontImage: true,
            hasBackImage: true,
          ),
        ),
        DriverProfile(
          id: 'driver-2',
          name: 'Nisha Fernandes',
          averageRating: 4.8,
          distanceKm: 3.4,
          etaMinutes: 8,
          isReadyToWork: true,
          verificationStatus: VerificationStatus.verified,
          completedTrips: 276,
          supportedTransmissions: const {
            TransmissionType.manual,
            TransmissionType.automatic,
          },
          supportedCategories: const {
            VehicleCategory.hatchback,
            VehicleCategory.sedan,
          },
          licenseDetails: LicenseDetails(
            licenseNumber: 'KA05-2019-9841022',
            expiryDate: DateTime(2027, 11, 30),
            hasFrontImage: true,
            hasBackImage: true,
          ),
        ),
        DriverProfile(
          id: 'driver-3',
          name: 'Imran Shaikh',
          averageRating: 4.7,
          distanceKm: 4.1,
          etaMinutes: 10,
          isReadyToWork: true,
          verificationStatus: VerificationStatus.verified,
          completedTrips: 193,
          supportedTransmissions: const {TransmissionType.automatic},
          supportedCategories: const {
            VehicleCategory.sedan,
            VehicleCategory.suv,
          },
          licenseDetails: LicenseDetails(
            licenseNumber: 'MH02-2021-2847305',
            expiryDate: DateTime(2029, 2, 17),
            hasFrontImage: true,
            hasBackImage: false,
          ),
        ),
        DriverProfile(
          id: 'driver-4',
          name: 'Danish Khan',
          averageRating: 4.6,
          distanceKm: 5.6,
          etaMinutes: 13,
          isReadyToWork: false,
          verificationStatus: VerificationStatus.verified,
          completedTrips: 124,
          supportedTransmissions: const {TransmissionType.manual},
          supportedCategories: const {
            VehicleCategory.hatchback,
            VehicleCategory.sedan,
          },
          licenseDetails: LicenseDetails(
            licenseNumber: 'DL03-2018-5558129',
            expiryDate: DateTime(2027, 6, 9),
            hasFrontImage: true,
            hasBackImage: true,
          ),
        ),
        DriverProfile(
          id: 'driver-5',
          name: 'Ritu Nair',
          averageRating: 4.8,
          distanceKm: 2.7,
          etaMinutes: 7,
          isReadyToWork: true,
          verificationStatus: VerificationStatus.pending,
          completedTrips: 88,
          supportedTransmissions: const {
            TransmissionType.manual,
            TransmissionType.automatic,
          },
          supportedCategories: const {
            VehicleCategory.hatchback,
            VehicleCategory.sedan,
            VehicleCategory.suv,
          },
          licenseDetails: LicenseDetails(
            licenseNumber: 'KL07-2022-1182042',
            expiryDate: DateTime(2028, 12, 5),
            hasFrontImage: true,
            hasBackImage: false,
          ),
        ),
      ],
    );
  }
}
