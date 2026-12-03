import 'package:flutter_test/flutter_test.dart';
import 'package:novel_reader/data.dart';

/// Giả lập PostgREST: [total] dòng, mỗi trang tối đa [size]; [grow] dòng chèn thêm sau trang đầu.
Future<List<Rec>> run(int total, {int size = 3, int grow = 0, bool noCount = false}) {
  var n = total;
  return fetchAllPages((from, withCount) async {
    final data = [for (var i = from; i < n && i < from + size; i++) <String, dynamic>{'i': i}];
    final c = withCount && !noCount ? n : null;
    if (withCount) n += grow;
    return (data: data, count: c);
  }, size: size);
}

void main() {
  test('ít hơn 1 trang', () async => expect((await run(2)).length, 2));
  test('đúng bội số trang', () async => expect((await run(6)).length, 6));
  test('nhiều trang, đủ thứ tự', () async {
    final r = await run(8);
    expect(r.map((e) => e['i']), List.generate(8, (i) => i));
  });
  test('chương mới chèn giữa lúc tải → tải bù', () async => expect((await run(6, grow: 2)).length, 8));
  test('thiếu tổng → tải nối tiếp', () async => expect((await run(7, noCount: true)).length, 7));
  test('rỗng', () async => expect(await run(0), isEmpty));
}
