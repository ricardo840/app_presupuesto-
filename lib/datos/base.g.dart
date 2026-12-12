// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'base.dart';

// ignore_for_file: type=lint
class $ArticulosTable extends Articulos
    with TableInfo<$ArticulosTable, FilaArticulo> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ArticulosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _claveMeta = const VerificationMeta('clave');
  @override
  late final GeneratedColumn<String> clave = GeneratedColumn<String>(
    'clave',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tipoMeta = const VerificationMeta('tipo');
  @override
  late final GeneratedColumn<String> tipo = GeneratedColumn<String>(
    'tipo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _familiaMeta = const VerificationMeta(
    'familia',
  );
  @override
  late final GeneratedColumn<String> familia = GeneratedColumn<String>(
    'familia',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Object?, String> geometriaJson =
      GeneratedColumn<String>(
        'geometria_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Object?>($ArticulosTable.$convertergeometriaJson);
  static const VerificationMeta _unidadCompraMeta = const VerificationMeta(
    'unidadCompra',
  );
  @override
  late final GeneratedColumn<String> unidadCompra = GeneratedColumn<String>(
    'unidad_compra',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _largoTramoMmMeta = const VerificationMeta(
    'largoTramoMm',
  );
  @override
  late final GeneratedColumn<double> largoTramoMm = GeneratedColumn<double>(
    'largo_tramo_mm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hojaAnchoMmMeta = const VerificationMeta(
    'hojaAnchoMm',
  );
  @override
  late final GeneratedColumn<double> hojaAnchoMm = GeneratedColumn<double>(
    'hoja_ancho_mm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hojaLargoMmMeta = const VerificationMeta(
    'hojaLargoMm',
  );
  @override
  late final GeneratedColumn<double> hojaLargoMm = GeneratedColumn<double>(
    'hoja_largo_mm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pesoKgMManualMeta = const VerificationMeta(
    'pesoKgMManual',
  );
  @override
  late final GeneratedColumn<double> pesoKgMManual = GeneratedColumn<double>(
    'peso_kg_m_manual',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _precioCentavosMeta = const VerificationMeta(
    'precioCentavos',
  );
  @override
  late final GeneratedColumn<int> precioCentavos = GeneratedColumn<int>(
    'precio_centavos',
    aliasedName,
    false,
    check: () => ComparableExpr(precioCentavos).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String>
  precioActualizadoEn = GeneratedColumn<String>(
    'precio_actualizado_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<DateTime>($ArticulosTable.$converterprecioActualizadoEn);
  static const VerificationMeta _proveedorMeta = const VerificationMeta(
    'proveedor',
  );
  @override
  late final GeneratedColumn<String> proveedor = GeneratedColumn<String>(
    'proveedor',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notasMeta = const VerificationMeta('notas');
  @override
  late final GeneratedColumn<String> notas = GeneratedColumn<String>(
    'notas',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _esEjemploMeta = const VerificationMeta(
    'esEjemplo',
  );
  @override
  late final GeneratedColumn<bool> esEjemplo = GeneratedColumn<bool>(
    'es_ejemplo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("es_ejemplo" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _activoMeta = const VerificationMeta('activo');
  @override
  late final GeneratedColumn<bool> activo = GeneratedColumn<bool>(
    'activo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("activo" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    clave,
    nombre,
    tipo,
    familia,
    geometriaJson,
    unidadCompra,
    largoTramoMm,
    hojaAnchoMm,
    hojaLargoMm,
    pesoKgMManual,
    precioCentavos,
    precioActualizadoEn,
    proveedor,
    notas,
    esEjemplo,
    activo,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'articulos';
  @override
  VerificationContext validateIntegrity(
    Insertable<FilaArticulo> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('clave')) {
      context.handle(
        _claveMeta,
        clave.isAcceptableOrUnknown(data['clave']!, _claveMeta),
      );
    } else if (isInserting) {
      context.missing(_claveMeta);
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('tipo')) {
      context.handle(
        _tipoMeta,
        tipo.isAcceptableOrUnknown(data['tipo']!, _tipoMeta),
      );
    } else if (isInserting) {
      context.missing(_tipoMeta);
    }
    if (data.containsKey('familia')) {
      context.handle(
        _familiaMeta,
        familia.isAcceptableOrUnknown(data['familia']!, _familiaMeta),
      );
    }
    if (data.containsKey('unidad_compra')) {
      context.handle(
        _unidadCompraMeta,
        unidadCompra.isAcceptableOrUnknown(
          data['unidad_compra']!,
          _unidadCompraMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_unidadCompraMeta);
    }
    if (data.containsKey('largo_tramo_mm')) {
      context.handle(
        _largoTramoMmMeta,
        largoTramoMm.isAcceptableOrUnknown(
          data['largo_tramo_mm']!,
          _largoTramoMmMeta,
        ),
      );
    }
    if (data.containsKey('hoja_ancho_mm')) {
      context.handle(
        _hojaAnchoMmMeta,
        hojaAnchoMm.isAcceptableOrUnknown(
          data['hoja_ancho_mm']!,
          _hojaAnchoMmMeta,
        ),
      );
    }
    if (data.containsKey('hoja_largo_mm')) {
      context.handle(
        _hojaLargoMmMeta,
        hojaLargoMm.isAcceptableOrUnknown(
          data['hoja_largo_mm']!,
          _hojaLargoMmMeta,
        ),
      );
    }
    if (data.containsKey('peso_kg_m_manual')) {
      context.handle(
        _pesoKgMManualMeta,
        pesoKgMManual.isAcceptableOrUnknown(
          data['peso_kg_m_manual']!,
          _pesoKgMManualMeta,
        ),
      );
    }
    if (data.containsKey('precio_centavos')) {
      context.handle(
        _precioCentavosMeta,
        precioCentavos.isAcceptableOrUnknown(
          data['precio_centavos']!,
          _precioCentavosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_precioCentavosMeta);
    }
    if (data.containsKey('proveedor')) {
      context.handle(
        _proveedorMeta,
        proveedor.isAcceptableOrUnknown(data['proveedor']!, _proveedorMeta),
      );
    }
    if (data.containsKey('notas')) {
      context.handle(
        _notasMeta,
        notas.isAcceptableOrUnknown(data['notas']!, _notasMeta),
      );
    }
    if (data.containsKey('es_ejemplo')) {
      context.handle(
        _esEjemploMeta,
        esEjemplo.isAcceptableOrUnknown(data['es_ejemplo']!, _esEjemploMeta),
      );
    }
    if (data.containsKey('activo')) {
      context.handle(
        _activoMeta,
        activo.isAcceptableOrUnknown(data['activo']!, _activoMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FilaArticulo map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FilaArticulo(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      clave: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}clave'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      tipo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipo'],
      )!,
      familia: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}familia'],
      ),
      geometriaJson: $ArticulosTable.$convertergeometriaJson.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}geometria_json'],
        )!,
      ),
      unidadCompra: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unidad_compra'],
      )!,
      largoTramoMm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}largo_tramo_mm'],
      ),
      hojaAnchoMm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}hoja_ancho_mm'],
      ),
      hojaLargoMm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}hoja_largo_mm'],
      ),
      pesoKgMManual: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}peso_kg_m_manual'],
      ),
      precioCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}precio_centavos'],
      )!,
      precioActualizadoEn: $ArticulosTable.$converterprecioActualizadoEn
          .fromSql(
            attachedDatabase.typeMapping.read(
              DriftSqlType.string,
              data['${effectivePrefix}precio_actualizado_en'],
            )!,
          ),
      proveedor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}proveedor'],
      ),
      notas: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notas'],
      ),
      esEjemplo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}es_ejemplo'],
      )!,
      activo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}activo'],
      )!,
    );
  }

  @override
  $ArticulosTable createAlias(String alias) {
    return $ArticulosTable(attachedDatabase, alias);
  }

  static TypeConverter<Object?, String> $convertergeometriaJson =
      const ValorJson();
  static TypeConverter<DateTime, String> $converterprecioActualizadoEn =
      const FechaUtc();
}

class FilaArticulo extends DataClass implements Insertable<FilaArticulo> {
  final int id;
  final String clave;
  final String nombre;
  final String tipo;
  final String? familia;
  final Object? geometriaJson;
  final String unidadCompra;
  final double? largoTramoMm;
  final double? hojaAnchoMm;
  final double? hojaLargoMm;
  final double? pesoKgMManual;

  /// Por unidad de compra, en centavos enteros.
  final int precioCentavos;
  final DateTime precioActualizadoEn;
  final String? proveedor;
  final String? notas;
  final bool esEjemplo;

  /// Un artículo usado no se borra: se desactiva.
  final bool activo;
  const FilaArticulo({
    required this.id,
    required this.clave,
    required this.nombre,
    required this.tipo,
    this.familia,
    this.geometriaJson,
    required this.unidadCompra,
    this.largoTramoMm,
    this.hojaAnchoMm,
    this.hojaLargoMm,
    this.pesoKgMManual,
    required this.precioCentavos,
    required this.precioActualizadoEn,
    this.proveedor,
    this.notas,
    required this.esEjemplo,
    required this.activo,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['clave'] = Variable<String>(clave);
    map['nombre'] = Variable<String>(nombre);
    map['tipo'] = Variable<String>(tipo);
    if (!nullToAbsent || familia != null) {
      map['familia'] = Variable<String>(familia);
    }
    if (!nullToAbsent || geometriaJson != null) {
      map['geometria_json'] = Variable<String>(
        $ArticulosTable.$convertergeometriaJson.toSql(geometriaJson),
      );
    }
    map['unidad_compra'] = Variable<String>(unidadCompra);
    if (!nullToAbsent || largoTramoMm != null) {
      map['largo_tramo_mm'] = Variable<double>(largoTramoMm);
    }
    if (!nullToAbsent || hojaAnchoMm != null) {
      map['hoja_ancho_mm'] = Variable<double>(hojaAnchoMm);
    }
    if (!nullToAbsent || hojaLargoMm != null) {
      map['hoja_largo_mm'] = Variable<double>(hojaLargoMm);
    }
    if (!nullToAbsent || pesoKgMManual != null) {
      map['peso_kg_m_manual'] = Variable<double>(pesoKgMManual);
    }
    map['precio_centavos'] = Variable<int>(precioCentavos);
    {
      map['precio_actualizado_en'] = Variable<String>(
        $ArticulosTable.$converterprecioActualizadoEn.toSql(
          precioActualizadoEn,
        ),
      );
    }
    if (!nullToAbsent || proveedor != null) {
      map['proveedor'] = Variable<String>(proveedor);
    }
    if (!nullToAbsent || notas != null) {
      map['notas'] = Variable<String>(notas);
    }
    map['es_ejemplo'] = Variable<bool>(esEjemplo);
    map['activo'] = Variable<bool>(activo);
    return map;
  }

  ArticulosCompanion toCompanion(bool nullToAbsent) {
    return ArticulosCompanion(
      id: Value(id),
      clave: Value(clave),
      nombre: Value(nombre),
      tipo: Value(tipo),
      familia: familia == null && nullToAbsent
          ? const Value.absent()
          : Value(familia),
      geometriaJson: geometriaJson == null && nullToAbsent
          ? const Value.absent()
          : Value(geometriaJson),
      unidadCompra: Value(unidadCompra),
      largoTramoMm: largoTramoMm == null && nullToAbsent
          ? const Value.absent()
          : Value(largoTramoMm),
      hojaAnchoMm: hojaAnchoMm == null && nullToAbsent
          ? const Value.absent()
          : Value(hojaAnchoMm),
      hojaLargoMm: hojaLargoMm == null && nullToAbsent
          ? const Value.absent()
          : Value(hojaLargoMm),
      pesoKgMManual: pesoKgMManual == null && nullToAbsent
          ? const Value.absent()
          : Value(pesoKgMManual),
      precioCentavos: Value(precioCentavos),
      precioActualizadoEn: Value(precioActualizadoEn),
      proveedor: proveedor == null && nullToAbsent
          ? const Value.absent()
          : Value(proveedor),
      notas: notas == null && nullToAbsent
          ? const Value.absent()
          : Value(notas),
      esEjemplo: Value(esEjemplo),
      activo: Value(activo),
    );
  }

  factory FilaArticulo.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FilaArticulo(
      id: serializer.fromJson<int>(json['id']),
      clave: serializer.fromJson<String>(json['clave']),
      nombre: serializer.fromJson<String>(json['nombre']),
      tipo: serializer.fromJson<String>(json['tipo']),
      familia: serializer.fromJson<String?>(json['familia']),
      geometriaJson: serializer.fromJson<Object?>(json['geometriaJson']),
      unidadCompra: serializer.fromJson<String>(json['unidadCompra']),
      largoTramoMm: serializer.fromJson<double?>(json['largoTramoMm']),
      hojaAnchoMm: serializer.fromJson<double?>(json['hojaAnchoMm']),
      hojaLargoMm: serializer.fromJson<double?>(json['hojaLargoMm']),
      pesoKgMManual: serializer.fromJson<double?>(json['pesoKgMManual']),
      precioCentavos: serializer.fromJson<int>(json['precioCentavos']),
      precioActualizadoEn: serializer.fromJson<DateTime>(
        json['precioActualizadoEn'],
      ),
      proveedor: serializer.fromJson<String?>(json['proveedor']),
      notas: serializer.fromJson<String?>(json['notas']),
      esEjemplo: serializer.fromJson<bool>(json['esEjemplo']),
      activo: serializer.fromJson<bool>(json['activo']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'clave': serializer.toJson<String>(clave),
      'nombre': serializer.toJson<String>(nombre),
      'tipo': serializer.toJson<String>(tipo),
      'familia': serializer.toJson<String?>(familia),
      'geometriaJson': serializer.toJson<Object?>(geometriaJson),
      'unidadCompra': serializer.toJson<String>(unidadCompra),
      'largoTramoMm': serializer.toJson<double?>(largoTramoMm),
      'hojaAnchoMm': serializer.toJson<double?>(hojaAnchoMm),
      'hojaLargoMm': serializer.toJson<double?>(hojaLargoMm),
      'pesoKgMManual': serializer.toJson<double?>(pesoKgMManual),
      'precioCentavos': serializer.toJson<int>(precioCentavos),
      'precioActualizadoEn': serializer.toJson<DateTime>(precioActualizadoEn),
      'proveedor': serializer.toJson<String?>(proveedor),
      'notas': serializer.toJson<String?>(notas),
      'esEjemplo': serializer.toJson<bool>(esEjemplo),
      'activo': serializer.toJson<bool>(activo),
    };
  }

  FilaArticulo copyWith({
    int? id,
    String? clave,
    String? nombre,
    String? tipo,
    Value<String?> familia = const Value.absent(),
    Value<Object?> geometriaJson = const Value.absent(),
    String? unidadCompra,
    Value<double?> largoTramoMm = const Value.absent(),
    Value<double?> hojaAnchoMm = const Value.absent(),
    Value<double?> hojaLargoMm = const Value.absent(),
    Value<double?> pesoKgMManual = const Value.absent(),
    int? precioCentavos,
    DateTime? precioActualizadoEn,
    Value<String?> proveedor = const Value.absent(),
    Value<String?> notas = const Value.absent(),
    bool? esEjemplo,
    bool? activo,
  }) => FilaArticulo(
    id: id ?? this.id,
    clave: clave ?? this.clave,
    nombre: nombre ?? this.nombre,
    tipo: tipo ?? this.tipo,
    familia: familia.present ? familia.value : this.familia,
    geometriaJson: geometriaJson.present
        ? geometriaJson.value
        : this.geometriaJson,
    unidadCompra: unidadCompra ?? this.unidadCompra,
    largoTramoMm: largoTramoMm.present ? largoTramoMm.value : this.largoTramoMm,
    hojaAnchoMm: hojaAnchoMm.present ? hojaAnchoMm.value : this.hojaAnchoMm,
    hojaLargoMm: hojaLargoMm.present ? hojaLargoMm.value : this.hojaLargoMm,
    pesoKgMManual: pesoKgMManual.present
        ? pesoKgMManual.value
        : this.pesoKgMManual,
    precioCentavos: precioCentavos ?? this.precioCentavos,
    precioActualizadoEn: precioActualizadoEn ?? this.precioActualizadoEn,
    proveedor: proveedor.present ? proveedor.value : this.proveedor,
    notas: notas.present ? notas.value : this.notas,
    esEjemplo: esEjemplo ?? this.esEjemplo,
    activo: activo ?? this.activo,
  );
  FilaArticulo copyWithCompanion(ArticulosCompanion data) {
    return FilaArticulo(
      id: data.id.present ? data.id.value : this.id,
      clave: data.clave.present ? data.clave.value : this.clave,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      familia: data.familia.present ? data.familia.value : this.familia,
      geometriaJson: data.geometriaJson.present
          ? data.geometriaJson.value
          : this.geometriaJson,
      unidadCompra: data.unidadCompra.present
          ? data.unidadCompra.value
          : this.unidadCompra,
      largoTramoMm: data.largoTramoMm.present
          ? data.largoTramoMm.value
          : this.largoTramoMm,
      hojaAnchoMm: data.hojaAnchoMm.present
          ? data.hojaAnchoMm.value
          : this.hojaAnchoMm,
      hojaLargoMm: data.hojaLargoMm.present
          ? data.hojaLargoMm.value
          : this.hojaLargoMm,
      pesoKgMManual: data.pesoKgMManual.present
          ? data.pesoKgMManual.value
          : this.pesoKgMManual,
      precioCentavos: data.precioCentavos.present
          ? data.precioCentavos.value
          : this.precioCentavos,
      precioActualizadoEn: data.precioActualizadoEn.present
          ? data.precioActualizadoEn.value
          : this.precioActualizadoEn,
      proveedor: data.proveedor.present ? data.proveedor.value : this.proveedor,
      notas: data.notas.present ? data.notas.value : this.notas,
      esEjemplo: data.esEjemplo.present ? data.esEjemplo.value : this.esEjemplo,
      activo: data.activo.present ? data.activo.value : this.activo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FilaArticulo(')
          ..write('id: $id, ')
          ..write('clave: $clave, ')
          ..write('nombre: $nombre, ')
          ..write('tipo: $tipo, ')
          ..write('familia: $familia, ')
          ..write('geometriaJson: $geometriaJson, ')
          ..write('unidadCompra: $unidadCompra, ')
          ..write('largoTramoMm: $largoTramoMm, ')
          ..write('hojaAnchoMm: $hojaAnchoMm, ')
          ..write('hojaLargoMm: $hojaLargoMm, ')
          ..write('pesoKgMManual: $pesoKgMManual, ')
          ..write('precioCentavos: $precioCentavos, ')
          ..write('precioActualizadoEn: $precioActualizadoEn, ')
          ..write('proveedor: $proveedor, ')
          ..write('notas: $notas, ')
          ..write('esEjemplo: $esEjemplo, ')
          ..write('activo: $activo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    clave,
    nombre,
    tipo,
    familia,
    geometriaJson,
    unidadCompra,
    largoTramoMm,
    hojaAnchoMm,
    hojaLargoMm,
    pesoKgMManual,
    precioCentavos,
    precioActualizadoEn,
    proveedor,
    notas,
    esEjemplo,
    activo,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FilaArticulo &&
          other.id == this.id &&
          other.clave == this.clave &&
          other.nombre == this.nombre &&
          other.tipo == this.tipo &&
          other.familia == this.familia &&
          other.geometriaJson == this.geometriaJson &&
          other.unidadCompra == this.unidadCompra &&
          other.largoTramoMm == this.largoTramoMm &&
          other.hojaAnchoMm == this.hojaAnchoMm &&
          other.hojaLargoMm == this.hojaLargoMm &&
          other.pesoKgMManual == this.pesoKgMManual &&
          other.precioCentavos == this.precioCentavos &&
          other.precioActualizadoEn == this.precioActualizadoEn &&
          other.proveedor == this.proveedor &&
          other.notas == this.notas &&
          other.esEjemplo == this.esEjemplo &&
          other.activo == this.activo);
}

class ArticulosCompanion extends UpdateCompanion<FilaArticulo> {
  final Value<int> id;
  final Value<String> clave;
  final Value<String> nombre;
  final Value<String> tipo;
  final Value<String?> familia;
  final Value<Object?> geometriaJson;
  final Value<String> unidadCompra;
  final Value<double?> largoTramoMm;
  final Value<double?> hojaAnchoMm;
  final Value<double?> hojaLargoMm;
  final Value<double?> pesoKgMManual;
  final Value<int> precioCentavos;
  final Value<DateTime> precioActualizadoEn;
  final Value<String?> proveedor;
  final Value<String?> notas;
  final Value<bool> esEjemplo;
  final Value<bool> activo;
  const ArticulosCompanion({
    this.id = const Value.absent(),
    this.clave = const Value.absent(),
    this.nombre = const Value.absent(),
    this.tipo = const Value.absent(),
    this.familia = const Value.absent(),
    this.geometriaJson = const Value.absent(),
    this.unidadCompra = const Value.absent(),
    this.largoTramoMm = const Value.absent(),
    this.hojaAnchoMm = const Value.absent(),
    this.hojaLargoMm = const Value.absent(),
    this.pesoKgMManual = const Value.absent(),
    this.precioCentavos = const Value.absent(),
    this.precioActualizadoEn = const Value.absent(),
    this.proveedor = const Value.absent(),
    this.notas = const Value.absent(),
    this.esEjemplo = const Value.absent(),
    this.activo = const Value.absent(),
  });
  ArticulosCompanion.insert({
    this.id = const Value.absent(),
    required String clave,
    required String nombre,
    required String tipo,
    this.familia = const Value.absent(),
    required Object? geometriaJson,
    required String unidadCompra,
    this.largoTramoMm = const Value.absent(),
    this.hojaAnchoMm = const Value.absent(),
    this.hojaLargoMm = const Value.absent(),
    this.pesoKgMManual = const Value.absent(),
    required int precioCentavos,
    required DateTime precioActualizadoEn,
    this.proveedor = const Value.absent(),
    this.notas = const Value.absent(),
    this.esEjemplo = const Value.absent(),
    this.activo = const Value.absent(),
  }) : clave = Value(clave),
       nombre = Value(nombre),
       tipo = Value(tipo),
       geometriaJson = Value(geometriaJson),
       unidadCompra = Value(unidadCompra),
       precioCentavos = Value(precioCentavos),
       precioActualizadoEn = Value(precioActualizadoEn);
  static Insertable<FilaArticulo> custom({
    Expression<int>? id,
    Expression<String>? clave,
    Expression<String>? nombre,
    Expression<String>? tipo,
    Expression<String>? familia,
    Expression<String>? geometriaJson,
    Expression<String>? unidadCompra,
    Expression<double>? largoTramoMm,
    Expression<double>? hojaAnchoMm,
    Expression<double>? hojaLargoMm,
    Expression<double>? pesoKgMManual,
    Expression<int>? precioCentavos,
    Expression<String>? precioActualizadoEn,
    Expression<String>? proveedor,
    Expression<String>? notas,
    Expression<bool>? esEjemplo,
    Expression<bool>? activo,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (clave != null) 'clave': clave,
      if (nombre != null) 'nombre': nombre,
      if (tipo != null) 'tipo': tipo,
      if (familia != null) 'familia': familia,
      if (geometriaJson != null) 'geometria_json': geometriaJson,
      if (unidadCompra != null) 'unidad_compra': unidadCompra,
      if (largoTramoMm != null) 'largo_tramo_mm': largoTramoMm,
      if (hojaAnchoMm != null) 'hoja_ancho_mm': hojaAnchoMm,
      if (hojaLargoMm != null) 'hoja_largo_mm': hojaLargoMm,
      if (pesoKgMManual != null) 'peso_kg_m_manual': pesoKgMManual,
      if (precioCentavos != null) 'precio_centavos': precioCentavos,
      if (precioActualizadoEn != null)
        'precio_actualizado_en': precioActualizadoEn,
      if (proveedor != null) 'proveedor': proveedor,
      if (notas != null) 'notas': notas,
      if (esEjemplo != null) 'es_ejemplo': esEjemplo,
      if (activo != null) 'activo': activo,
    });
  }

  ArticulosCompanion copyWith({
    Value<int>? id,
    Value<String>? clave,
    Value<String>? nombre,
    Value<String>? tipo,
    Value<String?>? familia,
    Value<Object?>? geometriaJson,
    Value<String>? unidadCompra,
    Value<double?>? largoTramoMm,
    Value<double?>? hojaAnchoMm,
    Value<double?>? hojaLargoMm,
    Value<double?>? pesoKgMManual,
    Value<int>? precioCentavos,
    Value<DateTime>? precioActualizadoEn,
    Value<String?>? proveedor,
    Value<String?>? notas,
    Value<bool>? esEjemplo,
    Value<bool>? activo,
  }) {
    return ArticulosCompanion(
      id: id ?? this.id,
      clave: clave ?? this.clave,
      nombre: nombre ?? this.nombre,
      tipo: tipo ?? this.tipo,
      familia: familia ?? this.familia,
      geometriaJson: geometriaJson ?? this.geometriaJson,
      unidadCompra: unidadCompra ?? this.unidadCompra,
      largoTramoMm: largoTramoMm ?? this.largoTramoMm,
      hojaAnchoMm: hojaAnchoMm ?? this.hojaAnchoMm,
      hojaLargoMm: hojaLargoMm ?? this.hojaLargoMm,
      pesoKgMManual: pesoKgMManual ?? this.pesoKgMManual,
      precioCentavos: precioCentavos ?? this.precioCentavos,
      precioActualizadoEn: precioActualizadoEn ?? this.precioActualizadoEn,
      proveedor: proveedor ?? this.proveedor,
      notas: notas ?? this.notas,
      esEjemplo: esEjemplo ?? this.esEjemplo,
      activo: activo ?? this.activo,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (clave.present) {
      map['clave'] = Variable<String>(clave.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(tipo.value);
    }
    if (familia.present) {
      map['familia'] = Variable<String>(familia.value);
    }
    if (geometriaJson.present) {
      map['geometria_json'] = Variable<String>(
        $ArticulosTable.$convertergeometriaJson.toSql(geometriaJson.value),
      );
    }
    if (unidadCompra.present) {
      map['unidad_compra'] = Variable<String>(unidadCompra.value);
    }
    if (largoTramoMm.present) {
      map['largo_tramo_mm'] = Variable<double>(largoTramoMm.value);
    }
    if (hojaAnchoMm.present) {
      map['hoja_ancho_mm'] = Variable<double>(hojaAnchoMm.value);
    }
    if (hojaLargoMm.present) {
      map['hoja_largo_mm'] = Variable<double>(hojaLargoMm.value);
    }
    if (pesoKgMManual.present) {
      map['peso_kg_m_manual'] = Variable<double>(pesoKgMManual.value);
    }
    if (precioCentavos.present) {
      map['precio_centavos'] = Variable<int>(precioCentavos.value);
    }
    if (precioActualizadoEn.present) {
      map['precio_actualizado_en'] = Variable<String>(
        $ArticulosTable.$converterprecioActualizadoEn.toSql(
          precioActualizadoEn.value,
        ),
      );
    }
    if (proveedor.present) {
      map['proveedor'] = Variable<String>(proveedor.value);
    }
    if (notas.present) {
      map['notas'] = Variable<String>(notas.value);
    }
    if (esEjemplo.present) {
      map['es_ejemplo'] = Variable<bool>(esEjemplo.value);
    }
    if (activo.present) {
      map['activo'] = Variable<bool>(activo.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ArticulosCompanion(')
          ..write('id: $id, ')
          ..write('clave: $clave, ')
          ..write('nombre: $nombre, ')
          ..write('tipo: $tipo, ')
          ..write('familia: $familia, ')
          ..write('geometriaJson: $geometriaJson, ')
          ..write('unidadCompra: $unidadCompra, ')
          ..write('largoTramoMm: $largoTramoMm, ')
          ..write('hojaAnchoMm: $hojaAnchoMm, ')
          ..write('hojaLargoMm: $hojaLargoMm, ')
          ..write('pesoKgMManual: $pesoKgMManual, ')
          ..write('precioCentavos: $precioCentavos, ')
          ..write('precioActualizadoEn: $precioActualizadoEn, ')
          ..write('proveedor: $proveedor, ')
          ..write('notas: $notas, ')
          ..write('esEjemplo: $esEjemplo, ')
          ..write('activo: $activo')
          ..write(')'))
        .toString();
  }
}

class $HistorialPreciosTable extends HistorialPrecios
    with TableInfo<$HistorialPreciosTable, FilaPrecioHistorico> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HistorialPreciosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _articuloIdMeta = const VerificationMeta(
    'articuloId',
  );
  @override
  late final GeneratedColumn<int> articuloId = GeneratedColumn<int>(
    'articulo_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES articulos (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _precioCentavosMeta = const VerificationMeta(
    'precioCentavos',
  );
  @override
  late final GeneratedColumn<int> precioCentavos = GeneratedColumn<int>(
    'precio_centavos',
    aliasedName,
    false,
    check: () => ComparableExpr(precioCentavos).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> fecha =
      GeneratedColumn<String>(
        'fecha',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($HistorialPreciosTable.$converterfecha);
  @override
  List<GeneratedColumn> get $columns => [id, articuloId, precioCentavos, fecha];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'historial_precios';
  @override
  VerificationContext validateIntegrity(
    Insertable<FilaPrecioHistorico> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('articulo_id')) {
      context.handle(
        _articuloIdMeta,
        articuloId.isAcceptableOrUnknown(data['articulo_id']!, _articuloIdMeta),
      );
    } else if (isInserting) {
      context.missing(_articuloIdMeta);
    }
    if (data.containsKey('precio_centavos')) {
      context.handle(
        _precioCentavosMeta,
        precioCentavos.isAcceptableOrUnknown(
          data['precio_centavos']!,
          _precioCentavosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_precioCentavosMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FilaPrecioHistorico map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FilaPrecioHistorico(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      articuloId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}articulo_id'],
      )!,
      precioCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}precio_centavos'],
      )!,
      fecha: $HistorialPreciosTable.$converterfecha.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}fecha'],
        )!,
      ),
    );
  }

  @override
  $HistorialPreciosTable createAlias(String alias) {
    return $HistorialPreciosTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $converterfecha = const FechaUtc();
}

class FilaPrecioHistorico extends DataClass
    implements Insertable<FilaPrecioHistorico> {
  final int id;
  final int articuloId;
  final int precioCentavos;
  final DateTime fecha;
  const FilaPrecioHistorico({
    required this.id,
    required this.articuloId,
    required this.precioCentavos,
    required this.fecha,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['articulo_id'] = Variable<int>(articuloId);
    map['precio_centavos'] = Variable<int>(precioCentavos);
    {
      map['fecha'] = Variable<String>(
        $HistorialPreciosTable.$converterfecha.toSql(fecha),
      );
    }
    return map;
  }

  HistorialPreciosCompanion toCompanion(bool nullToAbsent) {
    return HistorialPreciosCompanion(
      id: Value(id),
      articuloId: Value(articuloId),
      precioCentavos: Value(precioCentavos),
      fecha: Value(fecha),
    );
  }

  factory FilaPrecioHistorico.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FilaPrecioHistorico(
      id: serializer.fromJson<int>(json['id']),
      articuloId: serializer.fromJson<int>(json['articuloId']),
      precioCentavos: serializer.fromJson<int>(json['precioCentavos']),
      fecha: serializer.fromJson<DateTime>(json['fecha']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'articuloId': serializer.toJson<int>(articuloId),
      'precioCentavos': serializer.toJson<int>(precioCentavos),
      'fecha': serializer.toJson<DateTime>(fecha),
    };
  }

  FilaPrecioHistorico copyWith({
    int? id,
    int? articuloId,
    int? precioCentavos,
    DateTime? fecha,
  }) => FilaPrecioHistorico(
    id: id ?? this.id,
    articuloId: articuloId ?? this.articuloId,
    precioCentavos: precioCentavos ?? this.precioCentavos,
    fecha: fecha ?? this.fecha,
  );
  FilaPrecioHistorico copyWithCompanion(HistorialPreciosCompanion data) {
    return FilaPrecioHistorico(
      id: data.id.present ? data.id.value : this.id,
      articuloId: data.articuloId.present
          ? data.articuloId.value
          : this.articuloId,
      precioCentavos: data.precioCentavos.present
          ? data.precioCentavos.value
          : this.precioCentavos,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FilaPrecioHistorico(')
          ..write('id: $id, ')
          ..write('articuloId: $articuloId, ')
          ..write('precioCentavos: $precioCentavos, ')
          ..write('fecha: $fecha')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, articuloId, precioCentavos, fecha);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FilaPrecioHistorico &&
          other.id == this.id &&
          other.articuloId == this.articuloId &&
          other.precioCentavos == this.precioCentavos &&
          other.fecha == this.fecha);
}

class HistorialPreciosCompanion extends UpdateCompanion<FilaPrecioHistorico> {
  final Value<int> id;
  final Value<int> articuloId;
  final Value<int> precioCentavos;
  final Value<DateTime> fecha;
  const HistorialPreciosCompanion({
    this.id = const Value.absent(),
    this.articuloId = const Value.absent(),
    this.precioCentavos = const Value.absent(),
    this.fecha = const Value.absent(),
  });
  HistorialPreciosCompanion.insert({
    this.id = const Value.absent(),
    required int articuloId,
    required int precioCentavos,
    required DateTime fecha,
  }) : articuloId = Value(articuloId),
       precioCentavos = Value(precioCentavos),
       fecha = Value(fecha);
  static Insertable<FilaPrecioHistorico> custom({
    Expression<int>? id,
    Expression<int>? articuloId,
    Expression<int>? precioCentavos,
    Expression<String>? fecha,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (articuloId != null) 'articulo_id': articuloId,
      if (precioCentavos != null) 'precio_centavos': precioCentavos,
      if (fecha != null) 'fecha': fecha,
    });
  }

  HistorialPreciosCompanion copyWith({
    Value<int>? id,
    Value<int>? articuloId,
    Value<int>? precioCentavos,
    Value<DateTime>? fecha,
  }) {
    return HistorialPreciosCompanion(
      id: id ?? this.id,
      articuloId: articuloId ?? this.articuloId,
      precioCentavos: precioCentavos ?? this.precioCentavos,
      fecha: fecha ?? this.fecha,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (articuloId.present) {
      map['articulo_id'] = Variable<int>(articuloId.value);
    }
    if (precioCentavos.present) {
      map['precio_centavos'] = Variable<int>(precioCentavos.value);
    }
    if (fecha.present) {
      map['fecha'] = Variable<String>(
        $HistorialPreciosTable.$converterfecha.toSql(fecha.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HistorialPreciosCompanion(')
          ..write('id: $id, ')
          ..write('articuloId: $articuloId, ')
          ..write('precioCentavos: $precioCentavos, ')
          ..write('fecha: $fecha')
          ..write(')'))
        .toString();
  }
}

class $ParametrosTable extends Parametros
    with TableInfo<$ParametrosTable, FilaParametro> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ParametrosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _claveMeta = const VerificationMeta('clave');
  @override
  late final GeneratedColumn<String> clave = GeneratedColumn<String>(
    'clave',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tipoMeta = const VerificationMeta('tipo');
  @override
  late final GeneratedColumn<String> tipo = GeneratedColumn<String>(
    'tipo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Object?, String> valorJson =
      GeneratedColumn<String>(
        'valor_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Object?>($ParametrosTable.$convertervalorJson);
  static const VerificationMeta _unidadMeta = const VerificationMeta('unidad');
  @override
  late final GeneratedColumn<String> unidad = GeneratedColumn<String>(
    'unidad',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descripcionMeta = const VerificationMeta(
    'descripcion',
  );
  @override
  late final GeneratedColumn<String> descripcion = GeneratedColumn<String>(
    'descripcion',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _esEjemploMeta = const VerificationMeta(
    'esEjemplo',
  );
  @override
  late final GeneratedColumn<bool> esEjemplo = GeneratedColumn<bool>(
    'es_ejemplo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("es_ejemplo" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    clave,
    nombre,
    tipo,
    valorJson,
    unidad,
    descripcion,
    esEjemplo,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'parametros';
  @override
  VerificationContext validateIntegrity(
    Insertable<FilaParametro> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('clave')) {
      context.handle(
        _claveMeta,
        clave.isAcceptableOrUnknown(data['clave']!, _claveMeta),
      );
    } else if (isInserting) {
      context.missing(_claveMeta);
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('tipo')) {
      context.handle(
        _tipoMeta,
        tipo.isAcceptableOrUnknown(data['tipo']!, _tipoMeta),
      );
    } else if (isInserting) {
      context.missing(_tipoMeta);
    }
    if (data.containsKey('unidad')) {
      context.handle(
        _unidadMeta,
        unidad.isAcceptableOrUnknown(data['unidad']!, _unidadMeta),
      );
    } else if (isInserting) {
      context.missing(_unidadMeta);
    }
    if (data.containsKey('descripcion')) {
      context.handle(
        _descripcionMeta,
        descripcion.isAcceptableOrUnknown(
          data['descripcion']!,
          _descripcionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descripcionMeta);
    }
    if (data.containsKey('es_ejemplo')) {
      context.handle(
        _esEjemploMeta,
        esEjemplo.isAcceptableOrUnknown(data['es_ejemplo']!, _esEjemploMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FilaParametro map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FilaParametro(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      clave: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}clave'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      tipo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipo'],
      )!,
      valorJson: $ParametrosTable.$convertervalorJson.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}valor_json'],
        )!,
      ),
      unidad: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unidad'],
      )!,
      descripcion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}descripcion'],
      )!,
      esEjemplo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}es_ejemplo'],
      )!,
    );
  }

  @override
  $ParametrosTable createAlias(String alias) {
    return $ParametrosTable(attachedDatabase, alias);
  }

  static TypeConverter<Object?, String> $convertervalorJson = const ValorJson();
}

class FilaParametro extends DataClass implements Insertable<FilaParametro> {
  final int id;
  final String clave;
  final String nombre;
  final String tipo;
  final Object? valorJson;
  final String unidad;
  final String descripcion;
  final bool esEjemplo;
  const FilaParametro({
    required this.id,
    required this.clave,
    required this.nombre,
    required this.tipo,
    this.valorJson,
    required this.unidad,
    required this.descripcion,
    required this.esEjemplo,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['clave'] = Variable<String>(clave);
    map['nombre'] = Variable<String>(nombre);
    map['tipo'] = Variable<String>(tipo);
    if (!nullToAbsent || valorJson != null) {
      map['valor_json'] = Variable<String>(
        $ParametrosTable.$convertervalorJson.toSql(valorJson),
      );
    }
    map['unidad'] = Variable<String>(unidad);
    map['descripcion'] = Variable<String>(descripcion);
    map['es_ejemplo'] = Variable<bool>(esEjemplo);
    return map;
  }

  ParametrosCompanion toCompanion(bool nullToAbsent) {
    return ParametrosCompanion(
      id: Value(id),
      clave: Value(clave),
      nombre: Value(nombre),
      tipo: Value(tipo),
      valorJson: valorJson == null && nullToAbsent
          ? const Value.absent()
          : Value(valorJson),
      unidad: Value(unidad),
      descripcion: Value(descripcion),
      esEjemplo: Value(esEjemplo),
    );
  }

  factory FilaParametro.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FilaParametro(
      id: serializer.fromJson<int>(json['id']),
      clave: serializer.fromJson<String>(json['clave']),
      nombre: serializer.fromJson<String>(json['nombre']),
      tipo: serializer.fromJson<String>(json['tipo']),
      valorJson: serializer.fromJson<Object?>(json['valorJson']),
      unidad: serializer.fromJson<String>(json['unidad']),
      descripcion: serializer.fromJson<String>(json['descripcion']),
      esEjemplo: serializer.fromJson<bool>(json['esEjemplo']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'clave': serializer.toJson<String>(clave),
      'nombre': serializer.toJson<String>(nombre),
      'tipo': serializer.toJson<String>(tipo),
      'valorJson': serializer.toJson<Object?>(valorJson),
      'unidad': serializer.toJson<String>(unidad),
      'descripcion': serializer.toJson<String>(descripcion),
      'esEjemplo': serializer.toJson<bool>(esEjemplo),
    };
  }

  FilaParametro copyWith({
    int? id,
    String? clave,
    String? nombre,
    String? tipo,
    Value<Object?> valorJson = const Value.absent(),
    String? unidad,
    String? descripcion,
    bool? esEjemplo,
  }) => FilaParametro(
    id: id ?? this.id,
    clave: clave ?? this.clave,
    nombre: nombre ?? this.nombre,
    tipo: tipo ?? this.tipo,
    valorJson: valorJson.present ? valorJson.value : this.valorJson,
    unidad: unidad ?? this.unidad,
    descripcion: descripcion ?? this.descripcion,
    esEjemplo: esEjemplo ?? this.esEjemplo,
  );
  FilaParametro copyWithCompanion(ParametrosCompanion data) {
    return FilaParametro(
      id: data.id.present ? data.id.value : this.id,
      clave: data.clave.present ? data.clave.value : this.clave,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      valorJson: data.valorJson.present ? data.valorJson.value : this.valorJson,
      unidad: data.unidad.present ? data.unidad.value : this.unidad,
      descripcion: data.descripcion.present
          ? data.descripcion.value
          : this.descripcion,
      esEjemplo: data.esEjemplo.present ? data.esEjemplo.value : this.esEjemplo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FilaParametro(')
          ..write('id: $id, ')
          ..write('clave: $clave, ')
          ..write('nombre: $nombre, ')
          ..write('tipo: $tipo, ')
          ..write('valorJson: $valorJson, ')
          ..write('unidad: $unidad, ')
          ..write('descripcion: $descripcion, ')
          ..write('esEjemplo: $esEjemplo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    clave,
    nombre,
    tipo,
    valorJson,
    unidad,
    descripcion,
    esEjemplo,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FilaParametro &&
          other.id == this.id &&
          other.clave == this.clave &&
          other.nombre == this.nombre &&
          other.tipo == this.tipo &&
          other.valorJson == this.valorJson &&
          other.unidad == this.unidad &&
          other.descripcion == this.descripcion &&
          other.esEjemplo == this.esEjemplo);
}

class ParametrosCompanion extends UpdateCompanion<FilaParametro> {
  final Value<int> id;
  final Value<String> clave;
  final Value<String> nombre;
  final Value<String> tipo;
  final Value<Object?> valorJson;
  final Value<String> unidad;
  final Value<String> descripcion;
  final Value<bool> esEjemplo;
  const ParametrosCompanion({
    this.id = const Value.absent(),
    this.clave = const Value.absent(),
    this.nombre = const Value.absent(),
    this.tipo = const Value.absent(),
    this.valorJson = const Value.absent(),
    this.unidad = const Value.absent(),
    this.descripcion = const Value.absent(),
    this.esEjemplo = const Value.absent(),
  });
  ParametrosCompanion.insert({
    this.id = const Value.absent(),
    required String clave,
    required String nombre,
    required String tipo,
    required Object? valorJson,
    required String unidad,
    required String descripcion,
    this.esEjemplo = const Value.absent(),
  }) : clave = Value(clave),
       nombre = Value(nombre),
       tipo = Value(tipo),
       valorJson = Value(valorJson),
       unidad = Value(unidad),
       descripcion = Value(descripcion);
  static Insertable<FilaParametro> custom({
    Expression<int>? id,
    Expression<String>? clave,
    Expression<String>? nombre,
    Expression<String>? tipo,
    Expression<String>? valorJson,
    Expression<String>? unidad,
    Expression<String>? descripcion,
    Expression<bool>? esEjemplo,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (clave != null) 'clave': clave,
      if (nombre != null) 'nombre': nombre,
      if (tipo != null) 'tipo': tipo,
      if (valorJson != null) 'valor_json': valorJson,
      if (unidad != null) 'unidad': unidad,
      if (descripcion != null) 'descripcion': descripcion,
      if (esEjemplo != null) 'es_ejemplo': esEjemplo,
    });
  }

  ParametrosCompanion copyWith({
    Value<int>? id,
    Value<String>? clave,
    Value<String>? nombre,
    Value<String>? tipo,
    Value<Object?>? valorJson,
    Value<String>? unidad,
    Value<String>? descripcion,
    Value<bool>? esEjemplo,
  }) {
    return ParametrosCompanion(
      id: id ?? this.id,
      clave: clave ?? this.clave,
      nombre: nombre ?? this.nombre,
      tipo: tipo ?? this.tipo,
      valorJson: valorJson ?? this.valorJson,
      unidad: unidad ?? this.unidad,
      descripcion: descripcion ?? this.descripcion,
      esEjemplo: esEjemplo ?? this.esEjemplo,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (clave.present) {
      map['clave'] = Variable<String>(clave.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(tipo.value);
    }
    if (valorJson.present) {
      map['valor_json'] = Variable<String>(
        $ParametrosTable.$convertervalorJson.toSql(valorJson.value),
      );
    }
    if (unidad.present) {
      map['unidad'] = Variable<String>(unidad.value);
    }
    if (descripcion.present) {
      map['descripcion'] = Variable<String>(descripcion.value);
    }
    if (esEjemplo.present) {
      map['es_ejemplo'] = Variable<bool>(esEjemplo.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ParametrosCompanion(')
          ..write('id: $id, ')
          ..write('clave: $clave, ')
          ..write('nombre: $nombre, ')
          ..write('tipo: $tipo, ')
          ..write('valorJson: $valorJson, ')
          ..write('unidad: $unidad, ')
          ..write('descripcion: $descripcion, ')
          ..write('esEjemplo: $esEjemplo')
          ..write(')'))
        .toString();
  }
}

class $CamposTrabajoTable extends CamposTrabajo
    with TableInfo<$CamposTrabajoTable, FilaCampoTrabajo> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CamposTrabajoTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _claveMeta = const VerificationMeta('clave');
  @override
  late final GeneratedColumn<String> clave = GeneratedColumn<String>(
    'clave',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tipoMeta = const VerificationMeta('tipo');
  @override
  late final GeneratedColumn<String> tipo = GeneratedColumn<String>(
    'tipo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Object?, String> opcionesJson =
      GeneratedColumn<String>(
        'opciones_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Object?>($CamposTrabajoTable.$converteropcionesJson);
  @override
  late final GeneratedColumnWithTypeConverter<Object?, String> defectoJson =
      GeneratedColumn<String>(
        'defecto_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Object?>($CamposTrabajoTable.$converterdefectoJson);
  static const VerificationMeta _ordenMeta = const VerificationMeta('orden');
  @override
  late final GeneratedColumn<int> orden = GeneratedColumn<int>(
    'orden',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    clave,
    nombre,
    tipo,
    opcionesJson,
    defectoJson,
    orden,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'campos_trabajo';
  @override
  VerificationContext validateIntegrity(
    Insertable<FilaCampoTrabajo> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('clave')) {
      context.handle(
        _claveMeta,
        clave.isAcceptableOrUnknown(data['clave']!, _claveMeta),
      );
    } else if (isInserting) {
      context.missing(_claveMeta);
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('tipo')) {
      context.handle(
        _tipoMeta,
        tipo.isAcceptableOrUnknown(data['tipo']!, _tipoMeta),
      );
    } else if (isInserting) {
      context.missing(_tipoMeta);
    }
    if (data.containsKey('orden')) {
      context.handle(
        _ordenMeta,
        orden.isAcceptableOrUnknown(data['orden']!, _ordenMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FilaCampoTrabajo map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FilaCampoTrabajo(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      clave: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}clave'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      tipo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipo'],
      )!,
      opcionesJson: $CamposTrabajoTable.$converteropcionesJson.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}opciones_json'],
        ),
      ),
      defectoJson: $CamposTrabajoTable.$converterdefectoJson.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}defecto_json'],
        ),
      ),
      orden: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}orden'],
      )!,
    );
  }

  @override
  $CamposTrabajoTable createAlias(String alias) {
    return $CamposTrabajoTable(attachedDatabase, alias);
  }

  static TypeConverter<Object?, String?> $converteropcionesJson =
      NullAwareTypeConverter.wrap(const ValorJsonOpcional());
  static TypeConverter<Object?, String?> $converterdefectoJson =
      NullAwareTypeConverter.wrap(const ValorJsonOpcional());
}

class FilaCampoTrabajo extends DataClass
    implements Insertable<FilaCampoTrabajo> {
  final int id;
  final String clave;
  final String nombre;
  final String tipo;
  final Object? opcionesJson;
  final Object? defectoJson;
  final int orden;
  const FilaCampoTrabajo({
    required this.id,
    required this.clave,
    required this.nombre,
    required this.tipo,
    this.opcionesJson,
    this.defectoJson,
    required this.orden,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['clave'] = Variable<String>(clave);
    map['nombre'] = Variable<String>(nombre);
    map['tipo'] = Variable<String>(tipo);
    if (!nullToAbsent || opcionesJson != null) {
      map['opciones_json'] = Variable<String>(
        $CamposTrabajoTable.$converteropcionesJson.toSql(opcionesJson),
      );
    }
    if (!nullToAbsent || defectoJson != null) {
      map['defecto_json'] = Variable<String>(
        $CamposTrabajoTable.$converterdefectoJson.toSql(defectoJson),
      );
    }
    map['orden'] = Variable<int>(orden);
    return map;
  }

  CamposTrabajoCompanion toCompanion(bool nullToAbsent) {
    return CamposTrabajoCompanion(
      id: Value(id),
      clave: Value(clave),
      nombre: Value(nombre),
      tipo: Value(tipo),
      opcionesJson: opcionesJson == null && nullToAbsent
          ? const Value.absent()
          : Value(opcionesJson),
      defectoJson: defectoJson == null && nullToAbsent
          ? const Value.absent()
          : Value(defectoJson),
      orden: Value(orden),
    );
  }

  factory FilaCampoTrabajo.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FilaCampoTrabajo(
      id: serializer.fromJson<int>(json['id']),
      clave: serializer.fromJson<String>(json['clave']),
      nombre: serializer.fromJson<String>(json['nombre']),
      tipo: serializer.fromJson<String>(json['tipo']),
      opcionesJson: serializer.fromJson<Object?>(json['opcionesJson']),
      defectoJson: serializer.fromJson<Object?>(json['defectoJson']),
      orden: serializer.fromJson<int>(json['orden']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'clave': serializer.toJson<String>(clave),
      'nombre': serializer.toJson<String>(nombre),
      'tipo': serializer.toJson<String>(tipo),
      'opcionesJson': serializer.toJson<Object?>(opcionesJson),
      'defectoJson': serializer.toJson<Object?>(defectoJson),
      'orden': serializer.toJson<int>(orden),
    };
  }

  FilaCampoTrabajo copyWith({
    int? id,
    String? clave,
    String? nombre,
    String? tipo,
    Value<Object?> opcionesJson = const Value.absent(),
    Value<Object?> defectoJson = const Value.absent(),
    int? orden,
  }) => FilaCampoTrabajo(
    id: id ?? this.id,
    clave: clave ?? this.clave,
    nombre: nombre ?? this.nombre,
    tipo: tipo ?? this.tipo,
    opcionesJson: opcionesJson.present ? opcionesJson.value : this.opcionesJson,
    defectoJson: defectoJson.present ? defectoJson.value : this.defectoJson,
    orden: orden ?? this.orden,
  );
  FilaCampoTrabajo copyWithCompanion(CamposTrabajoCompanion data) {
    return FilaCampoTrabajo(
      id: data.id.present ? data.id.value : this.id,
      clave: data.clave.present ? data.clave.value : this.clave,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      opcionesJson: data.opcionesJson.present
          ? data.opcionesJson.value
          : this.opcionesJson,
      defectoJson: data.defectoJson.present
          ? data.defectoJson.value
          : this.defectoJson,
      orden: data.orden.present ? data.orden.value : this.orden,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FilaCampoTrabajo(')
          ..write('id: $id, ')
          ..write('clave: $clave, ')
          ..write('nombre: $nombre, ')
          ..write('tipo: $tipo, ')
          ..write('opcionesJson: $opcionesJson, ')
          ..write('defectoJson: $defectoJson, ')
          ..write('orden: $orden')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, clave, nombre, tipo, opcionesJson, defectoJson, orden);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FilaCampoTrabajo &&
          other.id == this.id &&
          other.clave == this.clave &&
          other.nombre == this.nombre &&
          other.tipo == this.tipo &&
          other.opcionesJson == this.opcionesJson &&
          other.defectoJson == this.defectoJson &&
          other.orden == this.orden);
}

class CamposTrabajoCompanion extends UpdateCompanion<FilaCampoTrabajo> {
  final Value<int> id;
  final Value<String> clave;
  final Value<String> nombre;
  final Value<String> tipo;
  final Value<Object?> opcionesJson;
  final Value<Object?> defectoJson;
  final Value<int> orden;
  const CamposTrabajoCompanion({
    this.id = const Value.absent(),
    this.clave = const Value.absent(),
    this.nombre = const Value.absent(),
    this.tipo = const Value.absent(),
    this.opcionesJson = const Value.absent(),
    this.defectoJson = const Value.absent(),
    this.orden = const Value.absent(),
  });
  CamposTrabajoCompanion.insert({
    this.id = const Value.absent(),
    required String clave,
    required String nombre,
    required String tipo,
    this.opcionesJson = const Value.absent(),
    this.defectoJson = const Value.absent(),
    this.orden = const Value.absent(),
  }) : clave = Value(clave),
       nombre = Value(nombre),
       tipo = Value(tipo);
  static Insertable<FilaCampoTrabajo> custom({
    Expression<int>? id,
    Expression<String>? clave,
    Expression<String>? nombre,
    Expression<String>? tipo,
    Expression<String>? opcionesJson,
    Expression<String>? defectoJson,
    Expression<int>? orden,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (clave != null) 'clave': clave,
      if (nombre != null) 'nombre': nombre,
      if (tipo != null) 'tipo': tipo,
      if (opcionesJson != null) 'opciones_json': opcionesJson,
      if (defectoJson != null) 'defecto_json': defectoJson,
      if (orden != null) 'orden': orden,
    });
  }

  CamposTrabajoCompanion copyWith({
    Value<int>? id,
    Value<String>? clave,
    Value<String>? nombre,
    Value<String>? tipo,
    Value<Object?>? opcionesJson,
    Value<Object?>? defectoJson,
    Value<int>? orden,
  }) {
    return CamposTrabajoCompanion(
      id: id ?? this.id,
      clave: clave ?? this.clave,
      nombre: nombre ?? this.nombre,
      tipo: tipo ?? this.tipo,
      opcionesJson: opcionesJson ?? this.opcionesJson,
      defectoJson: defectoJson ?? this.defectoJson,
      orden: orden ?? this.orden,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (clave.present) {
      map['clave'] = Variable<String>(clave.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(tipo.value);
    }
    if (opcionesJson.present) {
      map['opciones_json'] = Variable<String>(
        $CamposTrabajoTable.$converteropcionesJson.toSql(opcionesJson.value),
      );
    }
    if (defectoJson.present) {
      map['defecto_json'] = Variable<String>(
        $CamposTrabajoTable.$converterdefectoJson.toSql(defectoJson.value),
      );
    }
    if (orden.present) {
      map['orden'] = Variable<int>(orden.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CamposTrabajoCompanion(')
          ..write('id: $id, ')
          ..write('clave: $clave, ')
          ..write('nombre: $nombre, ')
          ..write('tipo: $tipo, ')
          ..write('opcionesJson: $opcionesJson, ')
          ..write('defectoJson: $defectoJson, ')
          ..write('orden: $orden')
          ..write(')'))
        .toString();
  }
}

class $RecetasTable extends Recetas with TableInfo<$RecetasTable, FilaReceta> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecetasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _claveMeta = const VerificationMeta('clave');
  @override
  late final GeneratedColumn<String> clave = GeneratedColumn<String>(
    'clave',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, Object?>, String>
  documentoJson = GeneratedColumn<String>(
    'documento_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<Map<String, Object?>>($RecetasTable.$converterdocumentoJson);
  static const VerificationMeta _esEjemploMeta = const VerificationMeta(
    'esEjemplo',
  );
  @override
  late final GeneratedColumn<bool> esEjemplo = GeneratedColumn<bool>(
    'es_ejemplo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("es_ejemplo" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _archivadaMeta = const VerificationMeta(
    'archivada',
  );
  @override
  late final GeneratedColumn<bool> archivada = GeneratedColumn<bool>(
    'archivada',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archivada" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> creadaEn =
      GeneratedColumn<String>(
        'creada_en',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($RecetasTable.$convertercreadaEn);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    clave,
    version,
    nombre,
    documentoJson,
    esEjemplo,
    archivada,
    creadaEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recetas';
  @override
  VerificationContext validateIntegrity(
    Insertable<FilaReceta> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('clave')) {
      context.handle(
        _claveMeta,
        clave.isAcceptableOrUnknown(data['clave']!, _claveMeta),
      );
    } else if (isInserting) {
      context.missing(_claveMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('es_ejemplo')) {
      context.handle(
        _esEjemploMeta,
        esEjemplo.isAcceptableOrUnknown(data['es_ejemplo']!, _esEjemploMeta),
      );
    }
    if (data.containsKey('archivada')) {
      context.handle(
        _archivadaMeta,
        archivada.isAcceptableOrUnknown(data['archivada']!, _archivadaMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {clave, version},
  ];
  @override
  FilaReceta map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FilaReceta(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      clave: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}clave'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      documentoJson: $RecetasTable.$converterdocumentoJson.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}documento_json'],
        )!,
      ),
      esEjemplo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}es_ejemplo'],
      )!,
      archivada: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archivada'],
      )!,
      creadaEn: $RecetasTable.$convertercreadaEn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}creada_en'],
        )!,
      ),
    );
  }

  @override
  $RecetasTable createAlias(String alias) {
    return $RecetasTable(attachedDatabase, alias);
  }

  static TypeConverter<Map<String, Object?>, String> $converterdocumentoJson =
      const DocumentoJson();
  static TypeConverter<DateTime, String> $convertercreadaEn = const FechaUtc();
}

class FilaReceta extends DataClass implements Insertable<FilaReceta> {
  final int id;
  final String clave;
  final int version;
  final String nombre;
  final Map<String, Object?> documentoJson;
  final bool esEjemplo;
  final bool archivada;
  final DateTime creadaEn;
  const FilaReceta({
    required this.id,
    required this.clave,
    required this.version,
    required this.nombre,
    required this.documentoJson,
    required this.esEjemplo,
    required this.archivada,
    required this.creadaEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['clave'] = Variable<String>(clave);
    map['version'] = Variable<int>(version);
    map['nombre'] = Variable<String>(nombre);
    {
      map['documento_json'] = Variable<String>(
        $RecetasTable.$converterdocumentoJson.toSql(documentoJson),
      );
    }
    map['es_ejemplo'] = Variable<bool>(esEjemplo);
    map['archivada'] = Variable<bool>(archivada);
    {
      map['creada_en'] = Variable<String>(
        $RecetasTable.$convertercreadaEn.toSql(creadaEn),
      );
    }
    return map;
  }

  RecetasCompanion toCompanion(bool nullToAbsent) {
    return RecetasCompanion(
      id: Value(id),
      clave: Value(clave),
      version: Value(version),
      nombre: Value(nombre),
      documentoJson: Value(documentoJson),
      esEjemplo: Value(esEjemplo),
      archivada: Value(archivada),
      creadaEn: Value(creadaEn),
    );
  }

  factory FilaReceta.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FilaReceta(
      id: serializer.fromJson<int>(json['id']),
      clave: serializer.fromJson<String>(json['clave']),
      version: serializer.fromJson<int>(json['version']),
      nombre: serializer.fromJson<String>(json['nombre']),
      documentoJson: serializer.fromJson<Map<String, Object?>>(
        json['documentoJson'],
      ),
      esEjemplo: serializer.fromJson<bool>(json['esEjemplo']),
      archivada: serializer.fromJson<bool>(json['archivada']),
      creadaEn: serializer.fromJson<DateTime>(json['creadaEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'clave': serializer.toJson<String>(clave),
      'version': serializer.toJson<int>(version),
      'nombre': serializer.toJson<String>(nombre),
      'documentoJson': serializer.toJson<Map<String, Object?>>(documentoJson),
      'esEjemplo': serializer.toJson<bool>(esEjemplo),
      'archivada': serializer.toJson<bool>(archivada),
      'creadaEn': serializer.toJson<DateTime>(creadaEn),
    };
  }

  FilaReceta copyWith({
    int? id,
    String? clave,
    int? version,
    String? nombre,
    Map<String, Object?>? documentoJson,
    bool? esEjemplo,
    bool? archivada,
    DateTime? creadaEn,
  }) => FilaReceta(
    id: id ?? this.id,
    clave: clave ?? this.clave,
    version: version ?? this.version,
    nombre: nombre ?? this.nombre,
    documentoJson: documentoJson ?? this.documentoJson,
    esEjemplo: esEjemplo ?? this.esEjemplo,
    archivada: archivada ?? this.archivada,
    creadaEn: creadaEn ?? this.creadaEn,
  );
  FilaReceta copyWithCompanion(RecetasCompanion data) {
    return FilaReceta(
      id: data.id.present ? data.id.value : this.id,
      clave: data.clave.present ? data.clave.value : this.clave,
      version: data.version.present ? data.version.value : this.version,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      documentoJson: data.documentoJson.present
          ? data.documentoJson.value
          : this.documentoJson,
      esEjemplo: data.esEjemplo.present ? data.esEjemplo.value : this.esEjemplo,
      archivada: data.archivada.present ? data.archivada.value : this.archivada,
      creadaEn: data.creadaEn.present ? data.creadaEn.value : this.creadaEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FilaReceta(')
          ..write('id: $id, ')
          ..write('clave: $clave, ')
          ..write('version: $version, ')
          ..write('nombre: $nombre, ')
          ..write('documentoJson: $documentoJson, ')
          ..write('esEjemplo: $esEjemplo, ')
          ..write('archivada: $archivada, ')
          ..write('creadaEn: $creadaEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    clave,
    version,
    nombre,
    documentoJson,
    esEjemplo,
    archivada,
    creadaEn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FilaReceta &&
          other.id == this.id &&
          other.clave == this.clave &&
          other.version == this.version &&
          other.nombre == this.nombre &&
          other.documentoJson == this.documentoJson &&
          other.esEjemplo == this.esEjemplo &&
          other.archivada == this.archivada &&
          other.creadaEn == this.creadaEn);
}

class RecetasCompanion extends UpdateCompanion<FilaReceta> {
  final Value<int> id;
  final Value<String> clave;
  final Value<int> version;
  final Value<String> nombre;
  final Value<Map<String, Object?>> documentoJson;
  final Value<bool> esEjemplo;
  final Value<bool> archivada;
  final Value<DateTime> creadaEn;
  const RecetasCompanion({
    this.id = const Value.absent(),
    this.clave = const Value.absent(),
    this.version = const Value.absent(),
    this.nombre = const Value.absent(),
    this.documentoJson = const Value.absent(),
    this.esEjemplo = const Value.absent(),
    this.archivada = const Value.absent(),
    this.creadaEn = const Value.absent(),
  });
  RecetasCompanion.insert({
    this.id = const Value.absent(),
    required String clave,
    required int version,
    required String nombre,
    required Map<String, Object?> documentoJson,
    this.esEjemplo = const Value.absent(),
    this.archivada = const Value.absent(),
    required DateTime creadaEn,
  }) : clave = Value(clave),
       version = Value(version),
       nombre = Value(nombre),
       documentoJson = Value(documentoJson),
       creadaEn = Value(creadaEn);
  static Insertable<FilaReceta> custom({
    Expression<int>? id,
    Expression<String>? clave,
    Expression<int>? version,
    Expression<String>? nombre,
    Expression<String>? documentoJson,
    Expression<bool>? esEjemplo,
    Expression<bool>? archivada,
    Expression<String>? creadaEn,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (clave != null) 'clave': clave,
      if (version != null) 'version': version,
      if (nombre != null) 'nombre': nombre,
      if (documentoJson != null) 'documento_json': documentoJson,
      if (esEjemplo != null) 'es_ejemplo': esEjemplo,
      if (archivada != null) 'archivada': archivada,
      if (creadaEn != null) 'creada_en': creadaEn,
    });
  }

  RecetasCompanion copyWith({
    Value<int>? id,
    Value<String>? clave,
    Value<int>? version,
    Value<String>? nombre,
    Value<Map<String, Object?>>? documentoJson,
    Value<bool>? esEjemplo,
    Value<bool>? archivada,
    Value<DateTime>? creadaEn,
  }) {
    return RecetasCompanion(
      id: id ?? this.id,
      clave: clave ?? this.clave,
      version: version ?? this.version,
      nombre: nombre ?? this.nombre,
      documentoJson: documentoJson ?? this.documentoJson,
      esEjemplo: esEjemplo ?? this.esEjemplo,
      archivada: archivada ?? this.archivada,
      creadaEn: creadaEn ?? this.creadaEn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (clave.present) {
      map['clave'] = Variable<String>(clave.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (documentoJson.present) {
      map['documento_json'] = Variable<String>(
        $RecetasTable.$converterdocumentoJson.toSql(documentoJson.value),
      );
    }
    if (esEjemplo.present) {
      map['es_ejemplo'] = Variable<bool>(esEjemplo.value);
    }
    if (archivada.present) {
      map['archivada'] = Variable<bool>(archivada.value);
    }
    if (creadaEn.present) {
      map['creada_en'] = Variable<String>(
        $RecetasTable.$convertercreadaEn.toSql(creadaEn.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecetasCompanion(')
          ..write('id: $id, ')
          ..write('clave: $clave, ')
          ..write('version: $version, ')
          ..write('nombre: $nombre, ')
          ..write('documentoJson: $documentoJson, ')
          ..write('esEjemplo: $esEjemplo, ')
          ..write('archivada: $archivada, ')
          ..write('creadaEn: $creadaEn')
          ..write(')'))
        .toString();
  }
}

class $RecetaPorPlantillaTable extends RecetaPorPlantilla
    with TableInfo<$RecetaPorPlantillaTable, FilaRecetaPorPlantilla> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecetaPorPlantillaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _plantillaMeta = const VerificationMeta(
    'plantilla',
  );
  @override
  late final GeneratedColumn<String> plantilla = GeneratedColumn<String>(
    'plantilla',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recetaClaveMeta = const VerificationMeta(
    'recetaClave',
  );
  @override
  late final GeneratedColumn<String> recetaClave = GeneratedColumn<String>(
    'receta_clave',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [plantilla, recetaClave];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'receta_por_plantilla';
  @override
  VerificationContext validateIntegrity(
    Insertable<FilaRecetaPorPlantilla> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('plantilla')) {
      context.handle(
        _plantillaMeta,
        plantilla.isAcceptableOrUnknown(data['plantilla']!, _plantillaMeta),
      );
    } else if (isInserting) {
      context.missing(_plantillaMeta);
    }
    if (data.containsKey('receta_clave')) {
      context.handle(
        _recetaClaveMeta,
        recetaClave.isAcceptableOrUnknown(
          data['receta_clave']!,
          _recetaClaveMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recetaClaveMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {plantilla};
  @override
  FilaRecetaPorPlantilla map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FilaRecetaPorPlantilla(
      plantilla: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plantilla'],
      )!,
      recetaClave: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}receta_clave'],
      )!,
    );
  }

  @override
  $RecetaPorPlantillaTable createAlias(String alias) {
    return $RecetaPorPlantillaTable(attachedDatabase, alias);
  }
}

class FilaRecetaPorPlantilla extends DataClass
    implements Insertable<FilaRecetaPorPlantilla> {
  final String plantilla;
  final String recetaClave;
  const FilaRecetaPorPlantilla({
    required this.plantilla,
    required this.recetaClave,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['plantilla'] = Variable<String>(plantilla);
    map['receta_clave'] = Variable<String>(recetaClave);
    return map;
  }

  RecetaPorPlantillaCompanion toCompanion(bool nullToAbsent) {
    return RecetaPorPlantillaCompanion(
      plantilla: Value(plantilla),
      recetaClave: Value(recetaClave),
    );
  }

  factory FilaRecetaPorPlantilla.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FilaRecetaPorPlantilla(
      plantilla: serializer.fromJson<String>(json['plantilla']),
      recetaClave: serializer.fromJson<String>(json['recetaClave']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'plantilla': serializer.toJson<String>(plantilla),
      'recetaClave': serializer.toJson<String>(recetaClave),
    };
  }

  FilaRecetaPorPlantilla copyWith({String? plantilla, String? recetaClave}) =>
      FilaRecetaPorPlantilla(
        plantilla: plantilla ?? this.plantilla,
        recetaClave: recetaClave ?? this.recetaClave,
      );
  FilaRecetaPorPlantilla copyWithCompanion(RecetaPorPlantillaCompanion data) {
    return FilaRecetaPorPlantilla(
      plantilla: data.plantilla.present ? data.plantilla.value : this.plantilla,
      recetaClave: data.recetaClave.present
          ? data.recetaClave.value
          : this.recetaClave,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FilaRecetaPorPlantilla(')
          ..write('plantilla: $plantilla, ')
          ..write('recetaClave: $recetaClave')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(plantilla, recetaClave);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FilaRecetaPorPlantilla &&
          other.plantilla == this.plantilla &&
          other.recetaClave == this.recetaClave);
}

class RecetaPorPlantillaCompanion
    extends UpdateCompanion<FilaRecetaPorPlantilla> {
  final Value<String> plantilla;
  final Value<String> recetaClave;
  final Value<int> rowid;
  const RecetaPorPlantillaCompanion({
    this.plantilla = const Value.absent(),
    this.recetaClave = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecetaPorPlantillaCompanion.insert({
    required String plantilla,
    required String recetaClave,
    this.rowid = const Value.absent(),
  }) : plantilla = Value(plantilla),
       recetaClave = Value(recetaClave);
  static Insertable<FilaRecetaPorPlantilla> custom({
    Expression<String>? plantilla,
    Expression<String>? recetaClave,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (plantilla != null) 'plantilla': plantilla,
      if (recetaClave != null) 'receta_clave': recetaClave,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecetaPorPlantillaCompanion copyWith({
    Value<String>? plantilla,
    Value<String>? recetaClave,
    Value<int>? rowid,
  }) {
    return RecetaPorPlantillaCompanion(
      plantilla: plantilla ?? this.plantilla,
      recetaClave: recetaClave ?? this.recetaClave,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (plantilla.present) {
      map['plantilla'] = Variable<String>(plantilla.value);
    }
    if (recetaClave.present) {
      map['receta_clave'] = Variable<String>(recetaClave.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecetaPorPlantillaCompanion(')
          ..write('plantilla: $plantilla, ')
          ..write('recetaClave: $recetaClave, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ClientesTable extends Clientes
    with TableInfo<$ClientesTable, FilaCliente> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ClientesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _telefonoMeta = const VerificationMeta(
    'telefono',
  );
  @override
  late final GeneratedColumn<String> telefono = GeneratedColumn<String>(
    'telefono',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _direccionMeta = const VerificationMeta(
    'direccion',
  );
  @override
  late final GeneratedColumn<String> direccion = GeneratedColumn<String>(
    'direccion',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notasMeta = const VerificationMeta('notas');
  @override
  late final GeneratedColumn<String> notas = GeneratedColumn<String>(
    'notas',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nombre,
    telefono,
    direccion,
    notas,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'clientes';
  @override
  VerificationContext validateIntegrity(
    Insertable<FilaCliente> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('telefono')) {
      context.handle(
        _telefonoMeta,
        telefono.isAcceptableOrUnknown(data['telefono']!, _telefonoMeta),
      );
    }
    if (data.containsKey('direccion')) {
      context.handle(
        _direccionMeta,
        direccion.isAcceptableOrUnknown(data['direccion']!, _direccionMeta),
      );
    }
    if (data.containsKey('notas')) {
      context.handle(
        _notasMeta,
        notas.isAcceptableOrUnknown(data['notas']!, _notasMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FilaCliente map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FilaCliente(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      telefono: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}telefono'],
      ),
      direccion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}direccion'],
      ),
      notas: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notas'],
      ),
    );
  }

  @override
  $ClientesTable createAlias(String alias) {
    return $ClientesTable(attachedDatabase, alias);
  }
}

class FilaCliente extends DataClass implements Insertable<FilaCliente> {
  final int id;
  final String nombre;
  final String? telefono;
  final String? direccion;
  final String? notas;
  const FilaCliente({
    required this.id,
    required this.nombre,
    this.telefono,
    this.direccion,
    this.notas,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nombre'] = Variable<String>(nombre);
    if (!nullToAbsent || telefono != null) {
      map['telefono'] = Variable<String>(telefono);
    }
    if (!nullToAbsent || direccion != null) {
      map['direccion'] = Variable<String>(direccion);
    }
    if (!nullToAbsent || notas != null) {
      map['notas'] = Variable<String>(notas);
    }
    return map;
  }

  ClientesCompanion toCompanion(bool nullToAbsent) {
    return ClientesCompanion(
      id: Value(id),
      nombre: Value(nombre),
      telefono: telefono == null && nullToAbsent
          ? const Value.absent()
          : Value(telefono),
      direccion: direccion == null && nullToAbsent
          ? const Value.absent()
          : Value(direccion),
      notas: notas == null && nullToAbsent
          ? const Value.absent()
          : Value(notas),
    );
  }

  factory FilaCliente.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FilaCliente(
      id: serializer.fromJson<int>(json['id']),
      nombre: serializer.fromJson<String>(json['nombre']),
      telefono: serializer.fromJson<String?>(json['telefono']),
      direccion: serializer.fromJson<String?>(json['direccion']),
      notas: serializer.fromJson<String?>(json['notas']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nombre': serializer.toJson<String>(nombre),
      'telefono': serializer.toJson<String?>(telefono),
      'direccion': serializer.toJson<String?>(direccion),
      'notas': serializer.toJson<String?>(notas),
    };
  }

  FilaCliente copyWith({
    int? id,
    String? nombre,
    Value<String?> telefono = const Value.absent(),
    Value<String?> direccion = const Value.absent(),
    Value<String?> notas = const Value.absent(),
  }) => FilaCliente(
    id: id ?? this.id,
    nombre: nombre ?? this.nombre,
    telefono: telefono.present ? telefono.value : this.telefono,
    direccion: direccion.present ? direccion.value : this.direccion,
    notas: notas.present ? notas.value : this.notas,
  );
  FilaCliente copyWithCompanion(ClientesCompanion data) {
    return FilaCliente(
      id: data.id.present ? data.id.value : this.id,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      telefono: data.telefono.present ? data.telefono.value : this.telefono,
      direccion: data.direccion.present ? data.direccion.value : this.direccion,
      notas: data.notas.present ? data.notas.value : this.notas,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FilaCliente(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('telefono: $telefono, ')
          ..write('direccion: $direccion, ')
          ..write('notas: $notas')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nombre, telefono, direccion, notas);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FilaCliente &&
          other.id == this.id &&
          other.nombre == this.nombre &&
          other.telefono == this.telefono &&
          other.direccion == this.direccion &&
          other.notas == this.notas);
}

class ClientesCompanion extends UpdateCompanion<FilaCliente> {
  final Value<int> id;
  final Value<String> nombre;
  final Value<String?> telefono;
  final Value<String?> direccion;
  final Value<String?> notas;
  const ClientesCompanion({
    this.id = const Value.absent(),
    this.nombre = const Value.absent(),
    this.telefono = const Value.absent(),
    this.direccion = const Value.absent(),
    this.notas = const Value.absent(),
  });
  ClientesCompanion.insert({
    this.id = const Value.absent(),
    required String nombre,
    this.telefono = const Value.absent(),
    this.direccion = const Value.absent(),
    this.notas = const Value.absent(),
  }) : nombre = Value(nombre);
  static Insertable<FilaCliente> custom({
    Expression<int>? id,
    Expression<String>? nombre,
    Expression<String>? telefono,
    Expression<String>? direccion,
    Expression<String>? notas,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nombre != null) 'nombre': nombre,
      if (telefono != null) 'telefono': telefono,
      if (direccion != null) 'direccion': direccion,
      if (notas != null) 'notas': notas,
    });
  }

  ClientesCompanion copyWith({
    Value<int>? id,
    Value<String>? nombre,
    Value<String?>? telefono,
    Value<String?>? direccion,
    Value<String?>? notas,
  }) {
    return ClientesCompanion(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      telefono: telefono ?? this.telefono,
      direccion: direccion ?? this.direccion,
      notas: notas ?? this.notas,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (telefono.present) {
      map['telefono'] = Variable<String>(telefono.value);
    }
    if (direccion.present) {
      map['direccion'] = Variable<String>(direccion.value);
    }
    if (notas.present) {
      map['notas'] = Variable<String>(notas.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ClientesCompanion(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('telefono: $telefono, ')
          ..write('direccion: $direccion, ')
          ..write('notas: $notas')
          ..write(')'))
        .toString();
  }
}

class $OpcionesTable extends Opciones
    with TableInfo<$OpcionesTable, FilaOpcion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OpcionesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _proyectoIdMeta = const VerificationMeta(
    'proyectoId',
  );
  @override
  late final GeneratedColumn<int> proyectoId = GeneratedColumn<int>(
    'proyecto_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES proyectos (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ordenMeta = const VerificationMeta('orden');
  @override
  late final GeneratedColumn<int> orden = GeneratedColumn<int>(
    'orden',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _plantillaMeta = const VerificationMeta(
    'plantilla',
  );
  @override
  late final GeneratedColumn<String> plantilla = GeneratedColumn<String>(
    'plantilla',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, Object?>, String>
  parametrosJson =
      GeneratedColumn<String>(
        'parametros_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Map<String, Object?>>(
        $OpcionesTable.$converterparametrosJson,
      );
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, Object?>, String>
  datosTrabajoJson =
      GeneratedColumn<String>(
        'datos_trabajo_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Map<String, Object?>>(
        $OpcionesTable.$converterdatosTrabajoJson,
      );
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, Object?>, String>
  ajustesJson = GeneratedColumn<String>(
    'ajustes_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<Map<String, Object?>>($OpcionesTable.$converterajustesJson);
  static const VerificationMeta _recetaClaveMeta = const VerificationMeta(
    'recetaClave',
  );
  @override
  late final GeneratedColumn<String> recetaClave = GeneratedColumn<String>(
    'receta_clave',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recetaVersionMeta = const VerificationMeta(
    'recetaVersion',
  );
  @override
  late final GeneratedColumn<int> recetaVersion = GeneratedColumn<int>(
    'receta_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _presentacionMeta = const VerificationMeta(
    'presentacion',
  );
  @override
  late final GeneratedColumn<String> presentacion = GeneratedColumn<String>(
    'presentacion',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('categorias'),
  );
  static const VerificationMeta _acabadoMeta = const VerificationMeta(
    'acabado',
  );
  @override
  late final GeneratedColumn<String> acabado = GeneratedColumn<String>(
    'acabado',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('negro_mate'),
  );
  static const VerificationMeta _congeladaMeta = const VerificationMeta(
    'congelada',
  );
  @override
  late final GeneratedColumn<bool> congelada = GeneratedColumn<bool>(
    'congelada',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("congelada" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, Object?>?, String>
  instantaneaJson =
      GeneratedColumn<String>(
        'instantanea_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Map<String, Object?>?>(
        $OpcionesTable.$converterinstantaneaJsonn,
      );
  static const VerificationMeta _totalCentavosMeta = const VerificationMeta(
    'totalCentavos',
  );
  @override
  late final GeneratedColumn<int> totalCentavos = GeneratedColumn<int>(
    'total_centavos',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> actualizadoEn =
      GeneratedColumn<String>(
        'actualizado_en',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($OpcionesTable.$converteractualizadoEn);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    proyectoId,
    nombre,
    orden,
    plantilla,
    parametrosJson,
    datosTrabajoJson,
    ajustesJson,
    recetaClave,
    recetaVersion,
    presentacion,
    acabado,
    congelada,
    instantaneaJson,
    totalCentavos,
    actualizadoEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'opciones';
  @override
  VerificationContext validateIntegrity(
    Insertable<FilaOpcion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('proyecto_id')) {
      context.handle(
        _proyectoIdMeta,
        proyectoId.isAcceptableOrUnknown(data['proyecto_id']!, _proyectoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_proyectoIdMeta);
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('orden')) {
      context.handle(
        _ordenMeta,
        orden.isAcceptableOrUnknown(data['orden']!, _ordenMeta),
      );
    }
    if (data.containsKey('plantilla')) {
      context.handle(
        _plantillaMeta,
        plantilla.isAcceptableOrUnknown(data['plantilla']!, _plantillaMeta),
      );
    } else if (isInserting) {
      context.missing(_plantillaMeta);
    }
    if (data.containsKey('receta_clave')) {
      context.handle(
        _recetaClaveMeta,
        recetaClave.isAcceptableOrUnknown(
          data['receta_clave']!,
          _recetaClaveMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recetaClaveMeta);
    }
    if (data.containsKey('receta_version')) {
      context.handle(
        _recetaVersionMeta,
        recetaVersion.isAcceptableOrUnknown(
          data['receta_version']!,
          _recetaVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recetaVersionMeta);
    }
    if (data.containsKey('presentacion')) {
      context.handle(
        _presentacionMeta,
        presentacion.isAcceptableOrUnknown(
          data['presentacion']!,
          _presentacionMeta,
        ),
      );
    }
    if (data.containsKey('acabado')) {
      context.handle(
        _acabadoMeta,
        acabado.isAcceptableOrUnknown(data['acabado']!, _acabadoMeta),
      );
    }
    if (data.containsKey('congelada')) {
      context.handle(
        _congeladaMeta,
        congelada.isAcceptableOrUnknown(data['congelada']!, _congeladaMeta),
      );
    }
    if (data.containsKey('total_centavos')) {
      context.handle(
        _totalCentavosMeta,
        totalCentavos.isAcceptableOrUnknown(
          data['total_centavos']!,
          _totalCentavosMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FilaOpcion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FilaOpcion(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      proyectoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}proyecto_id'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      orden: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}orden'],
      )!,
      plantilla: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plantilla'],
      )!,
      parametrosJson: $OpcionesTable.$converterparametrosJson.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}parametros_json'],
        )!,
      ),
      datosTrabajoJson: $OpcionesTable.$converterdatosTrabajoJson.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}datos_trabajo_json'],
        )!,
      ),
      ajustesJson: $OpcionesTable.$converterajustesJson.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}ajustes_json'],
        )!,
      ),
      recetaClave: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}receta_clave'],
      )!,
      recetaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}receta_version'],
      )!,
      presentacion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}presentacion'],
      )!,
      acabado: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}acabado'],
      )!,
      congelada: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}congelada'],
      )!,
      instantaneaJson: $OpcionesTable.$converterinstantaneaJsonn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}instantanea_json'],
        ),
      ),
      totalCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_centavos'],
      ),
      actualizadoEn: $OpcionesTable.$converteractualizadoEn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}actualizado_en'],
        )!,
      ),
    );
  }

  @override
  $OpcionesTable createAlias(String alias) {
    return $OpcionesTable(attachedDatabase, alias);
  }

  static TypeConverter<Map<String, Object?>, String> $converterparametrosJson =
      const DocumentoJson();
  static TypeConverter<Map<String, Object?>, String>
  $converterdatosTrabajoJson = const DocumentoJson();
  static TypeConverter<Map<String, Object?>, String> $converterajustesJson =
      const DocumentoJson();
  static TypeConverter<Map<String, Object?>, String> $converterinstantaneaJson =
      const InstantaneaJson();
  static TypeConverter<Map<String, Object?>?, String?>
  $converterinstantaneaJsonn = NullAwareTypeConverter.wrap(
    $converterinstantaneaJson,
  );
  static TypeConverter<DateTime, String> $converteractualizadoEn =
      const FechaUtc();
}

class FilaOpcion extends DataClass implements Insertable<FilaOpcion> {
  final int id;
  final int proyectoId;
  final String nombre;
  final int orden;
  final String plantilla;
  final Map<String, Object?> parametrosJson;
  final Map<String, Object?> datosTrabajoJson;
  final Map<String, Object?> ajustesJson;
  final String recetaClave;
  final int recetaVersion;
  final String presentacion;
  final String acabado;
  final bool congelada;
  final Map<String, Object?>? instantaneaJson;

  /// Copia del total para las listas; vacío si la opción tiene errores. Sin
  /// CHECK: un descuento excesivo da un total negativo y el borrador se guarda.
  final int? totalCentavos;
  final DateTime actualizadoEn;
  const FilaOpcion({
    required this.id,
    required this.proyectoId,
    required this.nombre,
    required this.orden,
    required this.plantilla,
    required this.parametrosJson,
    required this.datosTrabajoJson,
    required this.ajustesJson,
    required this.recetaClave,
    required this.recetaVersion,
    required this.presentacion,
    required this.acabado,
    required this.congelada,
    this.instantaneaJson,
    this.totalCentavos,
    required this.actualizadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['proyecto_id'] = Variable<int>(proyectoId);
    map['nombre'] = Variable<String>(nombre);
    map['orden'] = Variable<int>(orden);
    map['plantilla'] = Variable<String>(plantilla);
    {
      map['parametros_json'] = Variable<String>(
        $OpcionesTable.$converterparametrosJson.toSql(parametrosJson),
      );
    }
    {
      map['datos_trabajo_json'] = Variable<String>(
        $OpcionesTable.$converterdatosTrabajoJson.toSql(datosTrabajoJson),
      );
    }
    {
      map['ajustes_json'] = Variable<String>(
        $OpcionesTable.$converterajustesJson.toSql(ajustesJson),
      );
    }
    map['receta_clave'] = Variable<String>(recetaClave);
    map['receta_version'] = Variable<int>(recetaVersion);
    map['presentacion'] = Variable<String>(presentacion);
    map['acabado'] = Variable<String>(acabado);
    map['congelada'] = Variable<bool>(congelada);
    if (!nullToAbsent || instantaneaJson != null) {
      map['instantanea_json'] = Variable<String>(
        $OpcionesTable.$converterinstantaneaJsonn.toSql(instantaneaJson),
      );
    }
    if (!nullToAbsent || totalCentavos != null) {
      map['total_centavos'] = Variable<int>(totalCentavos);
    }
    {
      map['actualizado_en'] = Variable<String>(
        $OpcionesTable.$converteractualizadoEn.toSql(actualizadoEn),
      );
    }
    return map;
  }

  OpcionesCompanion toCompanion(bool nullToAbsent) {
    return OpcionesCompanion(
      id: Value(id),
      proyectoId: Value(proyectoId),
      nombre: Value(nombre),
      orden: Value(orden),
      plantilla: Value(plantilla),
      parametrosJson: Value(parametrosJson),
      datosTrabajoJson: Value(datosTrabajoJson),
      ajustesJson: Value(ajustesJson),
      recetaClave: Value(recetaClave),
      recetaVersion: Value(recetaVersion),
      presentacion: Value(presentacion),
      acabado: Value(acabado),
      congelada: Value(congelada),
      instantaneaJson: instantaneaJson == null && nullToAbsent
          ? const Value.absent()
          : Value(instantaneaJson),
      totalCentavos: totalCentavos == null && nullToAbsent
          ? const Value.absent()
          : Value(totalCentavos),
      actualizadoEn: Value(actualizadoEn),
    );
  }

  factory FilaOpcion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FilaOpcion(
      id: serializer.fromJson<int>(json['id']),
      proyectoId: serializer.fromJson<int>(json['proyectoId']),
      nombre: serializer.fromJson<String>(json['nombre']),
      orden: serializer.fromJson<int>(json['orden']),
      plantilla: serializer.fromJson<String>(json['plantilla']),
      parametrosJson: serializer.fromJson<Map<String, Object?>>(
        json['parametrosJson'],
      ),
      datosTrabajoJson: serializer.fromJson<Map<String, Object?>>(
        json['datosTrabajoJson'],
      ),
      ajustesJson: serializer.fromJson<Map<String, Object?>>(
        json['ajustesJson'],
      ),
      recetaClave: serializer.fromJson<String>(json['recetaClave']),
      recetaVersion: serializer.fromJson<int>(json['recetaVersion']),
      presentacion: serializer.fromJson<String>(json['presentacion']),
      acabado: serializer.fromJson<String>(json['acabado']),
      congelada: serializer.fromJson<bool>(json['congelada']),
      instantaneaJson: serializer.fromJson<Map<String, Object?>?>(
        json['instantaneaJson'],
      ),
      totalCentavos: serializer.fromJson<int?>(json['totalCentavos']),
      actualizadoEn: serializer.fromJson<DateTime>(json['actualizadoEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'proyectoId': serializer.toJson<int>(proyectoId),
      'nombre': serializer.toJson<String>(nombre),
      'orden': serializer.toJson<int>(orden),
      'plantilla': serializer.toJson<String>(plantilla),
      'parametrosJson': serializer.toJson<Map<String, Object?>>(parametrosJson),
      'datosTrabajoJson': serializer.toJson<Map<String, Object?>>(
        datosTrabajoJson,
      ),
      'ajustesJson': serializer.toJson<Map<String, Object?>>(ajustesJson),
      'recetaClave': serializer.toJson<String>(recetaClave),
      'recetaVersion': serializer.toJson<int>(recetaVersion),
      'presentacion': serializer.toJson<String>(presentacion),
      'acabado': serializer.toJson<String>(acabado),
      'congelada': serializer.toJson<bool>(congelada),
      'instantaneaJson': serializer.toJson<Map<String, Object?>?>(
        instantaneaJson,
      ),
      'totalCentavos': serializer.toJson<int?>(totalCentavos),
      'actualizadoEn': serializer.toJson<DateTime>(actualizadoEn),
    };
  }

  FilaOpcion copyWith({
    int? id,
    int? proyectoId,
    String? nombre,
    int? orden,
    String? plantilla,
    Map<String, Object?>? parametrosJson,
    Map<String, Object?>? datosTrabajoJson,
    Map<String, Object?>? ajustesJson,
    String? recetaClave,
    int? recetaVersion,
    String? presentacion,
    String? acabado,
    bool? congelada,
    Value<Map<String, Object?>?> instantaneaJson = const Value.absent(),
    Value<int?> totalCentavos = const Value.absent(),
    DateTime? actualizadoEn,
  }) => FilaOpcion(
    id: id ?? this.id,
    proyectoId: proyectoId ?? this.proyectoId,
    nombre: nombre ?? this.nombre,
    orden: orden ?? this.orden,
    plantilla: plantilla ?? this.plantilla,
    parametrosJson: parametrosJson ?? this.parametrosJson,
    datosTrabajoJson: datosTrabajoJson ?? this.datosTrabajoJson,
    ajustesJson: ajustesJson ?? this.ajustesJson,
    recetaClave: recetaClave ?? this.recetaClave,
    recetaVersion: recetaVersion ?? this.recetaVersion,
    presentacion: presentacion ?? this.presentacion,
    acabado: acabado ?? this.acabado,
    congelada: congelada ?? this.congelada,
    instantaneaJson: instantaneaJson.present
        ? instantaneaJson.value
        : this.instantaneaJson,
    totalCentavos: totalCentavos.present
        ? totalCentavos.value
        : this.totalCentavos,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
  );
  FilaOpcion copyWithCompanion(OpcionesCompanion data) {
    return FilaOpcion(
      id: data.id.present ? data.id.value : this.id,
      proyectoId: data.proyectoId.present
          ? data.proyectoId.value
          : this.proyectoId,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      orden: data.orden.present ? data.orden.value : this.orden,
      plantilla: data.plantilla.present ? data.plantilla.value : this.plantilla,
      parametrosJson: data.parametrosJson.present
          ? data.parametrosJson.value
          : this.parametrosJson,
      datosTrabajoJson: data.datosTrabajoJson.present
          ? data.datosTrabajoJson.value
          : this.datosTrabajoJson,
      ajustesJson: data.ajustesJson.present
          ? data.ajustesJson.value
          : this.ajustesJson,
      recetaClave: data.recetaClave.present
          ? data.recetaClave.value
          : this.recetaClave,
      recetaVersion: data.recetaVersion.present
          ? data.recetaVersion.value
          : this.recetaVersion,
      presentacion: data.presentacion.present
          ? data.presentacion.value
          : this.presentacion,
      acabado: data.acabado.present ? data.acabado.value : this.acabado,
      congelada: data.congelada.present ? data.congelada.value : this.congelada,
      instantaneaJson: data.instantaneaJson.present
          ? data.instantaneaJson.value
          : this.instantaneaJson,
      totalCentavos: data.totalCentavos.present
          ? data.totalCentavos.value
          : this.totalCentavos,
      actualizadoEn: data.actualizadoEn.present
          ? data.actualizadoEn.value
          : this.actualizadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FilaOpcion(')
          ..write('id: $id, ')
          ..write('proyectoId: $proyectoId, ')
          ..write('nombre: $nombre, ')
          ..write('orden: $orden, ')
          ..write('plantilla: $plantilla, ')
          ..write('parametrosJson: $parametrosJson, ')
          ..write('datosTrabajoJson: $datosTrabajoJson, ')
          ..write('ajustesJson: $ajustesJson, ')
          ..write('recetaClave: $recetaClave, ')
          ..write('recetaVersion: $recetaVersion, ')
          ..write('presentacion: $presentacion, ')
          ..write('acabado: $acabado, ')
          ..write('congelada: $congelada, ')
          ..write('instantaneaJson: $instantaneaJson, ')
          ..write('totalCentavos: $totalCentavos, ')
          ..write('actualizadoEn: $actualizadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    proyectoId,
    nombre,
    orden,
    plantilla,
    parametrosJson,
    datosTrabajoJson,
    ajustesJson,
    recetaClave,
    recetaVersion,
    presentacion,
    acabado,
    congelada,
    instantaneaJson,
    totalCentavos,
    actualizadoEn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FilaOpcion &&
          other.id == this.id &&
          other.proyectoId == this.proyectoId &&
          other.nombre == this.nombre &&
          other.orden == this.orden &&
          other.plantilla == this.plantilla &&
          other.parametrosJson == this.parametrosJson &&
          other.datosTrabajoJson == this.datosTrabajoJson &&
          other.ajustesJson == this.ajustesJson &&
          other.recetaClave == this.recetaClave &&
          other.recetaVersion == this.recetaVersion &&
          other.presentacion == this.presentacion &&
          other.acabado == this.acabado &&
          other.congelada == this.congelada &&
          other.instantaneaJson == this.instantaneaJson &&
          other.totalCentavos == this.totalCentavos &&
          other.actualizadoEn == this.actualizadoEn);
}

class OpcionesCompanion extends UpdateCompanion<FilaOpcion> {
  final Value<int> id;
  final Value<int> proyectoId;
  final Value<String> nombre;
  final Value<int> orden;
  final Value<String> plantilla;
  final Value<Map<String, Object?>> parametrosJson;
  final Value<Map<String, Object?>> datosTrabajoJson;
  final Value<Map<String, Object?>> ajustesJson;
  final Value<String> recetaClave;
  final Value<int> recetaVersion;
  final Value<String> presentacion;
  final Value<String> acabado;
  final Value<bool> congelada;
  final Value<Map<String, Object?>?> instantaneaJson;
  final Value<int?> totalCentavos;
  final Value<DateTime> actualizadoEn;
  const OpcionesCompanion({
    this.id = const Value.absent(),
    this.proyectoId = const Value.absent(),
    this.nombre = const Value.absent(),
    this.orden = const Value.absent(),
    this.plantilla = const Value.absent(),
    this.parametrosJson = const Value.absent(),
    this.datosTrabajoJson = const Value.absent(),
    this.ajustesJson = const Value.absent(),
    this.recetaClave = const Value.absent(),
    this.recetaVersion = const Value.absent(),
    this.presentacion = const Value.absent(),
    this.acabado = const Value.absent(),
    this.congelada = const Value.absent(),
    this.instantaneaJson = const Value.absent(),
    this.totalCentavos = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
  });
  OpcionesCompanion.insert({
    this.id = const Value.absent(),
    required int proyectoId,
    required String nombre,
    this.orden = const Value.absent(),
    required String plantilla,
    required Map<String, Object?> parametrosJson,
    required Map<String, Object?> datosTrabajoJson,
    required Map<String, Object?> ajustesJson,
    required String recetaClave,
    required int recetaVersion,
    this.presentacion = const Value.absent(),
    this.acabado = const Value.absent(),
    this.congelada = const Value.absent(),
    this.instantaneaJson = const Value.absent(),
    this.totalCentavos = const Value.absent(),
    required DateTime actualizadoEn,
  }) : proyectoId = Value(proyectoId),
       nombre = Value(nombre),
       plantilla = Value(plantilla),
       parametrosJson = Value(parametrosJson),
       datosTrabajoJson = Value(datosTrabajoJson),
       ajustesJson = Value(ajustesJson),
       recetaClave = Value(recetaClave),
       recetaVersion = Value(recetaVersion),
       actualizadoEn = Value(actualizadoEn);
  static Insertable<FilaOpcion> custom({
    Expression<int>? id,
    Expression<int>? proyectoId,
    Expression<String>? nombre,
    Expression<int>? orden,
    Expression<String>? plantilla,
    Expression<String>? parametrosJson,
    Expression<String>? datosTrabajoJson,
    Expression<String>? ajustesJson,
    Expression<String>? recetaClave,
    Expression<int>? recetaVersion,
    Expression<String>? presentacion,
    Expression<String>? acabado,
    Expression<bool>? congelada,
    Expression<String>? instantaneaJson,
    Expression<int>? totalCentavos,
    Expression<String>? actualizadoEn,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (proyectoId != null) 'proyecto_id': proyectoId,
      if (nombre != null) 'nombre': nombre,
      if (orden != null) 'orden': orden,
      if (plantilla != null) 'plantilla': plantilla,
      if (parametrosJson != null) 'parametros_json': parametrosJson,
      if (datosTrabajoJson != null) 'datos_trabajo_json': datosTrabajoJson,
      if (ajustesJson != null) 'ajustes_json': ajustesJson,
      if (recetaClave != null) 'receta_clave': recetaClave,
      if (recetaVersion != null) 'receta_version': recetaVersion,
      if (presentacion != null) 'presentacion': presentacion,
      if (acabado != null) 'acabado': acabado,
      if (congelada != null) 'congelada': congelada,
      if (instantaneaJson != null) 'instantanea_json': instantaneaJson,
      if (totalCentavos != null) 'total_centavos': totalCentavos,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
    });
  }

  OpcionesCompanion copyWith({
    Value<int>? id,
    Value<int>? proyectoId,
    Value<String>? nombre,
    Value<int>? orden,
    Value<String>? plantilla,
    Value<Map<String, Object?>>? parametrosJson,
    Value<Map<String, Object?>>? datosTrabajoJson,
    Value<Map<String, Object?>>? ajustesJson,
    Value<String>? recetaClave,
    Value<int>? recetaVersion,
    Value<String>? presentacion,
    Value<String>? acabado,
    Value<bool>? congelada,
    Value<Map<String, Object?>?>? instantaneaJson,
    Value<int?>? totalCentavos,
    Value<DateTime>? actualizadoEn,
  }) {
    return OpcionesCompanion(
      id: id ?? this.id,
      proyectoId: proyectoId ?? this.proyectoId,
      nombre: nombre ?? this.nombre,
      orden: orden ?? this.orden,
      plantilla: plantilla ?? this.plantilla,
      parametrosJson: parametrosJson ?? this.parametrosJson,
      datosTrabajoJson: datosTrabajoJson ?? this.datosTrabajoJson,
      ajustesJson: ajustesJson ?? this.ajustesJson,
      recetaClave: recetaClave ?? this.recetaClave,
      recetaVersion: recetaVersion ?? this.recetaVersion,
      presentacion: presentacion ?? this.presentacion,
      acabado: acabado ?? this.acabado,
      congelada: congelada ?? this.congelada,
      instantaneaJson: instantaneaJson ?? this.instantaneaJson,
      totalCentavos: totalCentavos ?? this.totalCentavos,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (proyectoId.present) {
      map['proyecto_id'] = Variable<int>(proyectoId.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (orden.present) {
      map['orden'] = Variable<int>(orden.value);
    }
    if (plantilla.present) {
      map['plantilla'] = Variable<String>(plantilla.value);
    }
    if (parametrosJson.present) {
      map['parametros_json'] = Variable<String>(
        $OpcionesTable.$converterparametrosJson.toSql(parametrosJson.value),
      );
    }
    if (datosTrabajoJson.present) {
      map['datos_trabajo_json'] = Variable<String>(
        $OpcionesTable.$converterdatosTrabajoJson.toSql(datosTrabajoJson.value),
      );
    }
    if (ajustesJson.present) {
      map['ajustes_json'] = Variable<String>(
        $OpcionesTable.$converterajustesJson.toSql(ajustesJson.value),
      );
    }
    if (recetaClave.present) {
      map['receta_clave'] = Variable<String>(recetaClave.value);
    }
    if (recetaVersion.present) {
      map['receta_version'] = Variable<int>(recetaVersion.value);
    }
    if (presentacion.present) {
      map['presentacion'] = Variable<String>(presentacion.value);
    }
    if (acabado.present) {
      map['acabado'] = Variable<String>(acabado.value);
    }
    if (congelada.present) {
      map['congelada'] = Variable<bool>(congelada.value);
    }
    if (instantaneaJson.present) {
      map['instantanea_json'] = Variable<String>(
        $OpcionesTable.$converterinstantaneaJsonn.toSql(instantaneaJson.value),
      );
    }
    if (totalCentavos.present) {
      map['total_centavos'] = Variable<int>(totalCentavos.value);
    }
    if (actualizadoEn.present) {
      map['actualizado_en'] = Variable<String>(
        $OpcionesTable.$converteractualizadoEn.toSql(actualizadoEn.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OpcionesCompanion(')
          ..write('id: $id, ')
          ..write('proyectoId: $proyectoId, ')
          ..write('nombre: $nombre, ')
          ..write('orden: $orden, ')
          ..write('plantilla: $plantilla, ')
          ..write('parametrosJson: $parametrosJson, ')
          ..write('datosTrabajoJson: $datosTrabajoJson, ')
          ..write('ajustesJson: $ajustesJson, ')
          ..write('recetaClave: $recetaClave, ')
          ..write('recetaVersion: $recetaVersion, ')
          ..write('presentacion: $presentacion, ')
          ..write('acabado: $acabado, ')
          ..write('congelada: $congelada, ')
          ..write('instantaneaJson: $instantaneaJson, ')
          ..write('totalCentavos: $totalCentavos, ')
          ..write('actualizadoEn: $actualizadoEn')
          ..write(')'))
        .toString();
  }
}

class $ProyectosTable extends Proyectos
    with TableInfo<$ProyectosTable, FilaProyecto> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProyectosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _folioMeta = const VerificationMeta('folio');
  @override
  late final GeneratedColumn<String> folio = GeneratedColumn<String>(
    'folio',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _tituloMeta = const VerificationMeta('titulo');
  @override
  late final GeneratedColumn<String> titulo = GeneratedColumn<String>(
    'titulo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tipoRegistroMeta = const VerificationMeta(
    'tipoRegistro',
  );
  @override
  late final GeneratedColumn<String> tipoRegistro = GeneratedColumn<String>(
    'tipo_registro',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _clienteIdMeta = const VerificationMeta(
    'clienteId',
  );
  @override
  late final GeneratedColumn<int> clienteId = GeneratedColumn<int>(
    'cliente_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES clientes (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _estadoMeta = const VerificationMeta('estado');
  @override
  late final GeneratedColumn<String> estado = GeneratedColumn<String>(
    'estado',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _direccionObraMeta = const VerificationMeta(
    'direccionObra',
  );
  @override
  late final GeneratedColumn<String> direccionObra = GeneratedColumn<String>(
    'direccion_obra',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notasMeta = const VerificationMeta('notas');
  @override
  late final GeneratedColumn<String> notas = GeneratedColumn<String>(
    'notas',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _opcionElegidaIdMeta = const VerificationMeta(
    'opcionElegidaId',
  );
  @override
  late final GeneratedColumn<int> opcionElegidaId = GeneratedColumn<int>(
    'opcion_elegida_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES opciones (id) ON DELETE SET NULL',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> creadoEn =
      GeneratedColumn<String>(
        'creado_en',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($ProyectosTable.$convertercreadoEn);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> actualizadoEn =
      GeneratedColumn<String>(
        'actualizado_en',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($ProyectosTable.$converteractualizadoEn);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> enviadoEn =
      GeneratedColumn<String>(
        'enviado_en',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($ProyectosTable.$converterenviadoEnn);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> aprobadoEn =
      GeneratedColumn<String>(
        'aprobado_en',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($ProyectosTable.$converteraprobadoEnn);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> terminadoEn =
      GeneratedColumn<String>(
        'terminado_en',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($ProyectosTable.$converterterminadoEnn);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    folio,
    titulo,
    tipoRegistro,
    clienteId,
    estado,
    direccionObra,
    notas,
    opcionElegidaId,
    creadoEn,
    actualizadoEn,
    enviadoEn,
    aprobadoEn,
    terminadoEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'proyectos';
  @override
  VerificationContext validateIntegrity(
    Insertable<FilaProyecto> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('folio')) {
      context.handle(
        _folioMeta,
        folio.isAcceptableOrUnknown(data['folio']!, _folioMeta),
      );
    } else if (isInserting) {
      context.missing(_folioMeta);
    }
    if (data.containsKey('titulo')) {
      context.handle(
        _tituloMeta,
        titulo.isAcceptableOrUnknown(data['titulo']!, _tituloMeta),
      );
    } else if (isInserting) {
      context.missing(_tituloMeta);
    }
    if (data.containsKey('tipo_registro')) {
      context.handle(
        _tipoRegistroMeta,
        tipoRegistro.isAcceptableOrUnknown(
          data['tipo_registro']!,
          _tipoRegistroMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_tipoRegistroMeta);
    }
    if (data.containsKey('cliente_id')) {
      context.handle(
        _clienteIdMeta,
        clienteId.isAcceptableOrUnknown(data['cliente_id']!, _clienteIdMeta),
      );
    }
    if (data.containsKey('estado')) {
      context.handle(
        _estadoMeta,
        estado.isAcceptableOrUnknown(data['estado']!, _estadoMeta),
      );
    }
    if (data.containsKey('direccion_obra')) {
      context.handle(
        _direccionObraMeta,
        direccionObra.isAcceptableOrUnknown(
          data['direccion_obra']!,
          _direccionObraMeta,
        ),
      );
    }
    if (data.containsKey('notas')) {
      context.handle(
        _notasMeta,
        notas.isAcceptableOrUnknown(data['notas']!, _notasMeta),
      );
    }
    if (data.containsKey('opcion_elegida_id')) {
      context.handle(
        _opcionElegidaIdMeta,
        opcionElegidaId.isAcceptableOrUnknown(
          data['opcion_elegida_id']!,
          _opcionElegidaIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FilaProyecto map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FilaProyecto(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      folio: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}folio'],
      )!,
      titulo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}titulo'],
      )!,
      tipoRegistro: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipo_registro'],
      )!,
      clienteId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cliente_id'],
      ),
      estado: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}estado'],
      ),
      direccionObra: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}direccion_obra'],
      ),
      notas: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notas'],
      ),
      opcionElegidaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}opcion_elegida_id'],
      ),
      creadoEn: $ProyectosTable.$convertercreadoEn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}creado_en'],
        )!,
      ),
      actualizadoEn: $ProyectosTable.$converteractualizadoEn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}actualizado_en'],
        )!,
      ),
      enviadoEn: $ProyectosTable.$converterenviadoEnn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}enviado_en'],
        ),
      ),
      aprobadoEn: $ProyectosTable.$converteraprobadoEnn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}aprobado_en'],
        ),
      ),
      terminadoEn: $ProyectosTable.$converterterminadoEnn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}terminado_en'],
        ),
      ),
    );
  }

  @override
  $ProyectosTable createAlias(String alias) {
    return $ProyectosTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $convertercreadoEn = const FechaUtc();
  static TypeConverter<DateTime, String> $converteractualizadoEn =
      const FechaUtc();
  static TypeConverter<DateTime, String> $converterenviadoEn = const FechaUtc();
  static TypeConverter<DateTime?, String?> $converterenviadoEnn =
      NullAwareTypeConverter.wrap($converterenviadoEn);
  static TypeConverter<DateTime, String> $converteraprobadoEn =
      const FechaUtc();
  static TypeConverter<DateTime?, String?> $converteraprobadoEnn =
      NullAwareTypeConverter.wrap($converteraprobadoEn);
  static TypeConverter<DateTime, String> $converterterminadoEn =
      const FechaUtc();
  static TypeConverter<DateTime?, String?> $converterterminadoEnn =
      NullAwareTypeConverter.wrap($converterterminadoEn);
}

class FilaProyecto extends DataClass implements Insertable<FilaProyecto> {
  final int id;
  final String folio;
  final String titulo;

  /// `trabajo` (real) o `modelo` (simulación o ejemplo reutilizable).
  final String tipoRegistro;
  final int? clienteId;

  /// Un `trabajo` siempre tiene estado y un `modelo` nunca.
  final String? estado;
  final String? direccionObra;
  final String? notas;
  final int? opcionElegidaId;
  final DateTime creadoEn;
  final DateTime actualizadoEn;
  final DateTime? enviadoEn;
  final DateTime? aprobadoEn;
  final DateTime? terminadoEn;
  const FilaProyecto({
    required this.id,
    required this.folio,
    required this.titulo,
    required this.tipoRegistro,
    this.clienteId,
    this.estado,
    this.direccionObra,
    this.notas,
    this.opcionElegidaId,
    required this.creadoEn,
    required this.actualizadoEn,
    this.enviadoEn,
    this.aprobadoEn,
    this.terminadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['folio'] = Variable<String>(folio);
    map['titulo'] = Variable<String>(titulo);
    map['tipo_registro'] = Variable<String>(tipoRegistro);
    if (!nullToAbsent || clienteId != null) {
      map['cliente_id'] = Variable<int>(clienteId);
    }
    if (!nullToAbsent || estado != null) {
      map['estado'] = Variable<String>(estado);
    }
    if (!nullToAbsent || direccionObra != null) {
      map['direccion_obra'] = Variable<String>(direccionObra);
    }
    if (!nullToAbsent || notas != null) {
      map['notas'] = Variable<String>(notas);
    }
    if (!nullToAbsent || opcionElegidaId != null) {
      map['opcion_elegida_id'] = Variable<int>(opcionElegidaId);
    }
    {
      map['creado_en'] = Variable<String>(
        $ProyectosTable.$convertercreadoEn.toSql(creadoEn),
      );
    }
    {
      map['actualizado_en'] = Variable<String>(
        $ProyectosTable.$converteractualizadoEn.toSql(actualizadoEn),
      );
    }
    if (!nullToAbsent || enviadoEn != null) {
      map['enviado_en'] = Variable<String>(
        $ProyectosTable.$converterenviadoEnn.toSql(enviadoEn),
      );
    }
    if (!nullToAbsent || aprobadoEn != null) {
      map['aprobado_en'] = Variable<String>(
        $ProyectosTable.$converteraprobadoEnn.toSql(aprobadoEn),
      );
    }
    if (!nullToAbsent || terminadoEn != null) {
      map['terminado_en'] = Variable<String>(
        $ProyectosTable.$converterterminadoEnn.toSql(terminadoEn),
      );
    }
    return map;
  }

  ProyectosCompanion toCompanion(bool nullToAbsent) {
    return ProyectosCompanion(
      id: Value(id),
      folio: Value(folio),
      titulo: Value(titulo),
      tipoRegistro: Value(tipoRegistro),
      clienteId: clienteId == null && nullToAbsent
          ? const Value.absent()
          : Value(clienteId),
      estado: estado == null && nullToAbsent
          ? const Value.absent()
          : Value(estado),
      direccionObra: direccionObra == null && nullToAbsent
          ? const Value.absent()
          : Value(direccionObra),
      notas: notas == null && nullToAbsent
          ? const Value.absent()
          : Value(notas),
      opcionElegidaId: opcionElegidaId == null && nullToAbsent
          ? const Value.absent()
          : Value(opcionElegidaId),
      creadoEn: Value(creadoEn),
      actualizadoEn: Value(actualizadoEn),
      enviadoEn: enviadoEn == null && nullToAbsent
          ? const Value.absent()
          : Value(enviadoEn),
      aprobadoEn: aprobadoEn == null && nullToAbsent
          ? const Value.absent()
          : Value(aprobadoEn),
      terminadoEn: terminadoEn == null && nullToAbsent
          ? const Value.absent()
          : Value(terminadoEn),
    );
  }

  factory FilaProyecto.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FilaProyecto(
      id: serializer.fromJson<int>(json['id']),
      folio: serializer.fromJson<String>(json['folio']),
      titulo: serializer.fromJson<String>(json['titulo']),
      tipoRegistro: serializer.fromJson<String>(json['tipoRegistro']),
      clienteId: serializer.fromJson<int?>(json['clienteId']),
      estado: serializer.fromJson<String?>(json['estado']),
      direccionObra: serializer.fromJson<String?>(json['direccionObra']),
      notas: serializer.fromJson<String?>(json['notas']),
      opcionElegidaId: serializer.fromJson<int?>(json['opcionElegidaId']),
      creadoEn: serializer.fromJson<DateTime>(json['creadoEn']),
      actualizadoEn: serializer.fromJson<DateTime>(json['actualizadoEn']),
      enviadoEn: serializer.fromJson<DateTime?>(json['enviadoEn']),
      aprobadoEn: serializer.fromJson<DateTime?>(json['aprobadoEn']),
      terminadoEn: serializer.fromJson<DateTime?>(json['terminadoEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'folio': serializer.toJson<String>(folio),
      'titulo': serializer.toJson<String>(titulo),
      'tipoRegistro': serializer.toJson<String>(tipoRegistro),
      'clienteId': serializer.toJson<int?>(clienteId),
      'estado': serializer.toJson<String?>(estado),
      'direccionObra': serializer.toJson<String?>(direccionObra),
      'notas': serializer.toJson<String?>(notas),
      'opcionElegidaId': serializer.toJson<int?>(opcionElegidaId),
      'creadoEn': serializer.toJson<DateTime>(creadoEn),
      'actualizadoEn': serializer.toJson<DateTime>(actualizadoEn),
      'enviadoEn': serializer.toJson<DateTime?>(enviadoEn),
      'aprobadoEn': serializer.toJson<DateTime?>(aprobadoEn),
      'terminadoEn': serializer.toJson<DateTime?>(terminadoEn),
    };
  }

  FilaProyecto copyWith({
    int? id,
    String? folio,
    String? titulo,
    String? tipoRegistro,
    Value<int?> clienteId = const Value.absent(),
    Value<String?> estado = const Value.absent(),
    Value<String?> direccionObra = const Value.absent(),
    Value<String?> notas = const Value.absent(),
    Value<int?> opcionElegidaId = const Value.absent(),
    DateTime? creadoEn,
    DateTime? actualizadoEn,
    Value<DateTime?> enviadoEn = const Value.absent(),
    Value<DateTime?> aprobadoEn = const Value.absent(),
    Value<DateTime?> terminadoEn = const Value.absent(),
  }) => FilaProyecto(
    id: id ?? this.id,
    folio: folio ?? this.folio,
    titulo: titulo ?? this.titulo,
    tipoRegistro: tipoRegistro ?? this.tipoRegistro,
    clienteId: clienteId.present ? clienteId.value : this.clienteId,
    estado: estado.present ? estado.value : this.estado,
    direccionObra: direccionObra.present
        ? direccionObra.value
        : this.direccionObra,
    notas: notas.present ? notas.value : this.notas,
    opcionElegidaId: opcionElegidaId.present
        ? opcionElegidaId.value
        : this.opcionElegidaId,
    creadoEn: creadoEn ?? this.creadoEn,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
    enviadoEn: enviadoEn.present ? enviadoEn.value : this.enviadoEn,
    aprobadoEn: aprobadoEn.present ? aprobadoEn.value : this.aprobadoEn,
    terminadoEn: terminadoEn.present ? terminadoEn.value : this.terminadoEn,
  );
  FilaProyecto copyWithCompanion(ProyectosCompanion data) {
    return FilaProyecto(
      id: data.id.present ? data.id.value : this.id,
      folio: data.folio.present ? data.folio.value : this.folio,
      titulo: data.titulo.present ? data.titulo.value : this.titulo,
      tipoRegistro: data.tipoRegistro.present
          ? data.tipoRegistro.value
          : this.tipoRegistro,
      clienteId: data.clienteId.present ? data.clienteId.value : this.clienteId,
      estado: data.estado.present ? data.estado.value : this.estado,
      direccionObra: data.direccionObra.present
          ? data.direccionObra.value
          : this.direccionObra,
      notas: data.notas.present ? data.notas.value : this.notas,
      opcionElegidaId: data.opcionElegidaId.present
          ? data.opcionElegidaId.value
          : this.opcionElegidaId,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      actualizadoEn: data.actualizadoEn.present
          ? data.actualizadoEn.value
          : this.actualizadoEn,
      enviadoEn: data.enviadoEn.present ? data.enviadoEn.value : this.enviadoEn,
      aprobadoEn: data.aprobadoEn.present
          ? data.aprobadoEn.value
          : this.aprobadoEn,
      terminadoEn: data.terminadoEn.present
          ? data.terminadoEn.value
          : this.terminadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FilaProyecto(')
          ..write('id: $id, ')
          ..write('folio: $folio, ')
          ..write('titulo: $titulo, ')
          ..write('tipoRegistro: $tipoRegistro, ')
          ..write('clienteId: $clienteId, ')
          ..write('estado: $estado, ')
          ..write('direccionObra: $direccionObra, ')
          ..write('notas: $notas, ')
          ..write('opcionElegidaId: $opcionElegidaId, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('enviadoEn: $enviadoEn, ')
          ..write('aprobadoEn: $aprobadoEn, ')
          ..write('terminadoEn: $terminadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    folio,
    titulo,
    tipoRegistro,
    clienteId,
    estado,
    direccionObra,
    notas,
    opcionElegidaId,
    creadoEn,
    actualizadoEn,
    enviadoEn,
    aprobadoEn,
    terminadoEn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FilaProyecto &&
          other.id == this.id &&
          other.folio == this.folio &&
          other.titulo == this.titulo &&
          other.tipoRegistro == this.tipoRegistro &&
          other.clienteId == this.clienteId &&
          other.estado == this.estado &&
          other.direccionObra == this.direccionObra &&
          other.notas == this.notas &&
          other.opcionElegidaId == this.opcionElegidaId &&
          other.creadoEn == this.creadoEn &&
          other.actualizadoEn == this.actualizadoEn &&
          other.enviadoEn == this.enviadoEn &&
          other.aprobadoEn == this.aprobadoEn &&
          other.terminadoEn == this.terminadoEn);
}

class ProyectosCompanion extends UpdateCompanion<FilaProyecto> {
  final Value<int> id;
  final Value<String> folio;
  final Value<String> titulo;
  final Value<String> tipoRegistro;
  final Value<int?> clienteId;
  final Value<String?> estado;
  final Value<String?> direccionObra;
  final Value<String?> notas;
  final Value<int?> opcionElegidaId;
  final Value<DateTime> creadoEn;
  final Value<DateTime> actualizadoEn;
  final Value<DateTime?> enviadoEn;
  final Value<DateTime?> aprobadoEn;
  final Value<DateTime?> terminadoEn;
  const ProyectosCompanion({
    this.id = const Value.absent(),
    this.folio = const Value.absent(),
    this.titulo = const Value.absent(),
    this.tipoRegistro = const Value.absent(),
    this.clienteId = const Value.absent(),
    this.estado = const Value.absent(),
    this.direccionObra = const Value.absent(),
    this.notas = const Value.absent(),
    this.opcionElegidaId = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.enviadoEn = const Value.absent(),
    this.aprobadoEn = const Value.absent(),
    this.terminadoEn = const Value.absent(),
  });
  ProyectosCompanion.insert({
    this.id = const Value.absent(),
    required String folio,
    required String titulo,
    required String tipoRegistro,
    this.clienteId = const Value.absent(),
    this.estado = const Value.absent(),
    this.direccionObra = const Value.absent(),
    this.notas = const Value.absent(),
    this.opcionElegidaId = const Value.absent(),
    required DateTime creadoEn,
    required DateTime actualizadoEn,
    this.enviadoEn = const Value.absent(),
    this.aprobadoEn = const Value.absent(),
    this.terminadoEn = const Value.absent(),
  }) : folio = Value(folio),
       titulo = Value(titulo),
       tipoRegistro = Value(tipoRegistro),
       creadoEn = Value(creadoEn),
       actualizadoEn = Value(actualizadoEn);
  static Insertable<FilaProyecto> custom({
    Expression<int>? id,
    Expression<String>? folio,
    Expression<String>? titulo,
    Expression<String>? tipoRegistro,
    Expression<int>? clienteId,
    Expression<String>? estado,
    Expression<String>? direccionObra,
    Expression<String>? notas,
    Expression<int>? opcionElegidaId,
    Expression<String>? creadoEn,
    Expression<String>? actualizadoEn,
    Expression<String>? enviadoEn,
    Expression<String>? aprobadoEn,
    Expression<String>? terminadoEn,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (folio != null) 'folio': folio,
      if (titulo != null) 'titulo': titulo,
      if (tipoRegistro != null) 'tipo_registro': tipoRegistro,
      if (clienteId != null) 'cliente_id': clienteId,
      if (estado != null) 'estado': estado,
      if (direccionObra != null) 'direccion_obra': direccionObra,
      if (notas != null) 'notas': notas,
      if (opcionElegidaId != null) 'opcion_elegida_id': opcionElegidaId,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
      if (enviadoEn != null) 'enviado_en': enviadoEn,
      if (aprobadoEn != null) 'aprobado_en': aprobadoEn,
      if (terminadoEn != null) 'terminado_en': terminadoEn,
    });
  }

  ProyectosCompanion copyWith({
    Value<int>? id,
    Value<String>? folio,
    Value<String>? titulo,
    Value<String>? tipoRegistro,
    Value<int?>? clienteId,
    Value<String?>? estado,
    Value<String?>? direccionObra,
    Value<String?>? notas,
    Value<int?>? opcionElegidaId,
    Value<DateTime>? creadoEn,
    Value<DateTime>? actualizadoEn,
    Value<DateTime?>? enviadoEn,
    Value<DateTime?>? aprobadoEn,
    Value<DateTime?>? terminadoEn,
  }) {
    return ProyectosCompanion(
      id: id ?? this.id,
      folio: folio ?? this.folio,
      titulo: titulo ?? this.titulo,
      tipoRegistro: tipoRegistro ?? this.tipoRegistro,
      clienteId: clienteId ?? this.clienteId,
      estado: estado ?? this.estado,
      direccionObra: direccionObra ?? this.direccionObra,
      notas: notas ?? this.notas,
      opcionElegidaId: opcionElegidaId ?? this.opcionElegidaId,
      creadoEn: creadoEn ?? this.creadoEn,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
      enviadoEn: enviadoEn ?? this.enviadoEn,
      aprobadoEn: aprobadoEn ?? this.aprobadoEn,
      terminadoEn: terminadoEn ?? this.terminadoEn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (folio.present) {
      map['folio'] = Variable<String>(folio.value);
    }
    if (titulo.present) {
      map['titulo'] = Variable<String>(titulo.value);
    }
    if (tipoRegistro.present) {
      map['tipo_registro'] = Variable<String>(tipoRegistro.value);
    }
    if (clienteId.present) {
      map['cliente_id'] = Variable<int>(clienteId.value);
    }
    if (estado.present) {
      map['estado'] = Variable<String>(estado.value);
    }
    if (direccionObra.present) {
      map['direccion_obra'] = Variable<String>(direccionObra.value);
    }
    if (notas.present) {
      map['notas'] = Variable<String>(notas.value);
    }
    if (opcionElegidaId.present) {
      map['opcion_elegida_id'] = Variable<int>(opcionElegidaId.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<String>(
        $ProyectosTable.$convertercreadoEn.toSql(creadoEn.value),
      );
    }
    if (actualizadoEn.present) {
      map['actualizado_en'] = Variable<String>(
        $ProyectosTable.$converteractualizadoEn.toSql(actualizadoEn.value),
      );
    }
    if (enviadoEn.present) {
      map['enviado_en'] = Variable<String>(
        $ProyectosTable.$converterenviadoEnn.toSql(enviadoEn.value),
      );
    }
    if (aprobadoEn.present) {
      map['aprobado_en'] = Variable<String>(
        $ProyectosTable.$converteraprobadoEnn.toSql(aprobadoEn.value),
      );
    }
    if (terminadoEn.present) {
      map['terminado_en'] = Variable<String>(
        $ProyectosTable.$converterterminadoEnn.toSql(terminadoEn.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProyectosCompanion(')
          ..write('id: $id, ')
          ..write('folio: $folio, ')
          ..write('titulo: $titulo, ')
          ..write('tipoRegistro: $tipoRegistro, ')
          ..write('clienteId: $clienteId, ')
          ..write('estado: $estado, ')
          ..write('direccionObra: $direccionObra, ')
          ..write('notas: $notas, ')
          ..write('opcionElegidaId: $opcionElegidaId, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('enviadoEn: $enviadoEn, ')
          ..write('aprobadoEn: $aprobadoEn, ')
          ..write('terminadoEn: $terminadoEn')
          ..write(')'))
        .toString();
  }
}

class $FotosTable extends Fotos with TableInfo<$FotosTable, FilaFoto> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FotosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _proyectoIdMeta = const VerificationMeta(
    'proyectoId',
  );
  @override
  late final GeneratedColumn<int> proyectoId = GeneratedColumn<int>(
    'proyecto_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES proyectos (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _opcionIdMeta = const VerificationMeta(
    'opcionId',
  );
  @override
  late final GeneratedColumn<int> opcionId = GeneratedColumn<int>(
    'opcion_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES opciones (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _tipoMeta = const VerificationMeta('tipo');
  @override
  late final GeneratedColumn<String> tipo = GeneratedColumn<String>(
    'tipo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rutaMeta = const VerificationMeta('ruta');
  @override
  late final GeneratedColumn<String> ruta = GeneratedColumn<String>(
    'ruta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, Object?>?, String>
  datosJson = GeneratedColumn<String>(
    'datos_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<Map<String, Object?>?>($FotosTable.$converterdatosJsonn);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> creadaEn =
      GeneratedColumn<String>(
        'creada_en',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($FotosTable.$convertercreadaEn);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    proyectoId,
    opcionId,
    tipo,
    ruta,
    datosJson,
    creadaEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fotos';
  @override
  VerificationContext validateIntegrity(
    Insertable<FilaFoto> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('proyecto_id')) {
      context.handle(
        _proyectoIdMeta,
        proyectoId.isAcceptableOrUnknown(data['proyecto_id']!, _proyectoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_proyectoIdMeta);
    }
    if (data.containsKey('opcion_id')) {
      context.handle(
        _opcionIdMeta,
        opcionId.isAcceptableOrUnknown(data['opcion_id']!, _opcionIdMeta),
      );
    }
    if (data.containsKey('tipo')) {
      context.handle(
        _tipoMeta,
        tipo.isAcceptableOrUnknown(data['tipo']!, _tipoMeta),
      );
    } else if (isInserting) {
      context.missing(_tipoMeta);
    }
    if (data.containsKey('ruta')) {
      context.handle(
        _rutaMeta,
        ruta.isAcceptableOrUnknown(data['ruta']!, _rutaMeta),
      );
    } else if (isInserting) {
      context.missing(_rutaMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FilaFoto map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FilaFoto(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      proyectoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}proyecto_id'],
      )!,
      opcionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}opcion_id'],
      ),
      tipo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipo'],
      )!,
      ruta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ruta'],
      )!,
      datosJson: $FotosTable.$converterdatosJsonn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}datos_json'],
        ),
      ),
      creadaEn: $FotosTable.$convertercreadaEn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}creada_en'],
        )!,
      ),
    );
  }

  @override
  $FotosTable createAlias(String alias) {
    return $FotosTable(attachedDatabase, alias);
  }

  static TypeConverter<Map<String, Object?>, String> $converterdatosJson =
      const DocumentoJson();
  static TypeConverter<Map<String, Object?>?, String?> $converterdatosJsonn =
      NullAwareTypeConverter.wrap($converterdatosJson);
  static TypeConverter<DateTime, String> $convertercreadaEn = const FechaUtc();
}

class FilaFoto extends DataClass implements Insertable<FilaFoto> {
  final int id;
  final int proyectoId;
  final int? opcionId;
  final String tipo;

  /// Relativa a la carpeta de la app.
  final String ruta;
  final Map<String, Object?>? datosJson;
  final DateTime creadaEn;
  const FilaFoto({
    required this.id,
    required this.proyectoId,
    this.opcionId,
    required this.tipo,
    required this.ruta,
    this.datosJson,
    required this.creadaEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['proyecto_id'] = Variable<int>(proyectoId);
    if (!nullToAbsent || opcionId != null) {
      map['opcion_id'] = Variable<int>(opcionId);
    }
    map['tipo'] = Variable<String>(tipo);
    map['ruta'] = Variable<String>(ruta);
    if (!nullToAbsent || datosJson != null) {
      map['datos_json'] = Variable<String>(
        $FotosTable.$converterdatosJsonn.toSql(datosJson),
      );
    }
    {
      map['creada_en'] = Variable<String>(
        $FotosTable.$convertercreadaEn.toSql(creadaEn),
      );
    }
    return map;
  }

  FotosCompanion toCompanion(bool nullToAbsent) {
    return FotosCompanion(
      id: Value(id),
      proyectoId: Value(proyectoId),
      opcionId: opcionId == null && nullToAbsent
          ? const Value.absent()
          : Value(opcionId),
      tipo: Value(tipo),
      ruta: Value(ruta),
      datosJson: datosJson == null && nullToAbsent
          ? const Value.absent()
          : Value(datosJson),
      creadaEn: Value(creadaEn),
    );
  }

  factory FilaFoto.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FilaFoto(
      id: serializer.fromJson<int>(json['id']),
      proyectoId: serializer.fromJson<int>(json['proyectoId']),
      opcionId: serializer.fromJson<int?>(json['opcionId']),
      tipo: serializer.fromJson<String>(json['tipo']),
      ruta: serializer.fromJson<String>(json['ruta']),
      datosJson: serializer.fromJson<Map<String, Object?>?>(json['datosJson']),
      creadaEn: serializer.fromJson<DateTime>(json['creadaEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'proyectoId': serializer.toJson<int>(proyectoId),
      'opcionId': serializer.toJson<int?>(opcionId),
      'tipo': serializer.toJson<String>(tipo),
      'ruta': serializer.toJson<String>(ruta),
      'datosJson': serializer.toJson<Map<String, Object?>?>(datosJson),
      'creadaEn': serializer.toJson<DateTime>(creadaEn),
    };
  }

  FilaFoto copyWith({
    int? id,
    int? proyectoId,
    Value<int?> opcionId = const Value.absent(),
    String? tipo,
    String? ruta,
    Value<Map<String, Object?>?> datosJson = const Value.absent(),
    DateTime? creadaEn,
  }) => FilaFoto(
    id: id ?? this.id,
    proyectoId: proyectoId ?? this.proyectoId,
    opcionId: opcionId.present ? opcionId.value : this.opcionId,
    tipo: tipo ?? this.tipo,
    ruta: ruta ?? this.ruta,
    datosJson: datosJson.present ? datosJson.value : this.datosJson,
    creadaEn: creadaEn ?? this.creadaEn,
  );
  FilaFoto copyWithCompanion(FotosCompanion data) {
    return FilaFoto(
      id: data.id.present ? data.id.value : this.id,
      proyectoId: data.proyectoId.present
          ? data.proyectoId.value
          : this.proyectoId,
      opcionId: data.opcionId.present ? data.opcionId.value : this.opcionId,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      ruta: data.ruta.present ? data.ruta.value : this.ruta,
      datosJson: data.datosJson.present ? data.datosJson.value : this.datosJson,
      creadaEn: data.creadaEn.present ? data.creadaEn.value : this.creadaEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FilaFoto(')
          ..write('id: $id, ')
          ..write('proyectoId: $proyectoId, ')
          ..write('opcionId: $opcionId, ')
          ..write('tipo: $tipo, ')
          ..write('ruta: $ruta, ')
          ..write('datosJson: $datosJson, ')
          ..write('creadaEn: $creadaEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, proyectoId, opcionId, tipo, ruta, datosJson, creadaEn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FilaFoto &&
          other.id == this.id &&
          other.proyectoId == this.proyectoId &&
          other.opcionId == this.opcionId &&
          other.tipo == this.tipo &&
          other.ruta == this.ruta &&
          other.datosJson == this.datosJson &&
          other.creadaEn == this.creadaEn);
}

class FotosCompanion extends UpdateCompanion<FilaFoto> {
  final Value<int> id;
  final Value<int> proyectoId;
  final Value<int?> opcionId;
  final Value<String> tipo;
  final Value<String> ruta;
  final Value<Map<String, Object?>?> datosJson;
  final Value<DateTime> creadaEn;
  const FotosCompanion({
    this.id = const Value.absent(),
    this.proyectoId = const Value.absent(),
    this.opcionId = const Value.absent(),
    this.tipo = const Value.absent(),
    this.ruta = const Value.absent(),
    this.datosJson = const Value.absent(),
    this.creadaEn = const Value.absent(),
  });
  FotosCompanion.insert({
    this.id = const Value.absent(),
    required int proyectoId,
    this.opcionId = const Value.absent(),
    required String tipo,
    required String ruta,
    this.datosJson = const Value.absent(),
    required DateTime creadaEn,
  }) : proyectoId = Value(proyectoId),
       tipo = Value(tipo),
       ruta = Value(ruta),
       creadaEn = Value(creadaEn);
  static Insertable<FilaFoto> custom({
    Expression<int>? id,
    Expression<int>? proyectoId,
    Expression<int>? opcionId,
    Expression<String>? tipo,
    Expression<String>? ruta,
    Expression<String>? datosJson,
    Expression<String>? creadaEn,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (proyectoId != null) 'proyecto_id': proyectoId,
      if (opcionId != null) 'opcion_id': opcionId,
      if (tipo != null) 'tipo': tipo,
      if (ruta != null) 'ruta': ruta,
      if (datosJson != null) 'datos_json': datosJson,
      if (creadaEn != null) 'creada_en': creadaEn,
    });
  }

  FotosCompanion copyWith({
    Value<int>? id,
    Value<int>? proyectoId,
    Value<int?>? opcionId,
    Value<String>? tipo,
    Value<String>? ruta,
    Value<Map<String, Object?>?>? datosJson,
    Value<DateTime>? creadaEn,
  }) {
    return FotosCompanion(
      id: id ?? this.id,
      proyectoId: proyectoId ?? this.proyectoId,
      opcionId: opcionId ?? this.opcionId,
      tipo: tipo ?? this.tipo,
      ruta: ruta ?? this.ruta,
      datosJson: datosJson ?? this.datosJson,
      creadaEn: creadaEn ?? this.creadaEn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (proyectoId.present) {
      map['proyecto_id'] = Variable<int>(proyectoId.value);
    }
    if (opcionId.present) {
      map['opcion_id'] = Variable<int>(opcionId.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(tipo.value);
    }
    if (ruta.present) {
      map['ruta'] = Variable<String>(ruta.value);
    }
    if (datosJson.present) {
      map['datos_json'] = Variable<String>(
        $FotosTable.$converterdatosJsonn.toSql(datosJson.value),
      );
    }
    if (creadaEn.present) {
      map['creada_en'] = Variable<String>(
        $FotosTable.$convertercreadaEn.toSql(creadaEn.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FotosCompanion(')
          ..write('id: $id, ')
          ..write('proyectoId: $proyectoId, ')
          ..write('opcionId: $opcionId, ')
          ..write('tipo: $tipo, ')
          ..write('ruta: $ruta, ')
          ..write('datosJson: $datosJson, ')
          ..write('creadaEn: $creadaEn')
          ..write(')'))
        .toString();
  }
}

class $RegistrosHorasTable extends RegistrosHoras
    with TableInfo<$RegistrosHorasTable, FilaRegistroHoras> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RegistrosHorasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _proyectoIdMeta = const VerificationMeta(
    'proyectoId',
  );
  @override
  late final GeneratedColumn<int> proyectoId = GeneratedColumn<int>(
    'proyecto_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES proyectos (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> fecha =
      GeneratedColumn<String>(
        'fecha',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($RegistrosHorasTable.$converterfecha);
  static const VerificationMeta _horasMeta = const VerificationMeta('horas');
  @override
  late final GeneratedColumn<double> horas = GeneratedColumn<double>(
    'horas',
    aliasedName,
    false,
    check: () => ComparableExpr(horas).isBiggerThanValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _personasMeta = const VerificationMeta(
    'personas',
  );
  @override
  late final GeneratedColumn<int> personas = GeneratedColumn<int>(
    'personas',
    aliasedName,
    false,
    check: () => ComparableExpr(personas).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notaMeta = const VerificationMeta('nota');
  @override
  late final GeneratedColumn<String> nota = GeneratedColumn<String>(
    'nota',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    proyectoId,
    fecha,
    horas,
    personas,
    nota,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'registros_horas';
  @override
  VerificationContext validateIntegrity(
    Insertable<FilaRegistroHoras> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('proyecto_id')) {
      context.handle(
        _proyectoIdMeta,
        proyectoId.isAcceptableOrUnknown(data['proyecto_id']!, _proyectoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_proyectoIdMeta);
    }
    if (data.containsKey('horas')) {
      context.handle(
        _horasMeta,
        horas.isAcceptableOrUnknown(data['horas']!, _horasMeta),
      );
    } else if (isInserting) {
      context.missing(_horasMeta);
    }
    if (data.containsKey('personas')) {
      context.handle(
        _personasMeta,
        personas.isAcceptableOrUnknown(data['personas']!, _personasMeta),
      );
    } else if (isInserting) {
      context.missing(_personasMeta);
    }
    if (data.containsKey('nota')) {
      context.handle(
        _notaMeta,
        nota.isAcceptableOrUnknown(data['nota']!, _notaMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FilaRegistroHoras map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FilaRegistroHoras(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      proyectoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}proyecto_id'],
      )!,
      fecha: $RegistrosHorasTable.$converterfecha.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}fecha'],
        )!,
      ),
      horas: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}horas'],
      )!,
      personas: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}personas'],
      )!,
      nota: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nota'],
      ),
    );
  }

  @override
  $RegistrosHorasTable createAlias(String alias) {
    return $RegistrosHorasTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $converterfecha = const FechaUtc();
}

class FilaRegistroHoras extends DataClass
    implements Insertable<FilaRegistroHoras> {
  final int id;
  final int proyectoId;
  final DateTime fecha;
  final double horas;
  final int personas;
  final String? nota;
  const FilaRegistroHoras({
    required this.id,
    required this.proyectoId,
    required this.fecha,
    required this.horas,
    required this.personas,
    this.nota,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['proyecto_id'] = Variable<int>(proyectoId);
    {
      map['fecha'] = Variable<String>(
        $RegistrosHorasTable.$converterfecha.toSql(fecha),
      );
    }
    map['horas'] = Variable<double>(horas);
    map['personas'] = Variable<int>(personas);
    if (!nullToAbsent || nota != null) {
      map['nota'] = Variable<String>(nota);
    }
    return map;
  }

  RegistrosHorasCompanion toCompanion(bool nullToAbsent) {
    return RegistrosHorasCompanion(
      id: Value(id),
      proyectoId: Value(proyectoId),
      fecha: Value(fecha),
      horas: Value(horas),
      personas: Value(personas),
      nota: nota == null && nullToAbsent ? const Value.absent() : Value(nota),
    );
  }

  factory FilaRegistroHoras.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FilaRegistroHoras(
      id: serializer.fromJson<int>(json['id']),
      proyectoId: serializer.fromJson<int>(json['proyectoId']),
      fecha: serializer.fromJson<DateTime>(json['fecha']),
      horas: serializer.fromJson<double>(json['horas']),
      personas: serializer.fromJson<int>(json['personas']),
      nota: serializer.fromJson<String?>(json['nota']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'proyectoId': serializer.toJson<int>(proyectoId),
      'fecha': serializer.toJson<DateTime>(fecha),
      'horas': serializer.toJson<double>(horas),
      'personas': serializer.toJson<int>(personas),
      'nota': serializer.toJson<String?>(nota),
    };
  }

  FilaRegistroHoras copyWith({
    int? id,
    int? proyectoId,
    DateTime? fecha,
    double? horas,
    int? personas,
    Value<String?> nota = const Value.absent(),
  }) => FilaRegistroHoras(
    id: id ?? this.id,
    proyectoId: proyectoId ?? this.proyectoId,
    fecha: fecha ?? this.fecha,
    horas: horas ?? this.horas,
    personas: personas ?? this.personas,
    nota: nota.present ? nota.value : this.nota,
  );
  FilaRegistroHoras copyWithCompanion(RegistrosHorasCompanion data) {
    return FilaRegistroHoras(
      id: data.id.present ? data.id.value : this.id,
      proyectoId: data.proyectoId.present
          ? data.proyectoId.value
          : this.proyectoId,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
      horas: data.horas.present ? data.horas.value : this.horas,
      personas: data.personas.present ? data.personas.value : this.personas,
      nota: data.nota.present ? data.nota.value : this.nota,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FilaRegistroHoras(')
          ..write('id: $id, ')
          ..write('proyectoId: $proyectoId, ')
          ..write('fecha: $fecha, ')
          ..write('horas: $horas, ')
          ..write('personas: $personas, ')
          ..write('nota: $nota')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, proyectoId, fecha, horas, personas, nota);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FilaRegistroHoras &&
          other.id == this.id &&
          other.proyectoId == this.proyectoId &&
          other.fecha == this.fecha &&
          other.horas == this.horas &&
          other.personas == this.personas &&
          other.nota == this.nota);
}

class RegistrosHorasCompanion extends UpdateCompanion<FilaRegistroHoras> {
  final Value<int> id;
  final Value<int> proyectoId;
  final Value<DateTime> fecha;
  final Value<double> horas;
  final Value<int> personas;
  final Value<String?> nota;
  const RegistrosHorasCompanion({
    this.id = const Value.absent(),
    this.proyectoId = const Value.absent(),
    this.fecha = const Value.absent(),
    this.horas = const Value.absent(),
    this.personas = const Value.absent(),
    this.nota = const Value.absent(),
  });
  RegistrosHorasCompanion.insert({
    this.id = const Value.absent(),
    required int proyectoId,
    required DateTime fecha,
    required double horas,
    required int personas,
    this.nota = const Value.absent(),
  }) : proyectoId = Value(proyectoId),
       fecha = Value(fecha),
       horas = Value(horas),
       personas = Value(personas);
  static Insertable<FilaRegistroHoras> custom({
    Expression<int>? id,
    Expression<int>? proyectoId,
    Expression<String>? fecha,
    Expression<double>? horas,
    Expression<int>? personas,
    Expression<String>? nota,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (proyectoId != null) 'proyecto_id': proyectoId,
      if (fecha != null) 'fecha': fecha,
      if (horas != null) 'horas': horas,
      if (personas != null) 'personas': personas,
      if (nota != null) 'nota': nota,
    });
  }

  RegistrosHorasCompanion copyWith({
    Value<int>? id,
    Value<int>? proyectoId,
    Value<DateTime>? fecha,
    Value<double>? horas,
    Value<int>? personas,
    Value<String?>? nota,
  }) {
    return RegistrosHorasCompanion(
      id: id ?? this.id,
      proyectoId: proyectoId ?? this.proyectoId,
      fecha: fecha ?? this.fecha,
      horas: horas ?? this.horas,
      personas: personas ?? this.personas,
      nota: nota ?? this.nota,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (proyectoId.present) {
      map['proyecto_id'] = Variable<int>(proyectoId.value);
    }
    if (fecha.present) {
      map['fecha'] = Variable<String>(
        $RegistrosHorasTable.$converterfecha.toSql(fecha.value),
      );
    }
    if (horas.present) {
      map['horas'] = Variable<double>(horas.value);
    }
    if (personas.present) {
      map['personas'] = Variable<int>(personas.value);
    }
    if (nota.present) {
      map['nota'] = Variable<String>(nota.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RegistrosHorasCompanion(')
          ..write('id: $id, ')
          ..write('proyectoId: $proyectoId, ')
          ..write('fecha: $fecha, ')
          ..write('horas: $horas, ')
          ..write('personas: $personas, ')
          ..write('nota: $nota')
          ..write(')'))
        .toString();
  }
}

class $CasosCalibracionTable extends CasosCalibracion
    with TableInfo<$CasosCalibracionTable, FilaCasoCalibracion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CasosCalibracionTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _plantillaMeta = const VerificationMeta(
    'plantilla',
  );
  @override
  late final GeneratedColumn<String> plantilla = GeneratedColumn<String>(
    'plantilla',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, Object?>, String>
  parametrosJson =
      GeneratedColumn<String>(
        'parametros_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Map<String, Object?>>(
        $CasosCalibracionTable.$converterparametrosJson,
      );
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, Object?>, String>
  datosTrabajoJson =
      GeneratedColumn<String>(
        'datos_trabajo_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Map<String, Object?>>(
        $CasosCalibracionTable.$converterdatosTrabajoJson,
      );
  static const VerificationMeta _precioCobradoCentavosMeta =
      const VerificationMeta('precioCobradoCentavos');
  @override
  late final GeneratedColumn<int> precioCobradoCentavos = GeneratedColumn<int>(
    'precio_cobrado_centavos',
    aliasedName,
    false,
    check: () => ComparableExpr(precioCobradoCentavos).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> fecha =
      GeneratedColumn<String>(
        'fecha',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($CasosCalibracionTable.$converterfecha);
  static const VerificationMeta _notasMeta = const VerificationMeta('notas');
  @override
  late final GeneratedColumn<String> notas = GeneratedColumn<String>(
    'notas',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nombre,
    plantilla,
    parametrosJson,
    datosTrabajoJson,
    precioCobradoCentavos,
    fecha,
    notas,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'casos_calibracion';
  @override
  VerificationContext validateIntegrity(
    Insertable<FilaCasoCalibracion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('plantilla')) {
      context.handle(
        _plantillaMeta,
        plantilla.isAcceptableOrUnknown(data['plantilla']!, _plantillaMeta),
      );
    } else if (isInserting) {
      context.missing(_plantillaMeta);
    }
    if (data.containsKey('precio_cobrado_centavos')) {
      context.handle(
        _precioCobradoCentavosMeta,
        precioCobradoCentavos.isAcceptableOrUnknown(
          data['precio_cobrado_centavos']!,
          _precioCobradoCentavosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_precioCobradoCentavosMeta);
    }
    if (data.containsKey('notas')) {
      context.handle(
        _notasMeta,
        notas.isAcceptableOrUnknown(data['notas']!, _notasMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FilaCasoCalibracion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FilaCasoCalibracion(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      plantilla: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plantilla'],
      )!,
      parametrosJson: $CasosCalibracionTable.$converterparametrosJson.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}parametros_json'],
        )!,
      ),
      datosTrabajoJson: $CasosCalibracionTable.$converterdatosTrabajoJson
          .fromSql(
            attachedDatabase.typeMapping.read(
              DriftSqlType.string,
              data['${effectivePrefix}datos_trabajo_json'],
            )!,
          ),
      precioCobradoCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}precio_cobrado_centavos'],
      )!,
      fecha: $CasosCalibracionTable.$converterfecha.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}fecha'],
        )!,
      ),
      notas: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notas'],
      ),
    );
  }

  @override
  $CasosCalibracionTable createAlias(String alias) {
    return $CasosCalibracionTable(attachedDatabase, alias);
  }

  static TypeConverter<Map<String, Object?>, String> $converterparametrosJson =
      const DocumentoJson();
  static TypeConverter<Map<String, Object?>, String>
  $converterdatosTrabajoJson = const DocumentoJson();
  static TypeConverter<DateTime, String> $converterfecha = const FechaUtc();
}

class FilaCasoCalibracion extends DataClass
    implements Insertable<FilaCasoCalibracion> {
  final int id;
  final String nombre;
  final String plantilla;
  final Map<String, Object?> parametrosJson;
  final Map<String, Object?> datosTrabajoJson;
  final int precioCobradoCentavos;
  final DateTime fecha;
  final String? notas;
  const FilaCasoCalibracion({
    required this.id,
    required this.nombre,
    required this.plantilla,
    required this.parametrosJson,
    required this.datosTrabajoJson,
    required this.precioCobradoCentavos,
    required this.fecha,
    this.notas,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nombre'] = Variable<String>(nombre);
    map['plantilla'] = Variable<String>(plantilla);
    {
      map['parametros_json'] = Variable<String>(
        $CasosCalibracionTable.$converterparametrosJson.toSql(parametrosJson),
      );
    }
    {
      map['datos_trabajo_json'] = Variable<String>(
        $CasosCalibracionTable.$converterdatosTrabajoJson.toSql(
          datosTrabajoJson,
        ),
      );
    }
    map['precio_cobrado_centavos'] = Variable<int>(precioCobradoCentavos);
    {
      map['fecha'] = Variable<String>(
        $CasosCalibracionTable.$converterfecha.toSql(fecha),
      );
    }
    if (!nullToAbsent || notas != null) {
      map['notas'] = Variable<String>(notas);
    }
    return map;
  }

  CasosCalibracionCompanion toCompanion(bool nullToAbsent) {
    return CasosCalibracionCompanion(
      id: Value(id),
      nombre: Value(nombre),
      plantilla: Value(plantilla),
      parametrosJson: Value(parametrosJson),
      datosTrabajoJson: Value(datosTrabajoJson),
      precioCobradoCentavos: Value(precioCobradoCentavos),
      fecha: Value(fecha),
      notas: notas == null && nullToAbsent
          ? const Value.absent()
          : Value(notas),
    );
  }

  factory FilaCasoCalibracion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FilaCasoCalibracion(
      id: serializer.fromJson<int>(json['id']),
      nombre: serializer.fromJson<String>(json['nombre']),
      plantilla: serializer.fromJson<String>(json['plantilla']),
      parametrosJson: serializer.fromJson<Map<String, Object?>>(
        json['parametrosJson'],
      ),
      datosTrabajoJson: serializer.fromJson<Map<String, Object?>>(
        json['datosTrabajoJson'],
      ),
      precioCobradoCentavos: serializer.fromJson<int>(
        json['precioCobradoCentavos'],
      ),
      fecha: serializer.fromJson<DateTime>(json['fecha']),
      notas: serializer.fromJson<String?>(json['notas']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nombre': serializer.toJson<String>(nombre),
      'plantilla': serializer.toJson<String>(plantilla),
      'parametrosJson': serializer.toJson<Map<String, Object?>>(parametrosJson),
      'datosTrabajoJson': serializer.toJson<Map<String, Object?>>(
        datosTrabajoJson,
      ),
      'precioCobradoCentavos': serializer.toJson<int>(precioCobradoCentavos),
      'fecha': serializer.toJson<DateTime>(fecha),
      'notas': serializer.toJson<String?>(notas),
    };
  }

  FilaCasoCalibracion copyWith({
    int? id,
    String? nombre,
    String? plantilla,
    Map<String, Object?>? parametrosJson,
    Map<String, Object?>? datosTrabajoJson,
    int? precioCobradoCentavos,
    DateTime? fecha,
    Value<String?> notas = const Value.absent(),
  }) => FilaCasoCalibracion(
    id: id ?? this.id,
    nombre: nombre ?? this.nombre,
    plantilla: plantilla ?? this.plantilla,
    parametrosJson: parametrosJson ?? this.parametrosJson,
    datosTrabajoJson: datosTrabajoJson ?? this.datosTrabajoJson,
    precioCobradoCentavos: precioCobradoCentavos ?? this.precioCobradoCentavos,
    fecha: fecha ?? this.fecha,
    notas: notas.present ? notas.value : this.notas,
  );
  FilaCasoCalibracion copyWithCompanion(CasosCalibracionCompanion data) {
    return FilaCasoCalibracion(
      id: data.id.present ? data.id.value : this.id,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      plantilla: data.plantilla.present ? data.plantilla.value : this.plantilla,
      parametrosJson: data.parametrosJson.present
          ? data.parametrosJson.value
          : this.parametrosJson,
      datosTrabajoJson: data.datosTrabajoJson.present
          ? data.datosTrabajoJson.value
          : this.datosTrabajoJson,
      precioCobradoCentavos: data.precioCobradoCentavos.present
          ? data.precioCobradoCentavos.value
          : this.precioCobradoCentavos,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
      notas: data.notas.present ? data.notas.value : this.notas,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FilaCasoCalibracion(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('plantilla: $plantilla, ')
          ..write('parametrosJson: $parametrosJson, ')
          ..write('datosTrabajoJson: $datosTrabajoJson, ')
          ..write('precioCobradoCentavos: $precioCobradoCentavos, ')
          ..write('fecha: $fecha, ')
          ..write('notas: $notas')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nombre,
    plantilla,
    parametrosJson,
    datosTrabajoJson,
    precioCobradoCentavos,
    fecha,
    notas,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FilaCasoCalibracion &&
          other.id == this.id &&
          other.nombre == this.nombre &&
          other.plantilla == this.plantilla &&
          other.parametrosJson == this.parametrosJson &&
          other.datosTrabajoJson == this.datosTrabajoJson &&
          other.precioCobradoCentavos == this.precioCobradoCentavos &&
          other.fecha == this.fecha &&
          other.notas == this.notas);
}

class CasosCalibracionCompanion extends UpdateCompanion<FilaCasoCalibracion> {
  final Value<int> id;
  final Value<String> nombre;
  final Value<String> plantilla;
  final Value<Map<String, Object?>> parametrosJson;
  final Value<Map<String, Object?>> datosTrabajoJson;
  final Value<int> precioCobradoCentavos;
  final Value<DateTime> fecha;
  final Value<String?> notas;
  const CasosCalibracionCompanion({
    this.id = const Value.absent(),
    this.nombre = const Value.absent(),
    this.plantilla = const Value.absent(),
    this.parametrosJson = const Value.absent(),
    this.datosTrabajoJson = const Value.absent(),
    this.precioCobradoCentavos = const Value.absent(),
    this.fecha = const Value.absent(),
    this.notas = const Value.absent(),
  });
  CasosCalibracionCompanion.insert({
    this.id = const Value.absent(),
    required String nombre,
    required String plantilla,
    required Map<String, Object?> parametrosJson,
    required Map<String, Object?> datosTrabajoJson,
    required int precioCobradoCentavos,
    required DateTime fecha,
    this.notas = const Value.absent(),
  }) : nombre = Value(nombre),
       plantilla = Value(plantilla),
       parametrosJson = Value(parametrosJson),
       datosTrabajoJson = Value(datosTrabajoJson),
       precioCobradoCentavos = Value(precioCobradoCentavos),
       fecha = Value(fecha);
  static Insertable<FilaCasoCalibracion> custom({
    Expression<int>? id,
    Expression<String>? nombre,
    Expression<String>? plantilla,
    Expression<String>? parametrosJson,
    Expression<String>? datosTrabajoJson,
    Expression<int>? precioCobradoCentavos,
    Expression<String>? fecha,
    Expression<String>? notas,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nombre != null) 'nombre': nombre,
      if (plantilla != null) 'plantilla': plantilla,
      if (parametrosJson != null) 'parametros_json': parametrosJson,
      if (datosTrabajoJson != null) 'datos_trabajo_json': datosTrabajoJson,
      if (precioCobradoCentavos != null)
        'precio_cobrado_centavos': precioCobradoCentavos,
      if (fecha != null) 'fecha': fecha,
      if (notas != null) 'notas': notas,
    });
  }

  CasosCalibracionCompanion copyWith({
    Value<int>? id,
    Value<String>? nombre,
    Value<String>? plantilla,
    Value<Map<String, Object?>>? parametrosJson,
    Value<Map<String, Object?>>? datosTrabajoJson,
    Value<int>? precioCobradoCentavos,
    Value<DateTime>? fecha,
    Value<String?>? notas,
  }) {
    return CasosCalibracionCompanion(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      plantilla: plantilla ?? this.plantilla,
      parametrosJson: parametrosJson ?? this.parametrosJson,
      datosTrabajoJson: datosTrabajoJson ?? this.datosTrabajoJson,
      precioCobradoCentavos:
          precioCobradoCentavos ?? this.precioCobradoCentavos,
      fecha: fecha ?? this.fecha,
      notas: notas ?? this.notas,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (plantilla.present) {
      map['plantilla'] = Variable<String>(plantilla.value);
    }
    if (parametrosJson.present) {
      map['parametros_json'] = Variable<String>(
        $CasosCalibracionTable.$converterparametrosJson.toSql(
          parametrosJson.value,
        ),
      );
    }
    if (datosTrabajoJson.present) {
      map['datos_trabajo_json'] = Variable<String>(
        $CasosCalibracionTable.$converterdatosTrabajoJson.toSql(
          datosTrabajoJson.value,
        ),
      );
    }
    if (precioCobradoCentavos.present) {
      map['precio_cobrado_centavos'] = Variable<int>(
        precioCobradoCentavos.value,
      );
    }
    if (fecha.present) {
      map['fecha'] = Variable<String>(
        $CasosCalibracionTable.$converterfecha.toSql(fecha.value),
      );
    }
    if (notas.present) {
      map['notas'] = Variable<String>(notas.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CasosCalibracionCompanion(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('plantilla: $plantilla, ')
          ..write('parametrosJson: $parametrosJson, ')
          ..write('datosTrabajoJson: $datosTrabajoJson, ')
          ..write('precioCobradoCentavos: $precioCobradoCentavos, ')
          ..write('fecha: $fecha, ')
          ..write('notas: $notas')
          ..write(')'))
        .toString();
  }
}

class $AjustesAppTable extends AjustesApp
    with TableInfo<$AjustesAppTable, FilaAjuste> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AjustesAppTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _claveMeta = const VerificationMeta('clave');
  @override
  late final GeneratedColumn<String> clave = GeneratedColumn<String>(
    'clave',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Object?, String> valorJson =
      GeneratedColumn<String>(
        'valor_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Object?>($AjustesAppTable.$convertervalorJson);
  @override
  List<GeneratedColumn> get $columns => [clave, valorJson];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ajustes_app';
  @override
  VerificationContext validateIntegrity(
    Insertable<FilaAjuste> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('clave')) {
      context.handle(
        _claveMeta,
        clave.isAcceptableOrUnknown(data['clave']!, _claveMeta),
      );
    } else if (isInserting) {
      context.missing(_claveMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {clave};
  @override
  FilaAjuste map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FilaAjuste(
      clave: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}clave'],
      )!,
      valorJson: $AjustesAppTable.$convertervalorJson.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}valor_json'],
        )!,
      ),
    );
  }

  @override
  $AjustesAppTable createAlias(String alias) {
    return $AjustesAppTable(attachedDatabase, alias);
  }

  static TypeConverter<Object?, String> $convertervalorJson = const ValorJson();
}

class FilaAjuste extends DataClass implements Insertable<FilaAjuste> {
  final String clave;
  final Object? valorJson;
  const FilaAjuste({required this.clave, this.valorJson});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['clave'] = Variable<String>(clave);
    if (!nullToAbsent || valorJson != null) {
      map['valor_json'] = Variable<String>(
        $AjustesAppTable.$convertervalorJson.toSql(valorJson),
      );
    }
    return map;
  }

  AjustesAppCompanion toCompanion(bool nullToAbsent) {
    return AjustesAppCompanion(
      clave: Value(clave),
      valorJson: valorJson == null && nullToAbsent
          ? const Value.absent()
          : Value(valorJson),
    );
  }

  factory FilaAjuste.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FilaAjuste(
      clave: serializer.fromJson<String>(json['clave']),
      valorJson: serializer.fromJson<Object?>(json['valorJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'clave': serializer.toJson<String>(clave),
      'valorJson': serializer.toJson<Object?>(valorJson),
    };
  }

  FilaAjuste copyWith({
    String? clave,
    Value<Object?> valorJson = const Value.absent(),
  }) => FilaAjuste(
    clave: clave ?? this.clave,
    valorJson: valorJson.present ? valorJson.value : this.valorJson,
  );
  FilaAjuste copyWithCompanion(AjustesAppCompanion data) {
    return FilaAjuste(
      clave: data.clave.present ? data.clave.value : this.clave,
      valorJson: data.valorJson.present ? data.valorJson.value : this.valorJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FilaAjuste(')
          ..write('clave: $clave, ')
          ..write('valorJson: $valorJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(clave, valorJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FilaAjuste &&
          other.clave == this.clave &&
          other.valorJson == this.valorJson);
}

class AjustesAppCompanion extends UpdateCompanion<FilaAjuste> {
  final Value<String> clave;
  final Value<Object?> valorJson;
  final Value<int> rowid;
  const AjustesAppCompanion({
    this.clave = const Value.absent(),
    this.valorJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AjustesAppCompanion.insert({
    required String clave,
    required Object? valorJson,
    this.rowid = const Value.absent(),
  }) : clave = Value(clave),
       valorJson = Value(valorJson);
  static Insertable<FilaAjuste> custom({
    Expression<String>? clave,
    Expression<String>? valorJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (clave != null) 'clave': clave,
      if (valorJson != null) 'valor_json': valorJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AjustesAppCompanion copyWith({
    Value<String>? clave,
    Value<Object?>? valorJson,
    Value<int>? rowid,
  }) {
    return AjustesAppCompanion(
      clave: clave ?? this.clave,
      valorJson: valorJson ?? this.valorJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (clave.present) {
      map['clave'] = Variable<String>(clave.value);
    }
    if (valorJson.present) {
      map['valor_json'] = Variable<String>(
        $AjustesAppTable.$convertervalorJson.toSql(valorJson.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AjustesAppCompanion(')
          ..write('clave: $clave, ')
          ..write('valorJson: $valorJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$BaseDatos extends GeneratedDatabase {
  _$BaseDatos(QueryExecutor e) : super(e);
  $BaseDatosManager get managers => $BaseDatosManager(this);
  late final $ArticulosTable articulos = $ArticulosTable(this);
  late final $HistorialPreciosTable historialPrecios = $HistorialPreciosTable(
    this,
  );
  late final $ParametrosTable parametros = $ParametrosTable(this);
  late final $CamposTrabajoTable camposTrabajo = $CamposTrabajoTable(this);
  late final $RecetasTable recetas = $RecetasTable(this);
  late final $RecetaPorPlantillaTable recetaPorPlantilla =
      $RecetaPorPlantillaTable(this);
  late final $ClientesTable clientes = $ClientesTable(this);
  late final $OpcionesTable opciones = $OpcionesTable(this);
  late final $ProyectosTable proyectos = $ProyectosTable(this);
  late final $FotosTable fotos = $FotosTable(this);
  late final $RegistrosHorasTable registrosHoras = $RegistrosHorasTable(this);
  late final $CasosCalibracionTable casosCalibracion = $CasosCalibracionTable(
    this,
  );
  late final $AjustesAppTable ajustesApp = $AjustesAppTable(this);
  late final Index idxHistorialPreciosArticuloFecha = Index(
    'idx_historial_precios_articulo_fecha',
    'CREATE INDEX idx_historial_precios_articulo_fecha ON historial_precios (articulo_id, fecha)',
  );
  late final Index idxProyectosEstadoActualizado = Index(
    'idx_proyectos_estado_actualizado',
    'CREATE INDEX idx_proyectos_estado_actualizado ON proyectos (estado, actualizado_en)',
  );
  late final Index idxOpcionesProyectoOrden = Index(
    'idx_opciones_proyecto_orden',
    'CREATE INDEX idx_opciones_proyecto_orden ON opciones (proyecto_id, orden)',
  );
  late final Index idxFotosProyecto = Index(
    'idx_fotos_proyecto',
    'CREATE INDEX idx_fotos_proyecto ON fotos (proyecto_id)',
  );
  late final Index idxRegistrosHorasProyecto = Index(
    'idx_registros_horas_proyecto',
    'CREATE INDEX idx_registros_horas_proyecto ON registros_horas (proyecto_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    articulos,
    historialPrecios,
    parametros,
    camposTrabajo,
    recetas,
    recetaPorPlantilla,
    clientes,
    opciones,
    proyectos,
    fotos,
    registrosHoras,
    casosCalibracion,
    ajustesApp,
    idxHistorialPreciosArticuloFecha,
    idxProyectosEstadoActualizado,
    idxOpcionesProyectoOrden,
    idxFotosProyecto,
    idxRegistrosHorasProyecto,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'articulos',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('historial_precios', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'proyectos',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('opciones', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'clientes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('proyectos', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'opciones',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('proyectos', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'proyectos',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('fotos', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'opciones',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('fotos', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'proyectos',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('registros_horas', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$ArticulosTableCreateCompanionBuilder = ArticulosCompanion Function({
  Value<int> id,
  required String clave,
  required String nombre,
  required String tipo,
  Value<String?> familia,
  required Object? geometriaJson,
  required String unidadCompra,
  Value<double?> largoTramoMm,
  Value<double?> hojaAnchoMm,
  Value<double?> hojaLargoMm,
  Value<double?> pesoKgMManual,
  required int precioCentavos,
  required DateTime precioActualizadoEn,
  Value<String?> proveedor,
  Value<String?> notas,
  Value<bool> esEjemplo,
  Value<bool> activo,
});
typedef $$ArticulosTableUpdateCompanionBuilder = ArticulosCompanion Function({
  Value<int> id,
  Value<String> clave,
  Value<String> nombre,
  Value<String> tipo,
  Value<String?> familia,
  Value<Object?> geometriaJson,
  Value<String> unidadCompra,
  Value<double?> largoTramoMm,
  Value<double?> hojaAnchoMm,
  Value<double?> hojaLargoMm,
  Value<double?> pesoKgMManual,
  Value<int> precioCentavos,
  Value<DateTime> precioActualizadoEn,
  Value<String?> proveedor,
  Value<String?> notas,
  Value<bool> esEjemplo,
  Value<bool> activo,
});

final class $$ArticulosTableReferences
    extends BaseReferences<_$BaseDatos, $ArticulosTable, FilaArticulo> {
  $$ArticulosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$HistorialPreciosTable, List<FilaPrecioHistorico>>
  _historialPreciosRefsTable(_$BaseDatos db) => MultiTypedResultKey.fromTable(
    db.historialPrecios,
    aliasName: 'articulos__id__historial_precios__articulo_id',
  );

  $$HistorialPreciosTableProcessedTableManager get historialPreciosRefs {
    final manager = $$HistorialPreciosTableTableManager(
      $_db,
      $_db.historialPrecios,
    ).filter((f) => f.articuloId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _historialPreciosRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ArticulosTableFilterComposer
    extends Composer<_$BaseDatos, $ArticulosTable> {
  $$ArticulosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get clave => $composableBuilder(
    column: $table.clave,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get familia => $composableBuilder(
    column: $table.familia,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Object?, Object, String> get geometriaJson =>
      $composableBuilder(
        column: $table.geometriaJson,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get unidadCompra => $composableBuilder(
    column: $table.unidadCompra,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get largoTramoMm => $composableBuilder(
    column: $table.largoTramoMm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get hojaAnchoMm => $composableBuilder(
    column: $table.hojaAnchoMm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get hojaLargoMm => $composableBuilder(
    column: $table.hojaLargoMm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get pesoKgMManual => $composableBuilder(
    column: $table.pesoKgMManual,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get precioCentavos => $composableBuilder(
    column: $table.precioCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, String>
  get precioActualizadoEn => $composableBuilder(
    column: $table.precioActualizadoEn,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get proveedor => $composableBuilder(
    column: $table.proveedor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notas => $composableBuilder(
    column: $table.notas,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get esEjemplo => $composableBuilder(
    column: $table.esEjemplo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get activo => $composableBuilder(
    column: $table.activo,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> historialPreciosRefs(
    Expression<bool> Function($$HistorialPreciosTableFilterComposer f) f,
  ) {
    final $$HistorialPreciosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.historialPrecios,
      getReferencedColumn: (t) => t.articuloId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HistorialPreciosTableFilterComposer(
            $db: $db,
            $table: $db.historialPrecios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ArticulosTableOrderingComposer
    extends Composer<_$BaseDatos, $ArticulosTable> {
  $$ArticulosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get clave => $composableBuilder(
    column: $table.clave,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get familia => $composableBuilder(
    column: $table.familia,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get geometriaJson => $composableBuilder(
    column: $table.geometriaJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unidadCompra => $composableBuilder(
    column: $table.unidadCompra,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get largoTramoMm => $composableBuilder(
    column: $table.largoTramoMm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get hojaAnchoMm => $composableBuilder(
    column: $table.hojaAnchoMm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get hojaLargoMm => $composableBuilder(
    column: $table.hojaLargoMm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get pesoKgMManual => $composableBuilder(
    column: $table.pesoKgMManual,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get precioCentavos => $composableBuilder(
    column: $table.precioCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get precioActualizadoEn => $composableBuilder(
    column: $table.precioActualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get proveedor => $composableBuilder(
    column: $table.proveedor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notas => $composableBuilder(
    column: $table.notas,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get esEjemplo => $composableBuilder(
    column: $table.esEjemplo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get activo => $composableBuilder(
    column: $table.activo,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ArticulosTableAnnotationComposer
    extends Composer<_$BaseDatos, $ArticulosTable> {
  $$ArticulosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get clave =>
      $composableBuilder(column: $table.clave, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<String> get familia =>
      $composableBuilder(column: $table.familia, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Object?, String> get geometriaJson =>
      $composableBuilder(
        column: $table.geometriaJson,
        builder: (column) => column,
      );

  GeneratedColumn<String> get unidadCompra => $composableBuilder(
    column: $table.unidadCompra,
    builder: (column) => column,
  );

  GeneratedColumn<double> get largoTramoMm => $composableBuilder(
    column: $table.largoTramoMm,
    builder: (column) => column,
  );

  GeneratedColumn<double> get hojaAnchoMm => $composableBuilder(
    column: $table.hojaAnchoMm,
    builder: (column) => column,
  );

  GeneratedColumn<double> get hojaLargoMm => $composableBuilder(
    column: $table.hojaLargoMm,
    builder: (column) => column,
  );

  GeneratedColumn<double> get pesoKgMManual => $composableBuilder(
    column: $table.pesoKgMManual,
    builder: (column) => column,
  );

  GeneratedColumn<int> get precioCentavos => $composableBuilder(
    column: $table.precioCentavos,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime, String> get precioActualizadoEn =>
      $composableBuilder(
        column: $table.precioActualizadoEn,
        builder: (column) => column,
      );

  GeneratedColumn<String> get proveedor =>
      $composableBuilder(column: $table.proveedor, builder: (column) => column);

  GeneratedColumn<String> get notas =>
      $composableBuilder(column: $table.notas, builder: (column) => column);

  GeneratedColumn<bool> get esEjemplo =>
      $composableBuilder(column: $table.esEjemplo, builder: (column) => column);

  GeneratedColumn<bool> get activo =>
      $composableBuilder(column: $table.activo, builder: (column) => column);

  Expression<T> historialPreciosRefs<T extends Object>(
    Expression<T> Function($$HistorialPreciosTableAnnotationComposer a) f,
  ) {
    final $$HistorialPreciosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.historialPrecios,
      getReferencedColumn: (t) => t.articuloId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HistorialPreciosTableAnnotationComposer(
            $db: $db,
            $table: $db.historialPrecios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ArticulosTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $ArticulosTable,
          FilaArticulo,
          $$ArticulosTableFilterComposer,
          $$ArticulosTableOrderingComposer,
          $$ArticulosTableAnnotationComposer,
          $$ArticulosTableCreateCompanionBuilder,
          $$ArticulosTableUpdateCompanionBuilder,
          (FilaArticulo, $$ArticulosTableReferences),
          FilaArticulo,
          PrefetchHooks Function({bool historialPreciosRefs})
        > {
  $$ArticulosTableTableManager(_$BaseDatos db, $ArticulosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ArticulosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ArticulosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ArticulosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> clave = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<String> tipo = const Value.absent(),
                Value<String?> familia = const Value.absent(),
                Value<Object?> geometriaJson = const Value.absent(),
                Value<String> unidadCompra = const Value.absent(),
                Value<double?> largoTramoMm = const Value.absent(),
                Value<double?> hojaAnchoMm = const Value.absent(),
                Value<double?> hojaLargoMm = const Value.absent(),
                Value<double?> pesoKgMManual = const Value.absent(),
                Value<int> precioCentavos = const Value.absent(),
                Value<DateTime> precioActualizadoEn = const Value.absent(),
                Value<String?> proveedor = const Value.absent(),
                Value<String?> notas = const Value.absent(),
                Value<bool> esEjemplo = const Value.absent(),
                Value<bool> activo = const Value.absent(),
              }) => ArticulosCompanion(
                id: id,
                clave: clave,
                nombre: nombre,
                tipo: tipo,
                familia: familia,
                geometriaJson: geometriaJson,
                unidadCompra: unidadCompra,
                largoTramoMm: largoTramoMm,
                hojaAnchoMm: hojaAnchoMm,
                hojaLargoMm: hojaLargoMm,
                pesoKgMManual: pesoKgMManual,
                precioCentavos: precioCentavos,
                precioActualizadoEn: precioActualizadoEn,
                proveedor: proveedor,
                notas: notas,
                esEjemplo: esEjemplo,
                activo: activo,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String clave,
                required String nombre,
                required String tipo,
                Value<String?> familia = const Value.absent(),
                required Object? geometriaJson,
                required String unidadCompra,
                Value<double?> largoTramoMm = const Value.absent(),
                Value<double?> hojaAnchoMm = const Value.absent(),
                Value<double?> hojaLargoMm = const Value.absent(),
                Value<double?> pesoKgMManual = const Value.absent(),
                required int precioCentavos,
                required DateTime precioActualizadoEn,
                Value<String?> proveedor = const Value.absent(),
                Value<String?> notas = const Value.absent(),
                Value<bool> esEjemplo = const Value.absent(),
                Value<bool> activo = const Value.absent(),
              }) => ArticulosCompanion.insert(
                id: id,
                clave: clave,
                nombre: nombre,
                tipo: tipo,
                familia: familia,
                geometriaJson: geometriaJson,
                unidadCompra: unidadCompra,
                largoTramoMm: largoTramoMm,
                hojaAnchoMm: hojaAnchoMm,
                hojaLargoMm: hojaLargoMm,
                pesoKgMManual: pesoKgMManual,
                precioCentavos: precioCentavos,
                precioActualizadoEn: precioActualizadoEn,
                proveedor: proveedor,
                notas: notas,
                esEjemplo: esEjemplo,
                activo: activo,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ArticulosTable, FilaArticulo>(table),
                  $$ArticulosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({historialPreciosRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (historialPreciosRefs) db.historialPrecios,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (historialPreciosRefs)
                    await $_getPrefetchedDataByColumns<
                      FilaArticulo,
                      $ArticulosTable,
                      FilaPrecioHistorico,
                      $HistorialPreciosTable
                    >(
                      currentTable: table,
                      referencedTable: $$ArticulosTableReferences
                          ._historialPreciosRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ArticulosTableReferences(
                            db,
                            table,
                            p0,
                          ).historialPreciosRefs,
                      currentColumn: 'id',
                      referencedColumn: 'articulo_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ArticulosTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $ArticulosTable,
      FilaArticulo,
      $$ArticulosTableFilterComposer,
      $$ArticulosTableOrderingComposer,
      $$ArticulosTableAnnotationComposer,
      $$ArticulosTableCreateCompanionBuilder,
      $$ArticulosTableUpdateCompanionBuilder,
      (FilaArticulo, $$ArticulosTableReferences),
      FilaArticulo,
      PrefetchHooks Function({bool historialPreciosRefs})
    >;
typedef $$HistorialPreciosTableCreateCompanionBuilder =
    HistorialPreciosCompanion Function({
      Value<int> id,
      required int articuloId,
      required int precioCentavos,
      required DateTime fecha,
    });
typedef $$HistorialPreciosTableUpdateCompanionBuilder =
    HistorialPreciosCompanion Function({
      Value<int> id,
      Value<int> articuloId,
      Value<int> precioCentavos,
      Value<DateTime> fecha,
    });

final class $$HistorialPreciosTableReferences
    extends
        BaseReferences<
          _$BaseDatos,
          $HistorialPreciosTable,
          FilaPrecioHistorico
        > {
  $$HistorialPreciosTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ArticulosTable _articuloIdTable(_$BaseDatos db) =>
      db.articulos.createAlias('historial_precios__articulo_id__articulos__id');

  $$ArticulosTableProcessedTableManager get articuloId {
    final $_column = $_itemColumn<int>('articulo_id')!;

    final manager = $$ArticulosTableTableManager(
      $_db,
      $_db.articulos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_articuloIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$HistorialPreciosTableFilterComposer
    extends Composer<_$BaseDatos, $HistorialPreciosTable> {
  $$HistorialPreciosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get precioCentavos => $composableBuilder(
    column: $table.precioCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get fecha =>
      $composableBuilder(
        column: $table.fecha,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$ArticulosTableFilterComposer get articuloId {
    final $$ArticulosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.articuloId,
      referencedTable: $db.articulos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArticulosTableFilterComposer(
            $db: $db,
            $table: $db.articulos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HistorialPreciosTableOrderingComposer
    extends Composer<_$BaseDatos, $HistorialPreciosTable> {
  $$HistorialPreciosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get precioCentavos => $composableBuilder(
    column: $table.precioCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnOrderings(column),
  );

  $$ArticulosTableOrderingComposer get articuloId {
    final $$ArticulosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.articuloId,
      referencedTable: $db.articulos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArticulosTableOrderingComposer(
            $db: $db,
            $table: $db.articulos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HistorialPreciosTableAnnotationComposer
    extends Composer<_$BaseDatos, $HistorialPreciosTable> {
  $$HistorialPreciosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get precioCentavos => $composableBuilder(
    column: $table.precioCentavos,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime, String> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);

  $$ArticulosTableAnnotationComposer get articuloId {
    final $$ArticulosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.articuloId,
      referencedTable: $db.articulos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArticulosTableAnnotationComposer(
            $db: $db,
            $table: $db.articulos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HistorialPreciosTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $HistorialPreciosTable,
          FilaPrecioHistorico,
          $$HistorialPreciosTableFilterComposer,
          $$HistorialPreciosTableOrderingComposer,
          $$HistorialPreciosTableAnnotationComposer,
          $$HistorialPreciosTableCreateCompanionBuilder,
          $$HistorialPreciosTableUpdateCompanionBuilder,
          (FilaPrecioHistorico, $$HistorialPreciosTableReferences),
          FilaPrecioHistorico,
          PrefetchHooks Function({bool articuloId})
        > {
  $$HistorialPreciosTableTableManager(
    _$BaseDatos db,
    $HistorialPreciosTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HistorialPreciosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HistorialPreciosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HistorialPreciosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> articuloId = const Value.absent(),
                Value<int> precioCentavos = const Value.absent(),
                Value<DateTime> fecha = const Value.absent(),
              }) => HistorialPreciosCompanion(
                id: id,
                articuloId: articuloId,
                precioCentavos: precioCentavos,
                fecha: fecha,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int articuloId,
                required int precioCentavos,
                required DateTime fecha,
              }) => HistorialPreciosCompanion.insert(
                id: id,
                articuloId: articuloId,
                precioCentavos: precioCentavos,
                fecha: fecha,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HistorialPreciosTable, FilaPrecioHistorico>(
                    table,
                  ),
                  $$HistorialPreciosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({articuloId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (articuloId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.articuloId,
                        referencedTable: $$HistorialPreciosTableReferences
                            ._articuloIdTable(db),
                        referencedColumn: $$HistorialPreciosTableReferences
                            ._articuloIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$HistorialPreciosTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $HistorialPreciosTable,
      FilaPrecioHistorico,
      $$HistorialPreciosTableFilterComposer,
      $$HistorialPreciosTableOrderingComposer,
      $$HistorialPreciosTableAnnotationComposer,
      $$HistorialPreciosTableCreateCompanionBuilder,
      $$HistorialPreciosTableUpdateCompanionBuilder,
      (FilaPrecioHistorico, $$HistorialPreciosTableReferences),
      FilaPrecioHistorico,
      PrefetchHooks Function({bool articuloId})
    >;
typedef $$ParametrosTableCreateCompanionBuilder = ParametrosCompanion Function({
  Value<int> id,
  required String clave,
  required String nombre,
  required String tipo,
  required Object? valorJson,
  required String unidad,
  required String descripcion,
  Value<bool> esEjemplo,
});
typedef $$ParametrosTableUpdateCompanionBuilder = ParametrosCompanion Function({
  Value<int> id,
  Value<String> clave,
  Value<String> nombre,
  Value<String> tipo,
  Value<Object?> valorJson,
  Value<String> unidad,
  Value<String> descripcion,
  Value<bool> esEjemplo,
});

class $$ParametrosTableFilterComposer
    extends Composer<_$BaseDatos, $ParametrosTable> {
  $$ParametrosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get clave => $composableBuilder(
    column: $table.clave,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Object?, Object, String> get valorJson =>
      $composableBuilder(
        column: $table.valorJson,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get unidad => $composableBuilder(
    column: $table.unidad,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get descripcion => $composableBuilder(
    column: $table.descripcion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get esEjemplo => $composableBuilder(
    column: $table.esEjemplo,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ParametrosTableOrderingComposer
    extends Composer<_$BaseDatos, $ParametrosTable> {
  $$ParametrosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get clave => $composableBuilder(
    column: $table.clave,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get valorJson => $composableBuilder(
    column: $table.valorJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unidad => $composableBuilder(
    column: $table.unidad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get descripcion => $composableBuilder(
    column: $table.descripcion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get esEjemplo => $composableBuilder(
    column: $table.esEjemplo,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ParametrosTableAnnotationComposer
    extends Composer<_$BaseDatos, $ParametrosTable> {
  $$ParametrosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get clave =>
      $composableBuilder(column: $table.clave, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Object?, String> get valorJson =>
      $composableBuilder(column: $table.valorJson, builder: (column) => column);

  GeneratedColumn<String> get unidad =>
      $composableBuilder(column: $table.unidad, builder: (column) => column);

  GeneratedColumn<String> get descripcion => $composableBuilder(
    column: $table.descripcion,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get esEjemplo =>
      $composableBuilder(column: $table.esEjemplo, builder: (column) => column);
}

class $$ParametrosTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $ParametrosTable,
          FilaParametro,
          $$ParametrosTableFilterComposer,
          $$ParametrosTableOrderingComposer,
          $$ParametrosTableAnnotationComposer,
          $$ParametrosTableCreateCompanionBuilder,
          $$ParametrosTableUpdateCompanionBuilder,
          (
            FilaParametro,
            BaseReferences<_$BaseDatos, $ParametrosTable, FilaParametro>,
          ),
          FilaParametro,
          PrefetchHooks Function()
        > {
  $$ParametrosTableTableManager(_$BaseDatos db, $ParametrosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ParametrosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ParametrosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ParametrosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> clave = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<String> tipo = const Value.absent(),
                Value<Object?> valorJson = const Value.absent(),
                Value<String> unidad = const Value.absent(),
                Value<String> descripcion = const Value.absent(),
                Value<bool> esEjemplo = const Value.absent(),
              }) => ParametrosCompanion(
                id: id,
                clave: clave,
                nombre: nombre,
                tipo: tipo,
                valorJson: valorJson,
                unidad: unidad,
                descripcion: descripcion,
                esEjemplo: esEjemplo,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String clave,
                required String nombre,
                required String tipo,
                required Object? valorJson,
                required String unidad,
                required String descripcion,
                Value<bool> esEjemplo = const Value.absent(),
              }) => ParametrosCompanion.insert(
                id: id,
                clave: clave,
                nombre: nombre,
                tipo: tipo,
                valorJson: valorJson,
                unidad: unidad,
                descripcion: descripcion,
                esEjemplo: esEjemplo,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ParametrosTable, FilaParametro>(table),
                  BaseReferences<_$BaseDatos, $ParametrosTable, FilaParametro>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ParametrosTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $ParametrosTable,
      FilaParametro,
      $$ParametrosTableFilterComposer,
      $$ParametrosTableOrderingComposer,
      $$ParametrosTableAnnotationComposer,
      $$ParametrosTableCreateCompanionBuilder,
      $$ParametrosTableUpdateCompanionBuilder,
      (
        FilaParametro,
        BaseReferences<_$BaseDatos, $ParametrosTable, FilaParametro>,
      ),
      FilaParametro,
      PrefetchHooks Function()
    >;
typedef $$CamposTrabajoTableCreateCompanionBuilder =
    CamposTrabajoCompanion Function({
      Value<int> id,
      required String clave,
      required String nombre,
      required String tipo,
      Value<Object?> opcionesJson,
      Value<Object?> defectoJson,
      Value<int> orden,
    });
typedef $$CamposTrabajoTableUpdateCompanionBuilder =
    CamposTrabajoCompanion Function({
      Value<int> id,
      Value<String> clave,
      Value<String> nombre,
      Value<String> tipo,
      Value<Object?> opcionesJson,
      Value<Object?> defectoJson,
      Value<int> orden,
    });

class $$CamposTrabajoTableFilterComposer
    extends Composer<_$BaseDatos, $CamposTrabajoTable> {
  $$CamposTrabajoTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get clave => $composableBuilder(
    column: $table.clave,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Object?, Object, String> get opcionesJson =>
      $composableBuilder(
        column: $table.opcionesJson,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Object?, Object, String> get defectoJson =>
      $composableBuilder(
        column: $table.defectoJson,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get orden => $composableBuilder(
    column: $table.orden,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CamposTrabajoTableOrderingComposer
    extends Composer<_$BaseDatos, $CamposTrabajoTable> {
  $$CamposTrabajoTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get clave => $composableBuilder(
    column: $table.clave,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get opcionesJson => $composableBuilder(
    column: $table.opcionesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defectoJson => $composableBuilder(
    column: $table.defectoJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orden => $composableBuilder(
    column: $table.orden,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CamposTrabajoTableAnnotationComposer
    extends Composer<_$BaseDatos, $CamposTrabajoTable> {
  $$CamposTrabajoTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get clave =>
      $composableBuilder(column: $table.clave, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Object?, String> get opcionesJson =>
      $composableBuilder(
        column: $table.opcionesJson,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<Object?, String> get defectoJson =>
      $composableBuilder(
        column: $table.defectoJson,
        builder: (column) => column,
      );

  GeneratedColumn<int> get orden =>
      $composableBuilder(column: $table.orden, builder: (column) => column);
}

class $$CamposTrabajoTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $CamposTrabajoTable,
          FilaCampoTrabajo,
          $$CamposTrabajoTableFilterComposer,
          $$CamposTrabajoTableOrderingComposer,
          $$CamposTrabajoTableAnnotationComposer,
          $$CamposTrabajoTableCreateCompanionBuilder,
          $$CamposTrabajoTableUpdateCompanionBuilder,
          (
            FilaCampoTrabajo,
            BaseReferences<_$BaseDatos, $CamposTrabajoTable, FilaCampoTrabajo>,
          ),
          FilaCampoTrabajo,
          PrefetchHooks Function()
        > {
  $$CamposTrabajoTableTableManager(_$BaseDatos db, $CamposTrabajoTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CamposTrabajoTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CamposTrabajoTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CamposTrabajoTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> clave = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<String> tipo = const Value.absent(),
                Value<Object?> opcionesJson = const Value.absent(),
                Value<Object?> defectoJson = const Value.absent(),
                Value<int> orden = const Value.absent(),
              }) => CamposTrabajoCompanion(
                id: id,
                clave: clave,
                nombre: nombre,
                tipo: tipo,
                opcionesJson: opcionesJson,
                defectoJson: defectoJson,
                orden: orden,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String clave,
                required String nombre,
                required String tipo,
                Value<Object?> opcionesJson = const Value.absent(),
                Value<Object?> defectoJson = const Value.absent(),
                Value<int> orden = const Value.absent(),
              }) => CamposTrabajoCompanion.insert(
                id: id,
                clave: clave,
                nombre: nombre,
                tipo: tipo,
                opcionesJson: opcionesJson,
                defectoJson: defectoJson,
                orden: orden,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CamposTrabajoTable, FilaCampoTrabajo>(table),
                  BaseReferences<
                    _$BaseDatos,
                    $CamposTrabajoTable,
                    FilaCampoTrabajo
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CamposTrabajoTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $CamposTrabajoTable,
      FilaCampoTrabajo,
      $$CamposTrabajoTableFilterComposer,
      $$CamposTrabajoTableOrderingComposer,
      $$CamposTrabajoTableAnnotationComposer,
      $$CamposTrabajoTableCreateCompanionBuilder,
      $$CamposTrabajoTableUpdateCompanionBuilder,
      (
        FilaCampoTrabajo,
        BaseReferences<_$BaseDatos, $CamposTrabajoTable, FilaCampoTrabajo>,
      ),
      FilaCampoTrabajo,
      PrefetchHooks Function()
    >;
typedef $$RecetasTableCreateCompanionBuilder = RecetasCompanion Function({
  Value<int> id,
  required String clave,
  required int version,
  required String nombre,
  required Map<String, Object?> documentoJson,
  Value<bool> esEjemplo,
  Value<bool> archivada,
  required DateTime creadaEn,
});
typedef $$RecetasTableUpdateCompanionBuilder = RecetasCompanion Function({
  Value<int> id,
  Value<String> clave,
  Value<int> version,
  Value<String> nombre,
  Value<Map<String, Object?>> documentoJson,
  Value<bool> esEjemplo,
  Value<bool> archivada,
  Value<DateTime> creadaEn,
});

class $$RecetasTableFilterComposer
    extends Composer<_$BaseDatos, $RecetasTable> {
  $$RecetasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get clave => $composableBuilder(
    column: $table.clave,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    Map<String, Object?>,
    Map<String, Object>,
    String
  >
  get documentoJson => $composableBuilder(
    column: $table.documentoJson,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get esEjemplo => $composableBuilder(
    column: $table.esEjemplo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get archivada => $composableBuilder(
    column: $table.archivada,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get creadaEn =>
      $composableBuilder(
        column: $table.creadaEn,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$RecetasTableOrderingComposer
    extends Composer<_$BaseDatos, $RecetasTable> {
  $$RecetasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get clave => $composableBuilder(
    column: $table.clave,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get documentoJson => $composableBuilder(
    column: $table.documentoJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get esEjemplo => $composableBuilder(
    column: $table.esEjemplo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get archivada => $composableBuilder(
    column: $table.archivada,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get creadaEn => $composableBuilder(
    column: $table.creadaEn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecetasTableAnnotationComposer
    extends Composer<_$BaseDatos, $RecetasTable> {
  $$RecetasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get clave =>
      $composableBuilder(column: $table.clave, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Map<String, Object?>, String>
  get documentoJson => $composableBuilder(
    column: $table.documentoJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get esEjemplo =>
      $composableBuilder(column: $table.esEjemplo, builder: (column) => column);

  GeneratedColumn<bool> get archivada =>
      $composableBuilder(column: $table.archivada, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, String> get creadaEn =>
      $composableBuilder(column: $table.creadaEn, builder: (column) => column);
}

class $$RecetasTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $RecetasTable,
          FilaReceta,
          $$RecetasTableFilterComposer,
          $$RecetasTableOrderingComposer,
          $$RecetasTableAnnotationComposer,
          $$RecetasTableCreateCompanionBuilder,
          $$RecetasTableUpdateCompanionBuilder,
          (FilaReceta, BaseReferences<_$BaseDatos, $RecetasTable, FilaReceta>),
          FilaReceta,
          PrefetchHooks Function()
        > {
  $$RecetasTableTableManager(_$BaseDatos db, $RecetasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecetasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecetasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecetasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> clave = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<Map<String, Object?>> documentoJson =
                    const Value.absent(),
                Value<bool> esEjemplo = const Value.absent(),
                Value<bool> archivada = const Value.absent(),
                Value<DateTime> creadaEn = const Value.absent(),
              }) => RecetasCompanion(
                id: id,
                clave: clave,
                version: version,
                nombre: nombre,
                documentoJson: documentoJson,
                esEjemplo: esEjemplo,
                archivada: archivada,
                creadaEn: creadaEn,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String clave,
                required int version,
                required String nombre,
                required Map<String, Object?> documentoJson,
                Value<bool> esEjemplo = const Value.absent(),
                Value<bool> archivada = const Value.absent(),
                required DateTime creadaEn,
              }) => RecetasCompanion.insert(
                id: id,
                clave: clave,
                version: version,
                nombre: nombre,
                documentoJson: documentoJson,
                esEjemplo: esEjemplo,
                archivada: archivada,
                creadaEn: creadaEn,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecetasTable, FilaReceta>(table),
                  BaseReferences<_$BaseDatos, $RecetasTable, FilaReceta>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RecetasTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $RecetasTable,
      FilaReceta,
      $$RecetasTableFilterComposer,
      $$RecetasTableOrderingComposer,
      $$RecetasTableAnnotationComposer,
      $$RecetasTableCreateCompanionBuilder,
      $$RecetasTableUpdateCompanionBuilder,
      (FilaReceta, BaseReferences<_$BaseDatos, $RecetasTable, FilaReceta>),
      FilaReceta,
      PrefetchHooks Function()
    >;
typedef $$RecetaPorPlantillaTableCreateCompanionBuilder =
    RecetaPorPlantillaCompanion Function({
      required String plantilla,
      required String recetaClave,
      Value<int> rowid,
    });
typedef $$RecetaPorPlantillaTableUpdateCompanionBuilder =
    RecetaPorPlantillaCompanion Function({
      Value<String> plantilla,
      Value<String> recetaClave,
      Value<int> rowid,
    });

class $$RecetaPorPlantillaTableFilterComposer
    extends Composer<_$BaseDatos, $RecetaPorPlantillaTable> {
  $$RecetaPorPlantillaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get plantilla => $composableBuilder(
    column: $table.plantilla,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recetaClave => $composableBuilder(
    column: $table.recetaClave,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RecetaPorPlantillaTableOrderingComposer
    extends Composer<_$BaseDatos, $RecetaPorPlantillaTable> {
  $$RecetaPorPlantillaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get plantilla => $composableBuilder(
    column: $table.plantilla,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recetaClave => $composableBuilder(
    column: $table.recetaClave,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecetaPorPlantillaTableAnnotationComposer
    extends Composer<_$BaseDatos, $RecetaPorPlantillaTable> {
  $$RecetaPorPlantillaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get plantilla =>
      $composableBuilder(column: $table.plantilla, builder: (column) => column);

  GeneratedColumn<String> get recetaClave => $composableBuilder(
    column: $table.recetaClave,
    builder: (column) => column,
  );
}

class $$RecetaPorPlantillaTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $RecetaPorPlantillaTable,
          FilaRecetaPorPlantilla,
          $$RecetaPorPlantillaTableFilterComposer,
          $$RecetaPorPlantillaTableOrderingComposer,
          $$RecetaPorPlantillaTableAnnotationComposer,
          $$RecetaPorPlantillaTableCreateCompanionBuilder,
          $$RecetaPorPlantillaTableUpdateCompanionBuilder,
          (
            FilaRecetaPorPlantilla,
            BaseReferences<
              _$BaseDatos,
              $RecetaPorPlantillaTable,
              FilaRecetaPorPlantilla
            >,
          ),
          FilaRecetaPorPlantilla,
          PrefetchHooks Function()
        > {
  $$RecetaPorPlantillaTableTableManager(
    _$BaseDatos db,
    $RecetaPorPlantillaTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecetaPorPlantillaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecetaPorPlantillaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecetaPorPlantillaTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> plantilla = const Value.absent(),
                Value<String> recetaClave = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecetaPorPlantillaCompanion(
                plantilla: plantilla,
                recetaClave: recetaClave,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String plantilla,
                required String recetaClave,
                Value<int> rowid = const Value.absent(),
              }) => RecetaPorPlantillaCompanion.insert(
                plantilla: plantilla,
                recetaClave: recetaClave,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecetaPorPlantillaTable, FilaRecetaPorPlantilla>(
                    table,
                  ),
                  BaseReferences<
                    _$BaseDatos,
                    $RecetaPorPlantillaTable,
                    FilaRecetaPorPlantilla
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RecetaPorPlantillaTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $RecetaPorPlantillaTable,
      FilaRecetaPorPlantilla,
      $$RecetaPorPlantillaTableFilterComposer,
      $$RecetaPorPlantillaTableOrderingComposer,
      $$RecetaPorPlantillaTableAnnotationComposer,
      $$RecetaPorPlantillaTableCreateCompanionBuilder,
      $$RecetaPorPlantillaTableUpdateCompanionBuilder,
      (
        FilaRecetaPorPlantilla,
        BaseReferences<
          _$BaseDatos,
          $RecetaPorPlantillaTable,
          FilaRecetaPorPlantilla
        >,
      ),
      FilaRecetaPorPlantilla,
      PrefetchHooks Function()
    >;
typedef $$ClientesTableCreateCompanionBuilder = ClientesCompanion Function({
  Value<int> id,
  required String nombre,
  Value<String?> telefono,
  Value<String?> direccion,
  Value<String?> notas,
});
typedef $$ClientesTableUpdateCompanionBuilder = ClientesCompanion Function({
  Value<int> id,
  Value<String> nombre,
  Value<String?> telefono,
  Value<String?> direccion,
  Value<String?> notas,
});

final class $$ClientesTableReferences
    extends BaseReferences<_$BaseDatos, $ClientesTable, FilaCliente> {
  $$ClientesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ProyectosTable, List<FilaProyecto>>
  _proyectosRefsTable(_$BaseDatos db) => MultiTypedResultKey.fromTable(
    db.proyectos,
    aliasName: 'clientes__id__proyectos__cliente_id',
  );

  $$ProyectosTableProcessedTableManager get proyectosRefs {
    final manager = $$ProyectosTableTableManager(
      $_db,
      $_db.proyectos,
    ).filter((f) => f.clienteId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_proyectosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ClientesTableFilterComposer
    extends Composer<_$BaseDatos, $ClientesTable> {
  $$ClientesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get telefono => $composableBuilder(
    column: $table.telefono,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get direccion => $composableBuilder(
    column: $table.direccion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notas => $composableBuilder(
    column: $table.notas,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> proyectosRefs(
    Expression<bool> Function($$ProyectosTableFilterComposer f) f,
  ) {
    final $$ProyectosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.proyectos,
      getReferencedColumn: (t) => t.clienteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProyectosTableFilterComposer(
            $db: $db,
            $table: $db.proyectos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ClientesTableOrderingComposer
    extends Composer<_$BaseDatos, $ClientesTable> {
  $$ClientesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get telefono => $composableBuilder(
    column: $table.telefono,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get direccion => $composableBuilder(
    column: $table.direccion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notas => $composableBuilder(
    column: $table.notas,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ClientesTableAnnotationComposer
    extends Composer<_$BaseDatos, $ClientesTable> {
  $$ClientesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<String> get telefono =>
      $composableBuilder(column: $table.telefono, builder: (column) => column);

  GeneratedColumn<String> get direccion =>
      $composableBuilder(column: $table.direccion, builder: (column) => column);

  GeneratedColumn<String> get notas =>
      $composableBuilder(column: $table.notas, builder: (column) => column);

  Expression<T> proyectosRefs<T extends Object>(
    Expression<T> Function($$ProyectosTableAnnotationComposer a) f,
  ) {
    final $$ProyectosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.proyectos,
      getReferencedColumn: (t) => t.clienteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProyectosTableAnnotationComposer(
            $db: $db,
            $table: $db.proyectos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ClientesTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $ClientesTable,
          FilaCliente,
          $$ClientesTableFilterComposer,
          $$ClientesTableOrderingComposer,
          $$ClientesTableAnnotationComposer,
          $$ClientesTableCreateCompanionBuilder,
          $$ClientesTableUpdateCompanionBuilder,
          (FilaCliente, $$ClientesTableReferences),
          FilaCliente,
          PrefetchHooks Function({bool proyectosRefs})
        > {
  $$ClientesTableTableManager(_$BaseDatos db, $ClientesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ClientesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ClientesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ClientesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<String?> telefono = const Value.absent(),
                Value<String?> direccion = const Value.absent(),
                Value<String?> notas = const Value.absent(),
              }) => ClientesCompanion(
                id: id,
                nombre: nombre,
                telefono: telefono,
                direccion: direccion,
                notas: notas,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nombre,
                Value<String?> telefono = const Value.absent(),
                Value<String?> direccion = const Value.absent(),
                Value<String?> notas = const Value.absent(),
              }) => ClientesCompanion.insert(
                id: id,
                nombre: nombre,
                telefono: telefono,
                direccion: direccion,
                notas: notas,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ClientesTable, FilaCliente>(table),
                  $$ClientesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({proyectosRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (proyectosRefs) db.proyectos],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (proyectosRefs)
                    await $_getPrefetchedDataByColumns<
                      FilaCliente,
                      $ClientesTable,
                      FilaProyecto,
                      $ProyectosTable
                    >(
                      currentTable: table,
                      referencedTable: $$ClientesTableReferences
                          ._proyectosRefsTable(db),
                      managerFromTypedResult: (p0) => $$ClientesTableReferences(
                        db,
                        table,
                        p0,
                      ).proyectosRefs,
                      currentColumn: 'id',
                      referencedColumn: 'cliente_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ClientesTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $ClientesTable,
      FilaCliente,
      $$ClientesTableFilterComposer,
      $$ClientesTableOrderingComposer,
      $$ClientesTableAnnotationComposer,
      $$ClientesTableCreateCompanionBuilder,
      $$ClientesTableUpdateCompanionBuilder,
      (FilaCliente, $$ClientesTableReferences),
      FilaCliente,
      PrefetchHooks Function({bool proyectosRefs})
    >;
typedef $$OpcionesTableCreateCompanionBuilder = OpcionesCompanion Function({
  Value<int> id,
  required int proyectoId,
  required String nombre,
  Value<int> orden,
  required String plantilla,
  required Map<String, Object?> parametrosJson,
  required Map<String, Object?> datosTrabajoJson,
  required Map<String, Object?> ajustesJson,
  required String recetaClave,
  required int recetaVersion,
  Value<String> presentacion,
  Value<String> acabado,
  Value<bool> congelada,
  Value<Map<String, Object?>?> instantaneaJson,
  Value<int?> totalCentavos,
  required DateTime actualizadoEn,
});
typedef $$OpcionesTableUpdateCompanionBuilder = OpcionesCompanion Function({
  Value<int> id,
  Value<int> proyectoId,
  Value<String> nombre,
  Value<int> orden,
  Value<String> plantilla,
  Value<Map<String, Object?>> parametrosJson,
  Value<Map<String, Object?>> datosTrabajoJson,
  Value<Map<String, Object?>> ajustesJson,
  Value<String> recetaClave,
  Value<int> recetaVersion,
  Value<String> presentacion,
  Value<String> acabado,
  Value<bool> congelada,
  Value<Map<String, Object?>?> instantaneaJson,
  Value<int?> totalCentavos,
  Value<DateTime> actualizadoEn,
});

final class $$OpcionesTableReferences
    extends BaseReferences<_$BaseDatos, $OpcionesTable, FilaOpcion> {
  $$OpcionesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProyectosTable _proyectoIdTable(_$BaseDatos db) =>
      db.proyectos.createAlias('opciones__proyecto_id__proyectos__id');

  $$ProyectosTableProcessedTableManager get proyectoId {
    final $_column = $_itemColumn<int>('proyecto_id')!;

    final manager = $$ProyectosTableTableManager(
      $_db,
      $_db.proyectos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_proyectoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ProyectosTable, List<FilaProyecto>>
  _proyectosRefsTable(_$BaseDatos db) => MultiTypedResultKey.fromTable(
    db.proyectos,
    aliasName: 'opciones__id__proyectos__opcion_elegida_id',
  );

  $$ProyectosTableProcessedTableManager get proyectosRefs {
    final manager = $$ProyectosTableTableManager(
      $_db,
      $_db.proyectos,
    ).filter((f) => f.opcionElegidaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_proyectosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FotosTable, List<FilaFoto>> _fotosRefsTable(
    _$BaseDatos db,
  ) => MultiTypedResultKey.fromTable(
    db.fotos,
    aliasName: 'opciones__id__fotos__opcion_id',
  );

  $$FotosTableProcessedTableManager get fotosRefs {
    final manager = $$FotosTableTableManager(
      $_db,
      $_db.fotos,
    ).filter((f) => f.opcionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_fotosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$OpcionesTableFilterComposer
    extends Composer<_$BaseDatos, $OpcionesTable> {
  $$OpcionesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get orden => $composableBuilder(
    column: $table.orden,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get plantilla => $composableBuilder(
    column: $table.plantilla,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    Map<String, Object?>,
    Map<String, Object>,
    String
  >
  get parametrosJson => $composableBuilder(
    column: $table.parametrosJson,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<
    Map<String, Object?>,
    Map<String, Object>,
    String
  >
  get datosTrabajoJson => $composableBuilder(
    column: $table.datosTrabajoJson,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<
    Map<String, Object?>,
    Map<String, Object>,
    String
  >
  get ajustesJson => $composableBuilder(
    column: $table.ajustesJson,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get recetaClave => $composableBuilder(
    column: $table.recetaClave,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recetaVersion => $composableBuilder(
    column: $table.recetaVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get presentacion => $composableBuilder(
    column: $table.presentacion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get acabado => $composableBuilder(
    column: $table.acabado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get congelada => $composableBuilder(
    column: $table.congelada,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    Map<String, Object?>?,
    Map<String, Object>?,
    String
  >
  get instantaneaJson => $composableBuilder(
    column: $table.instantaneaJson,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get totalCentavos => $composableBuilder(
    column: $table.totalCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, String>
  get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  $$ProyectosTableFilterComposer get proyectoId {
    final $$ProyectosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.proyectoId,
      referencedTable: $db.proyectos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProyectosTableFilterComposer(
            $db: $db,
            $table: $db.proyectos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> proyectosRefs(
    Expression<bool> Function($$ProyectosTableFilterComposer f) f,
  ) {
    final $$ProyectosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.proyectos,
      getReferencedColumn: (t) => t.opcionElegidaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProyectosTableFilterComposer(
            $db: $db,
            $table: $db.proyectos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> fotosRefs(
    Expression<bool> Function($$FotosTableFilterComposer f) f,
  ) {
    final $$FotosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fotos,
      getReferencedColumn: (t) => t.opcionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FotosTableFilterComposer(
            $db: $db,
            $table: $db.fotos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$OpcionesTableOrderingComposer
    extends Composer<_$BaseDatos, $OpcionesTable> {
  $$OpcionesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orden => $composableBuilder(
    column: $table.orden,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get plantilla => $composableBuilder(
    column: $table.plantilla,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parametrosJson => $composableBuilder(
    column: $table.parametrosJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get datosTrabajoJson => $composableBuilder(
    column: $table.datosTrabajoJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ajustesJson => $composableBuilder(
    column: $table.ajustesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recetaClave => $composableBuilder(
    column: $table.recetaClave,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recetaVersion => $composableBuilder(
    column: $table.recetaVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get presentacion => $composableBuilder(
    column: $table.presentacion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get acabado => $composableBuilder(
    column: $table.acabado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get congelada => $composableBuilder(
    column: $table.congelada,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get instantaneaJson => $composableBuilder(
    column: $table.instantaneaJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalCentavos => $composableBuilder(
    column: $table.totalCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProyectosTableOrderingComposer get proyectoId {
    final $$ProyectosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.proyectoId,
      referencedTable: $db.proyectos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProyectosTableOrderingComposer(
            $db: $db,
            $table: $db.proyectos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OpcionesTableAnnotationComposer
    extends Composer<_$BaseDatos, $OpcionesTable> {
  $$OpcionesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<int> get orden =>
      $composableBuilder(column: $table.orden, builder: (column) => column);

  GeneratedColumn<String> get plantilla =>
      $composableBuilder(column: $table.plantilla, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Map<String, Object?>, String>
  get parametrosJson => $composableBuilder(
    column: $table.parametrosJson,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Map<String, Object?>, String>
  get datosTrabajoJson => $composableBuilder(
    column: $table.datosTrabajoJson,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Map<String, Object?>, String>
  get ajustesJson => $composableBuilder(
    column: $table.ajustesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get recetaClave => $composableBuilder(
    column: $table.recetaClave,
    builder: (column) => column,
  );

  GeneratedColumn<int> get recetaVersion => $composableBuilder(
    column: $table.recetaVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get presentacion => $composableBuilder(
    column: $table.presentacion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get acabado =>
      $composableBuilder(column: $table.acabado, builder: (column) => column);

  GeneratedColumn<bool> get congelada =>
      $composableBuilder(column: $table.congelada, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Map<String, Object?>?, String>
  get instantaneaJson => $composableBuilder(
    column: $table.instantaneaJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalCentavos => $composableBuilder(
    column: $table.totalCentavos,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime, String> get actualizadoEn =>
      $composableBuilder(
        column: $table.actualizadoEn,
        builder: (column) => column,
      );

  $$ProyectosTableAnnotationComposer get proyectoId {
    final $$ProyectosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.proyectoId,
      referencedTable: $db.proyectos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProyectosTableAnnotationComposer(
            $db: $db,
            $table: $db.proyectos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> proyectosRefs<T extends Object>(
    Expression<T> Function($$ProyectosTableAnnotationComposer a) f,
  ) {
    final $$ProyectosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.proyectos,
      getReferencedColumn: (t) => t.opcionElegidaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProyectosTableAnnotationComposer(
            $db: $db,
            $table: $db.proyectos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> fotosRefs<T extends Object>(
    Expression<T> Function($$FotosTableAnnotationComposer a) f,
  ) {
    final $$FotosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fotos,
      getReferencedColumn: (t) => t.opcionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FotosTableAnnotationComposer(
            $db: $db,
            $table: $db.fotos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$OpcionesTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $OpcionesTable,
          FilaOpcion,
          $$OpcionesTableFilterComposer,
          $$OpcionesTableOrderingComposer,
          $$OpcionesTableAnnotationComposer,
          $$OpcionesTableCreateCompanionBuilder,
          $$OpcionesTableUpdateCompanionBuilder,
          (FilaOpcion, $$OpcionesTableReferences),
          FilaOpcion,
          PrefetchHooks Function({
            bool proyectoId,
            bool proyectosRefs,
            bool fotosRefs,
          })
        > {
  $$OpcionesTableTableManager(_$BaseDatos db, $OpcionesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OpcionesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OpcionesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OpcionesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> proyectoId = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<int> orden = const Value.absent(),
                Value<String> plantilla = const Value.absent(),
                Value<Map<String, Object?>> parametrosJson =
                    const Value.absent(),
                Value<Map<String, Object?>> datosTrabajoJson =
                    const Value.absent(),
                Value<Map<String, Object?>> ajustesJson = const Value.absent(),
                Value<String> recetaClave = const Value.absent(),
                Value<int> recetaVersion = const Value.absent(),
                Value<String> presentacion = const Value.absent(),
                Value<String> acabado = const Value.absent(),
                Value<bool> congelada = const Value.absent(),
                Value<Map<String, Object?>?> instantaneaJson =
                    const Value.absent(),
                Value<int?> totalCentavos = const Value.absent(),
                Value<DateTime> actualizadoEn = const Value.absent(),
              }) => OpcionesCompanion(
                id: id,
                proyectoId: proyectoId,
                nombre: nombre,
                orden: orden,
                plantilla: plantilla,
                parametrosJson: parametrosJson,
                datosTrabajoJson: datosTrabajoJson,
                ajustesJson: ajustesJson,
                recetaClave: recetaClave,
                recetaVersion: recetaVersion,
                presentacion: presentacion,
                acabado: acabado,
                congelada: congelada,
                instantaneaJson: instantaneaJson,
                totalCentavos: totalCentavos,
                actualizadoEn: actualizadoEn,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int proyectoId,
                required String nombre,
                Value<int> orden = const Value.absent(),
                required String plantilla,
                required Map<String, Object?> parametrosJson,
                required Map<String, Object?> datosTrabajoJson,
                required Map<String, Object?> ajustesJson,
                required String recetaClave,
                required int recetaVersion,
                Value<String> presentacion = const Value.absent(),
                Value<String> acabado = const Value.absent(),
                Value<bool> congelada = const Value.absent(),
                Value<Map<String, Object?>?> instantaneaJson =
                    const Value.absent(),
                Value<int?> totalCentavos = const Value.absent(),
                required DateTime actualizadoEn,
              }) => OpcionesCompanion.insert(
                id: id,
                proyectoId: proyectoId,
                nombre: nombre,
                orden: orden,
                plantilla: plantilla,
                parametrosJson: parametrosJson,
                datosTrabajoJson: datosTrabajoJson,
                ajustesJson: ajustesJson,
                recetaClave: recetaClave,
                recetaVersion: recetaVersion,
                presentacion: presentacion,
                acabado: acabado,
                congelada: congelada,
                instantaneaJson: instantaneaJson,
                totalCentavos: totalCentavos,
                actualizadoEn: actualizadoEn,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OpcionesTable, FilaOpcion>(table),
                  $$OpcionesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({proyectoId = false, proyectosRefs = false, fotosRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (proyectosRefs) db.proyectos,
                    if (fotosRefs) db.fotos,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (proyectoId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.proyectoId,
                            referencedTable: $$OpcionesTableReferences
                                ._proyectoIdTable(db),
                            referencedColumn: $$OpcionesTableReferences
                                ._proyectoIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (proyectosRefs)
                        await $_getPrefetchedDataByColumns<
                          FilaOpcion,
                          $OpcionesTable,
                          FilaProyecto,
                          $ProyectosTable
                        >(
                          currentTable: table,
                          referencedTable: $$OpcionesTableReferences
                              ._proyectosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$OpcionesTableReferences(
                                db,
                                table,
                                p0,
                              ).proyectosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'opcion_elegida_id',
                          typedResults: items,
                        ),
                      if (fotosRefs)
                        await $_getPrefetchedDataByColumns<
                          FilaOpcion,
                          $OpcionesTable,
                          FilaFoto,
                          $FotosTable
                        >(
                          currentTable: table,
                          referencedTable: $$OpcionesTableReferences
                              ._fotosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$OpcionesTableReferences(
                                db,
                                table,
                                p0,
                              ).fotosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'opcion_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$OpcionesTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $OpcionesTable,
      FilaOpcion,
      $$OpcionesTableFilterComposer,
      $$OpcionesTableOrderingComposer,
      $$OpcionesTableAnnotationComposer,
      $$OpcionesTableCreateCompanionBuilder,
      $$OpcionesTableUpdateCompanionBuilder,
      (FilaOpcion, $$OpcionesTableReferences),
      FilaOpcion,
      PrefetchHooks Function({
        bool proyectoId,
        bool proyectosRefs,
        bool fotosRefs,
      })
    >;
typedef $$ProyectosTableCreateCompanionBuilder = ProyectosCompanion Function({
  Value<int> id,
  required String folio,
  required String titulo,
  required String tipoRegistro,
  Value<int?> clienteId,
  Value<String?> estado,
  Value<String?> direccionObra,
  Value<String?> notas,
  Value<int?> opcionElegidaId,
  required DateTime creadoEn,
  required DateTime actualizadoEn,
  Value<DateTime?> enviadoEn,
  Value<DateTime?> aprobadoEn,
  Value<DateTime?> terminadoEn,
});
typedef $$ProyectosTableUpdateCompanionBuilder = ProyectosCompanion Function({
  Value<int> id,
  Value<String> folio,
  Value<String> titulo,
  Value<String> tipoRegistro,
  Value<int?> clienteId,
  Value<String?> estado,
  Value<String?> direccionObra,
  Value<String?> notas,
  Value<int?> opcionElegidaId,
  Value<DateTime> creadoEn,
  Value<DateTime> actualizadoEn,
  Value<DateTime?> enviadoEn,
  Value<DateTime?> aprobadoEn,
  Value<DateTime?> terminadoEn,
});

final class $$ProyectosTableReferences
    extends BaseReferences<_$BaseDatos, $ProyectosTable, FilaProyecto> {
  $$ProyectosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ClientesTable _clienteIdTable(_$BaseDatos db) =>
      db.clientes.createAlias('proyectos__cliente_id__clientes__id');

  $$ClientesTableProcessedTableManager? get clienteId {
    final $_column = $_itemColumn<int>('cliente_id');
    if ($_column == null) return null;
    final manager = $$ClientesTableTableManager(
      $_db,
      $_db.clientes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_clienteIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $OpcionesTable _opcionElegidaIdTable(_$BaseDatos db) =>
      db.opciones.createAlias('proyectos__opcion_elegida_id__opciones__id');

  $$OpcionesTableProcessedTableManager? get opcionElegidaId {
    final $_column = $_itemColumn<int>('opcion_elegida_id');
    if ($_column == null) return null;
    final manager = $$OpcionesTableTableManager(
      $_db,
      $_db.opciones,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_opcionElegidaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$OpcionesTable, List<FilaOpcion>>
  _opcionesRefsTable(_$BaseDatos db) => MultiTypedResultKey.fromTable(
    db.opciones,
    aliasName: 'proyectos__id__opciones__proyecto_id',
  );

  $$OpcionesTableProcessedTableManager get opcionesRefs {
    final manager = $$OpcionesTableTableManager(
      $_db,
      $_db.opciones,
    ).filter((f) => f.proyectoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_opcionesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FotosTable, List<FilaFoto>> _fotosRefsTable(
    _$BaseDatos db,
  ) => MultiTypedResultKey.fromTable(
    db.fotos,
    aliasName: 'proyectos__id__fotos__proyecto_id',
  );

  $$FotosTableProcessedTableManager get fotosRefs {
    final manager = $$FotosTableTableManager(
      $_db,
      $_db.fotos,
    ).filter((f) => f.proyectoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_fotosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RegistrosHorasTable, List<FilaRegistroHoras>>
  _registrosHorasRefsTable(_$BaseDatos db) => MultiTypedResultKey.fromTable(
    db.registrosHoras,
    aliasName: 'proyectos__id__registros_horas__proyecto_id',
  );

  $$RegistrosHorasTableProcessedTableManager get registrosHorasRefs {
    final manager = $$RegistrosHorasTableTableManager(
      $_db,
      $_db.registrosHoras,
    ).filter((f) => f.proyectoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_registrosHorasRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ProyectosTableFilterComposer
    extends Composer<_$BaseDatos, $ProyectosTable> {
  $$ProyectosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get folio => $composableBuilder(
    column: $table.folio,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titulo => $composableBuilder(
    column: $table.titulo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipoRegistro => $composableBuilder(
    column: $table.tipoRegistro,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get direccionObra => $composableBuilder(
    column: $table.direccionObra,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notas => $composableBuilder(
    column: $table.notas,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get creadoEn =>
      $composableBuilder(
        column: $table.creadoEn,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, String>
  get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, String> get enviadoEn =>
      $composableBuilder(
        column: $table.enviadoEn,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, String> get aprobadoEn =>
      $composableBuilder(
        column: $table.aprobadoEn,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, String> get terminadoEn =>
      $composableBuilder(
        column: $table.terminadoEn,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$ClientesTableFilterComposer get clienteId {
    final $$ClientesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.clienteId,
      referencedTable: $db.clientes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClientesTableFilterComposer(
            $db: $db,
            $table: $db.clientes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$OpcionesTableFilterComposer get opcionElegidaId {
    final $$OpcionesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.opcionElegidaId,
      referencedTable: $db.opciones,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OpcionesTableFilterComposer(
            $db: $db,
            $table: $db.opciones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> opcionesRefs(
    Expression<bool> Function($$OpcionesTableFilterComposer f) f,
  ) {
    final $$OpcionesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.opciones,
      getReferencedColumn: (t) => t.proyectoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OpcionesTableFilterComposer(
            $db: $db,
            $table: $db.opciones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> fotosRefs(
    Expression<bool> Function($$FotosTableFilterComposer f) f,
  ) {
    final $$FotosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fotos,
      getReferencedColumn: (t) => t.proyectoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FotosTableFilterComposer(
            $db: $db,
            $table: $db.fotos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> registrosHorasRefs(
    Expression<bool> Function($$RegistrosHorasTableFilterComposer f) f,
  ) {
    final $$RegistrosHorasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.registrosHoras,
      getReferencedColumn: (t) => t.proyectoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RegistrosHorasTableFilterComposer(
            $db: $db,
            $table: $db.registrosHoras,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProyectosTableOrderingComposer
    extends Composer<_$BaseDatos, $ProyectosTable> {
  $$ProyectosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get folio => $composableBuilder(
    column: $table.folio,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titulo => $composableBuilder(
    column: $table.titulo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipoRegistro => $composableBuilder(
    column: $table.tipoRegistro,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get direccionObra => $composableBuilder(
    column: $table.direccionObra,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notas => $composableBuilder(
    column: $table.notas,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get enviadoEn => $composableBuilder(
    column: $table.enviadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aprobadoEn => $composableBuilder(
    column: $table.aprobadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get terminadoEn => $composableBuilder(
    column: $table.terminadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  $$ClientesTableOrderingComposer get clienteId {
    final $$ClientesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.clienteId,
      referencedTable: $db.clientes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClientesTableOrderingComposer(
            $db: $db,
            $table: $db.clientes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$OpcionesTableOrderingComposer get opcionElegidaId {
    final $$OpcionesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.opcionElegidaId,
      referencedTable: $db.opciones,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OpcionesTableOrderingComposer(
            $db: $db,
            $table: $db.opciones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProyectosTableAnnotationComposer
    extends Composer<_$BaseDatos, $ProyectosTable> {
  $$ProyectosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get folio =>
      $composableBuilder(column: $table.folio, builder: (column) => column);

  GeneratedColumn<String> get titulo =>
      $composableBuilder(column: $table.titulo, builder: (column) => column);

  GeneratedColumn<String> get tipoRegistro => $composableBuilder(
    column: $table.tipoRegistro,
    builder: (column) => column,
  );

  GeneratedColumn<String> get estado =>
      $composableBuilder(column: $table.estado, builder: (column) => column);

  GeneratedColumn<String> get direccionObra => $composableBuilder(
    column: $table.direccionObra,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notas =>
      $composableBuilder(column: $table.notas, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, String> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, String> get actualizadoEn =>
      $composableBuilder(
        column: $table.actualizadoEn,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<DateTime?, String> get enviadoEn =>
      $composableBuilder(column: $table.enviadoEn, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, String> get aprobadoEn =>
      $composableBuilder(
        column: $table.aprobadoEn,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<DateTime?, String> get terminadoEn =>
      $composableBuilder(
        column: $table.terminadoEn,
        builder: (column) => column,
      );

  $$ClientesTableAnnotationComposer get clienteId {
    final $$ClientesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.clienteId,
      referencedTable: $db.clientes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClientesTableAnnotationComposer(
            $db: $db,
            $table: $db.clientes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$OpcionesTableAnnotationComposer get opcionElegidaId {
    final $$OpcionesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.opcionElegidaId,
      referencedTable: $db.opciones,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OpcionesTableAnnotationComposer(
            $db: $db,
            $table: $db.opciones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> opcionesRefs<T extends Object>(
    Expression<T> Function($$OpcionesTableAnnotationComposer a) f,
  ) {
    final $$OpcionesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.opciones,
      getReferencedColumn: (t) => t.proyectoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OpcionesTableAnnotationComposer(
            $db: $db,
            $table: $db.opciones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> fotosRefs<T extends Object>(
    Expression<T> Function($$FotosTableAnnotationComposer a) f,
  ) {
    final $$FotosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fotos,
      getReferencedColumn: (t) => t.proyectoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FotosTableAnnotationComposer(
            $db: $db,
            $table: $db.fotos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> registrosHorasRefs<T extends Object>(
    Expression<T> Function($$RegistrosHorasTableAnnotationComposer a) f,
  ) {
    final $$RegistrosHorasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.registrosHoras,
      getReferencedColumn: (t) => t.proyectoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RegistrosHorasTableAnnotationComposer(
            $db: $db,
            $table: $db.registrosHoras,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProyectosTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $ProyectosTable,
          FilaProyecto,
          $$ProyectosTableFilterComposer,
          $$ProyectosTableOrderingComposer,
          $$ProyectosTableAnnotationComposer,
          $$ProyectosTableCreateCompanionBuilder,
          $$ProyectosTableUpdateCompanionBuilder,
          (FilaProyecto, $$ProyectosTableReferences),
          FilaProyecto,
          PrefetchHooks Function({
            bool clienteId,
            bool opcionElegidaId,
            bool opcionesRefs,
            bool fotosRefs,
            bool registrosHorasRefs,
          })
        > {
  $$ProyectosTableTableManager(_$BaseDatos db, $ProyectosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProyectosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProyectosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProyectosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> folio = const Value.absent(),
                Value<String> titulo = const Value.absent(),
                Value<String> tipoRegistro = const Value.absent(),
                Value<int?> clienteId = const Value.absent(),
                Value<String?> estado = const Value.absent(),
                Value<String?> direccionObra = const Value.absent(),
                Value<String?> notas = const Value.absent(),
                Value<int?> opcionElegidaId = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
                Value<DateTime> actualizadoEn = const Value.absent(),
                Value<DateTime?> enviadoEn = const Value.absent(),
                Value<DateTime?> aprobadoEn = const Value.absent(),
                Value<DateTime?> terminadoEn = const Value.absent(),
              }) => ProyectosCompanion(
                id: id,
                folio: folio,
                titulo: titulo,
                tipoRegistro: tipoRegistro,
                clienteId: clienteId,
                estado: estado,
                direccionObra: direccionObra,
                notas: notas,
                opcionElegidaId: opcionElegidaId,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                enviadoEn: enviadoEn,
                aprobadoEn: aprobadoEn,
                terminadoEn: terminadoEn,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String folio,
                required String titulo,
                required String tipoRegistro,
                Value<int?> clienteId = const Value.absent(),
                Value<String?> estado = const Value.absent(),
                Value<String?> direccionObra = const Value.absent(),
                Value<String?> notas = const Value.absent(),
                Value<int?> opcionElegidaId = const Value.absent(),
                required DateTime creadoEn,
                required DateTime actualizadoEn,
                Value<DateTime?> enviadoEn = const Value.absent(),
                Value<DateTime?> aprobadoEn = const Value.absent(),
                Value<DateTime?> terminadoEn = const Value.absent(),
              }) => ProyectosCompanion.insert(
                id: id,
                folio: folio,
                titulo: titulo,
                tipoRegistro: tipoRegistro,
                clienteId: clienteId,
                estado: estado,
                direccionObra: direccionObra,
                notas: notas,
                opcionElegidaId: opcionElegidaId,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                enviadoEn: enviadoEn,
                aprobadoEn: aprobadoEn,
                terminadoEn: terminadoEn,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProyectosTable, FilaProyecto>(table),
                  $$ProyectosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                clienteId = false,
                opcionElegidaId = false,
                opcionesRefs = false,
                fotosRefs = false,
                registrosHorasRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (opcionesRefs) db.opciones,
                    if (fotosRefs) db.fotos,
                    if (registrosHorasRefs) db.registrosHoras,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (clienteId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.clienteId,
                            referencedTable: $$ProyectosTableReferences
                                ._clienteIdTable(db),
                            referencedColumn: $$ProyectosTableReferences
                                ._clienteIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (opcionElegidaId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.opcionElegidaId,
                            referencedTable: $$ProyectosTableReferences
                                ._opcionElegidaIdTable(db),
                            referencedColumn: $$ProyectosTableReferences
                                ._opcionElegidaIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (opcionesRefs)
                        await $_getPrefetchedDataByColumns<
                          FilaProyecto,
                          $ProyectosTable,
                          FilaOpcion,
                          $OpcionesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProyectosTableReferences
                              ._opcionesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProyectosTableReferences(
                                db,
                                table,
                                p0,
                              ).opcionesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'proyecto_id',
                          typedResults: items,
                        ),
                      if (fotosRefs)
                        await $_getPrefetchedDataByColumns<
                          FilaProyecto,
                          $ProyectosTable,
                          FilaFoto,
                          $FotosTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProyectosTableReferences
                              ._fotosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProyectosTableReferences(
                                db,
                                table,
                                p0,
                              ).fotosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'proyecto_id',
                          typedResults: items,
                        ),
                      if (registrosHorasRefs)
                        await $_getPrefetchedDataByColumns<
                          FilaProyecto,
                          $ProyectosTable,
                          FilaRegistroHoras,
                          $RegistrosHorasTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProyectosTableReferences
                              ._registrosHorasRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProyectosTableReferences(
                                db,
                                table,
                                p0,
                              ).registrosHorasRefs,
                          currentColumn: 'id',
                          referencedColumn: 'proyecto_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ProyectosTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $ProyectosTable,
      FilaProyecto,
      $$ProyectosTableFilterComposer,
      $$ProyectosTableOrderingComposer,
      $$ProyectosTableAnnotationComposer,
      $$ProyectosTableCreateCompanionBuilder,
      $$ProyectosTableUpdateCompanionBuilder,
      (FilaProyecto, $$ProyectosTableReferences),
      FilaProyecto,
      PrefetchHooks Function({
        bool clienteId,
        bool opcionElegidaId,
        bool opcionesRefs,
        bool fotosRefs,
        bool registrosHorasRefs,
      })
    >;
typedef $$FotosTableCreateCompanionBuilder = FotosCompanion Function({
  Value<int> id,
  required int proyectoId,
  Value<int?> opcionId,
  required String tipo,
  required String ruta,
  Value<Map<String, Object?>?> datosJson,
  required DateTime creadaEn,
});
typedef $$FotosTableUpdateCompanionBuilder = FotosCompanion Function({
  Value<int> id,
  Value<int> proyectoId,
  Value<int?> opcionId,
  Value<String> tipo,
  Value<String> ruta,
  Value<Map<String, Object?>?> datosJson,
  Value<DateTime> creadaEn,
});

final class $$FotosTableReferences
    extends BaseReferences<_$BaseDatos, $FotosTable, FilaFoto> {
  $$FotosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProyectosTable _proyectoIdTable(_$BaseDatos db) =>
      db.proyectos.createAlias('fotos__proyecto_id__proyectos__id');

  $$ProyectosTableProcessedTableManager get proyectoId {
    final $_column = $_itemColumn<int>('proyecto_id')!;

    final manager = $$ProyectosTableTableManager(
      $_db,
      $_db.proyectos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_proyectoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $OpcionesTable _opcionIdTable(_$BaseDatos db) =>
      db.opciones.createAlias('fotos__opcion_id__opciones__id');

  $$OpcionesTableProcessedTableManager? get opcionId {
    final $_column = $_itemColumn<int>('opcion_id');
    if ($_column == null) return null;
    final manager = $$OpcionesTableTableManager(
      $_db,
      $_db.opciones,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_opcionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$FotosTableFilterComposer extends Composer<_$BaseDatos, $FotosTable> {
  $$FotosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ruta => $composableBuilder(
    column: $table.ruta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    Map<String, Object?>?,
    Map<String, Object>?,
    String
  >
  get datosJson => $composableBuilder(
    column: $table.datosJson,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get creadaEn =>
      $composableBuilder(
        column: $table.creadaEn,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$ProyectosTableFilterComposer get proyectoId {
    final $$ProyectosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.proyectoId,
      referencedTable: $db.proyectos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProyectosTableFilterComposer(
            $db: $db,
            $table: $db.proyectos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$OpcionesTableFilterComposer get opcionId {
    final $$OpcionesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.opcionId,
      referencedTable: $db.opciones,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OpcionesTableFilterComposer(
            $db: $db,
            $table: $db.opciones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FotosTableOrderingComposer extends Composer<_$BaseDatos, $FotosTable> {
  $$FotosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ruta => $composableBuilder(
    column: $table.ruta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get datosJson => $composableBuilder(
    column: $table.datosJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get creadaEn => $composableBuilder(
    column: $table.creadaEn,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProyectosTableOrderingComposer get proyectoId {
    final $$ProyectosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.proyectoId,
      referencedTable: $db.proyectos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProyectosTableOrderingComposer(
            $db: $db,
            $table: $db.proyectos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$OpcionesTableOrderingComposer get opcionId {
    final $$OpcionesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.opcionId,
      referencedTable: $db.opciones,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OpcionesTableOrderingComposer(
            $db: $db,
            $table: $db.opciones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FotosTableAnnotationComposer
    extends Composer<_$BaseDatos, $FotosTable> {
  $$FotosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<String> get ruta =>
      $composableBuilder(column: $table.ruta, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Map<String, Object?>?, String>
  get datosJson =>
      $composableBuilder(column: $table.datosJson, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, String> get creadaEn =>
      $composableBuilder(column: $table.creadaEn, builder: (column) => column);

  $$ProyectosTableAnnotationComposer get proyectoId {
    final $$ProyectosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.proyectoId,
      referencedTable: $db.proyectos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProyectosTableAnnotationComposer(
            $db: $db,
            $table: $db.proyectos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$OpcionesTableAnnotationComposer get opcionId {
    final $$OpcionesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.opcionId,
      referencedTable: $db.opciones,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OpcionesTableAnnotationComposer(
            $db: $db,
            $table: $db.opciones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FotosTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $FotosTable,
          FilaFoto,
          $$FotosTableFilterComposer,
          $$FotosTableOrderingComposer,
          $$FotosTableAnnotationComposer,
          $$FotosTableCreateCompanionBuilder,
          $$FotosTableUpdateCompanionBuilder,
          (FilaFoto, $$FotosTableReferences),
          FilaFoto,
          PrefetchHooks Function({bool proyectoId, bool opcionId})
        > {
  $$FotosTableTableManager(_$BaseDatos db, $FotosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FotosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FotosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FotosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> proyectoId = const Value.absent(),
                Value<int?> opcionId = const Value.absent(),
                Value<String> tipo = const Value.absent(),
                Value<String> ruta = const Value.absent(),
                Value<Map<String, Object?>?> datosJson = const Value.absent(),
                Value<DateTime> creadaEn = const Value.absent(),
              }) => FotosCompanion(
                id: id,
                proyectoId: proyectoId,
                opcionId: opcionId,
                tipo: tipo,
                ruta: ruta,
                datosJson: datosJson,
                creadaEn: creadaEn,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int proyectoId,
                Value<int?> opcionId = const Value.absent(),
                required String tipo,
                required String ruta,
                Value<Map<String, Object?>?> datosJson = const Value.absent(),
                required DateTime creadaEn,
              }) => FotosCompanion.insert(
                id: id,
                proyectoId: proyectoId,
                opcionId: opcionId,
                tipo: tipo,
                ruta: ruta,
                datosJson: datosJson,
                creadaEn: creadaEn,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FotosTable, FilaFoto>(table),
                  $$FotosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({proyectoId = false, opcionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (proyectoId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.proyectoId,
                        referencedTable: $$FotosTableReferences
                            ._proyectoIdTable(db),
                        referencedColumn: $$FotosTableReferences
                            ._proyectoIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (opcionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.opcionId,
                        referencedTable: $$FotosTableReferences._opcionIdTable(
                          db,
                        ),
                        referencedColumn: $$FotosTableReferences
                            ._opcionIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$FotosTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $FotosTable,
      FilaFoto,
      $$FotosTableFilterComposer,
      $$FotosTableOrderingComposer,
      $$FotosTableAnnotationComposer,
      $$FotosTableCreateCompanionBuilder,
      $$FotosTableUpdateCompanionBuilder,
      (FilaFoto, $$FotosTableReferences),
      FilaFoto,
      PrefetchHooks Function({bool proyectoId, bool opcionId})
    >;
typedef $$RegistrosHorasTableCreateCompanionBuilder =
    RegistrosHorasCompanion Function({
      Value<int> id,
      required int proyectoId,
      required DateTime fecha,
      required double horas,
      required int personas,
      Value<String?> nota,
    });
typedef $$RegistrosHorasTableUpdateCompanionBuilder =
    RegistrosHorasCompanion Function({
      Value<int> id,
      Value<int> proyectoId,
      Value<DateTime> fecha,
      Value<double> horas,
      Value<int> personas,
      Value<String?> nota,
    });

final class $$RegistrosHorasTableReferences
    extends
        BaseReferences<_$BaseDatos, $RegistrosHorasTable, FilaRegistroHoras> {
  $$RegistrosHorasTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProyectosTable _proyectoIdTable(_$BaseDatos db) =>
      db.proyectos.createAlias('registros_horas__proyecto_id__proyectos__id');

  $$ProyectosTableProcessedTableManager get proyectoId {
    final $_column = $_itemColumn<int>('proyecto_id')!;

    final manager = $$ProyectosTableTableManager(
      $_db,
      $_db.proyectos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_proyectoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RegistrosHorasTableFilterComposer
    extends Composer<_$BaseDatos, $RegistrosHorasTable> {
  $$RegistrosHorasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get fecha =>
      $composableBuilder(
        column: $table.fecha,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<double> get horas => $composableBuilder(
    column: $table.horas,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get personas => $composableBuilder(
    column: $table.personas,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nota => $composableBuilder(
    column: $table.nota,
    builder: (column) => ColumnFilters(column),
  );

  $$ProyectosTableFilterComposer get proyectoId {
    final $$ProyectosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.proyectoId,
      referencedTable: $db.proyectos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProyectosTableFilterComposer(
            $db: $db,
            $table: $db.proyectos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RegistrosHorasTableOrderingComposer
    extends Composer<_$BaseDatos, $RegistrosHorasTable> {
  $$RegistrosHorasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get horas => $composableBuilder(
    column: $table.horas,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get personas => $composableBuilder(
    column: $table.personas,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nota => $composableBuilder(
    column: $table.nota,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProyectosTableOrderingComposer get proyectoId {
    final $$ProyectosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.proyectoId,
      referencedTable: $db.proyectos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProyectosTableOrderingComposer(
            $db: $db,
            $table: $db.proyectos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RegistrosHorasTableAnnotationComposer
    extends Composer<_$BaseDatos, $RegistrosHorasTable> {
  $$RegistrosHorasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, String> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);

  GeneratedColumn<double> get horas =>
      $composableBuilder(column: $table.horas, builder: (column) => column);

  GeneratedColumn<int> get personas =>
      $composableBuilder(column: $table.personas, builder: (column) => column);

  GeneratedColumn<String> get nota =>
      $composableBuilder(column: $table.nota, builder: (column) => column);

  $$ProyectosTableAnnotationComposer get proyectoId {
    final $$ProyectosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.proyectoId,
      referencedTable: $db.proyectos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProyectosTableAnnotationComposer(
            $db: $db,
            $table: $db.proyectos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RegistrosHorasTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $RegistrosHorasTable,
          FilaRegistroHoras,
          $$RegistrosHorasTableFilterComposer,
          $$RegistrosHorasTableOrderingComposer,
          $$RegistrosHorasTableAnnotationComposer,
          $$RegistrosHorasTableCreateCompanionBuilder,
          $$RegistrosHorasTableUpdateCompanionBuilder,
          (FilaRegistroHoras, $$RegistrosHorasTableReferences),
          FilaRegistroHoras,
          PrefetchHooks Function({bool proyectoId})
        > {
  $$RegistrosHorasTableTableManager(_$BaseDatos db, $RegistrosHorasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RegistrosHorasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RegistrosHorasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RegistrosHorasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> proyectoId = const Value.absent(),
                Value<DateTime> fecha = const Value.absent(),
                Value<double> horas = const Value.absent(),
                Value<int> personas = const Value.absent(),
                Value<String?> nota = const Value.absent(),
              }) => RegistrosHorasCompanion(
                id: id,
                proyectoId: proyectoId,
                fecha: fecha,
                horas: horas,
                personas: personas,
                nota: nota,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int proyectoId,
                required DateTime fecha,
                required double horas,
                required int personas,
                Value<String?> nota = const Value.absent(),
              }) => RegistrosHorasCompanion.insert(
                id: id,
                proyectoId: proyectoId,
                fecha: fecha,
                horas: horas,
                personas: personas,
                nota: nota,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RegistrosHorasTable, FilaRegistroHoras>(table),
                  $$RegistrosHorasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({proyectoId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (proyectoId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.proyectoId,
                        referencedTable: $$RegistrosHorasTableReferences
                            ._proyectoIdTable(db),
                        referencedColumn: $$RegistrosHorasTableReferences
                            ._proyectoIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$RegistrosHorasTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $RegistrosHorasTable,
      FilaRegistroHoras,
      $$RegistrosHorasTableFilterComposer,
      $$RegistrosHorasTableOrderingComposer,
      $$RegistrosHorasTableAnnotationComposer,
      $$RegistrosHorasTableCreateCompanionBuilder,
      $$RegistrosHorasTableUpdateCompanionBuilder,
      (FilaRegistroHoras, $$RegistrosHorasTableReferences),
      FilaRegistroHoras,
      PrefetchHooks Function({bool proyectoId})
    >;
typedef $$CasosCalibracionTableCreateCompanionBuilder =
    CasosCalibracionCompanion Function({
      Value<int> id,
      required String nombre,
      required String plantilla,
      required Map<String, Object?> parametrosJson,
      required Map<String, Object?> datosTrabajoJson,
      required int precioCobradoCentavos,
      required DateTime fecha,
      Value<String?> notas,
    });
typedef $$CasosCalibracionTableUpdateCompanionBuilder =
    CasosCalibracionCompanion Function({
      Value<int> id,
      Value<String> nombre,
      Value<String> plantilla,
      Value<Map<String, Object?>> parametrosJson,
      Value<Map<String, Object?>> datosTrabajoJson,
      Value<int> precioCobradoCentavos,
      Value<DateTime> fecha,
      Value<String?> notas,
    });

class $$CasosCalibracionTableFilterComposer
    extends Composer<_$BaseDatos, $CasosCalibracionTable> {
  $$CasosCalibracionTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get plantilla => $composableBuilder(
    column: $table.plantilla,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    Map<String, Object?>,
    Map<String, Object>,
    String
  >
  get parametrosJson => $composableBuilder(
    column: $table.parametrosJson,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<
    Map<String, Object?>,
    Map<String, Object>,
    String
  >
  get datosTrabajoJson => $composableBuilder(
    column: $table.datosTrabajoJson,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get precioCobradoCentavos => $composableBuilder(
    column: $table.precioCobradoCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get fecha =>
      $composableBuilder(
        column: $table.fecha,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get notas => $composableBuilder(
    column: $table.notas,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CasosCalibracionTableOrderingComposer
    extends Composer<_$BaseDatos, $CasosCalibracionTable> {
  $$CasosCalibracionTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get plantilla => $composableBuilder(
    column: $table.plantilla,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parametrosJson => $composableBuilder(
    column: $table.parametrosJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get datosTrabajoJson => $composableBuilder(
    column: $table.datosTrabajoJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get precioCobradoCentavos => $composableBuilder(
    column: $table.precioCobradoCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notas => $composableBuilder(
    column: $table.notas,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CasosCalibracionTableAnnotationComposer
    extends Composer<_$BaseDatos, $CasosCalibracionTable> {
  $$CasosCalibracionTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<String> get plantilla =>
      $composableBuilder(column: $table.plantilla, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Map<String, Object?>, String>
  get parametrosJson => $composableBuilder(
    column: $table.parametrosJson,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Map<String, Object?>, String>
  get datosTrabajoJson => $composableBuilder(
    column: $table.datosTrabajoJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get precioCobradoCentavos => $composableBuilder(
    column: $table.precioCobradoCentavos,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime, String> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);

  GeneratedColumn<String> get notas =>
      $composableBuilder(column: $table.notas, builder: (column) => column);
}

class $$CasosCalibracionTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $CasosCalibracionTable,
          FilaCasoCalibracion,
          $$CasosCalibracionTableFilterComposer,
          $$CasosCalibracionTableOrderingComposer,
          $$CasosCalibracionTableAnnotationComposer,
          $$CasosCalibracionTableCreateCompanionBuilder,
          $$CasosCalibracionTableUpdateCompanionBuilder,
          (
            FilaCasoCalibracion,
            BaseReferences<
              _$BaseDatos,
              $CasosCalibracionTable,
              FilaCasoCalibracion
            >,
          ),
          FilaCasoCalibracion,
          PrefetchHooks Function()
        > {
  $$CasosCalibracionTableTableManager(
    _$BaseDatos db,
    $CasosCalibracionTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CasosCalibracionTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CasosCalibracionTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CasosCalibracionTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<String> plantilla = const Value.absent(),
                Value<Map<String, Object?>> parametrosJson =
                    const Value.absent(),
                Value<Map<String, Object?>> datosTrabajoJson =
                    const Value.absent(),
                Value<int> precioCobradoCentavos = const Value.absent(),
                Value<DateTime> fecha = const Value.absent(),
                Value<String?> notas = const Value.absent(),
              }) => CasosCalibracionCompanion(
                id: id,
                nombre: nombre,
                plantilla: plantilla,
                parametrosJson: parametrosJson,
                datosTrabajoJson: datosTrabajoJson,
                precioCobradoCentavos: precioCobradoCentavos,
                fecha: fecha,
                notas: notas,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nombre,
                required String plantilla,
                required Map<String, Object?> parametrosJson,
                required Map<String, Object?> datosTrabajoJson,
                required int precioCobradoCentavos,
                required DateTime fecha,
                Value<String?> notas = const Value.absent(),
              }) => CasosCalibracionCompanion.insert(
                id: id,
                nombre: nombre,
                plantilla: plantilla,
                parametrosJson: parametrosJson,
                datosTrabajoJson: datosTrabajoJson,
                precioCobradoCentavos: precioCobradoCentavos,
                fecha: fecha,
                notas: notas,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CasosCalibracionTable, FilaCasoCalibracion>(
                    table,
                  ),
                  BaseReferences<
                    _$BaseDatos,
                    $CasosCalibracionTable,
                    FilaCasoCalibracion
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CasosCalibracionTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $CasosCalibracionTable,
      FilaCasoCalibracion,
      $$CasosCalibracionTableFilterComposer,
      $$CasosCalibracionTableOrderingComposer,
      $$CasosCalibracionTableAnnotationComposer,
      $$CasosCalibracionTableCreateCompanionBuilder,
      $$CasosCalibracionTableUpdateCompanionBuilder,
      (
        FilaCasoCalibracion,
        BaseReferences<
          _$BaseDatos,
          $CasosCalibracionTable,
          FilaCasoCalibracion
        >,
      ),
      FilaCasoCalibracion,
      PrefetchHooks Function()
    >;
typedef $$AjustesAppTableCreateCompanionBuilder = AjustesAppCompanion Function({
  required String clave,
  required Object? valorJson,
  Value<int> rowid,
});
typedef $$AjustesAppTableUpdateCompanionBuilder = AjustesAppCompanion Function({
  Value<String> clave,
  Value<Object?> valorJson,
  Value<int> rowid,
});

class $$AjustesAppTableFilterComposer
    extends Composer<_$BaseDatos, $AjustesAppTable> {
  $$AjustesAppTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get clave => $composableBuilder(
    column: $table.clave,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Object?, Object, String> get valorJson =>
      $composableBuilder(
        column: $table.valorJson,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$AjustesAppTableOrderingComposer
    extends Composer<_$BaseDatos, $AjustesAppTable> {
  $$AjustesAppTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get clave => $composableBuilder(
    column: $table.clave,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get valorJson => $composableBuilder(
    column: $table.valorJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AjustesAppTableAnnotationComposer
    extends Composer<_$BaseDatos, $AjustesAppTable> {
  $$AjustesAppTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get clave =>
      $composableBuilder(column: $table.clave, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Object?, String> get valorJson =>
      $composableBuilder(column: $table.valorJson, builder: (column) => column);
}

class $$AjustesAppTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $AjustesAppTable,
          FilaAjuste,
          $$AjustesAppTableFilterComposer,
          $$AjustesAppTableOrderingComposer,
          $$AjustesAppTableAnnotationComposer,
          $$AjustesAppTableCreateCompanionBuilder,
          $$AjustesAppTableUpdateCompanionBuilder,
          (
            FilaAjuste,
            BaseReferences<_$BaseDatos, $AjustesAppTable, FilaAjuste>,
          ),
          FilaAjuste,
          PrefetchHooks Function()
        > {
  $$AjustesAppTableTableManager(_$BaseDatos db, $AjustesAppTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AjustesAppTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AjustesAppTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AjustesAppTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> clave = const Value.absent(),
                Value<Object?> valorJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AjustesAppCompanion(
                clave: clave,
                valorJson: valorJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String clave,
                required Object? valorJson,
                Value<int> rowid = const Value.absent(),
              }) => AjustesAppCompanion.insert(
                clave: clave,
                valorJson: valorJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AjustesAppTable, FilaAjuste>(table),
                  BaseReferences<_$BaseDatos, $AjustesAppTable, FilaAjuste>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AjustesAppTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $AjustesAppTable,
      FilaAjuste,
      $$AjustesAppTableFilterComposer,
      $$AjustesAppTableOrderingComposer,
      $$AjustesAppTableAnnotationComposer,
      $$AjustesAppTableCreateCompanionBuilder,
      $$AjustesAppTableUpdateCompanionBuilder,
      (FilaAjuste, BaseReferences<_$BaseDatos, $AjustesAppTable, FilaAjuste>),
      FilaAjuste,
      PrefetchHooks Function()
    >;

class $BaseDatosManager {
  final _$BaseDatos _db;
  $BaseDatosManager(this._db);
  $$ArticulosTableTableManager get articulos =>
      $$ArticulosTableTableManager(_db, _db.articulos);
  $$HistorialPreciosTableTableManager get historialPrecios =>
      $$HistorialPreciosTableTableManager(_db, _db.historialPrecios);
  $$ParametrosTableTableManager get parametros =>
      $$ParametrosTableTableManager(_db, _db.parametros);
  $$CamposTrabajoTableTableManager get camposTrabajo =>
      $$CamposTrabajoTableTableManager(_db, _db.camposTrabajo);
  $$RecetasTableTableManager get recetas =>
      $$RecetasTableTableManager(_db, _db.recetas);
  $$RecetaPorPlantillaTableTableManager get recetaPorPlantilla =>
      $$RecetaPorPlantillaTableTableManager(_db, _db.recetaPorPlantilla);
  $$ClientesTableTableManager get clientes =>
      $$ClientesTableTableManager(_db, _db.clientes);
  $$OpcionesTableTableManager get opciones =>
      $$OpcionesTableTableManager(_db, _db.opciones);
  $$ProyectosTableTableManager get proyectos =>
      $$ProyectosTableTableManager(_db, _db.proyectos);
  $$FotosTableTableManager get fotos =>
      $$FotosTableTableManager(_db, _db.fotos);
  $$RegistrosHorasTableTableManager get registrosHoras =>
      $$RegistrosHorasTableTableManager(_db, _db.registrosHoras);
  $$CasosCalibracionTableTableManager get casosCalibracion =>
      $$CasosCalibracionTableTableManager(_db, _db.casosCalibracion);
  $$AjustesAppTableTableManager get ajustesApp =>
      $$AjustesAppTableTableManager(_db, _db.ajustesApp);
}
