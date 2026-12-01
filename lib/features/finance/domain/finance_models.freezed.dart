// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'finance_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FinanceAccount {

 String get id; String get name; FinanceAccountType get type; int get initialBalanceMinorUnits; String? get bankName;
/// Create a copy of FinanceAccount
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FinanceAccountCopyWith<FinanceAccount> get copyWith => _$FinanceAccountCopyWithImpl<FinanceAccount>(this as FinanceAccount, _$identity);

  /// Serializes this FinanceAccount to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FinanceAccount&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.type, type) || other.type == type)&&(identical(other.initialBalanceMinorUnits, initialBalanceMinorUnits) || other.initialBalanceMinorUnits == initialBalanceMinorUnits)&&(identical(other.bankName, bankName) || other.bankName == bankName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,type,initialBalanceMinorUnits,bankName);

@override
String toString() {
  return 'FinanceAccount(id: $id, name: $name, type: $type, initialBalanceMinorUnits: $initialBalanceMinorUnits, bankName: $bankName)';
}


}

/// @nodoc
abstract mixin class $FinanceAccountCopyWith<$Res>  {
  factory $FinanceAccountCopyWith(FinanceAccount value, $Res Function(FinanceAccount) _then) = _$FinanceAccountCopyWithImpl;
@useResult
$Res call({
 String id, String name, FinanceAccountType type, int initialBalanceMinorUnits, String? bankName
});




}
/// @nodoc
class _$FinanceAccountCopyWithImpl<$Res>
    implements $FinanceAccountCopyWith<$Res> {
  _$FinanceAccountCopyWithImpl(this._self, this._then);

  final FinanceAccount _self;
  final $Res Function(FinanceAccount) _then;

/// Create a copy of FinanceAccount
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? type = null,Object? initialBalanceMinorUnits = null,Object? bankName = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as FinanceAccountType,initialBalanceMinorUnits: null == initialBalanceMinorUnits ? _self.initialBalanceMinorUnits : initialBalanceMinorUnits // ignore: cast_nullable_to_non_nullable
as int,bankName: freezed == bankName ? _self.bankName : bankName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [FinanceAccount].
extension FinanceAccountPatterns on FinanceAccount {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FinanceAccount value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FinanceAccount() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FinanceAccount value)  $default,){
final _that = this;
switch (_that) {
case _FinanceAccount():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FinanceAccount value)?  $default,){
final _that = this;
switch (_that) {
case _FinanceAccount() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  FinanceAccountType type,  int initialBalanceMinorUnits,  String? bankName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FinanceAccount() when $default != null:
return $default(_that.id,_that.name,_that.type,_that.initialBalanceMinorUnits,_that.bankName);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  FinanceAccountType type,  int initialBalanceMinorUnits,  String? bankName)  $default,) {final _that = this;
switch (_that) {
case _FinanceAccount():
return $default(_that.id,_that.name,_that.type,_that.initialBalanceMinorUnits,_that.bankName);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  FinanceAccountType type,  int initialBalanceMinorUnits,  String? bankName)?  $default,) {final _that = this;
switch (_that) {
case _FinanceAccount() when $default != null:
return $default(_that.id,_that.name,_that.type,_that.initialBalanceMinorUnits,_that.bankName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FinanceAccount implements FinanceAccount {
  const _FinanceAccount({required this.id, required this.name, required this.type, required this.initialBalanceMinorUnits, this.bankName});
  factory _FinanceAccount.fromJson(Map<String, dynamic> json) => _$FinanceAccountFromJson(json);

@override final  String id;
@override final  String name;
@override final  FinanceAccountType type;
@override final  int initialBalanceMinorUnits;
@override final  String? bankName;

/// Create a copy of FinanceAccount
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FinanceAccountCopyWith<_FinanceAccount> get copyWith => __$FinanceAccountCopyWithImpl<_FinanceAccount>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FinanceAccountToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FinanceAccount&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.type, type) || other.type == type)&&(identical(other.initialBalanceMinorUnits, initialBalanceMinorUnits) || other.initialBalanceMinorUnits == initialBalanceMinorUnits)&&(identical(other.bankName, bankName) || other.bankName == bankName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,type,initialBalanceMinorUnits,bankName);

@override
String toString() {
  return 'FinanceAccount(id: $id, name: $name, type: $type, initialBalanceMinorUnits: $initialBalanceMinorUnits, bankName: $bankName)';
}


}

/// @nodoc
abstract mixin class _$FinanceAccountCopyWith<$Res> implements $FinanceAccountCopyWith<$Res> {
  factory _$FinanceAccountCopyWith(_FinanceAccount value, $Res Function(_FinanceAccount) _then) = __$FinanceAccountCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, FinanceAccountType type, int initialBalanceMinorUnits, String? bankName
});




}
/// @nodoc
class __$FinanceAccountCopyWithImpl<$Res>
    implements _$FinanceAccountCopyWith<$Res> {
  __$FinanceAccountCopyWithImpl(this._self, this._then);

  final _FinanceAccount _self;
  final $Res Function(_FinanceAccount) _then;

/// Create a copy of FinanceAccount
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? type = null,Object? initialBalanceMinorUnits = null,Object? bankName = freezed,}) {
  return _then(_FinanceAccount(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as FinanceAccountType,initialBalanceMinorUnits: null == initialBalanceMinorUnits ? _self.initialBalanceMinorUnits : initialBalanceMinorUnits // ignore: cast_nullable_to_non_nullable
as int,bankName: freezed == bankName ? _self.bankName : bankName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$FinanceCategory {

 String get id; String get name; String get description;
/// Create a copy of FinanceCategory
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FinanceCategoryCopyWith<FinanceCategory> get copyWith => _$FinanceCategoryCopyWithImpl<FinanceCategory>(this as FinanceCategory, _$identity);

  /// Serializes this FinanceCategory to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FinanceCategory&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,description);

@override
String toString() {
  return 'FinanceCategory(id: $id, name: $name, description: $description)';
}


}

/// @nodoc
abstract mixin class $FinanceCategoryCopyWith<$Res>  {
  factory $FinanceCategoryCopyWith(FinanceCategory value, $Res Function(FinanceCategory) _then) = _$FinanceCategoryCopyWithImpl;
@useResult
$Res call({
 String id, String name, String description
});




}
/// @nodoc
class _$FinanceCategoryCopyWithImpl<$Res>
    implements $FinanceCategoryCopyWith<$Res> {
  _$FinanceCategoryCopyWithImpl(this._self, this._then);

  final FinanceCategory _self;
  final $Res Function(FinanceCategory) _then;

/// Create a copy of FinanceCategory
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? description = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [FinanceCategory].
extension FinanceCategoryPatterns on FinanceCategory {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FinanceCategory value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FinanceCategory() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FinanceCategory value)  $default,){
final _that = this;
switch (_that) {
case _FinanceCategory():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FinanceCategory value)?  $default,){
final _that = this;
switch (_that) {
case _FinanceCategory() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String description)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FinanceCategory() when $default != null:
return $default(_that.id,_that.name,_that.description);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String description)  $default,) {final _that = this;
switch (_that) {
case _FinanceCategory():
return $default(_that.id,_that.name,_that.description);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String description)?  $default,) {final _that = this;
switch (_that) {
case _FinanceCategory() when $default != null:
return $default(_that.id,_that.name,_that.description);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FinanceCategory implements FinanceCategory {
  const _FinanceCategory({required this.id, required this.name, required this.description});
  factory _FinanceCategory.fromJson(Map<String, dynamic> json) => _$FinanceCategoryFromJson(json);

@override final  String id;
@override final  String name;
@override final  String description;

/// Create a copy of FinanceCategory
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FinanceCategoryCopyWith<_FinanceCategory> get copyWith => __$FinanceCategoryCopyWithImpl<_FinanceCategory>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FinanceCategoryToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FinanceCategory&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,description);

@override
String toString() {
  return 'FinanceCategory(id: $id, name: $name, description: $description)';
}


}

/// @nodoc
abstract mixin class _$FinanceCategoryCopyWith<$Res> implements $FinanceCategoryCopyWith<$Res> {
  factory _$FinanceCategoryCopyWith(_FinanceCategory value, $Res Function(_FinanceCategory) _then) = __$FinanceCategoryCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String description
});




}
/// @nodoc
class __$FinanceCategoryCopyWithImpl<$Res>
    implements _$FinanceCategoryCopyWith<$Res> {
  __$FinanceCategoryCopyWithImpl(this._self, this._then);

  final _FinanceCategory _self;
  final $Res Function(_FinanceCategory) _then;

/// Create a copy of FinanceCategory
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? description = null,}) {
  return _then(_FinanceCategory(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$FinanceTransaction {

 String get id; String get accountId; String get categoryId; FinanceTransactionType get type; int get amountMinorUnits; DateTime get date; String get description;
/// Create a copy of FinanceTransaction
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FinanceTransactionCopyWith<FinanceTransaction> get copyWith => _$FinanceTransactionCopyWithImpl<FinanceTransaction>(this as FinanceTransaction, _$identity);

  /// Serializes this FinanceTransaction to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FinanceTransaction&&(identical(other.id, id) || other.id == id)&&(identical(other.accountId, accountId) || other.accountId == accountId)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.type, type) || other.type == type)&&(identical(other.amountMinorUnits, amountMinorUnits) || other.amountMinorUnits == amountMinorUnits)&&(identical(other.date, date) || other.date == date)&&(identical(other.description, description) || other.description == description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,accountId,categoryId,type,amountMinorUnits,date,description);

@override
String toString() {
  return 'FinanceTransaction(id: $id, accountId: $accountId, categoryId: $categoryId, type: $type, amountMinorUnits: $amountMinorUnits, date: $date, description: $description)';
}


}

/// @nodoc
abstract mixin class $FinanceTransactionCopyWith<$Res>  {
  factory $FinanceTransactionCopyWith(FinanceTransaction value, $Res Function(FinanceTransaction) _then) = _$FinanceTransactionCopyWithImpl;
@useResult
$Res call({
 String id, String accountId, String categoryId, FinanceTransactionType type, int amountMinorUnits, DateTime date, String description
});




}
/// @nodoc
class _$FinanceTransactionCopyWithImpl<$Res>
    implements $FinanceTransactionCopyWith<$Res> {
  _$FinanceTransactionCopyWithImpl(this._self, this._then);

  final FinanceTransaction _self;
  final $Res Function(FinanceTransaction) _then;

/// Create a copy of FinanceTransaction
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? accountId = null,Object? categoryId = null,Object? type = null,Object? amountMinorUnits = null,Object? date = null,Object? description = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,accountId: null == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as FinanceTransactionType,amountMinorUnits: null == amountMinorUnits ? _self.amountMinorUnits : amountMinorUnits // ignore: cast_nullable_to_non_nullable
as int,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [FinanceTransaction].
extension FinanceTransactionPatterns on FinanceTransaction {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FinanceTransaction value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FinanceTransaction() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FinanceTransaction value)  $default,){
final _that = this;
switch (_that) {
case _FinanceTransaction():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FinanceTransaction value)?  $default,){
final _that = this;
switch (_that) {
case _FinanceTransaction() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String accountId,  String categoryId,  FinanceTransactionType type,  int amountMinorUnits,  DateTime date,  String description)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FinanceTransaction() when $default != null:
return $default(_that.id,_that.accountId,_that.categoryId,_that.type,_that.amountMinorUnits,_that.date,_that.description);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String accountId,  String categoryId,  FinanceTransactionType type,  int amountMinorUnits,  DateTime date,  String description)  $default,) {final _that = this;
switch (_that) {
case _FinanceTransaction():
return $default(_that.id,_that.accountId,_that.categoryId,_that.type,_that.amountMinorUnits,_that.date,_that.description);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String accountId,  String categoryId,  FinanceTransactionType type,  int amountMinorUnits,  DateTime date,  String description)?  $default,) {final _that = this;
switch (_that) {
case _FinanceTransaction() when $default != null:
return $default(_that.id,_that.accountId,_that.categoryId,_that.type,_that.amountMinorUnits,_that.date,_that.description);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FinanceTransaction implements FinanceTransaction {
  const _FinanceTransaction({required this.id, required this.accountId, required this.categoryId, required this.type, required this.amountMinorUnits, required this.date, this.description = ''});
  factory _FinanceTransaction.fromJson(Map<String, dynamic> json) => _$FinanceTransactionFromJson(json);

@override final  String id;
@override final  String accountId;
@override final  String categoryId;
@override final  FinanceTransactionType type;
@override final  int amountMinorUnits;
@override final  DateTime date;
@override@JsonKey() final  String description;

/// Create a copy of FinanceTransaction
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FinanceTransactionCopyWith<_FinanceTransaction> get copyWith => __$FinanceTransactionCopyWithImpl<_FinanceTransaction>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FinanceTransactionToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FinanceTransaction&&(identical(other.id, id) || other.id == id)&&(identical(other.accountId, accountId) || other.accountId == accountId)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.type, type) || other.type == type)&&(identical(other.amountMinorUnits, amountMinorUnits) || other.amountMinorUnits == amountMinorUnits)&&(identical(other.date, date) || other.date == date)&&(identical(other.description, description) || other.description == description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,accountId,categoryId,type,amountMinorUnits,date,description);

@override
String toString() {
  return 'FinanceTransaction(id: $id, accountId: $accountId, categoryId: $categoryId, type: $type, amountMinorUnits: $amountMinorUnits, date: $date, description: $description)';
}


}

/// @nodoc
abstract mixin class _$FinanceTransactionCopyWith<$Res> implements $FinanceTransactionCopyWith<$Res> {
  factory _$FinanceTransactionCopyWith(_FinanceTransaction value, $Res Function(_FinanceTransaction) _then) = __$FinanceTransactionCopyWithImpl;
@override @useResult
$Res call({
 String id, String accountId, String categoryId, FinanceTransactionType type, int amountMinorUnits, DateTime date, String description
});




}
/// @nodoc
class __$FinanceTransactionCopyWithImpl<$Res>
    implements _$FinanceTransactionCopyWith<$Res> {
  __$FinanceTransactionCopyWithImpl(this._self, this._then);

  final _FinanceTransaction _self;
  final $Res Function(_FinanceTransaction) _then;

/// Create a copy of FinanceTransaction
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? accountId = null,Object? categoryId = null,Object? type = null,Object? amountMinorUnits = null,Object? date = null,Object? description = null,}) {
  return _then(_FinanceTransaction(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,accountId: null == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as FinanceTransactionType,amountMinorUnits: null == amountMinorUnits ? _self.amountMinorUnits : amountMinorUnits // ignore: cast_nullable_to_non_nullable
as int,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$FinanceBudget {

 String get id; String get categoryId; int get limitMinorUnits; FinanceBudgetPeriod get period;
/// Create a copy of FinanceBudget
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FinanceBudgetCopyWith<FinanceBudget> get copyWith => _$FinanceBudgetCopyWithImpl<FinanceBudget>(this as FinanceBudget, _$identity);

  /// Serializes this FinanceBudget to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FinanceBudget&&(identical(other.id, id) || other.id == id)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.limitMinorUnits, limitMinorUnits) || other.limitMinorUnits == limitMinorUnits)&&(identical(other.period, period) || other.period == period));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,categoryId,limitMinorUnits,period);

@override
String toString() {
  return 'FinanceBudget(id: $id, categoryId: $categoryId, limitMinorUnits: $limitMinorUnits, period: $period)';
}


}

/// @nodoc
abstract mixin class $FinanceBudgetCopyWith<$Res>  {
  factory $FinanceBudgetCopyWith(FinanceBudget value, $Res Function(FinanceBudget) _then) = _$FinanceBudgetCopyWithImpl;
@useResult
$Res call({
 String id, String categoryId, int limitMinorUnits, FinanceBudgetPeriod period
});




}
/// @nodoc
class _$FinanceBudgetCopyWithImpl<$Res>
    implements $FinanceBudgetCopyWith<$Res> {
  _$FinanceBudgetCopyWithImpl(this._self, this._then);

  final FinanceBudget _self;
  final $Res Function(FinanceBudget) _then;

/// Create a copy of FinanceBudget
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? categoryId = null,Object? limitMinorUnits = null,Object? period = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,limitMinorUnits: null == limitMinorUnits ? _self.limitMinorUnits : limitMinorUnits // ignore: cast_nullable_to_non_nullable
as int,period: null == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as FinanceBudgetPeriod,
  ));
}

}


/// Adds pattern-matching-related methods to [FinanceBudget].
extension FinanceBudgetPatterns on FinanceBudget {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FinanceBudget value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FinanceBudget() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FinanceBudget value)  $default,){
final _that = this;
switch (_that) {
case _FinanceBudget():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FinanceBudget value)?  $default,){
final _that = this;
switch (_that) {
case _FinanceBudget() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String categoryId,  int limitMinorUnits,  FinanceBudgetPeriod period)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FinanceBudget() when $default != null:
return $default(_that.id,_that.categoryId,_that.limitMinorUnits,_that.period);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String categoryId,  int limitMinorUnits,  FinanceBudgetPeriod period)  $default,) {final _that = this;
switch (_that) {
case _FinanceBudget():
return $default(_that.id,_that.categoryId,_that.limitMinorUnits,_that.period);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String categoryId,  int limitMinorUnits,  FinanceBudgetPeriod period)?  $default,) {final _that = this;
switch (_that) {
case _FinanceBudget() when $default != null:
return $default(_that.id,_that.categoryId,_that.limitMinorUnits,_that.period);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FinanceBudget implements FinanceBudget {
  const _FinanceBudget({required this.id, required this.categoryId, required this.limitMinorUnits, required this.period});
  factory _FinanceBudget.fromJson(Map<String, dynamic> json) => _$FinanceBudgetFromJson(json);

@override final  String id;
@override final  String categoryId;
@override final  int limitMinorUnits;
@override final  FinanceBudgetPeriod period;

/// Create a copy of FinanceBudget
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FinanceBudgetCopyWith<_FinanceBudget> get copyWith => __$FinanceBudgetCopyWithImpl<_FinanceBudget>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FinanceBudgetToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FinanceBudget&&(identical(other.id, id) || other.id == id)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.limitMinorUnits, limitMinorUnits) || other.limitMinorUnits == limitMinorUnits)&&(identical(other.period, period) || other.period == period));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,categoryId,limitMinorUnits,period);

@override
String toString() {
  return 'FinanceBudget(id: $id, categoryId: $categoryId, limitMinorUnits: $limitMinorUnits, period: $period)';
}


}

/// @nodoc
abstract mixin class _$FinanceBudgetCopyWith<$Res> implements $FinanceBudgetCopyWith<$Res> {
  factory _$FinanceBudgetCopyWith(_FinanceBudget value, $Res Function(_FinanceBudget) _then) = __$FinanceBudgetCopyWithImpl;
@override @useResult
$Res call({
 String id, String categoryId, int limitMinorUnits, FinanceBudgetPeriod period
});




}
/// @nodoc
class __$FinanceBudgetCopyWithImpl<$Res>
    implements _$FinanceBudgetCopyWith<$Res> {
  __$FinanceBudgetCopyWithImpl(this._self, this._then);

  final _FinanceBudget _self;
  final $Res Function(_FinanceBudget) _then;

/// Create a copy of FinanceBudget
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? categoryId = null,Object? limitMinorUnits = null,Object? period = null,}) {
  return _then(_FinanceBudget(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,limitMinorUnits: null == limitMinorUnits ? _self.limitMinorUnits : limitMinorUnits // ignore: cast_nullable_to_non_nullable
as int,period: null == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as FinanceBudgetPeriod,
  ));
}


}


/// @nodoc
mixin _$FinanceSnapshot {

@JsonKey(fromJson: _decodeFinanceSchemaVersion, required: true, disallowNullValue: true) int get schemaVersion; List<FinanceAccount> get accounts; List<FinanceCategory> get categories; List<FinanceTransaction> get transactions; List<FinanceBudget> get budgets;
/// Create a copy of FinanceSnapshot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FinanceSnapshotCopyWith<FinanceSnapshot> get copyWith => _$FinanceSnapshotCopyWithImpl<FinanceSnapshot>(this as FinanceSnapshot, _$identity);

  /// Serializes this FinanceSnapshot to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FinanceSnapshot&&(identical(other.schemaVersion, schemaVersion) || other.schemaVersion == schemaVersion)&&const DeepCollectionEquality().equals(other.accounts, accounts)&&const DeepCollectionEquality().equals(other.categories, categories)&&const DeepCollectionEquality().equals(other.transactions, transactions)&&const DeepCollectionEquality().equals(other.budgets, budgets));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,schemaVersion,const DeepCollectionEquality().hash(accounts),const DeepCollectionEquality().hash(categories),const DeepCollectionEquality().hash(transactions),const DeepCollectionEquality().hash(budgets));

@override
String toString() {
  return 'FinanceSnapshot(schemaVersion: $schemaVersion, accounts: $accounts, categories: $categories, transactions: $transactions, budgets: $budgets)';
}


}

/// @nodoc
abstract mixin class $FinanceSnapshotCopyWith<$Res>  {
  factory $FinanceSnapshotCopyWith(FinanceSnapshot value, $Res Function(FinanceSnapshot) _then) = _$FinanceSnapshotCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: _decodeFinanceSchemaVersion, required: true, disallowNullValue: true) int schemaVersion, List<FinanceAccount> accounts, List<FinanceCategory> categories, List<FinanceTransaction> transactions, List<FinanceBudget> budgets
});




}
/// @nodoc
class _$FinanceSnapshotCopyWithImpl<$Res>
    implements $FinanceSnapshotCopyWith<$Res> {
  _$FinanceSnapshotCopyWithImpl(this._self, this._then);

  final FinanceSnapshot _self;
  final $Res Function(FinanceSnapshot) _then;

/// Create a copy of FinanceSnapshot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? schemaVersion = null,Object? accounts = null,Object? categories = null,Object? transactions = null,Object? budgets = null,}) {
  return _then(_self.copyWith(
schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,accounts: null == accounts ? _self.accounts : accounts // ignore: cast_nullable_to_non_nullable
as List<FinanceAccount>,categories: null == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as List<FinanceCategory>,transactions: null == transactions ? _self.transactions : transactions // ignore: cast_nullable_to_non_nullable
as List<FinanceTransaction>,budgets: null == budgets ? _self.budgets : budgets // ignore: cast_nullable_to_non_nullable
as List<FinanceBudget>,
  ));
}

}


/// Adds pattern-matching-related methods to [FinanceSnapshot].
extension FinanceSnapshotPatterns on FinanceSnapshot {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FinanceSnapshot value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FinanceSnapshot() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FinanceSnapshot value)  $default,){
final _that = this;
switch (_that) {
case _FinanceSnapshot():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FinanceSnapshot value)?  $default,){
final _that = this;
switch (_that) {
case _FinanceSnapshot() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _decodeFinanceSchemaVersion, required: true, disallowNullValue: true)  int schemaVersion,  List<FinanceAccount> accounts,  List<FinanceCategory> categories,  List<FinanceTransaction> transactions,  List<FinanceBudget> budgets)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FinanceSnapshot() when $default != null:
return $default(_that.schemaVersion,_that.accounts,_that.categories,_that.transactions,_that.budgets);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _decodeFinanceSchemaVersion, required: true, disallowNullValue: true)  int schemaVersion,  List<FinanceAccount> accounts,  List<FinanceCategory> categories,  List<FinanceTransaction> transactions,  List<FinanceBudget> budgets)  $default,) {final _that = this;
switch (_that) {
case _FinanceSnapshot():
return $default(_that.schemaVersion,_that.accounts,_that.categories,_that.transactions,_that.budgets);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: _decodeFinanceSchemaVersion, required: true, disallowNullValue: true)  int schemaVersion,  List<FinanceAccount> accounts,  List<FinanceCategory> categories,  List<FinanceTransaction> transactions,  List<FinanceBudget> budgets)?  $default,) {final _that = this;
switch (_that) {
case _FinanceSnapshot() when $default != null:
return $default(_that.schemaVersion,_that.accounts,_that.categories,_that.transactions,_that.budgets);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FinanceSnapshot extends FinanceSnapshot {
  const _FinanceSnapshot({@JsonKey(fromJson: _decodeFinanceSchemaVersion, required: true, disallowNullValue: true) this.schemaVersion = 1, final  List<FinanceAccount> accounts = const [], final  List<FinanceCategory> categories = const [], final  List<FinanceTransaction> transactions = const [], final  List<FinanceBudget> budgets = const []}): _accounts = accounts,_categories = categories,_transactions = transactions,_budgets = budgets,super._();
  factory _FinanceSnapshot.fromJson(Map<String, dynamic> json) => _$FinanceSnapshotFromJson(json);

@override@JsonKey(fromJson: _decodeFinanceSchemaVersion, required: true, disallowNullValue: true) final  int schemaVersion;
 final  List<FinanceAccount> _accounts;
@override@JsonKey() List<FinanceAccount> get accounts {
  if (_accounts is EqualUnmodifiableListView) return _accounts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_accounts);
}

 final  List<FinanceCategory> _categories;
@override@JsonKey() List<FinanceCategory> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}

 final  List<FinanceTransaction> _transactions;
@override@JsonKey() List<FinanceTransaction> get transactions {
  if (_transactions is EqualUnmodifiableListView) return _transactions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_transactions);
}

 final  List<FinanceBudget> _budgets;
@override@JsonKey() List<FinanceBudget> get budgets {
  if (_budgets is EqualUnmodifiableListView) return _budgets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_budgets);
}


/// Create a copy of FinanceSnapshot
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FinanceSnapshotCopyWith<_FinanceSnapshot> get copyWith => __$FinanceSnapshotCopyWithImpl<_FinanceSnapshot>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FinanceSnapshotToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FinanceSnapshot&&(identical(other.schemaVersion, schemaVersion) || other.schemaVersion == schemaVersion)&&const DeepCollectionEquality().equals(other._accounts, _accounts)&&const DeepCollectionEquality().equals(other._categories, _categories)&&const DeepCollectionEquality().equals(other._transactions, _transactions)&&const DeepCollectionEquality().equals(other._budgets, _budgets));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,schemaVersion,const DeepCollectionEquality().hash(_accounts),const DeepCollectionEquality().hash(_categories),const DeepCollectionEquality().hash(_transactions),const DeepCollectionEquality().hash(_budgets));

@override
String toString() {
  return 'FinanceSnapshot(schemaVersion: $schemaVersion, accounts: $accounts, categories: $categories, transactions: $transactions, budgets: $budgets)';
}


}

/// @nodoc
abstract mixin class _$FinanceSnapshotCopyWith<$Res> implements $FinanceSnapshotCopyWith<$Res> {
  factory _$FinanceSnapshotCopyWith(_FinanceSnapshot value, $Res Function(_FinanceSnapshot) _then) = __$FinanceSnapshotCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: _decodeFinanceSchemaVersion, required: true, disallowNullValue: true) int schemaVersion, List<FinanceAccount> accounts, List<FinanceCategory> categories, List<FinanceTransaction> transactions, List<FinanceBudget> budgets
});




}
/// @nodoc
class __$FinanceSnapshotCopyWithImpl<$Res>
    implements _$FinanceSnapshotCopyWith<$Res> {
  __$FinanceSnapshotCopyWithImpl(this._self, this._then);

  final _FinanceSnapshot _self;
  final $Res Function(_FinanceSnapshot) _then;

/// Create a copy of FinanceSnapshot
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? schemaVersion = null,Object? accounts = null,Object? categories = null,Object? transactions = null,Object? budgets = null,}) {
  return _then(_FinanceSnapshot(
schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,accounts: null == accounts ? _self._accounts : accounts // ignore: cast_nullable_to_non_nullable
as List<FinanceAccount>,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<FinanceCategory>,transactions: null == transactions ? _self._transactions : transactions // ignore: cast_nullable_to_non_nullable
as List<FinanceTransaction>,budgets: null == budgets ? _self._budgets : budgets // ignore: cast_nullable_to_non_nullable
as List<FinanceBudget>,
  ));
}


}

// dart format on
