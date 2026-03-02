import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<Map<String, dynamic>>> getDataFromSubCollection(
    String mainId,
    String mainPath,
    String subPath,
  ) async {
    var res = await _firestore
        .collection(mainPath)
        .doc(mainId)
        .collection(subPath)
        .get();
    return res.docs.map((e) {
      return e.data();
    }).toList();
  }

  Future<void> addDataToSubCollection(
    String mainId,
    String subId,
    String mainPath,
    String subPath,
    Map<String, dynamic> data,
  ) async {
    await _firestore
        .collection(mainPath)
        .doc(mainId)
        .collection(subPath)
        .doc(subId)
        .set(data);
  }

  Future<void> addData(
    String mainId,
    String mainPath,
    Map<String, dynamic> data,
  ) async {
    await _firestore.collection(mainPath).doc(mainId).set(data);
  }

  Future<Map<String, dynamic>?> getData(
    String mainId,
    String mainPath, {
    Map<String, dynamic>? query,
  }) async {
    if (query?['where'] != null) {
      var res = await _firestore
          .collection(mainPath)
          .where('email', isEqualTo: query?['where'])
          .get();
      if (res.docs.isEmpty) {
        return null;
      }
      return res.docs.first.data();
    }

    if (query?['orderBy'] != null) {
      var res = await _firestore
          .collection(mainPath)
          .orderBy(query?['orderBy'], descending: query?['desc'] ?? false)
          .get();
      if (res.docs.isEmpty) {
        return null;
      }
      return res.docs.first.data();
    }
    var res = await _firestore.collection(mainPath).doc(mainId).get();

    return res.data() ?? {};
  }

  // Future<List<Map<String, dynamic>>> getAllData(
  //   String mainPath, {
  //   Map<String, dynamic>? query,
  // }) async {
  //   Query<Map<String, dynamic>> data = _firestore.collection(mainPath);
  //   if (query != null) {
  //     if (query['where'] != null && query['value'] != null) {
  //       data = data.where(query['where'], isEqualTo: query['value']);
  //     }
  //     if (query['orderBy'] != null) {
  //       data = data.orderBy(query['orderBy'], descending: query['descending']);
  //     }
  //     if (query['limit'] != null) {
  //       data = data.limit(query['limit']);
  //     }
  //   }
  //   var res = await data.get();
  //   return res.docs.map((e) => e.data()).toList();
  // }
  Future<List<Map<String, dynamic>>> getAllData(
    String mainPath, {
    Map<String, dynamic>? query,
  }) async {
    Query<Map<String, dynamic>> data = _firestore.collection(mainPath);

    if (query != null) {
      /// where conditions
      if (query['where'] != null) {
        for (var condition in query['where']) {
          data = data.where(
            condition['field'],
            isEqualTo: condition['isEqualTo'],
            isGreaterThanOrEqualTo: condition['isGreaterThanOrEqualTo'],
            isLessThanOrEqualTo: condition['isLessThanOrEqualTo'],
          );
        }
      }

      /// order
      if (query['orderBy'] != null) {
        data = data.orderBy(
          query['orderBy'],
          descending: query['descending'] ?? false,
        );
      }

      /// limit
      if (query['limit'] != null) {
        data = data.limit(query['limit']);
      }
    }

    var res = await data.get();
    return res.docs.map((e) => e.data()).toList();
  }

  Future<QuerySnapshot<Map<String, dynamic>>> getAllDataWithPagination(
    String mainPath, {
    Map<String, dynamic>? query,
  }) async {
    Query<Map<String, dynamic>> data = _firestore.collection(mainPath);

    if (query != null) {
      /// where
      if (query['where'] != null) {
        for (var condition in query['where']) {
          data = data.where(
            condition['field'],
            isEqualTo: condition['isEqualTo'],
            isGreaterThanOrEqualTo: condition['isGreaterThanOrEqualTo'],
            isLessThanOrEqualTo: condition['isLessThanOrEqualTo'],
          );
        }
      }

      /// orderBy (إجباري مع pagination)
      if (query['orderBy'] != null) {
        data = data.orderBy(
          query['orderBy'],
          descending: query['descending'] ?? false,
        );
      }

      /// startAfterDocument
      if (query['startAfter'] != null) {
        data = data.startAfterDocument(query['startAfter']);
      }

      /// limit
      if (query['limit'] != null) {
        data = data.limit(query['limit']);
      }
    }

    return await data.get();
  }

  // Future<List<Map<String, dynamic>>> getDataList({
  //     required String path,
  //     Map<String, dynamic>? query,
  //   }) async {
  //     Query<Map<String, dynamic>> data = _firestore.collection(path);
  //     if (query != null) {
  //       if (query['where'] != null && query['value'] != null) {
  //         data = data.where(query['where'], isEqualTo: query['value']);
  //       }
  //       if (query['orderBy'] != null) {
  //         data = data.orderBy(query['orderBy'], descending: query['descending']);
  //       }
  //       if (query['limit'] != null) {
  //         data = data.limit(query['limit']);
  //       }
  //     }
  Future<void> deleteDataToSubCollection(
    String mainId,
    String subId,
    String mainPath,
    String subPath,
  ) async {
    await _firestore
        .collection(mainPath)
        .doc(mainId)
        .collection(subPath)
        .doc(subId)
        .delete();
  }

  Future<void> deleteData(String mainId, String mainPath) async {
    await _firestore.collection(mainPath).doc(mainId).delete();
  }

  Future<void> updateData(
    String mainId,
    String mainPath, {
    Map<String, dynamic>? query,
    Map<String, dynamic>? data,
  }) async {
    if (query?['where'] != null) {
      var snapshot = await _firestore
          .collection(mainPath)
          .where('name', isEqualTo: query?['where'])
          .get();

      for (var doc in snapshot.docs) {
        await doc.reference.update(data ?? {});
      }
    }

    var docRef = _firestore.collection(mainPath).doc(mainId);

    await docRef.update(data ?? {});
  }

  Future<bool> isUserExist(String email, String mainPath) async {
    final res = await _firestore
        .collection(mainPath)
        .where('email', isEqualTo: email)
        .limit(1)
        .get();

    return res.docs.isNotEmpty;
  }
}
