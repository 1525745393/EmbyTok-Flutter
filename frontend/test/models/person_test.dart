/// Person 模型测试
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:embytok_flutter/models/person.dart';

void main() {
  group('Person', () {
    group('fromJson', () {
      test('正确解析 Emby PascalCase 字段', () {
        final json = {
          'Name': 'John Doe',
          'Id': 'person-1',
          'Role': 'Director',
          'Type': 'Director',
        };
        final person = Person.fromJson(json);
        expect(person.name, 'John Doe');
        expect(person.id, 'person-1');
        expect(person.role, 'Director');
        expect(person.type, 'Director');
      });

      test('正确解析简化 snake_case 字段', () {
        final json = {
          'name': 'Jane Smith',
          'id': 'person-2',
          'role': '主角',
          'type': 'Actor',
        };
        final person = Person.fromJson(json);
        expect(person.name, 'Jane Smith');
        expect(person.id, 'person-2');
        expect(person.role, '主角');
        expect(person.type, 'Actor');
      });

      test('空 JSON 使用默认值', () {
        final person = Person.fromJson(<String, dynamic>{});
        expect(person.name, '');
        expect(person.id, isNull);
        expect(person.role, '');
        expect(person.type, 'Actor');
      });

      test('从 ImageTags.Primary 兜底解析 primaryImageTag', () {
        final person = Person.fromJson({
          'Name': 'Tag Person',
          'Id': 'p-tag',
          'ImageTags': {'Primary': 'abc123hash'},
        });
        expect(person.primaryImageTag, 'abc123hash');
        expect(person.hasPrimaryImage, isTrue);
      });
    });

    group('hasPrimaryImage', () {
      test('有 PrimaryImageTag 视为有头像', () {
        const person = Person(name: 'A', id: 'p1', primaryImageTag: 'hash123');
        expect(person.hasPrimaryImage, isTrue);
      });

      test('imageUrl 为完整 http 地址视为有头像', () {
        const person = Person(name: 'B', id: 'p2', imageUrl: 'https://image.tmdb.org/t/p/w200/x.jpg');
        expect(person.hasPrimaryImage, isTrue);
      });

      test('无 tag 且无 http imageUrl 视为无头像', () {
        const person = Person(name: 'C', id: 'p3');
        expect(person.hasPrimaryImage, isFalse);
      });

      test('空字符串 tag 与非 http imageUrl 视为无头像', () {
        const person = Person(
          name: 'D',
          id: 'p4',
          primaryImageTag: '',
          imageUrl: 'local/path.png',
        );
        expect(person.hasPrimaryImage, isFalse);
      });
    });

    group('typeKey', () {
      test('PascalCase 归一化为小写', () {
        const person = Person(name: 'A', type: 'Director');
        expect(person.typeKey, 'director');
      });

      test('小写原样保留为小写', () {
        const person = Person(name: 'B', type: 'actor');
        expect(person.typeKey, 'actor');
      });

      test('去除前后空格', () {
        const person = Person(name: 'C', type: ' Writer ');
        expect(person.typeKey, 'writer');
      });

      test('空类型返回空串', () {
        const person = Person(name: 'D', type: '');
        expect(person.typeKey, '');
      });
    });

    group('toJson', () {
      test('正确序列化为 JSON', () {
        const person = Person(
          name: 'John Doe',
          id: 'p-1',
          role: 'Director',
          type: 'Director',
          imageUrl: 'http://example.com/image.jpg',
        );
        final json = person.toJson();
        expect(json['name'], 'John Doe');
        expect(json['id'], 'p-1');
        expect(json['role'], 'Director');
        expect(json['type'], 'Director');
        expect(json['image_url'], 'http://example.com/image.jpg');
      });
    });
  });
}
