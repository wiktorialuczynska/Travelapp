import 'dart:async';

import 'package:geolocator/geolocator.dart';

import 'location.dart';

/// Co telefon pozwala z lokalizacją.
enum LocatorAccess { granted, denied, deniedForever, serviceOff }

/// Źródło pozycji telefonu (w testach podmieniane).
abstract class Locator {
  /// Sprawdza zgodę bez pytania użytkownika.
  Future<LocatorAccess> check();

  /// Pyta o zgodę „gdy aplikacja jest otwarta”, jeśli trzeba.
  Future<LocatorAccess> request();

  /// Pozycje przy zmianie miejsca o ok. [distanceM] metrów.
  Stream<GeoPoint> positions({int distanceM = 75});

  /// Otwiera ustawienia aplikacji (gdy zgoda jest odrzucona na stałe); false, gdy się nie da.
  Future<bool> openSettings();
}

class DeviceLocator implements Locator {
  const DeviceLocator();

  LocatorAccess _map(LocationPermission p) => switch (p) {
    LocationPermission.always || LocationPermission.whileInUse => LocatorAccess.granted,
    LocationPermission.deniedForever => LocatorAccess.deniedForever,
    _ => LocatorAccess.denied,
  };

  @override
  Future<LocatorAccess> check() async {
    if (!await Geolocator.isLocationServiceEnabled()) return LocatorAccess.serviceOff;
    return _map(await Geolocator.checkPermission());
  }

  @override
  Future<LocatorAccess> request() async {
    if (!await Geolocator.isLocationServiceEnabled()) return LocatorAccess.serviceOff;
    var p = await Geolocator.checkPermission();
    if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
    return _map(p);
  }

  @override
  Stream<GeoPoint> positions({int distanceM = 75}) => Geolocator.getPositionStream(
    // Wysoka dokładność, ale bez ciągłych aktualizacji: dopiero po przejściu kilkudziesięciu metrów.
    locationSettings: LocationSettings(accuracy: LocationAccuracy.high, distanceFilter: distanceM),
  ).map((p) => GeoPoint(p.latitude, p.longitude, accuracyM: p.accuracy));

  @override
  Future<bool> openSettings() async {
    try {
      return await Geolocator.openAppSettings();
    } catch (_) {
      return false;
    }
  }
}
