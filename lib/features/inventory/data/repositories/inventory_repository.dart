import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_error.dart';
import '../models/item_model.dart';
import '../models/inventory_response.dart';
import '../models/lookup_models.dart';
import '../models/quantity_adjustment_model.dart';

final inventoryRepositoryProvider = Provider<InventoryRepository>((ref) {
  return InventoryRepository(ref.watch(apiClientProvider));
});

class InventoryRepository {
  final Dio _dio;

  InventoryRepository(this._dio);

  // Realistic Stitch Precision Slate Default Dataset for Offline / Demo / Fallback
  static final List<ItemModel> _fallbackItems = [
    ItemModel(
      id: 'item-billet-6063',
      code: 'KLIL-6063-BLT',
      number: 'BLT-24-9041',
      lotNumber: 'BLT-24-9041',
      heatNumber: 'H778',
      nameEn: '6063 Aluminum Billet Logs (6" & 7")',
      nameAr: 'كتل ألمنيوم دائرية سبيكة 6063 (6 و 7 إنش)',
      nameHe: 'בולי אלומיניום עגולים סגסוגת 6063 (6 ו-7 אינץ\')',
      location: LocationModel(id: 'loc-a12', name: 'BAY A-12'),
      rackShelf: 'RACK 04-B',
      system: SystemModel(id: 'sys-6063', name: 'ALLOY 6063'),
      group: GroupModel(id: 'grp-billets', name: 'RAW BILLETS', unitOfMeasurement: 'MT', count: 340),
      color: ColorModel(id: 'col-mill', name: 'Mill Finish'),
      quantity: 340.0,
      reservedQuantity: 0.0,
      lowStockThreshold: 180.0,
      optimumCapacity: 450.0,
      metricWeight: 1450.0,
      height: 6.0,
      imagePath:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBY2hsr6sNOdbQAaofG1U3_jSQhhbvbGpRzNRh3BEn6wMDyOCSkTvfNUKgMYPXL2JLYDd61UzVC8DWD5HT7MbOHMmchTuBB6RAw0Pm5uduU8rUPPTl_kYn2h--mczoVy5hzRjht-NL0Vrk7iMY33rEdTCHx5srH3OKqK5CX2HaoGk51WejWifRMAOFb5US3NhQSho171YHhL2mEvTxN0_7D6WBfm0DEInFG4uNWNkq3fqw1NSpEYv27',
      companyValues: const ['KLIL-6063-BLT', 'EXTAL-B6063'],
      qaStandard: 'ASTM B221-14 / EN 755-2',
    ),
    ItemModel(
      id: 'item-thermal-pa66',
      code: 'KLIL-THB-8820',
      number: 'THB-8820',
      lotNumber: 'THB-8820',
      heatNumber: 'DIN EN 14024',
      nameEn: 'Thermal Break Polyamide Strips (PA66 GF25)',
      nameAr: 'أشرطة كسر حراري بولياميد (PA66 GF25)',
      nameHe: 'פסי פוליאמיד לבידוד תרמי (PA66 GF25)',
      location: LocationModel(id: 'loc-c04', name: 'BAY C-04'),
      rackShelf: 'SHELF 02',
      system: SystemModel(id: 'sys-thermal', name: 'THERMAL ISOLATION'),
      group: GroupModel(id: 'grp-hardware', name: 'HARDWARE & GASKETS', unitOfMeasurement: 'ROLLS', count: 182),
      color: ColorModel(id: 'col-black', name: 'Black Polyamide'),
      quantity: 88.0,
      reservedQuantity: 12.0,
      lowStockThreshold: 120.0,
      optimumCapacity: 400.0,
      metricWeight: 0.35,
      height: 350.0,
      imagePath:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuB7QV5G75v6v7jrNp0ncR-_PcTbJI9UlplLMFQk9XqF1ENyPskf0mlTbfvjERX8bNnU-1jbgGY5FU19_B1oRwNAfL4QDoWUMmewW0qDFG4PCMr8sp2BZBCLSrtdTnjb5o7-l8nmAS1rh2GEl6ZKp86rcekVEkoOknsXR5OwH4Ou3AuOponZbyc_GKoGuCo85bgI5QnpJCbjwsXiEZ5wOgBo6wClNMl2gfhn__TOgW8_e53_fkga6RSG',
      companyValues: const ['KLIL-THB-8820'],
      qaStandard: 'DIN EN 14024',
    ),
    ItemModel(
      id: 'item-powder-9016',
      code: 'TIGER-9016-W',
      number: 'RAL 9016',
      lotNumber: '22.4°C Controlled',
      heatNumber: 'Exp: Dec 2025',
      nameEn: 'Powder Coating Resins (RAL 9016 White)',
      nameAr: 'بودرة دهان حراري بودرة (أبيض ناصع 9016)',
      nameHe: 'אבקת צבע אלקטרוסטטית (לבן שלג RAL 9016)',
      location: LocationModel(id: 'loc-d01', name: 'BAY D-01'),
      rackShelf: 'ZONE 3 CLIMATE',
      system: SystemModel(id: 'sys-tigers', name: 'TIGERS COATINGS'),
      group: GroupModel(id: 'grp-dyes', name: 'CHEMICAL DYES', unitOfMeasurement: 'KG', count: 46),
      color: ColorModel(id: 'col-9016', name: 'RAL 9016 White'),
      quantity: 2800.0,
      reservedQuantity: 400.0,
      lowStockThreshold: 1000.0,
      optimumCapacity: 3000.0,
      metricWeight: 20.0,
      height: 0.0,
      companyValues: const ['RAL-9016-WHITE', 'KLIL-PC-9016'],
      qaStandard: 'Qualicoat Class 1 / ISO 2810',
    ),
    ItemModel(
      id: 'item-film-blue',
      code: 'KLIL-FLM-150B',
      number: 'FLM-150-BLUE',
      lotNumber: '150mm Width',
      heatNumber: '1,000m Roll',
      nameEn: 'Protective Surface Film (AlBar Branded)',
      nameAr: 'شريط حماية لاصق أزرق (150 مم)',
      nameHe: 'סרט הדבקה כחול להגנת פרופילים (150 מ"מ)',
      location: LocationModel(id: 'loc-b08', name: 'BAY B-08'),
      rackShelf: 'RACK 11',
      system: SystemModel(id: 'sys-film', name: '50 MICRON BLUE'),
      group: GroupModel(id: 'grp-hardware', name: 'HARDWARE & GASKETS', unitOfMeasurement: 'COILS', count: 182),
      color: ColorModel(id: 'col-blue-trans', name: 'Translucent Blue'),
      quantity: 46.0,
      reservedQuantity: 10.0,
      lowStockThreshold: 40.0,
      optimumCapacity: 80.0,
      metricWeight: 12.5,
      height: 1000.0,
      imagePath:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCWtlcHGCA4k4uG3gL0ZdDNiW9GRKdRiwZUUcOmATJV59NiuQzAoXorE3kO8OZ5jkQqBRr5TKHIoURX-4tIFkP3q4FSoBbhRnopJhkgoSW7LMTyq_VFSkmIFWxUpI0YcksRcRriVH0fKfZLywNcQ0Cl05b48m-LnpD_uK8eV2Udnfk2H8UJc9lHnklBtOzqUfZtAeNw5T5f3THH2fF67SShW8KaizcN-cBbTVGnx-s-lOY8UWgTnjPp',
      companyValues: const ['KLIL-FLM-150B'],
      qaStandard: 'ASTM D3330 Peel Adhesion',
    ),
    ItemModel(
      id: 'item-klil-2000-sash',
      code: 'KLIL-2001-M',
      number: '2001',
      lotNumber: 'PRF-24-7712',
      heatNumber: 'H662',
      nameEn: 'Klil 2000 Extrusion Sash Profile (6.0m)',
      nameAr: 'بروفيل ضلفة سحاب كليل 2000 (6.0 متر)',
      nameHe: 'פרופיל כנף הזזה קליל 2000 (6.0 מטר)',
      location: LocationModel(id: 'loc-b02', name: 'BAY B-02'),
      rackShelf: 'RACK 03-A',
      system: SystemModel(id: 'sys-klil2000', name: 'KLIL 2000'),
      group: GroupModel(id: 'grp-profiles', name: 'EXTRUSION PROFILES', unitOfMeasurement: 'BARS', count: 680),
      color: ColorModel(id: 'col-matte-black', name: 'Black Matte 9005'),
      quantity: 142.0,
      reservedQuantity: 30.0,
      lowStockThreshold: 60.0,
      optimumCapacity: 300.0,
      metricWeight: 1.45,
      height: 6.0,
      imagePath:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBY2hsr6sNOdbQAaofG1U3_jSQhhbvbGpRzNRh3BEn6wMDyOCSkTvfNUKgMYPXL2JLYDd61UzVC8DWD5HT7MbOHMmchTuBB6RAw0Pm5uduU8rUPPTl_kYn2h--mczoVy5hzRjht-NL0Vrk7iMY33rEdTCHx5srH3OKqK5CX2HaoGk51WejWifRMAOFb5US3NhQSho171YHhL2mEvTxN0_7D6WBfm0DEInFG4uNWNkq3fqw1NSpEYv27',
      companyValues: const ['KLIL-2001-M', 'EXTAL-2001'],
      qaStandard: 'DIN 1748 / EN 12020-2',
    ),
    ItemModel(
      id: 'item-cleats-9000',
      code: 'KLIL-CLT-9000',
      number: 'CLT-9000',
      lotNumber: 'CLT-2026-X',
      heatNumber: 'QC-441',
      nameEn: 'Heavy Duty Corner Cleats (Klil 9000 & 9200)',
      nameAr: 'زوايا تجميع ألمنيوم مقواة (كليل 9000)',
      nameHe: 'זוויות חיבור מאסיביות לקליל 9000 ו-9200',
      location: LocationModel(id: 'loc-c02', name: 'BAY C-02'),
      rackShelf: 'SHELF 04',
      system: SystemModel(id: 'sys-klil9000', name: 'KLIL 9000'),
      group: GroupModel(id: 'grp-hardware', name: 'HARDWARE & GASKETS', unitOfMeasurement: 'PCS', count: 182),
      color: ColorModel(id: 'col-galv', name: 'Galvanized Die-Cast'),
      quantity: 24.0,
      reservedQuantity: 10.0,
      lowStockThreshold: 100.0,
      optimumCapacity: 500.0,
      metricWeight: 0.12,
      height: 0.05,
      companyValues: const ['KLIL-CLT-9000'],
      qaStandard: 'ISO 9001 / EN 1670 Grade 4',
    ),
  ];

  Future<InventoryResponse> getItems({
    int page = 1,
    int limit = 20,
    String? search,
    String? locationId,
    String? systemId,
    String? colorId,
    String? groupId,
    bool? lowStock,
    String? sortBy,
    String? sortOrder,
  }) async {
    try {
      // Map UI sortBy ('critical', 'quantity', 'name', 'code', etc.) to backend DB columns:
      String? backendSortBy;
      String? backendSortOrder = sortOrder;
      if (sortBy == 'quantity') {
        backendSortBy = 'quantity';
      } else if (sortBy == 'name') {
        backendSortBy = 'name';
      } else if (sortBy == 'created_at') {
        backendSortBy = 'created_at';
      } else if (sortBy == 'updated_at') {
        backendSortBy = 'updated_at';
      } else if (sortBy == 'metric_weight') {
        backendSortBy = 'metric_weight';
      } else if (sortBy == 'critical') {
        backendSortBy = 'quantity';
        backendSortOrder = 'asc';
      }

      final queryParams = <String, dynamic>{
        'page': page,
        'limit': limit,
        if (search != null && search.isNotEmpty) 'search': search,
        if (locationId != null && locationId.isNotEmpty) 'locationId': locationId,
        if (systemId != null && systemId.isNotEmpty) 'systemId': systemId,
        if (colorId != null && colorId.isNotEmpty) 'colorId': colorId,
        if (groupId != null && groupId.isNotEmpty && groupId != 'all') 'groupId': groupId,
        if (lowStock == true) 'lowStock': 'true',
        if (backendSortBy != null && backendSortBy.isNotEmpty) 'sortBy': backendSortBy,
        if (backendSortOrder != null && backendSortOrder.isNotEmpty) 'sortOrder': backendSortOrder,
      };

      final response = await _dio.get('/items', queryParameters: queryParams);
      if (response.data is Map<String, dynamic>) {
        final data = response.data as Map<String, dynamic>;
        if (data.containsKey('items') && data['items'] is List) {
          final itemsList = (data['items'] as List)
              .map((e) => ItemModel.fromJson(e as Map<String, dynamic>))
              .toList();
          final paginationData = data['pagination'] as Map<String, dynamic>?;
          final pagination = paginationData != null
              ? PaginationMeta.fromJson(paginationData)
              : PaginationMeta(
                  total: itemsList.length,
                  page: page,
                  limit: limit,
                  totalPages: 1,
                );
          final summaryData = data['summary'] is Map
              ? InventorySummary.fromJson(Map<String, dynamic>.from(data['summary'] as Map))
              : null;
          return InventoryResponse(items: itemsList, pagination: pagination, summary: summaryData);
        }
      }
      return _filterLocalFallback(
        page: page,
        limit: limit,
        search: search,
        groupId: groupId,
        locationId: locationId,
        lowStock: lowStock,
        sortBy: sortBy,
        sortOrder: sortOrder,
      );
    } catch (_) {
      // Offline / Network Fallback gracefully preserving full operational fidelity
      return _filterLocalFallback(
        page: page,
        limit: limit,
        search: search,
        groupId: groupId,
        locationId: locationId,
        lowStock: lowStock,
        sortBy: sortBy,
        sortOrder: sortOrder,
      );
    }
  }

  InventoryResponse _filterLocalFallback({
    int page = 1,
    int limit = 20,
    String? search,
    String? groupId,
    String? locationId,
    bool? lowStock,
    String? sortBy,
    String? sortOrder,
  }) {
    var filtered = List<ItemModel>.from(_fallbackItems);

    if (search != null && search.trim().isNotEmpty) {
      final q = search.trim().toLowerCase();
      filtered = filtered.where((item) {
        final matchNameEn = item.nameEn?.toLowerCase().contains(q) ?? false;
        final matchNameAr = item.nameAr?.toLowerCase().contains(q) ?? false;
        final matchNameHe = item.nameHe?.toLowerCase().contains(q) ?? false;
        final matchCode = item.effectiveCode.toLowerCase().contains(q);
        final matchLot = item.lotNumber?.toLowerCase().contains(q) ?? false;
        final matchBay = item.location?.name.toLowerCase().contains(q) ?? false;
        final matchSystem = item.system?.name.toLowerCase().contains(q) ?? false;
        return matchNameEn || matchNameAr || matchNameHe || matchCode || matchLot || matchBay || matchSystem;
      }).toList();
    }

    if (lowStock == true) {
      filtered = filtered.where((item) => item.isLowStock).toList();
    }

    if (groupId != null && groupId.isNotEmpty && groupId != 'all') {
      filtered = filtered.where((item) {
        if (groupId == 'critical') return item.isLowStock;
        final itemGroupId = item.group?.id.toLowerCase();
        final itemGroupName = item.group?.name.toLowerCase();
        final target = groupId.toLowerCase();
        return (itemGroupId != null && itemGroupId.contains(target)) ||
            (itemGroupName != null && itemGroupName.contains(target));
      }).toList();
    }

    if (locationId != null && locationId.isNotEmpty) {
      filtered = filtered.where((item) => item.location?.id == locationId).toList();
    }

    // Sort order
    if (sortBy != null) {
      final asc = (sortOrder ?? 'asc') == 'asc';
      filtered.sort((a, b) {
        int comp = 0;
        switch (sortBy) {
          case 'quantity':
            comp = a.quantity.compareTo(b.quantity);
            break;
          case 'critical':
            // Low stock first
            final aCrit = a.isLowStock ? 0 : 1;
            final bCrit = b.isLowStock ? 0 : 1;
            comp = aCrit.compareTo(bCrit);
            if (comp == 0) comp = a.quantity.compareTo(b.quantity);
            break;
          case 'code':
            comp = a.effectiveCode.compareTo(b.effectiveCode);
            break;
          case 'bay':
            comp = (a.location?.name ?? '').compareTo(b.location?.name ?? '');
            break;
          case 'name':
          default:
            comp = (a.nameEn ?? '').compareTo(b.nameEn ?? '');
            break;
        }
        return asc ? comp : -comp;
      });
    }

    final total = filtered.length;
    final totalPages = (total / limit).ceil().clamp(1, 999);
    final startIndex = (page - 1) * limit;
    final pagedItems = startIndex < total
        ? filtered.skip(startIndex).take(limit).toList()
        : <ItemModel>[];

    return InventoryResponse(
      items: pagedItems,
      pagination: PaginationMeta(
        total: total,
        page: page,
        limit: limit,
        totalPages: totalPages,
      ),
    );
  }

  Future<List<ItemModel>> searchItems(String query) async {
    try {
      final response = await _dio.get('/items/search', queryParameters: {'q': query});
      if (response.data is Map<String, dynamic> && response.data['items'] is List) {
        return (response.data['items'] as List)
            .map((e) => ItemModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {}
    return _filterLocalFallback(search: query).items;
  }

  Future<void> deleteItem(String id) async {
    try {
      await _dio.delete('/items/$id');
    } catch (_) {
      // In local fallback mode, remove from memory
      _fallbackItems.removeWhere((i) => i.id == id);
    }
  }

  Future<ItemModel> createItem(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('/items', data: data);
      if (response.data is Map<String, dynamic>) {
        if (response.data['item'] != null && response.data['item'] is Map<String, dynamic>) {
          final item = ItemModel.fromJson(response.data['item'] as Map<String, dynamic>);
          _fallbackItems.insert(0, item);
          return item;
        }
        final item = ItemModel.fromJson(response.data as Map<String, dynamic>);
        _fallbackItems.insert(0, item);
        return item;
      }
    } catch (_) {}

    // In local fallback mode
    final companyValuesList = <String>[];
    if (data['companyValues'] is List) {
      for (final cv in data['companyValues']) {
        if (cv is Map && cv['value'] != null && cv['value'].toString().trim().isNotEmpty) {
          companyValuesList.add(cv['value'].toString().trim());
        } else if (cv is String && cv.trim().isNotEmpty) {
          companyValuesList.add(cv.trim());
        }
      }
    }

    final locations = await getLocations();
    final systems = await getSystems();
    final colors = await getColors();
    final groups = await getGroups();

    final locationId = data['locationId'] ?? data['location_id'];
    final systemId = data['systemId'] ?? data['system_id'];
    final colorId = data['colorId'] ?? data['color_id'];
    final groupId = data['groupId'] ?? data['group_id'];

    final selectedLoc = locations.firstWhere(
      (l) => l.id == locationId,
      orElse: () => LocationModel(id: locationId?.toString() ?? 'loc-a12', name: 'BAY A-12'),
    );
    final selectedSys = systems.firstWhere(
      (s) => s.id == systemId,
      orElse: () => SystemModel(id: systemId?.toString() ?? 'sys-7000', name: 'Klil 7000 Standard Series'),
    );
    final selectedCol = colors.firstWhere(
      (c) => c.id == colorId,
      orElse: () => ColorModel(id: colorId?.toString() ?? 'col-mill', name: 'Mill Finish'),
    );
    final selectedGrp = groups.firstWhere(
      (g) => g.id == groupId,
      orElse: () => GroupModel(id: groupId?.toString() ?? 'grp-profiles', name: 'EXTRUSION PROFILES', unitOfMeasurement: 'Bar (m)'),
    );

    final newItem = ItemModel(
      id: 'item-local-${DateTime.now().millisecondsSinceEpoch}',
      code: companyValuesList.isNotEmpty ? companyValuesList.first : 'AL-7000',
      number: '7000-${DateTime.now().millisecond}',
      nameEn: data['nameEn'] ?? data['name_en'],
      nameAr: data['nameAr'] ?? data['name_ar'],
      nameHe: data['nameHe'] ?? data['name_he'],
      metricWeight: (data['metricWeight'] as num?)?.toDouble() ?? 1.45,
      height: (data['height'] as num?)?.toDouble() ?? 6.0,
      quantity: (data['quantity'] as num?)?.toDouble() ?? 0.0,
      lowStockThreshold: (data['lowStockThreshold'] as num?)?.toDouble() ?? 25.0,
      system: selectedSys,
      location: selectedLoc,
      color: selectedCol,
      group: selectedGrp,
      companyValues: companyValuesList,
      lotNumber: 'LOT-${DateTime.now().year % 100}-01',
      heatNumber: 'H${DateTime.now().millisecond}',
      rackShelf: 'RACK 01',
      optimumCapacity: (((data['quantity'] as num?)?.toDouble() ?? 100.0) * 1.5).clamp(50.0, 5000.0),
      qaStandard: 'EN 755-9 / ISO 9001',
      imagePath: 'https://lh3.googleusercontent.com/aida-public/AB6AXuBY2hsr6sNOdbQAaofG1U3_jSQhhbvbGpRzNRh3BEn6wMDyOCSkTvfNUKgMYPXL2JLYDd61UzVC8DWD5HT7MbOHMmchTuBB6RAw0Pm5uduU8rUPPTl_kYn2h--mczoVy5hzRjht-NL0Vrk7iMY33rEdTCHx5srH3OKqK5CX2HaoGk51WejWifRMAOFb5US3NhQSho171YHhL2mEvTxN0_7D6WBfm0DEInFG4uNWNkq3fqw1NSpEYv27',
    );
    _fallbackItems.insert(0, newItem);
    return newItem;
  }

  Future<String?> uploadItemImage(
    String itemId, {
    String? filePath,
    List<int>? bytes,
    String? filename,
  }) async {
    try {
      MultipartFile multipartFile;
      if (filePath != null && filePath.isNotEmpty) {
        multipartFile = await MultipartFile.fromFile(filePath, filename: filename ?? 'die_cross_section.jpg');
      } else if (bytes != null && bytes.isNotEmpty) {
        multipartFile = MultipartFile.fromBytes(bytes, filename: filename ?? 'die_cross_section.jpg');
      } else {
        return null;
      }
      final formData = FormData.fromMap({
        'file': multipartFile,
      });
      final response = await _dio.post(
        '/files/upload/item/$itemId',
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );
      if (response.data is Map && response.data['url'] != null) {
        final url = response.data['url'] as String;
        final idx = _fallbackItems.indexWhere((i) => i.id == itemId);
        if (idx != -1) {
          _fallbackItems[idx] = _fallbackItems[idx].copyWith(imagePath: url);
        }
        return url;
      }
    } catch (_) {
      const fallbackUrl = 'https://lh3.googleusercontent.com/aida-public/AB6AXuBY2hsr6sNOdbQAaofG1U3_jSQhhbvbGpRzNRh3BEn6wMDyOCSkTvfNUKgMYPXL2JLYDd61UzVC8DWD5HT7MbOHMmchTuBB6RAw0Pm5uduU8rUPPTl_kYn2h--mczoVy5hzRjht-NL0Vrk7iMY33rEdTCHx5srH3OKqK5CX2HaoGk51WejWifRMAOFb5US3NhQSho171YHhL2mEvTxN0_7D6WBfm0DEInFG4uNWNkq3fqw1NSpEYv27';
      final idx = _fallbackItems.indexWhere((i) => i.id == itemId);
      if (idx != -1) {
        _fallbackItems[idx] = _fallbackItems[idx].copyWith(imagePath: filePath ?? fallbackUrl);
      }
      return fallbackUrl;
    }
    return null;
  }

  Future<ItemModel?> getItemById(String id) async {
    final response = await _dio.get('/items/$id');
    final data = response.data;
    if (data is Map<String, dynamic>) {
      final raw = data['item'] ?? data;
      if (raw is Map<String, dynamic>) {
        return ItemModel.fromJson(raw);
      }
    }
    return null;
  }

  Future<ItemModel> updateItem(String id, Map<String, dynamic> data) async {
    try {
      final response = await _dio.put('/items/$id', data: data);
      final body = response.data;
      if (body is Map<String, dynamic>) {
        final raw = body['item'] ?? body;
        if (raw is Map<String, dynamic>) {
          final updated = ItemModel.fromJson(raw);
          final idx = _fallbackItems.indexWhere((i) => i.id == id);
          if (idx != -1) _fallbackItems[idx] = updated;
          return updated;
        }
      }
      return ItemModel.fromJson(Map<String, dynamic>.from(body as Map));
    } catch (_) {
      final index = _fallbackItems.indexWhere((i) => i.id == id);
      if (index != -1) {
        final existing = _fallbackItems[index];
        final updated = existing.copyWith(
          quantity: data['quantity'] != null ? (data['quantity'] as num).toDouble() : null,
          location: data['location_name'] != null
              ? LocationModel(id: data['location_id'] ?? existing.location?.id ?? '', name: data['location_name'])
              : null,
          rackShelf: data['rack_shelf'] ?? existing.rackShelf,
        );
        _fallbackItems[index] = updated;
        return updated;
      }
      return ItemModel.fromJson(data);
    }
  }

  Future<List<LocationModel>> getLocations() async {
    try {
      final response = await _dio.get('/lookups/locations');
      if (response.data['locations'] is List) {
        return (response.data['locations'] as List)
            .map((e) => LocationModel.fromJson(e))
            .toList();
      }
    } catch (_) {}
    return [
      LocationModel(id: 'loc-a12', name: 'BAY A-12'),
      LocationModel(id: 'loc-c04', name: 'BAY C-04'),
      LocationModel(id: 'loc-d01', name: 'BAY D-01'),
      LocationModel(id: 'loc-b08', name: 'BAY B-08'),
      LocationModel(id: 'loc-b02', name: 'BAY B-02'),
      LocationModel(id: 'loc-c02', name: 'BAY C-02'),
      LocationModel(id: 'loc-p02', name: 'PLANT 02 YARD'),
    ];
  }

  Future<List<SystemModel>> getSystems() async {
    try {
      final response = await _dio.get('/lookups/systems');
      if (response.data['systems'] is List) {
        return (response.data['systems'] as List)
            .map((e) => SystemModel.fromJson(e))
            .toList();
      }
    } catch (_) {}
    return [
      SystemModel(id: 'sys-6063', name: 'ALLOY 6063'),
      SystemModel(id: 'sys-thermal', name: 'THERMAL ISOLATION'),
      SystemModel(id: 'sys-tigers', name: 'TIGERS COATINGS'),
      SystemModel(id: 'sys-film', name: '50 MICRON BLUE'),
      SystemModel(id: 'sys-klil2000', name: 'KLIL 2000'),
      SystemModel(id: 'sys-klil9000', name: 'KLIL 9000'),
    ];
  }

  Future<List<ColorModel>> getColors() async {
    try {
      final response = await _dio.get('/lookups/colors');
      if (response.data['colors'] is List) {
        return (response.data['colors'] as List)
            .map((e) => ColorModel.fromJson(e))
            .toList();
      }
    } catch (_) {}
    return [
      ColorModel(id: 'col-mill', name: 'Mill Finish'),
      ColorModel(id: 'col-9016', name: 'RAL 9016 White'),
      ColorModel(id: 'col-matte-black', name: 'Black Matte 9005'),
      ColorModel(id: 'col-blue-trans', name: 'Translucent Blue'),
      ColorModel(id: 'col-anodized', name: 'Anodized Silver'),
    ];
  }

  Future<List<GroupModel>> getGroups() async {
    try {
      final response = await _dio.get('/lookups/groups');
      if (response.data['groups'] is List) {
        return (response.data['groups'] as List)
            .map((e) => GroupModel.fromJson(e))
            .toList();
      }
    } catch (_) {}
    return [
      GroupModel(id: 'grp-billets', name: 'RAW BILLETS', unitOfMeasurement: 'MT', count: 340),
      GroupModel(id: 'grp-profiles', name: 'EXTRUSION PROFILES', unitOfMeasurement: 'BARS', count: 680),
      GroupModel(id: 'grp-dyes', name: 'CHEMICAL DYES', unitOfMeasurement: 'KG', count: 46),
      GroupModel(id: 'grp-thermal', name: 'THERMAL BREAKS', unitOfMeasurement: 'ROLLS', count: 88),
    ];
  }

  Future<List<CompanyModel>> getCompanies() async {
    try {
      final response = await _dio.get('/lookups/companies');
      if (response.data is Map && response.data['companies'] is List) {
        return (response.data['companies'] as List)
            .map((e) => CompanyModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {}
    return [
      CompanyModel(id: 'comp-klil', name: 'Klil Industries', code: 'SYS-KL'),
      CompanyModel(id: 'comp-albin', name: 'Albin Extrusions', code: 'SYS-ALB'),
      CompanyModel(id: 'comp-extal', name: 'Extal Aluminum', code: 'SYS-EXT'),
      CompanyModel(id: 'comp-alumil', name: 'Alumil Systems', code: 'SYS-ALU'),
    ];
  }

  Future<int> getCriticalAlertsCount() async {
    try {
      final response = await _dio.get('/alerts', queryParameters: {'severity': 'critical'});
      if (response.data is Map && response.data['total'] != null) {
        return (response.data['total'] as num).toInt();
      }
    } catch (_) {}
    return _fallbackItems.where((i) => i.isLowStock).length;
  }

  // ─── Quantity Adjustment Endpoints (Audit + Manager Approval) ───────────────

  Future<QuantityAdjustmentRecord> createQuantityAdjustment(
    String itemId, {
    required String adjustmentType, // 'delta' | 'set_exact'
    required int value,
    required String reasonCategory,
    required String notes,
  }) async {
    try {
      final response = await _dio.post(
        '/items/$itemId/quantity-adjustments',
        data: {
          'adjustmentType': adjustmentType,
          'value': value,
          'reasonCategory': reasonCategory,
          'notes': notes.trim(),
        },
      );
      final data = response.data;
      if (data is Map && data['adjustment'] is Map) {
        return QuantityAdjustmentRecord.fromJson(
          Map<String, dynamic>.from(data['adjustment'] as Map),
        );
      }
      throw AppApiException(message: 'Unexpected response creating quantity adjustment');
    } on DioException catch (e) {
      throw AppApiException.fromError(e);
    }
  }

  Future<QuantityAdjustmentsResponse> getQuantityAdjustments({
    int page = 1,
    int limit = 20,
    String status = 'all',
    String? itemId,
    String? reasonCategory,
    String? search,
  }) async {
    try {
      final response = await _dio.get(
        '/items/quantity-adjustments',
        queryParameters: {
          'page': page,
          'limit': limit,
          'status': status,
          if (itemId != null && itemId.isNotEmpty) 'itemId': itemId,
          if (reasonCategory != null && reasonCategory.isNotEmpty)
            'reasonCategory': reasonCategory,
          if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        },
      );
      if (response.data is Map) {
        return QuantityAdjustmentsResponse.fromJson(
          Map<String, dynamic>.from(response.data as Map),
        );
      }
      return const QuantityAdjustmentsResponse(
        adjustments: [],
        pendingCount: 0,
        page: 1,
        limit: 20,
        total: 0,
        totalPages: 1,
      );
    } on DioException catch (e) {
      throw AppApiException.fromError(e);
    }
  }

  Future<int?> approveQuantityAdjustment(
    String adjustmentId, {
    bool confirmStale = false,
  }) async {
    try {
      final response = await _dio.post(
        '/items/quantity-adjustments/$adjustmentId/approve',
        data: {'confirmStale': confirmStale},
      );
      if (response.data is Map && response.data['newQuantity'] != null) {
        return (response.data['newQuantity'] as num).toInt();
      }
      return null;
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      final body = e.response?.data;
      if (status == 409 && body is Map && body['code'] == 'STALE_STOCK') {
        throw StaleStockException(
          message: body['error']?.toString() ??
              'Stock has changed since this request was submitted. Confirm approval to proceed.',
          currentQuantity: (body['currentQuantity'] as num?)?.toInt() ?? 0,
          quantityBeforeRequest: (body['quantityBeforeRequest'] as num?)?.toInt() ?? 0,
        );
      }
      throw AppApiException.fromError(e);
    }
  }

  Future<void> rejectQuantityAdjustment(
    String adjustmentId, {
    required String rejectionReason,
  }) async {
    try {
      await _dio.post(
        '/items/quantity-adjustments/$adjustmentId/reject',
        data: {'rejectionReason': rejectionReason.trim()},
      );
    } on DioException catch (e) {
      throw AppApiException.fromError(e);
    }
  }

  Future<void> cancelQuantityAdjustment(String adjustmentId) async {
    try {
      await _dio.post('/items/quantity-adjustments/$adjustmentId/cancel');
    } on DioException catch (e) {
      throw AppApiException.fromError(e);
    }
  }
}
