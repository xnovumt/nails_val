import '../domain/models/addon.dart';
import '../domain/models/appointment.dart';
import '../domain/models/nail_design.dart';
import '../domain/models/technician.dart';

abstract class StudioRepository {
  bool get isCloudConnected;
  String get backendLabel;

  Future<List<NailDesign>> fetchDesigns();
  Future<List<DesignAddon>> fetchAddons();
  Future<List<Technician>> fetchTechnicians();
  Future<List<Appointment>> fetchAppointments();
  Future<Appointment> createAppointment(Appointment appointment);
  Future<void> updateAppointmentStatus(String id, AppointmentStatus status);
  Future<NailDesign> createDesign(NailDesign design);
}
