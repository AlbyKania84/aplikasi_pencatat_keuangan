// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $KategoriTable extends Kategori
    with TableInfo<$KategoriTable, KategoriItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KategoriTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _namaMeta = const VerificationMeta('nama');
  @override
  late final GeneratedColumn<String> nama = GeneratedColumn<String>(
    'nama',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ikonMeta = const VerificationMeta('ikon');
  @override
  late final GeneratedColumn<int> ikon = GeneratedColumn<int>(
    'ikon',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(5),
  );
  @override
  List<GeneratedColumn> get $columns => [id, nama, ikon];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'kategori';
  @override
  VerificationContext validateIntegrity(
    Insertable<KategoriItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nama')) {
      context.handle(
        _namaMeta,
        nama.isAcceptableOrUnknown(data['nama']!, _namaMeta),
      );
    } else if (isInserting) {
      context.missing(_namaMeta);
    }
    if (data.containsKey('ikon')) {
      context.handle(
        _ikonMeta,
        ikon.isAcceptableOrUnknown(data['ikon']!, _ikonMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  KategoriItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KategoriItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama'],
      )!,
      ikon: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ikon'],
      )!,
    );
  }

  @override
  $KategoriTable createAlias(String alias) {
    return $KategoriTable(attachedDatabase, alias);
  }
}

class KategoriItem extends DataClass implements Insertable<KategoriItem> {
  final int id;
  final String nama;
  final int ikon;
  const KategoriItem({
    required this.id,
    required this.nama,
    required this.ikon,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nama'] = Variable<String>(nama);
    map['ikon'] = Variable<int>(ikon);
    return map;
  }

  KategoriCompanion toCompanion(bool nullToAbsent) {
    return KategoriCompanion(
      id: Value(id),
      nama: Value(nama),
      ikon: Value(ikon),
    );
  }

  factory KategoriItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KategoriItem(
      id: serializer.fromJson<int>(json['id']),
      nama: serializer.fromJson<String>(json['nama']),
      ikon: serializer.fromJson<int>(json['ikon']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nama': serializer.toJson<String>(nama),
      'ikon': serializer.toJson<int>(ikon),
    };
  }

  KategoriItem copyWith({int? id, String? nama, int? ikon}) => KategoriItem(
    id: id ?? this.id,
    nama: nama ?? this.nama,
    ikon: ikon ?? this.ikon,
  );
  KategoriItem copyWithCompanion(KategoriCompanion data) {
    return KategoriItem(
      id: data.id.present ? data.id.value : this.id,
      nama: data.nama.present ? data.nama.value : this.nama,
      ikon: data.ikon.present ? data.ikon.value : this.ikon,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KategoriItem(')
          ..write('id: $id, ')
          ..write('nama: $nama, ')
          ..write('ikon: $ikon')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nama, ikon);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KategoriItem &&
          other.id == this.id &&
          other.nama == this.nama &&
          other.ikon == this.ikon);
}

class KategoriCompanion extends UpdateCompanion<KategoriItem> {
  final Value<int> id;
  final Value<String> nama;
  final Value<int> ikon;
  const KategoriCompanion({
    this.id = const Value.absent(),
    this.nama = const Value.absent(),
    this.ikon = const Value.absent(),
  });
  KategoriCompanion.insert({
    this.id = const Value.absent(),
    required String nama,
    this.ikon = const Value.absent(),
  }) : nama = Value(nama);
  static Insertable<KategoriItem> custom({
    Expression<int>? id,
    Expression<String>? nama,
    Expression<int>? ikon,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nama != null) 'nama': nama,
      if (ikon != null) 'ikon': ikon,
    });
  }

  KategoriCompanion copyWith({
    Value<int>? id,
    Value<String>? nama,
    Value<int>? ikon,
  }) {
    return KategoriCompanion(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      ikon: ikon ?? this.ikon,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nama.present) {
      map['nama'] = Variable<String>(nama.value);
    }
    if (ikon.present) {
      map['ikon'] = Variable<int>(ikon.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KategoriCompanion(')
          ..write('id: $id, ')
          ..write('nama: $nama, ')
          ..write('ikon: $ikon')
          ..write(')'))
        .toString();
  }
}

class $DompetTable extends Dompet with TableInfo<$DompetTable, DompetItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DompetTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _namaMeta = const VerificationMeta('nama');
  @override
  late final GeneratedColumn<String> nama = GeneratedColumn<String>(
    'nama',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jenisMeta = const VerificationMeta('jenis');
  @override
  late final GeneratedColumn<String> jenis = GeneratedColumn<String>(
    'jenis',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('tunai'),
  );
  static const VerificationMeta _keteranganMeta = const VerificationMeta(
    'keterangan',
  );
  @override
  late final GeneratedColumn<String> keterangan = GeneratedColumn<String>(
    'keterangan',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _warnaMeta = const VerificationMeta('warna');
  @override
  late final GeneratedColumn<int> warna = GeneratedColumn<int>(
    'warna',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ikonMeta = const VerificationMeta('ikon');
  @override
  late final GeneratedColumn<int> ikon = GeneratedColumn<int>(
    'ikon',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _saldoAwalMeta = const VerificationMeta(
    'saldoAwal',
  );
  @override
  late final GeneratedColumn<int> saldoAwal = GeneratedColumn<int>(
    'saldo_awal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nama,
    jenis,
    keterangan,
    warna,
    ikon,
    saldoAwal,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dompet';
  @override
  VerificationContext validateIntegrity(
    Insertable<DompetItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nama')) {
      context.handle(
        _namaMeta,
        nama.isAcceptableOrUnknown(data['nama']!, _namaMeta),
      );
    } else if (isInserting) {
      context.missing(_namaMeta);
    }
    if (data.containsKey('jenis')) {
      context.handle(
        _jenisMeta,
        jenis.isAcceptableOrUnknown(data['jenis']!, _jenisMeta),
      );
    }
    if (data.containsKey('keterangan')) {
      context.handle(
        _keteranganMeta,
        keterangan.isAcceptableOrUnknown(data['keterangan']!, _keteranganMeta),
      );
    }
    if (data.containsKey('warna')) {
      context.handle(
        _warnaMeta,
        warna.isAcceptableOrUnknown(data['warna']!, _warnaMeta),
      );
    } else if (isInserting) {
      context.missing(_warnaMeta);
    }
    if (data.containsKey('ikon')) {
      context.handle(
        _ikonMeta,
        ikon.isAcceptableOrUnknown(data['ikon']!, _ikonMeta),
      );
    }
    if (data.containsKey('saldo_awal')) {
      context.handle(
        _saldoAwalMeta,
        saldoAwal.isAcceptableOrUnknown(data['saldo_awal']!, _saldoAwalMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DompetItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DompetItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama'],
      )!,
      jenis: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}jenis'],
      )!,
      keterangan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}keterangan'],
      )!,
      warna: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}warna'],
      )!,
      ikon: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ikon'],
      )!,
      saldoAwal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}saldo_awal'],
      )!,
    );
  }

  @override
  $DompetTable createAlias(String alias) {
    return $DompetTable(attachedDatabase, alias);
  }
}

class DompetItem extends DataClass implements Insertable<DompetItem> {
  final int id;
  final String nama;
  final String jenis;
  final String keterangan;
  final int warna;
  final int ikon;
  final int saldoAwal;
  const DompetItem({
    required this.id,
    required this.nama,
    required this.jenis,
    required this.keterangan,
    required this.warna,
    required this.ikon,
    required this.saldoAwal,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nama'] = Variable<String>(nama);
    map['jenis'] = Variable<String>(jenis);
    map['keterangan'] = Variable<String>(keterangan);
    map['warna'] = Variable<int>(warna);
    map['ikon'] = Variable<int>(ikon);
    map['saldo_awal'] = Variable<int>(saldoAwal);
    return map;
  }

  DompetCompanion toCompanion(bool nullToAbsent) {
    return DompetCompanion(
      id: Value(id),
      nama: Value(nama),
      jenis: Value(jenis),
      keterangan: Value(keterangan),
      warna: Value(warna),
      ikon: Value(ikon),
      saldoAwal: Value(saldoAwal),
    );
  }

  factory DompetItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DompetItem(
      id: serializer.fromJson<int>(json['id']),
      nama: serializer.fromJson<String>(json['nama']),
      jenis: serializer.fromJson<String>(json['jenis']),
      keterangan: serializer.fromJson<String>(json['keterangan']),
      warna: serializer.fromJson<int>(json['warna']),
      ikon: serializer.fromJson<int>(json['ikon']),
      saldoAwal: serializer.fromJson<int>(json['saldoAwal']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nama': serializer.toJson<String>(nama),
      'jenis': serializer.toJson<String>(jenis),
      'keterangan': serializer.toJson<String>(keterangan),
      'warna': serializer.toJson<int>(warna),
      'ikon': serializer.toJson<int>(ikon),
      'saldoAwal': serializer.toJson<int>(saldoAwal),
    };
  }

  DompetItem copyWith({
    int? id,
    String? nama,
    String? jenis,
    String? keterangan,
    int? warna,
    int? ikon,
    int? saldoAwal,
  }) => DompetItem(
    id: id ?? this.id,
    nama: nama ?? this.nama,
    jenis: jenis ?? this.jenis,
    keterangan: keterangan ?? this.keterangan,
    warna: warna ?? this.warna,
    ikon: ikon ?? this.ikon,
    saldoAwal: saldoAwal ?? this.saldoAwal,
  );
  DompetItem copyWithCompanion(DompetCompanion data) {
    return DompetItem(
      id: data.id.present ? data.id.value : this.id,
      nama: data.nama.present ? data.nama.value : this.nama,
      jenis: data.jenis.present ? data.jenis.value : this.jenis,
      keterangan: data.keterangan.present
          ? data.keterangan.value
          : this.keterangan,
      warna: data.warna.present ? data.warna.value : this.warna,
      ikon: data.ikon.present ? data.ikon.value : this.ikon,
      saldoAwal: data.saldoAwal.present ? data.saldoAwal.value : this.saldoAwal,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DompetItem(')
          ..write('id: $id, ')
          ..write('nama: $nama, ')
          ..write('jenis: $jenis, ')
          ..write('keterangan: $keterangan, ')
          ..write('warna: $warna, ')
          ..write('ikon: $ikon, ')
          ..write('saldoAwal: $saldoAwal')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, nama, jenis, keterangan, warna, ikon, saldoAwal);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DompetItem &&
          other.id == this.id &&
          other.nama == this.nama &&
          other.jenis == this.jenis &&
          other.keterangan == this.keterangan &&
          other.warna == this.warna &&
          other.ikon == this.ikon &&
          other.saldoAwal == this.saldoAwal);
}

class DompetCompanion extends UpdateCompanion<DompetItem> {
  final Value<int> id;
  final Value<String> nama;
  final Value<String> jenis;
  final Value<String> keterangan;
  final Value<int> warna;
  final Value<int> ikon;
  final Value<int> saldoAwal;
  const DompetCompanion({
    this.id = const Value.absent(),
    this.nama = const Value.absent(),
    this.jenis = const Value.absent(),
    this.keterangan = const Value.absent(),
    this.warna = const Value.absent(),
    this.ikon = const Value.absent(),
    this.saldoAwal = const Value.absent(),
  });
  DompetCompanion.insert({
    this.id = const Value.absent(),
    required String nama,
    this.jenis = const Value.absent(),
    this.keterangan = const Value.absent(),
    required int warna,
    this.ikon = const Value.absent(),
    this.saldoAwal = const Value.absent(),
  }) : nama = Value(nama),
       warna = Value(warna);
  static Insertable<DompetItem> custom({
    Expression<int>? id,
    Expression<String>? nama,
    Expression<String>? jenis,
    Expression<String>? keterangan,
    Expression<int>? warna,
    Expression<int>? ikon,
    Expression<int>? saldoAwal,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nama != null) 'nama': nama,
      if (jenis != null) 'jenis': jenis,
      if (keterangan != null) 'keterangan': keterangan,
      if (warna != null) 'warna': warna,
      if (ikon != null) 'ikon': ikon,
      if (saldoAwal != null) 'saldo_awal': saldoAwal,
    });
  }

  DompetCompanion copyWith({
    Value<int>? id,
    Value<String>? nama,
    Value<String>? jenis,
    Value<String>? keterangan,
    Value<int>? warna,
    Value<int>? ikon,
    Value<int>? saldoAwal,
  }) {
    return DompetCompanion(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      jenis: jenis ?? this.jenis,
      keterangan: keterangan ?? this.keterangan,
      warna: warna ?? this.warna,
      ikon: ikon ?? this.ikon,
      saldoAwal: saldoAwal ?? this.saldoAwal,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nama.present) {
      map['nama'] = Variable<String>(nama.value);
    }
    if (jenis.present) {
      map['jenis'] = Variable<String>(jenis.value);
    }
    if (keterangan.present) {
      map['keterangan'] = Variable<String>(keterangan.value);
    }
    if (warna.present) {
      map['warna'] = Variable<int>(warna.value);
    }
    if (ikon.present) {
      map['ikon'] = Variable<int>(ikon.value);
    }
    if (saldoAwal.present) {
      map['saldo_awal'] = Variable<int>(saldoAwal.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DompetCompanion(')
          ..write('id: $id, ')
          ..write('nama: $nama, ')
          ..write('jenis: $jenis, ')
          ..write('keterangan: $keterangan, ')
          ..write('warna: $warna, ')
          ..write('ikon: $ikon, ')
          ..write('saldoAwal: $saldoAwal')
          ..write(')'))
        .toString();
  }
}

class $TransaksiTable extends Transaksi
    with TableInfo<$TransaksiTable, TransaksiItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransaksiTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _tanggalMeta = const VerificationMeta(
    'tanggal',
  );
  @override
  late final GeneratedColumn<DateTime> tanggal = GeneratedColumn<DateTime>(
    'tanggal',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _namaBarangMeta = const VerificationMeta(
    'namaBarang',
  );
  @override
  late final GeneratedColumn<String> namaBarang = GeneratedColumn<String>(
    'nama_barang',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _qtyMeta = const VerificationMeta('qty');
  @override
  late final GeneratedColumn<int> qty = GeneratedColumn<int>(
    'qty',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _hargaSatuanMeta = const VerificationMeta(
    'hargaSatuan',
  );
  @override
  late final GeneratedColumn<int> hargaSatuan = GeneratedColumn<int>(
    'harga_satuan',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _satuanMeta = const VerificationMeta('satuan');
  @override
  late final GeneratedColumn<String> satuan = GeneratedColumn<String>(
    'satuan',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pcs'),
  );
  static const VerificationMeta _jumlahMeta = const VerificationMeta('jumlah');
  @override
  late final GeneratedColumn<int> jumlah = GeneratedColumn<int>(
    'jumlah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tipeMeta = const VerificationMeta('tipe');
  @override
  late final GeneratedColumn<String> tipe = GeneratedColumn<String>(
    'tipe',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kategoriIdMeta = const VerificationMeta(
    'kategoriId',
  );
  @override
  late final GeneratedColumn<int> kategoriId = GeneratedColumn<int>(
    'kategori_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES kategori (id)',
    ),
  );
  static const VerificationMeta _dompetIdMeta = const VerificationMeta(
    'dompetId',
  );
  @override
  late final GeneratedColumn<int> dompetId = GeneratedColumn<int>(
    'dompet_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES dompet (id)',
    ),
  );
  static const VerificationMeta _keteranganMeta = const VerificationMeta(
    'keterangan',
  );
  @override
  late final GeneratedColumn<String> keterangan = GeneratedColumn<String>(
    'keterangan',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _penerimaMeta = const VerificationMeta(
    'penerima',
  );
  @override
  late final GeneratedColumn<String> penerima = GeneratedColumn<String>(
    'penerima',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _noBuktiMeta = const VerificationMeta(
    'noBukti',
  );
  @override
  late final GeneratedColumn<String> noBukti = GeneratedColumn<String>(
    'no_bukti',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tanggal,
    namaBarang,
    qty,
    hargaSatuan,
    satuan,
    jumlah,
    tipe,
    kategoriId,
    dompetId,
    keterangan,
    penerima,
    noBukti,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transaksi';
  @override
  VerificationContext validateIntegrity(
    Insertable<TransaksiItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('tanggal')) {
      context.handle(
        _tanggalMeta,
        tanggal.isAcceptableOrUnknown(data['tanggal']!, _tanggalMeta),
      );
    } else if (isInserting) {
      context.missing(_tanggalMeta);
    }
    if (data.containsKey('nama_barang')) {
      context.handle(
        _namaBarangMeta,
        namaBarang.isAcceptableOrUnknown(data['nama_barang']!, _namaBarangMeta),
      );
    } else if (isInserting) {
      context.missing(_namaBarangMeta);
    }
    if (data.containsKey('qty')) {
      context.handle(
        _qtyMeta,
        qty.isAcceptableOrUnknown(data['qty']!, _qtyMeta),
      );
    }
    if (data.containsKey('harga_satuan')) {
      context.handle(
        _hargaSatuanMeta,
        hargaSatuan.isAcceptableOrUnknown(
          data['harga_satuan']!,
          _hargaSatuanMeta,
        ),
      );
    }
    if (data.containsKey('satuan')) {
      context.handle(
        _satuanMeta,
        satuan.isAcceptableOrUnknown(data['satuan']!, _satuanMeta),
      );
    }
    if (data.containsKey('jumlah')) {
      context.handle(
        _jumlahMeta,
        jumlah.isAcceptableOrUnknown(data['jumlah']!, _jumlahMeta),
      );
    } else if (isInserting) {
      context.missing(_jumlahMeta);
    }
    if (data.containsKey('tipe')) {
      context.handle(
        _tipeMeta,
        tipe.isAcceptableOrUnknown(data['tipe']!, _tipeMeta),
      );
    } else if (isInserting) {
      context.missing(_tipeMeta);
    }
    if (data.containsKey('kategori_id')) {
      context.handle(
        _kategoriIdMeta,
        kategoriId.isAcceptableOrUnknown(data['kategori_id']!, _kategoriIdMeta),
      );
    } else if (isInserting) {
      context.missing(_kategoriIdMeta);
    }
    if (data.containsKey('dompet_id')) {
      context.handle(
        _dompetIdMeta,
        dompetId.isAcceptableOrUnknown(data['dompet_id']!, _dompetIdMeta),
      );
    } else if (isInserting) {
      context.missing(_dompetIdMeta);
    }
    if (data.containsKey('keterangan')) {
      context.handle(
        _keteranganMeta,
        keterangan.isAcceptableOrUnknown(data['keterangan']!, _keteranganMeta),
      );
    }
    if (data.containsKey('penerima')) {
      context.handle(
        _penerimaMeta,
        penerima.isAcceptableOrUnknown(data['penerima']!, _penerimaMeta),
      );
    }
    if (data.containsKey('no_bukti')) {
      context.handle(
        _noBuktiMeta,
        noBukti.isAcceptableOrUnknown(data['no_bukti']!, _noBuktiMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TransaksiItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransaksiItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      tanggal: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}tanggal'],
      )!,
      namaBarang: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama_barang'],
      )!,
      qty: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}qty'],
      )!,
      hargaSatuan: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}harga_satuan'],
      )!,
      satuan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}satuan'],
      )!,
      jumlah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}jumlah'],
      )!,
      tipe: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipe'],
      )!,
      kategoriId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}kategori_id'],
      )!,
      dompetId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dompet_id'],
      )!,
      keterangan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}keterangan'],
      )!,
      penerima: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}penerima'],
      )!,
      noBukti: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}no_bukti'],
      )!,
    );
  }

  @override
  $TransaksiTable createAlias(String alias) {
    return $TransaksiTable(attachedDatabase, alias);
  }
}

class TransaksiItem extends DataClass implements Insertable<TransaksiItem> {
  final int id;
  final DateTime tanggal;
  final String namaBarang;
  final int qty;
  final int hargaSatuan;
  final String satuan;
  final int jumlah;
  final String tipe;
  final int kategoriId;
  final int dompetId;
  final String keterangan;
  final String penerima;
  final String noBukti;
  const TransaksiItem({
    required this.id,
    required this.tanggal,
    required this.namaBarang,
    required this.qty,
    required this.hargaSatuan,
    required this.satuan,
    required this.jumlah,
    required this.tipe,
    required this.kategoriId,
    required this.dompetId,
    required this.keterangan,
    required this.penerima,
    required this.noBukti,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['tanggal'] = Variable<DateTime>(tanggal);
    map['nama_barang'] = Variable<String>(namaBarang);
    map['qty'] = Variable<int>(qty);
    map['harga_satuan'] = Variable<int>(hargaSatuan);
    map['satuan'] = Variable<String>(satuan);
    map['jumlah'] = Variable<int>(jumlah);
    map['tipe'] = Variable<String>(tipe);
    map['kategori_id'] = Variable<int>(kategoriId);
    map['dompet_id'] = Variable<int>(dompetId);
    map['keterangan'] = Variable<String>(keterangan);
    map['penerima'] = Variable<String>(penerima);
    map['no_bukti'] = Variable<String>(noBukti);
    return map;
  }

  TransaksiCompanion toCompanion(bool nullToAbsent) {
    return TransaksiCompanion(
      id: Value(id),
      tanggal: Value(tanggal),
      namaBarang: Value(namaBarang),
      qty: Value(qty),
      hargaSatuan: Value(hargaSatuan),
      satuan: Value(satuan),
      jumlah: Value(jumlah),
      tipe: Value(tipe),
      kategoriId: Value(kategoriId),
      dompetId: Value(dompetId),
      keterangan: Value(keterangan),
      penerima: Value(penerima),
      noBukti: Value(noBukti),
    );
  }

  factory TransaksiItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransaksiItem(
      id: serializer.fromJson<int>(json['id']),
      tanggal: serializer.fromJson<DateTime>(json['tanggal']),
      namaBarang: serializer.fromJson<String>(json['namaBarang']),
      qty: serializer.fromJson<int>(json['qty']),
      hargaSatuan: serializer.fromJson<int>(json['hargaSatuan']),
      satuan: serializer.fromJson<String>(json['satuan']),
      jumlah: serializer.fromJson<int>(json['jumlah']),
      tipe: serializer.fromJson<String>(json['tipe']),
      kategoriId: serializer.fromJson<int>(json['kategoriId']),
      dompetId: serializer.fromJson<int>(json['dompetId']),
      keterangan: serializer.fromJson<String>(json['keterangan']),
      penerima: serializer.fromJson<String>(json['penerima']),
      noBukti: serializer.fromJson<String>(json['noBukti']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'tanggal': serializer.toJson<DateTime>(tanggal),
      'namaBarang': serializer.toJson<String>(namaBarang),
      'qty': serializer.toJson<int>(qty),
      'hargaSatuan': serializer.toJson<int>(hargaSatuan),
      'satuan': serializer.toJson<String>(satuan),
      'jumlah': serializer.toJson<int>(jumlah),
      'tipe': serializer.toJson<String>(tipe),
      'kategoriId': serializer.toJson<int>(kategoriId),
      'dompetId': serializer.toJson<int>(dompetId),
      'keterangan': serializer.toJson<String>(keterangan),
      'penerima': serializer.toJson<String>(penerima),
      'noBukti': serializer.toJson<String>(noBukti),
    };
  }

  TransaksiItem copyWith({
    int? id,
    DateTime? tanggal,
    String? namaBarang,
    int? qty,
    int? hargaSatuan,
    String? satuan,
    int? jumlah,
    String? tipe,
    int? kategoriId,
    int? dompetId,
    String? keterangan,
    String? penerima,
    String? noBukti,
  }) => TransaksiItem(
    id: id ?? this.id,
    tanggal: tanggal ?? this.tanggal,
    namaBarang: namaBarang ?? this.namaBarang,
    qty: qty ?? this.qty,
    hargaSatuan: hargaSatuan ?? this.hargaSatuan,
    satuan: satuan ?? this.satuan,
    jumlah: jumlah ?? this.jumlah,
    tipe: tipe ?? this.tipe,
    kategoriId: kategoriId ?? this.kategoriId,
    dompetId: dompetId ?? this.dompetId,
    keterangan: keterangan ?? this.keterangan,
    penerima: penerima ?? this.penerima,
    noBukti: noBukti ?? this.noBukti,
  );
  TransaksiItem copyWithCompanion(TransaksiCompanion data) {
    return TransaksiItem(
      id: data.id.present ? data.id.value : this.id,
      tanggal: data.tanggal.present ? data.tanggal.value : this.tanggal,
      namaBarang: data.namaBarang.present
          ? data.namaBarang.value
          : this.namaBarang,
      qty: data.qty.present ? data.qty.value : this.qty,
      hargaSatuan: data.hargaSatuan.present
          ? data.hargaSatuan.value
          : this.hargaSatuan,
      satuan: data.satuan.present ? data.satuan.value : this.satuan,
      jumlah: data.jumlah.present ? data.jumlah.value : this.jumlah,
      tipe: data.tipe.present ? data.tipe.value : this.tipe,
      kategoriId: data.kategoriId.present
          ? data.kategoriId.value
          : this.kategoriId,
      dompetId: data.dompetId.present ? data.dompetId.value : this.dompetId,
      keterangan: data.keterangan.present
          ? data.keterangan.value
          : this.keterangan,
      penerima: data.penerima.present ? data.penerima.value : this.penerima,
      noBukti: data.noBukti.present ? data.noBukti.value : this.noBukti,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransaksiItem(')
          ..write('id: $id, ')
          ..write('tanggal: $tanggal, ')
          ..write('namaBarang: $namaBarang, ')
          ..write('qty: $qty, ')
          ..write('hargaSatuan: $hargaSatuan, ')
          ..write('satuan: $satuan, ')
          ..write('jumlah: $jumlah, ')
          ..write('tipe: $tipe, ')
          ..write('kategoriId: $kategoriId, ')
          ..write('dompetId: $dompetId, ')
          ..write('keterangan: $keterangan, ')
          ..write('penerima: $penerima, ')
          ..write('noBukti: $noBukti')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    tanggal,
    namaBarang,
    qty,
    hargaSatuan,
    satuan,
    jumlah,
    tipe,
    kategoriId,
    dompetId,
    keterangan,
    penerima,
    noBukti,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransaksiItem &&
          other.id == this.id &&
          other.tanggal == this.tanggal &&
          other.namaBarang == this.namaBarang &&
          other.qty == this.qty &&
          other.hargaSatuan == this.hargaSatuan &&
          other.satuan == this.satuan &&
          other.jumlah == this.jumlah &&
          other.tipe == this.tipe &&
          other.kategoriId == this.kategoriId &&
          other.dompetId == this.dompetId &&
          other.keterangan == this.keterangan &&
          other.penerima == this.penerima &&
          other.noBukti == this.noBukti);
}

class TransaksiCompanion extends UpdateCompanion<TransaksiItem> {
  final Value<int> id;
  final Value<DateTime> tanggal;
  final Value<String> namaBarang;
  final Value<int> qty;
  final Value<int> hargaSatuan;
  final Value<String> satuan;
  final Value<int> jumlah;
  final Value<String> tipe;
  final Value<int> kategoriId;
  final Value<int> dompetId;
  final Value<String> keterangan;
  final Value<String> penerima;
  final Value<String> noBukti;
  const TransaksiCompanion({
    this.id = const Value.absent(),
    this.tanggal = const Value.absent(),
    this.namaBarang = const Value.absent(),
    this.qty = const Value.absent(),
    this.hargaSatuan = const Value.absent(),
    this.satuan = const Value.absent(),
    this.jumlah = const Value.absent(),
    this.tipe = const Value.absent(),
    this.kategoriId = const Value.absent(),
    this.dompetId = const Value.absent(),
    this.keterangan = const Value.absent(),
    this.penerima = const Value.absent(),
    this.noBukti = const Value.absent(),
  });
  TransaksiCompanion.insert({
    this.id = const Value.absent(),
    required DateTime tanggal,
    required String namaBarang,
    this.qty = const Value.absent(),
    this.hargaSatuan = const Value.absent(),
    this.satuan = const Value.absent(),
    required int jumlah,
    required String tipe,
    required int kategoriId,
    required int dompetId,
    this.keterangan = const Value.absent(),
    this.penerima = const Value.absent(),
    this.noBukti = const Value.absent(),
  }) : tanggal = Value(tanggal),
       namaBarang = Value(namaBarang),
       jumlah = Value(jumlah),
       tipe = Value(tipe),
       kategoriId = Value(kategoriId),
       dompetId = Value(dompetId);
  static Insertable<TransaksiItem> custom({
    Expression<int>? id,
    Expression<DateTime>? tanggal,
    Expression<String>? namaBarang,
    Expression<int>? qty,
    Expression<int>? hargaSatuan,
    Expression<String>? satuan,
    Expression<int>? jumlah,
    Expression<String>? tipe,
    Expression<int>? kategoriId,
    Expression<int>? dompetId,
    Expression<String>? keterangan,
    Expression<String>? penerima,
    Expression<String>? noBukti,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tanggal != null) 'tanggal': tanggal,
      if (namaBarang != null) 'nama_barang': namaBarang,
      if (qty != null) 'qty': qty,
      if (hargaSatuan != null) 'harga_satuan': hargaSatuan,
      if (satuan != null) 'satuan': satuan,
      if (jumlah != null) 'jumlah': jumlah,
      if (tipe != null) 'tipe': tipe,
      if (kategoriId != null) 'kategori_id': kategoriId,
      if (dompetId != null) 'dompet_id': dompetId,
      if (keterangan != null) 'keterangan': keterangan,
      if (penerima != null) 'penerima': penerima,
      if (noBukti != null) 'no_bukti': noBukti,
    });
  }

  TransaksiCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? tanggal,
    Value<String>? namaBarang,
    Value<int>? qty,
    Value<int>? hargaSatuan,
    Value<String>? satuan,
    Value<int>? jumlah,
    Value<String>? tipe,
    Value<int>? kategoriId,
    Value<int>? dompetId,
    Value<String>? keterangan,
    Value<String>? penerima,
    Value<String>? noBukti,
  }) {
    return TransaksiCompanion(
      id: id ?? this.id,
      tanggal: tanggal ?? this.tanggal,
      namaBarang: namaBarang ?? this.namaBarang,
      qty: qty ?? this.qty,
      hargaSatuan: hargaSatuan ?? this.hargaSatuan,
      satuan: satuan ?? this.satuan,
      jumlah: jumlah ?? this.jumlah,
      tipe: tipe ?? this.tipe,
      kategoriId: kategoriId ?? this.kategoriId,
      dompetId: dompetId ?? this.dompetId,
      keterangan: keterangan ?? this.keterangan,
      penerima: penerima ?? this.penerima,
      noBukti: noBukti ?? this.noBukti,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (tanggal.present) {
      map['tanggal'] = Variable<DateTime>(tanggal.value);
    }
    if (namaBarang.present) {
      map['nama_barang'] = Variable<String>(namaBarang.value);
    }
    if (qty.present) {
      map['qty'] = Variable<int>(qty.value);
    }
    if (hargaSatuan.present) {
      map['harga_satuan'] = Variable<int>(hargaSatuan.value);
    }
    if (satuan.present) {
      map['satuan'] = Variable<String>(satuan.value);
    }
    if (jumlah.present) {
      map['jumlah'] = Variable<int>(jumlah.value);
    }
    if (tipe.present) {
      map['tipe'] = Variable<String>(tipe.value);
    }
    if (kategoriId.present) {
      map['kategori_id'] = Variable<int>(kategoriId.value);
    }
    if (dompetId.present) {
      map['dompet_id'] = Variable<int>(dompetId.value);
    }
    if (keterangan.present) {
      map['keterangan'] = Variable<String>(keterangan.value);
    }
    if (penerima.present) {
      map['penerima'] = Variable<String>(penerima.value);
    }
    if (noBukti.present) {
      map['no_bukti'] = Variable<String>(noBukti.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransaksiCompanion(')
          ..write('id: $id, ')
          ..write('tanggal: $tanggal, ')
          ..write('namaBarang: $namaBarang, ')
          ..write('qty: $qty, ')
          ..write('hargaSatuan: $hargaSatuan, ')
          ..write('satuan: $satuan, ')
          ..write('jumlah: $jumlah, ')
          ..write('tipe: $tipe, ')
          ..write('kategoriId: $kategoriId, ')
          ..write('dompetId: $dompetId, ')
          ..write('keterangan: $keterangan, ')
          ..write('penerima: $penerima, ')
          ..write('noBukti: $noBukti')
          ..write(')'))
        .toString();
  }
}

class $FotoDompetTable extends FotoDompet
    with TableInfo<$FotoDompetTable, FotoDompetItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FotoDompetTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dompetIdMeta = const VerificationMeta(
    'dompetId',
  );
  @override
  late final GeneratedColumn<int> dompetId = GeneratedColumn<int>(
    'dompet_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gambarMeta = const VerificationMeta('gambar');
  @override
  late final GeneratedColumn<Uint8List> gambar = GeneratedColumn<Uint8List>(
    'gambar',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [dompetId, gambar];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'foto_dompet';
  @override
  VerificationContext validateIntegrity(
    Insertable<FotoDompetItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('dompet_id')) {
      context.handle(
        _dompetIdMeta,
        dompetId.isAcceptableOrUnknown(data['dompet_id']!, _dompetIdMeta),
      );
    }
    if (data.containsKey('gambar')) {
      context.handle(
        _gambarMeta,
        gambar.isAcceptableOrUnknown(data['gambar']!, _gambarMeta),
      );
    } else if (isInserting) {
      context.missing(_gambarMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {dompetId};
  @override
  FotoDompetItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FotoDompetItem(
      dompetId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dompet_id'],
      )!,
      gambar: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}gambar'],
      )!,
    );
  }

  @override
  $FotoDompetTable createAlias(String alias) {
    return $FotoDompetTable(attachedDatabase, alias);
  }
}

class FotoDompetItem extends DataClass implements Insertable<FotoDompetItem> {
  final int dompetId;
  final Uint8List gambar;
  const FotoDompetItem({required this.dompetId, required this.gambar});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['dompet_id'] = Variable<int>(dompetId);
    map['gambar'] = Variable<Uint8List>(gambar);
    return map;
  }

  FotoDompetCompanion toCompanion(bool nullToAbsent) {
    return FotoDompetCompanion(
      dompetId: Value(dompetId),
      gambar: Value(gambar),
    );
  }

  factory FotoDompetItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FotoDompetItem(
      dompetId: serializer.fromJson<int>(json['dompetId']),
      gambar: serializer.fromJson<Uint8List>(json['gambar']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'dompetId': serializer.toJson<int>(dompetId),
      'gambar': serializer.toJson<Uint8List>(gambar),
    };
  }

  FotoDompetItem copyWith({int? dompetId, Uint8List? gambar}) => FotoDompetItem(
    dompetId: dompetId ?? this.dompetId,
    gambar: gambar ?? this.gambar,
  );
  FotoDompetItem copyWithCompanion(FotoDompetCompanion data) {
    return FotoDompetItem(
      dompetId: data.dompetId.present ? data.dompetId.value : this.dompetId,
      gambar: data.gambar.present ? data.gambar.value : this.gambar,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FotoDompetItem(')
          ..write('dompetId: $dompetId, ')
          ..write('gambar: $gambar')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(dompetId, $driftBlobEquality.hash(gambar));
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FotoDompetItem &&
          other.dompetId == this.dompetId &&
          $driftBlobEquality.equals(other.gambar, this.gambar));
}

class FotoDompetCompanion extends UpdateCompanion<FotoDompetItem> {
  final Value<int> dompetId;
  final Value<Uint8List> gambar;
  const FotoDompetCompanion({
    this.dompetId = const Value.absent(),
    this.gambar = const Value.absent(),
  });
  FotoDompetCompanion.insert({
    this.dompetId = const Value.absent(),
    required Uint8List gambar,
  }) : gambar = Value(gambar);
  static Insertable<FotoDompetItem> custom({
    Expression<int>? dompetId,
    Expression<Uint8List>? gambar,
  }) {
    return RawValuesInsertable({
      if (dompetId != null) 'dompet_id': dompetId,
      if (gambar != null) 'gambar': gambar,
    });
  }

  FotoDompetCompanion copyWith({
    Value<int>? dompetId,
    Value<Uint8List>? gambar,
  }) {
    return FotoDompetCompanion(
      dompetId: dompetId ?? this.dompetId,
      gambar: gambar ?? this.gambar,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (dompetId.present) {
      map['dompet_id'] = Variable<int>(dompetId.value);
    }
    if (gambar.present) {
      map['gambar'] = Variable<Uint8List>(gambar.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FotoDompetCompanion(')
          ..write('dompetId: $dompetId, ')
          ..write('gambar: $gambar')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $KategoriTable kategori = $KategoriTable(this);
  late final $DompetTable dompet = $DompetTable(this);
  late final $TransaksiTable transaksi = $TransaksiTable(this);
  late final $FotoDompetTable fotoDompet = $FotoDompetTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    kategori,
    dompet,
    transaksi,
    fotoDompet,
  ];
}

typedef $$KategoriTableCreateCompanionBuilder = KategoriCompanion Function({
  Value<int> id,
  required String nama,
  Value<int> ikon,
});
typedef $$KategoriTableUpdateCompanionBuilder = KategoriCompanion Function({
  Value<int> id,
  Value<String> nama,
  Value<int> ikon,
});

final class $$KategoriTableReferences
    extends BaseReferences<_$AppDatabase, $KategoriTable, KategoriItem> {
  $$KategoriTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TransaksiTable, List<TransaksiItem>>
  _transaksiRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.transaksi,
    aliasName: 'kategori__id__transaksi__kategori_id',
  );

  $$TransaksiTableProcessedTableManager get transaksiRefs {
    final manager = $$TransaksiTableTableManager(
      $_db,
      $_db.transaksi,
    ).filter((f) => f.kategoriId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_transaksiRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$KategoriTableFilterComposer
    extends Composer<_$AppDatabase, $KategoriTable> {
  $$KategoriTableFilterComposer({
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

  ColumnFilters<String> get nama => $composableBuilder(
    column: $table.nama,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ikon => $composableBuilder(
    column: $table.ikon,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> transaksiRefs(
    Expression<bool> Function($$TransaksiTableFilterComposer f) f,
  ) {
    final $$TransaksiTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transaksi,
      getReferencedColumn: (t) => t.kategoriId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransaksiTableFilterComposer(
            $db: $db,
            $table: $db.transaksi,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$KategoriTableOrderingComposer
    extends Composer<_$AppDatabase, $KategoriTable> {
  $$KategoriTableOrderingComposer({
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

  ColumnOrderings<String> get nama => $composableBuilder(
    column: $table.nama,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ikon => $composableBuilder(
    column: $table.ikon,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KategoriTableAnnotationComposer
    extends Composer<_$AppDatabase, $KategoriTable> {
  $$KategoriTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nama =>
      $composableBuilder(column: $table.nama, builder: (column) => column);

  GeneratedColumn<int> get ikon =>
      $composableBuilder(column: $table.ikon, builder: (column) => column);

  Expression<T> transaksiRefs<T extends Object>(
    Expression<T> Function($$TransaksiTableAnnotationComposer a) f,
  ) {
    final $$TransaksiTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transaksi,
      getReferencedColumn: (t) => t.kategoriId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransaksiTableAnnotationComposer(
            $db: $db,
            $table: $db.transaksi,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$KategoriTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $KategoriTable,
          KategoriItem,
          $$KategoriTableFilterComposer,
          $$KategoriTableOrderingComposer,
          $$KategoriTableAnnotationComposer,
          $$KategoriTableCreateCompanionBuilder,
          $$KategoriTableUpdateCompanionBuilder,
          (KategoriItem, $$KategoriTableReferences),
          KategoriItem,
          PrefetchHooks Function({bool transaksiRefs})
        > {
  $$KategoriTableTableManager(_$AppDatabase db, $KategoriTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KategoriTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KategoriTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KategoriTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> nama = const Value.absent(),
            Value<int> ikon = const Value.absent(),
          }) => KategoriCompanion(id: id, nama: nama, ikon: ikon),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String nama,
            Value<int> ikon = const Value.absent(),
          }) => KategoriCompanion.insert(id: id, nama: nama, ikon: ikon),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KategoriTable, KategoriItem>(table),
                  $$KategoriTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({transaksiRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (transaksiRefs) db.transaksi],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (transaksiRefs)
                    await $_getPrefetchedDataByColumns<
                      KategoriItem,
                      $KategoriTable,
                      TransaksiItem,
                      $TransaksiTable
                    >(
                      currentTable: table,
                      referencedTable: $$KategoriTableReferences
                          ._transaksiRefsTable(db),
                      managerFromTypedResult: (p0) => $$KategoriTableReferences(
                        db,
                        table,
                        p0,
                      ).transaksiRefs,
                      currentColumn: 'id',
                      referencedColumn: 'kategori_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$KategoriTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $KategoriTable,
      KategoriItem,
      $$KategoriTableFilterComposer,
      $$KategoriTableOrderingComposer,
      $$KategoriTableAnnotationComposer,
      $$KategoriTableCreateCompanionBuilder,
      $$KategoriTableUpdateCompanionBuilder,
      (KategoriItem, $$KategoriTableReferences),
      KategoriItem,
      PrefetchHooks Function({bool transaksiRefs})
    >;
typedef $$DompetTableCreateCompanionBuilder = DompetCompanion Function({
  Value<int> id,
  required String nama,
  Value<String> jenis,
  Value<String> keterangan,
  required int warna,
  Value<int> ikon,
  Value<int> saldoAwal,
});
typedef $$DompetTableUpdateCompanionBuilder = DompetCompanion Function({
  Value<int> id,
  Value<String> nama,
  Value<String> jenis,
  Value<String> keterangan,
  Value<int> warna,
  Value<int> ikon,
  Value<int> saldoAwal,
});

final class $$DompetTableReferences
    extends BaseReferences<_$AppDatabase, $DompetTable, DompetItem> {
  $$DompetTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TransaksiTable, List<TransaksiItem>>
  _transaksiRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.transaksi,
    aliasName: 'dompet__id__transaksi__dompet_id',
  );

  $$TransaksiTableProcessedTableManager get transaksiRefs {
    final manager = $$TransaksiTableTableManager(
      $_db,
      $_db.transaksi,
    ).filter((f) => f.dompetId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_transaksiRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DompetTableFilterComposer
    extends Composer<_$AppDatabase, $DompetTable> {
  $$DompetTableFilterComposer({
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

  ColumnFilters<String> get nama => $composableBuilder(
    column: $table.nama,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get jenis => $composableBuilder(
    column: $table.jenis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get keterangan => $composableBuilder(
    column: $table.keterangan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get warna => $composableBuilder(
    column: $table.warna,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ikon => $composableBuilder(
    column: $table.ikon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get saldoAwal => $composableBuilder(
    column: $table.saldoAwal,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> transaksiRefs(
    Expression<bool> Function($$TransaksiTableFilterComposer f) f,
  ) {
    final $$TransaksiTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transaksi,
      getReferencedColumn: (t) => t.dompetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransaksiTableFilterComposer(
            $db: $db,
            $table: $db.transaksi,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DompetTableOrderingComposer
    extends Composer<_$AppDatabase, $DompetTable> {
  $$DompetTableOrderingComposer({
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

  ColumnOrderings<String> get nama => $composableBuilder(
    column: $table.nama,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get jenis => $composableBuilder(
    column: $table.jenis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get keterangan => $composableBuilder(
    column: $table.keterangan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get warna => $composableBuilder(
    column: $table.warna,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ikon => $composableBuilder(
    column: $table.ikon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get saldoAwal => $composableBuilder(
    column: $table.saldoAwal,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DompetTableAnnotationComposer
    extends Composer<_$AppDatabase, $DompetTable> {
  $$DompetTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nama =>
      $composableBuilder(column: $table.nama, builder: (column) => column);

  GeneratedColumn<String> get jenis =>
      $composableBuilder(column: $table.jenis, builder: (column) => column);

  GeneratedColumn<String> get keterangan => $composableBuilder(
    column: $table.keterangan,
    builder: (column) => column,
  );

  GeneratedColumn<int> get warna =>
      $composableBuilder(column: $table.warna, builder: (column) => column);

  GeneratedColumn<int> get ikon =>
      $composableBuilder(column: $table.ikon, builder: (column) => column);

  GeneratedColumn<int> get saldoAwal =>
      $composableBuilder(column: $table.saldoAwal, builder: (column) => column);

  Expression<T> transaksiRefs<T extends Object>(
    Expression<T> Function($$TransaksiTableAnnotationComposer a) f,
  ) {
    final $$TransaksiTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transaksi,
      getReferencedColumn: (t) => t.dompetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransaksiTableAnnotationComposer(
            $db: $db,
            $table: $db.transaksi,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DompetTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DompetTable,
          DompetItem,
          $$DompetTableFilterComposer,
          $$DompetTableOrderingComposer,
          $$DompetTableAnnotationComposer,
          $$DompetTableCreateCompanionBuilder,
          $$DompetTableUpdateCompanionBuilder,
          (DompetItem, $$DompetTableReferences),
          DompetItem,
          PrefetchHooks Function({bool transaksiRefs})
        > {
  $$DompetTableTableManager(_$AppDatabase db, $DompetTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DompetTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DompetTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DompetTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nama = const Value.absent(),
                Value<String> jenis = const Value.absent(),
                Value<String> keterangan = const Value.absent(),
                Value<int> warna = const Value.absent(),
                Value<int> ikon = const Value.absent(),
                Value<int> saldoAwal = const Value.absent(),
              }) => DompetCompanion(
                id: id,
                nama: nama,
                jenis: jenis,
                keterangan: keterangan,
                warna: warna,
                ikon: ikon,
                saldoAwal: saldoAwal,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nama,
                Value<String> jenis = const Value.absent(),
                Value<String> keterangan = const Value.absent(),
                required int warna,
                Value<int> ikon = const Value.absent(),
                Value<int> saldoAwal = const Value.absent(),
              }) => DompetCompanion.insert(
                id: id,
                nama: nama,
                jenis: jenis,
                keterangan: keterangan,
                warna: warna,
                ikon: ikon,
                saldoAwal: saldoAwal,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DompetTable, DompetItem>(table),
                  $$DompetTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({transaksiRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (transaksiRefs) db.transaksi],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (transaksiRefs)
                    await $_getPrefetchedDataByColumns<
                      DompetItem,
                      $DompetTable,
                      TransaksiItem,
                      $TransaksiTable
                    >(
                      currentTable: table,
                      referencedTable: $$DompetTableReferences
                          ._transaksiRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$DompetTableReferences(db, table, p0).transaksiRefs,
                      currentColumn: 'id',
                      referencedColumn: 'dompet_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$DompetTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DompetTable,
      DompetItem,
      $$DompetTableFilterComposer,
      $$DompetTableOrderingComposer,
      $$DompetTableAnnotationComposer,
      $$DompetTableCreateCompanionBuilder,
      $$DompetTableUpdateCompanionBuilder,
      (DompetItem, $$DompetTableReferences),
      DompetItem,
      PrefetchHooks Function({bool transaksiRefs})
    >;
typedef $$TransaksiTableCreateCompanionBuilder = TransaksiCompanion Function({
  Value<int> id,
  required DateTime tanggal,
  required String namaBarang,
  Value<int> qty,
  Value<int> hargaSatuan,
  Value<String> satuan,
  required int jumlah,
  required String tipe,
  required int kategoriId,
  required int dompetId,
  Value<String> keterangan,
  Value<String> penerima,
  Value<String> noBukti,
});
typedef $$TransaksiTableUpdateCompanionBuilder = TransaksiCompanion Function({
  Value<int> id,
  Value<DateTime> tanggal,
  Value<String> namaBarang,
  Value<int> qty,
  Value<int> hargaSatuan,
  Value<String> satuan,
  Value<int> jumlah,
  Value<String> tipe,
  Value<int> kategoriId,
  Value<int> dompetId,
  Value<String> keterangan,
  Value<String> penerima,
  Value<String> noBukti,
});

final class $$TransaksiTableReferences
    extends BaseReferences<_$AppDatabase, $TransaksiTable, TransaksiItem> {
  $$TransaksiTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $KategoriTable _kategoriIdTable(_$AppDatabase db) =>
      db.kategori.createAlias('transaksi__kategori_id__kategori__id');

  $$KategoriTableProcessedTableManager get kategoriId {
    final $_column = $_itemColumn<int>('kategori_id')!;

    final manager = $$KategoriTableTableManager(
      $_db,
      $_db.kategori,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_kategoriIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $DompetTable _dompetIdTable(_$AppDatabase db) =>
      db.dompet.createAlias('transaksi__dompet_id__dompet__id');

  $$DompetTableProcessedTableManager get dompetId {
    final $_column = $_itemColumn<int>('dompet_id')!;

    final manager = $$DompetTableTableManager(
      $_db,
      $_db.dompet,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_dompetIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TransaksiTableFilterComposer
    extends Composer<_$AppDatabase, $TransaksiTable> {
  $$TransaksiTableFilterComposer({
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

  ColumnFilters<DateTime> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get namaBarang => $composableBuilder(
    column: $table.namaBarang,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get qty => $composableBuilder(
    column: $table.qty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hargaSatuan => $composableBuilder(
    column: $table.hargaSatuan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get satuan => $composableBuilder(
    column: $table.satuan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get jumlah => $composableBuilder(
    column: $table.jumlah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipe => $composableBuilder(
    column: $table.tipe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get keterangan => $composableBuilder(
    column: $table.keterangan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get penerima => $composableBuilder(
    column: $table.penerima,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get noBukti => $composableBuilder(
    column: $table.noBukti,
    builder: (column) => ColumnFilters(column),
  );

  $$KategoriTableFilterComposer get kategoriId {
    final $$KategoriTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.kategoriId,
      referencedTable: $db.kategori,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KategoriTableFilterComposer(
            $db: $db,
            $table: $db.kategori,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DompetTableFilterComposer get dompetId {
    final $$DompetTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.dompetId,
      referencedTable: $db.dompet,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DompetTableFilterComposer(
            $db: $db,
            $table: $db.dompet,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TransaksiTableOrderingComposer
    extends Composer<_$AppDatabase, $TransaksiTable> {
  $$TransaksiTableOrderingComposer({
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

  ColumnOrderings<DateTime> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get namaBarang => $composableBuilder(
    column: $table.namaBarang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get qty => $composableBuilder(
    column: $table.qty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hargaSatuan => $composableBuilder(
    column: $table.hargaSatuan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get satuan => $composableBuilder(
    column: $table.satuan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get jumlah => $composableBuilder(
    column: $table.jumlah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipe => $composableBuilder(
    column: $table.tipe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get keterangan => $composableBuilder(
    column: $table.keterangan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get penerima => $composableBuilder(
    column: $table.penerima,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get noBukti => $composableBuilder(
    column: $table.noBukti,
    builder: (column) => ColumnOrderings(column),
  );

  $$KategoriTableOrderingComposer get kategoriId {
    final $$KategoriTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.kategoriId,
      referencedTable: $db.kategori,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KategoriTableOrderingComposer(
            $db: $db,
            $table: $db.kategori,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DompetTableOrderingComposer get dompetId {
    final $$DompetTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.dompetId,
      referencedTable: $db.dompet,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DompetTableOrderingComposer(
            $db: $db,
            $table: $db.dompet,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TransaksiTableAnnotationComposer
    extends Composer<_$AppDatabase, $TransaksiTable> {
  $$TransaksiTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get tanggal =>
      $composableBuilder(column: $table.tanggal, builder: (column) => column);

  GeneratedColumn<String> get namaBarang => $composableBuilder(
    column: $table.namaBarang,
    builder: (column) => column,
  );

  GeneratedColumn<int> get qty =>
      $composableBuilder(column: $table.qty, builder: (column) => column);

  GeneratedColumn<int> get hargaSatuan => $composableBuilder(
    column: $table.hargaSatuan,
    builder: (column) => column,
  );

  GeneratedColumn<String> get satuan =>
      $composableBuilder(column: $table.satuan, builder: (column) => column);

  GeneratedColumn<int> get jumlah =>
      $composableBuilder(column: $table.jumlah, builder: (column) => column);

  GeneratedColumn<String> get tipe =>
      $composableBuilder(column: $table.tipe, builder: (column) => column);

  GeneratedColumn<String> get keterangan => $composableBuilder(
    column: $table.keterangan,
    builder: (column) => column,
  );

  GeneratedColumn<String> get penerima =>
      $composableBuilder(column: $table.penerima, builder: (column) => column);

  GeneratedColumn<String> get noBukti =>
      $composableBuilder(column: $table.noBukti, builder: (column) => column);

  $$KategoriTableAnnotationComposer get kategoriId {
    final $$KategoriTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.kategoriId,
      referencedTable: $db.kategori,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KategoriTableAnnotationComposer(
            $db: $db,
            $table: $db.kategori,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DompetTableAnnotationComposer get dompetId {
    final $$DompetTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.dompetId,
      referencedTable: $db.dompet,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DompetTableAnnotationComposer(
            $db: $db,
            $table: $db.dompet,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TransaksiTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TransaksiTable,
          TransaksiItem,
          $$TransaksiTableFilterComposer,
          $$TransaksiTableOrderingComposer,
          $$TransaksiTableAnnotationComposer,
          $$TransaksiTableCreateCompanionBuilder,
          $$TransaksiTableUpdateCompanionBuilder,
          (TransaksiItem, $$TransaksiTableReferences),
          TransaksiItem,
          PrefetchHooks Function({bool kategoriId, bool dompetId})
        > {
  $$TransaksiTableTableManager(_$AppDatabase db, $TransaksiTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransaksiTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TransaksiTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransaksiTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> tanggal = const Value.absent(),
                Value<String> namaBarang = const Value.absent(),
                Value<int> qty = const Value.absent(),
                Value<int> hargaSatuan = const Value.absent(),
                Value<String> satuan = const Value.absent(),
                Value<int> jumlah = const Value.absent(),
                Value<String> tipe = const Value.absent(),
                Value<int> kategoriId = const Value.absent(),
                Value<int> dompetId = const Value.absent(),
                Value<String> keterangan = const Value.absent(),
                Value<String> penerima = const Value.absent(),
                Value<String> noBukti = const Value.absent(),
              }) => TransaksiCompanion(
                id: id,
                tanggal: tanggal,
                namaBarang: namaBarang,
                qty: qty,
                hargaSatuan: hargaSatuan,
                satuan: satuan,
                jumlah: jumlah,
                tipe: tipe,
                kategoriId: kategoriId,
                dompetId: dompetId,
                keterangan: keterangan,
                penerima: penerima,
                noBukti: noBukti,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime tanggal,
                required String namaBarang,
                Value<int> qty = const Value.absent(),
                Value<int> hargaSatuan = const Value.absent(),
                Value<String> satuan = const Value.absent(),
                required int jumlah,
                required String tipe,
                required int kategoriId,
                required int dompetId,
                Value<String> keterangan = const Value.absent(),
                Value<String> penerima = const Value.absent(),
                Value<String> noBukti = const Value.absent(),
              }) => TransaksiCompanion.insert(
                id: id,
                tanggal: tanggal,
                namaBarang: namaBarang,
                qty: qty,
                hargaSatuan: hargaSatuan,
                satuan: satuan,
                jumlah: jumlah,
                tipe: tipe,
                kategoriId: kategoriId,
                dompetId: dompetId,
                keterangan: keterangan,
                penerima: penerima,
                noBukti: noBukti,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TransaksiTable, TransaksiItem>(table),
                  $$TransaksiTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({kategoriId = false, dompetId = false}) {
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
                    if (kategoriId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.kategoriId,
                        referencedTable: $$TransaksiTableReferences
                            ._kategoriIdTable(db),
                        referencedColumn: $$TransaksiTableReferences
                            ._kategoriIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (dompetId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.dompetId,
                        referencedTable: $$TransaksiTableReferences
                            ._dompetIdTable(db),
                        referencedColumn: $$TransaksiTableReferences
                            ._dompetIdTable(db)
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

typedef $$TransaksiTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TransaksiTable,
      TransaksiItem,
      $$TransaksiTableFilterComposer,
      $$TransaksiTableOrderingComposer,
      $$TransaksiTableAnnotationComposer,
      $$TransaksiTableCreateCompanionBuilder,
      $$TransaksiTableUpdateCompanionBuilder,
      (TransaksiItem, $$TransaksiTableReferences),
      TransaksiItem,
      PrefetchHooks Function({bool kategoriId, bool dompetId})
    >;
typedef $$FotoDompetTableCreateCompanionBuilder = FotoDompetCompanion Function({
  Value<int> dompetId,
  required Uint8List gambar,
});
typedef $$FotoDompetTableUpdateCompanionBuilder = FotoDompetCompanion Function({
  Value<int> dompetId,
  Value<Uint8List> gambar,
});

class $$FotoDompetTableFilterComposer
    extends Composer<_$AppDatabase, $FotoDompetTable> {
  $$FotoDompetTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get dompetId => $composableBuilder(
    column: $table.dompetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get gambar => $composableBuilder(
    column: $table.gambar,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FotoDompetTableOrderingComposer
    extends Composer<_$AppDatabase, $FotoDompetTable> {
  $$FotoDompetTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get dompetId => $composableBuilder(
    column: $table.dompetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get gambar => $composableBuilder(
    column: $table.gambar,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FotoDompetTableAnnotationComposer
    extends Composer<_$AppDatabase, $FotoDompetTable> {
  $$FotoDompetTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get dompetId =>
      $composableBuilder(column: $table.dompetId, builder: (column) => column);

  GeneratedColumn<Uint8List> get gambar =>
      $composableBuilder(column: $table.gambar, builder: (column) => column);
}

class $$FotoDompetTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FotoDompetTable,
          FotoDompetItem,
          $$FotoDompetTableFilterComposer,
          $$FotoDompetTableOrderingComposer,
          $$FotoDompetTableAnnotationComposer,
          $$FotoDompetTableCreateCompanionBuilder,
          $$FotoDompetTableUpdateCompanionBuilder,
          (
            FotoDompetItem,
            BaseReferences<_$AppDatabase, $FotoDompetTable, FotoDompetItem>,
          ),
          FotoDompetItem,
          PrefetchHooks Function()
        > {
  $$FotoDompetTableTableManager(_$AppDatabase db, $FotoDompetTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FotoDompetTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FotoDompetTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FotoDompetTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> dompetId = const Value.absent(),
            Value<Uint8List> gambar = const Value.absent(),
          }) => FotoDompetCompanion(dompetId: dompetId, gambar: gambar),
          createCompanionCallback: ({
            Value<int> dompetId = const Value.absent(),
            required Uint8List gambar,
          }) => FotoDompetCompanion.insert(dompetId: dompetId, gambar: gambar),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FotoDompetTable, FotoDompetItem>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $FotoDompetTable,
                    FotoDompetItem
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FotoDompetTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FotoDompetTable,
      FotoDompetItem,
      $$FotoDompetTableFilterComposer,
      $$FotoDompetTableOrderingComposer,
      $$FotoDompetTableAnnotationComposer,
      $$FotoDompetTableCreateCompanionBuilder,
      $$FotoDompetTableUpdateCompanionBuilder,
      (
        FotoDompetItem,
        BaseReferences<_$AppDatabase, $FotoDompetTable, FotoDompetItem>,
      ),
      FotoDompetItem,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$KategoriTableTableManager get kategori =>
      $$KategoriTableTableManager(_db, _db.kategori);
  $$DompetTableTableManager get dompet =>
      $$DompetTableTableManager(_db, _db.dompet);
  $$TransaksiTableTableManager get transaksi =>
      $$TransaksiTableTableManager(_db, _db.transaksi);
  $$FotoDompetTableTableManager get fotoDompet =>
      $$FotoDompetTableTableManager(_db, _db.fotoDompet);
}
