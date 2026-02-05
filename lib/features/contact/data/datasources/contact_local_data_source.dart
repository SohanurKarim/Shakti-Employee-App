import 'package:hive/hive.dart';

import '../models/contact_model.dart';

abstract class ContactLocalDataSource {
  Future<void> cacheContacts(List<ContactModel> contacts);
  Future<List<ContactModel>?> getCachedContacts();
  Future<void> clearCache();
}

class ContactLocalDataSourceImpl implements ContactLocalDataSource {
  static const String boxName = 'contacts_box';

  @override
  Future<void> cacheContacts(List<ContactModel> contacts) async {
    final box = await Hive.openBox(boxName);
    final jsonList = contacts.map((c) => c.toJson()).toList();
    await box.put('contacts', jsonList);
    await box.close();
  }

  @override
  Future<List<ContactModel>?> getCachedContacts() async {
    final box = await Hive.openBox(boxName);
    final jsonList = box.get('contacts');
    await box.close();

    if (jsonList == null) return null;

    return (jsonList as List)
        .map((json) => ContactModel.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  @override
  Future<void> clearCache() async {
    final box = await Hive.openBox(boxName);
    await box.delete('contacts');
    await box.close();
  }
}
