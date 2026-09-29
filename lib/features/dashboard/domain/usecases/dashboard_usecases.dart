import '../entities/business_profile.dart';
import '../entities/product.dart';
import '../repositories/i_business_management_repository.dart';
import '../../../../core/errors/failures.dart';
import '../../../discoveries/domain/entities/service.dart';

class GetMyProfileUseCase {
  const GetMyProfileUseCase(this._repo);
  final IBusinessManagementRepository _repo;
  Future<({BusinessProfile? profile, Failure? failure})> call() =>
      _repo.getMyProfile();
}

class CreateProfileUseCase {
  const CreateProfileUseCase(this._repo);
  final IBusinessManagementRepository _repo;
  Future<({BusinessProfile? profile, Failure? failure})> call({
    required String businessName,
    required String businessType,
    String? description,
    String? website,
    String? instagram,
    String? facebook,
    String? whatsapp,
  }) =>
      _repo.createProfile(
        businessName: businessName,
        businessType: businessType,
        description: description,
        website: website,
        instagram: instagram,
        facebook: facebook,
        whatsapp: whatsapp,
      );
}


class UpdateProfileUseCase {
  const UpdateProfileUseCase(this._repo);
  final IBusinessManagementRepository _repo;
  Future<({BusinessProfile? profile, Failure? failure})> call({
    required String businessName,
    String? description,
    String? website,
    String? instagram,
    String? facebook,
    String? whatsapp,
    Map<String, dynamic>? businessHours,
  }) =>
      _repo.updateProfile(
        businessName:  businessName,
        description:   description,
        website:       website,
        instagram:     instagram,
        facebook:      facebook,
        whatsapp:      whatsapp,
        businessHours: businessHours,
      );
}

class GetScheduleUseCase {
  const GetScheduleUseCase(this._repo);
  final IBusinessManagementRepository _repo;
  Future<({List<ServiceAvailability>? schedule, Failure? failure})> call() =>
      _repo.getSchedule();
}

class UpdateScheduleUseCase {
  const UpdateScheduleUseCase(this._repo);
  final IBusinessManagementRepository _repo;
  Future<({List<ServiceAvailability>? schedule, Failure? failure})> call(
      List<ServiceAvailability> schedule,
      ) =>
      _repo.updateSchedule(schedule);
}

class GetStaffUseCase {
  const GetStaffUseCase(this._repo);
  final IBusinessManagementRepository _repo;
  Future<({List<StaffMember>? staff, Failure? failure})> call() =>
      _repo.getStaff();
}

class AddStaffUseCase {
  const AddStaffUseCase(this._repo);
  final IBusinessManagementRepository _repo;
  Future<({StaffMember? member, Failure? failure})> call({
    required String name,
    String? email,
    String? phone,
    List<String>? specialties,
  }) =>
      _repo.addStaff(
          name: name, email: email, phone: phone, specialties: specialties);
}

class RemoveStaffUseCase {
  const RemoveStaffUseCase(this._repo);
  final IBusinessManagementRepository _repo;
  Future<({bool? success, Failure? failure})> call(String staffId) =>
      _repo.removeStaff(staffId);
}

class GetAnalyticsUseCase {
  const GetAnalyticsUseCase(this._repo);
  final IBusinessManagementRepository _repo;
  Future<({AnalyticsSummary? analytics, Failure? failure})> call() =>
      _repo.getAnalytics();
}

class PaySubscriptionUseCase {
  const PaySubscriptionUseCase(this._repo);
  final IBusinessManagementRepository _repo;
  Future<({bool? success, Failure? failure})> call({required String phone}) =>
      _repo.paySubscription(phone: phone);
}

class AddServiceUseCase {
  const AddServiceUseCase(this._repo);
  final IBusinessManagementRepository _repo;
  Future<({Service? service, Failure? failure})> call({
    required String name,
    required String categoryId,
    required double price,
    int? durationMinutes,
    String? description,
  }) =>
      _repo.addService(
        name: name,
        categoryId: categoryId,
        price: price,
        durationMinutes: durationMinutes,
        description: description,
      );
}

class GetProductsUseCase {
  const GetProductsUseCase(this._repo);
  final IBusinessManagementRepository _repo;
  Future<({List<Product>? products, Failure? failure})> call() =>
      _repo.getProducts();
}

class AddProductUseCase {
  const AddProductUseCase(this._repo);
  final IBusinessManagementRepository _repo;
  Future<({Product? product, Failure? failure})> call({
    required String name,
    required String categoryId,
    required double price,
    required int stock,
    String? description,
  }) =>
      _repo.addProduct(
        name: name,
        categoryId: categoryId,
        price: price,
        stock: stock,
        description: description,
      );
}

class UploadProductImagesUseCase {
  const UploadProductImagesUseCase(this._repo);
  final IBusinessManagementRepository _repo;
  Future<({Product? product, Failure? failure})> call({
    required String productId,
    required List<String> imagePaths,
  }) =>
      _repo.uploadProductImages(productId: productId, imagePaths: imagePaths);
}

class UploadServiceImagesUseCase {
  const UploadServiceImagesUseCase(this._repo);
  final IBusinessManagementRepository _repo;
  Future<({Service? service, Failure? failure})> call({
    required String serviceId,
    required List<String> imagePaths,
  }) =>
      _repo.uploadServiceImages(serviceId: serviceId, imagePaths: imagePaths);
}