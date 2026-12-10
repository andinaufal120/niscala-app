//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

import 'package:niscala_api/api.dart';
import 'package:test/test.dart';


/// tests for ManagersApi
void main() {
  // final instance = ManagersApi();

  group('tests for ManagersApi', () {
    // Create Manager
    //
    // Add a manager to properties of the Owner and return them with an invitation.
    //
    //Future<Manager> createManager(ManagerInput managerInput) async
    test('test createManager', () async {
      // TODO
    });

    // Delete Manager
    //
    // Revoke the manager's assignments to the Owner's properties; history is kept.
    //
    //Future deleteManager(String managerId) async
    test('test deleteManager', () async {
      // TODO
    });

    // Get Installment Review Permission
    //
    // Return whether this Manager can decide proposals on this property.
    //
    //Future<InstallmentReviewPermission> getInstallmentReviewPermission(String managerId, String propertyId) async
    test('test getInstallmentReviewPermission', () async {
      // TODO
    });

    // Get Manager
    //
    // Return a manager's detail, with the invitation while not activated.
    //
    //Future<Manager> getManager(String managerId) async
    test('test getManager', () async {
      // TODO
    });

    // List Managers
    //
    // List the Owner's managers, optionally only those assigned to one property.
    //
    //Future<ManagerList> listManagers({ String propertyId }) async
    test('test listManagers', () async {
      // TODO
    });

    // Regenerate Manager Invitation
    //
    // Create a new invitation link for a manager, invalidating the old one.
    //
    //Future<ManagerInvitation> regenerateManagerInvitation(String managerId) async
    test('test regenerateManagerInvitation', () async {
      // TODO
    });

    // Update Installment Review Permission
    //
    // Change this Manager's proposal review permission for this property.
    //
    //Future<InstallmentReviewPermission> updateInstallmentReviewPermission(String managerId, String propertyId, InstallmentReviewPermission installmentReviewPermission) async
    test('test updateInstallmentReviewPermission', () async {
      // TODO
    });

    // Update Manager
    //
    // Replace a manager's fields; access to removed properties is revoked.
    //
    //Future<Manager> updateManager(String managerId, ManagerInput managerInput, { String ifMatch }) async
    test('test updateManager', () async {
      // TODO
    });

  });
}
