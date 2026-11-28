import 'package:grocer_mate/core/storage/json_fields.dart';
import 'package:json_annotation/json_annotation.dart';

part 'order_receipt.g.dart';

@JsonSerializable()
class const OrderReceipt({required final String id, required final int total}) {
  factory fromJson(Json json) {
    readText(json, 'id');
    readInt(json, 'total');
    return _$OrderReceiptFromJson(json);
  }

  Json toJson() => _$OrderReceiptToJson(this);
}
