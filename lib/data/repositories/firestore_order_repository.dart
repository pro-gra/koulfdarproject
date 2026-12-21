import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/utils/localized_text.dart';
import '../models/cook.dart';
import '../models/order.dart';
import '../providers/cart_providers.dart';

class FirestoreOrderRepository {
  FirestoreOrderRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _db = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;
  CollectionReference<Map<String, dynamic>> get _orders => _db.collection('orders');

  Stream<List<Order>> watchBuyer(String uid) => _orders
      .where('buyerId', isEqualTo: uid)
      .snapshots()
      .map((snapshot) => snapshot.docs.map(_fromDoc).toList());

  Stream<List<Order>> watchCook(String uid) => _orders
      .where('cookId', isEqualTo: uid)
      .snapshots()
      .map((snapshot) => snapshot.docs.map(_fromDoc).toList());

  Future<Order> place({
    required Cart cart,
    required Cook cook,
    required String buyerName,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('Sign in is required to place an order.');
    final now = DateTime.now();
    final id = 'K-${now.millisecondsSinceEpoch}';
    final order = Order(
      id: id,
      buyerId: user.uid,
      buyerName: buyerName,
      cookId: cook.id,
      cookName: cook.name,
      cookAvatar: cook.avatarUrl,
      items: [
        for (final line in cart.lines)
          OrderItem(
            dishId: line.dish.id,
            title: line.dish.title,
            price: line.price,
            qty: line.qty,
            photo: line.dish.cover,
            portionKey: line.portionKey,
          ),
      ],
      fulfillment: cart.fulfillment,
      requestedTime: cart.time ?? now.add(const Duration(hours: 1)),
      status: OrderStatus.requested,
      createdAt: now,
      history: [OrderEvent(status: OrderStatus.requested, at: now)],
      addressNote: cart.address,
      note: cart.note,
      deliveryFee: cook.deliveryFee,
      paymentMethod: 'cashOnDelivery',
      promoCode: cart.promoCode,
      discountAmount: cart.discountAmount,
    );
    final cookRef=_db.collection('cooks').doc(cook.id);
    final orderRef=_orders.doc(id);
    final capacityRef=cookRef.collection('dailyCapacity').doc(day);
    final requestedDay=order.requestedTime;
    final day='${requestedDay.year.toString().padLeft(4,'0')}-${requestedDay.month.toString().padLeft(2,'0')}-${requestedDay.day.toString().padLeft(2,'0')}';
    await _db.runTransaction((transaction) async {
      final cookSnapshot=await transaction.get(cookRef);
      if(!cookSnapshot.exists||cookSnapshot.data()?['isPublished']!=true)throw StateError('This kitchen is not accepting orders.');
      final cookData=cookSnapshot.data()!;
      final configSnapshot=await transaction.get(_db.collection('marketplace_config').doc('main'));
      final commissionPercent=(configSnapshot.data()?['commissionPercent'] as num?)?.toDouble()??0;
      final commissionAmount=(order.subtotal*commissionPercent/100).round();
      final limit=(cookData['maxDailyOrders'] as num?)?.toInt()??20;
      final storedCounts=cookData['dailyOrderCounts'];
      final counts=storedCounts is Map?Map<String,int>.from(storedCounts.map((k,v)=>MapEntry(k.toString(),v is num?v.toInt():0))):<String,int>{};
      final current=counts[day]??0;
      if(current>=limit)throw StateError('This kitchen has reached its daily order capacity. Please choose another date or chef.');
      final quantities=<String,int>{};
      for(final line in cart.lines){quantities.update(line.dish.id,(v)=>v+line.qty,ifAbsent:()=>line.qty);}
      final dishRefs=quantities.keys.map((dishId)=>_db.collection('dishes').doc(dishId)).toList();
      final dishSnapshots=<DocumentSnapshot<Map<String,dynamic>>>[];
      for(final dishRef in dishRefs){dishSnapshots.add(await transaction.get(dishRef));}
      final reservations=<String,int>{};
      for(var i=0;i<dishRefs.length;i++){
        final data=dishSnapshots[i].data();
        if(data==null||data['cookId']!=cook.id||data['status']!='available'||data['isActive']==false)throw StateError('One of the dishes is no longer available.');
        final stock=(data['quantityLeft'] as num?)?.toInt()??0;
        final requested=quantities[dishRefs[i].id]??0;
        if(stock<requested)throw StateError('Not enough stock remains for one of the dishes.');
        reservations[dishRefs[i].id]=requested;
      }
      transaction.set(orderRef,{..._toMap(order),'orderDay':day,'inventoryReservations':reservations,'commissionPercent':commissionPercent,'commissionAmount':commissionAmount});
      transaction.set(capacityRef,{'day':day,'count':current+1,'lastOrderId':id,'updatedAt':FieldValue.serverTimestamp()});
      for(var i=0;i<dishRefs.length;i++){
        final dishRef=dishRefs[i];final data=dishSnapshots[i].data()!;
        final remaining=((data['quantityLeft'] as num?)?.toInt()??0)-(quantities[dishRef.id]??0);
        transaction.update(dishRef,{'quantityLeft':remaining,'isActive':remaining>0,'inventoryOrderId':id,'updatedAt':FieldValue.serverTimestamp()});
      }
    });
    return order;
  }

  Future<void> setStatus(String id, OrderStatus status) async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('Sign in is required.');
    final ref = _orders.doc(id);
    await _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(ref);
      if (!snapshot.exists) throw StateError('This order no longer exists.');
      final order = _fromMap(snapshot.id, snapshot.data()!);
      final isBuyer = order.buyerId == user.uid;
      final isCook = order.cookId == user.uid;
      final validBuyerCancel = isBuyer &&
          status == OrderStatus.cancelledByBuyer &&
          order.status == OrderStatus.requested;
      final validCookStep = isCook && order.status.nextForCook == status;
      final validCookDecline = isCook &&
          order.status == OrderStatus.requested &&
          status == OrderStatus.declined;
      if (!validBuyerCancel && !validCookStep && !validCookDecline) {
        throw StateError('This order status change is not allowed.');
      }
      final shouldReleaseStock=status==OrderStatus.cancelledByBuyer||status==OrderStatus.declined;
      final reservationsRaw=snapshot.data()?['inventoryReservations'];
      final reservations=reservationsRaw is Map?reservationsRaw.map((k,v)=>MapEntry(k.toString(),v is num?v.toInt():0)):<String,int>{};
      final releaseRefs=shouldReleaseStock?reservations.keys.map((dishId)=>_db.collection('dishes').doc(dishId)).toList():<DocumentReference<Map<String,dynamic>>>[];
      final releaseSnapshots=<DocumentSnapshot<Map<String,dynamic>>>[];
      for(final dishRef in releaseRefs){releaseSnapshots.add(await transaction.get(dishRef));}
      final orderDay=snapshot.data()?['orderDay'] as String?;
      final capacityRef=orderDay==null?null:_db.collection('cooks').doc(order.cookId).collection('dailyCapacity').doc(orderDay);
      final capacitySnapshot=shouldReleaseStock&&capacityRef!=null?await transaction.get(capacityRef):null;
      final history = [...order.history, OrderEvent(status: status, at: DateTime.now())];
      transaction.update(ref, {
        'status': status.name,
        'history': history.map((event) => {
          'status': event.status.name,
          'at': Timestamp.fromDate(event.at),
        }).toList(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      // A private buyer/chef conversation is created only after acceptance.
      // The order ID is also the chat ID, so both sides always open the same thread.
      final chatRef = _db.collection('chats').doc(id);
      if (status == OrderStatus.accepted || status == OrderStatus.declined) {
        transaction.set(chatRef, {
          'orderId': id,
          'buyerId': order.buyerId,
          'cookId': order.cookId,
          'participants': [order.buyerId, order.cookId],
          'isOpen': true,
          'lastMessage': '',
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      if(shouldReleaseStock){
        for(var i=0;i<releaseRefs.length;i++){
          final data=releaseSnapshots[i].data();if(data==null)continue;
          final restored=((data['quantityLeft'] as num?)?.toInt()??0)+(reservations[releaseRefs[i].id]??0);
          transaction.update(releaseRefs[i],{'quantityLeft':restored,'isActive':true,'inventoryOrderId':id,'updatedAt':FieldValue.serverTimestamp()});
        }
      }
      if(capacityRef!=null&&capacitySnapshot?.exists==true){
        final count=(capacitySnapshot?.data()?['count'] as num?)?.toInt()??0;
        transaction.update(capacityRef,{'count':(count-1).clamp(0,1<<31).toInt(),'lastOrderId':id,'updatedAt':FieldValue.serverTimestamp()});
      }
      if(status == OrderStatus.completed) {
        transaction.set(chatRef, {
          'isOpen': false,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
    });
  }

  Future<void> rate(String id, int stars, {String comment = ''}) async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('Sign in is required.');
    final ref = _orders.doc(id);
    await _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(ref);
      if (!snapshot.exists || snapshot.data()?['buyerId'] != user.uid ||
          snapshot.data()?['status'] != OrderStatus.completed.name) {
        throw StateError('Only the buyer can rate a completed order.');
      }
      final rating = stars.clamp(1, 5).toInt();
      final reviewRef = _db.collection('reviews').doc(id);
      transaction.update(ref, {
        'rating': rating,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      transaction.set(reviewRef, {
        'orderId': id,
        'cookId': snapshot.data()?['cookId'],
        'buyerId': user.uid,
        'authorName': snapshot.data()?['buyerName'] ?? 'Koulfdar customer',
        'rating': rating,
        'comment': comment.trim(),
        'isPublic': true,
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }

  Map<String, dynamic> _toMap(Order order) => {
    'buyerId': order.buyerId,
    'buyerName': order.buyerName,
    'cookId': order.cookId,
    'cookName': _localizedMap(order.cookName),
    'cookAvatar': order.cookAvatar,
    'items': order.items.map((item) => {
      'dishId': item.dishId,
      'title': _localizedMap(item.title),
      'price': item.price,
      'qty': item.qty,
      'portionKey': item.portionKey,
      'photo': item.photo,
    }).toList(),
    'fulfillment': order.fulfillment.name,
    'requestedTime': Timestamp.fromDate(order.requestedTime),
    'status': order.status.name,
    'createdAt': Timestamp.fromDate(order.createdAt),
    'history': order.history.map((event) => {
      'status': event.status.name,
      'at': Timestamp.fromDate(event.at),
    }).toList(),
    'addressNote': order.addressNote,
    'note': order.note,
    'deliveryFee': order.deliveryFee,
    'paymentMethod': order.paymentMethod,
    'promoCode': order.promoCode,
    'discountAmount': order.discountAmount,
    'commissionPercent': order.commissionPercent,
    'commissionAmount': order.commissionAmount,
    'rating': order.rating,
    'updatedAt': FieldValue.serverTimestamp(),
  };

  Order _fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
      _fromMap(doc.id, doc.data());

  Order _fromMap(String id, Map<String, dynamic> data) {
    final Timestamp? requested = data['requestedTime'] is Timestamp
        ? data['requestedTime'] as Timestamp
        : null;
    final Timestamp? created = data['createdAt'] is Timestamp
        ? data['createdAt'] as Timestamp
        : null;
    final items = (data['items'] as List<dynamic>? ?? []).whereType<Map<String, dynamic>>().map((raw) {
      return OrderItem(
        dishId: raw['dishId'] as String? ?? '',
        title: _localized(raw['title']),
        price: (raw['price'] as num?)?.round() ?? 0,
        qty: (raw['qty'] as num?)?.round() ?? 1,
        photo: raw['photo'] as String? ?? '',
        portionKey: raw['portionKey'] as String? ?? 'regular',
      );
    }).toList();
    final history = (data['history'] as List<dynamic>? ?? []).whereType<Map<String, dynamic>>().map((raw) {
      final rawAt = raw['at'];
      final DateTime eventDate = rawAt is Timestamp ? rawAt.toDate() : DateTime.now();
      return OrderEvent(
        status: _status(raw['status']),
        at: eventDate,
      );
    }).toList();
    return Order(
      id: id,
      buyerId: data['buyerId'] as String? ?? '',
      buyerName: data['buyerName'] as String? ?? '',
      cookId: data['cookId'] as String? ?? '',
      cookName: _localized(data['cookName']),
      cookAvatar: data['cookAvatar'] as String? ?? '',
      items: items,
      fulfillment: data['fulfillment'] == 'delivery' ? Fulfillment.delivery : Fulfillment.pickup,
      requestedTime: requested?.toDate() ?? DateTime.now(),
      status: _status(data['status']),
      createdAt: created?.toDate() ?? DateTime.now(),
      history: history,
      addressNote: data['addressNote'] as String? ?? '',
      note: data['note'] as String? ?? '',
      deliveryFee: (data['deliveryFee'] as num?)?.round() ?? 0,
      rating: (data['rating'] as num?)?.round(),
      paymentMethod: data['paymentMethod'] as String? ?? 'cashOnDelivery',
      promoCode: data['promoCode'] as String? ?? '',
      discountAmount: (data['discountAmount'] as num?)?.round() ?? 0,
      commissionPercent: (data['commissionPercent'] as num?)?.toDouble() ?? 0,
      commissionAmount: (data['commissionAmount'] as num?)?.round() ?? 0,
    );
  }
}

Map<String, String> _localizedMap(LocalizedText value) => {
  'en': value.en,
  'fr': value.fr,
  'ar': value.ar,
};
LocalizedText _localized(dynamic value) {
  if (value is Map) {
    return LocalizedText(
      value['en'] as String? ?? '',
      value['fr'] as String? ?? '',
      value['ar'] as String? ?? '',
    );
  }
  return LocalizedText.same(value as String? ?? '');
}
OrderStatus _status(dynamic value) {
  for (final status in OrderStatus.values) {
    if (status.name == value) return status;
  }
  return OrderStatus.requested;
}
