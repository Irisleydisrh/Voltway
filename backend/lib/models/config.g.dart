// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'config.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SystemConfig _$SystemConfigFromJson(Map<String, dynamic> json) => SystemConfig(
      id: json['id'] as String,
      key: json['key'] as String,
      value: json['value'] as String,
      description: json['description'] as String?,
      dataType: json['dataType'] as String,
      isPublic: json['isPublic'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$SystemConfigToJson(SystemConfig instance) =>
    <String, dynamic>{
      'id': instance.id,
      'key': instance.key,
      'value': instance.value,
      'description': instance.description,
      'dataType': instance.dataType,
      'isPublic': instance.isPublic,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };

AppVersion _$AppVersionFromJson(Map<String, dynamic> json) => AppVersion(
      id: json['id'] as String,
      version: json['version'] as String,
      platform: json['platform'] as String,
      buildNumber: json['buildNumber'] as String,
      isMandatory: json['isMandatory'] as bool? ?? false,
      releaseNotes: json['releaseNotes'] as String,
      downloadUrl: json['downloadUrl'] as String,
      releasedAt: DateTime.parse(json['releasedAt'] as String),
    );

Map<String, dynamic> _$AppVersionToJson(AppVersion instance) =>
    <String, dynamic>{
      'id': instance.id,
      'version': instance.version,
      'platform': instance.platform,
      'buildNumber': instance.buildNumber,
      'isMandatory': instance.isMandatory,
      'releaseNotes': instance.releaseNotes,
      'downloadUrl': instance.downloadUrl,
      'releasedAt': instance.releasedAt.toIso8601String(),
    };
