import 'dart:convert';
import 'dart:developer';
import 'dart:math' hide log;
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:my_project/services/api_service/api_endpoints.dart';

class DataMarchesAdminController extends GetxController {
  // Observable lists and state
  RxList<Map<String, dynamic>> marches = <Map<String, dynamic>>[].obs;
  RxList<Map<String, dynamic>> marchesEnArret = <Map<String, dynamic>>[].obs;
  RxList<Map<String, dynamic>> marchesEnCours = <Map<String, dynamic>>[].obs;
  RxList<Map<String, dynamic>> marchesEnRetard = <Map<String, dynamic>>[].obs;
  RxList<Map<String, dynamic>> marchesRisqueRetard =
      <Map<String, dynamic>>[].obs;

  // Map to store progress rates: <LotID, ProgressRate>
  RxMap<String, dynamic> progressMap = <String, dynamic>{}.obs;

  RxBool isLoading = false.obs;
  RxInt currentPage = 0.obs;
  RxInt totalElements = 0.obs;

  // Total pages is now a getter or computed, but for Obx binding we can keep RxInt and update it
  RxInt totalPages = 0.obs;

  RxString searchQuery = ''.obs;
  RxInt selectedFilter = 0.obs;

  final int pageSize = 25; // Updated to 25 per user request

  @override
  void onInit() {
    super.onInit();
    // Fetch delay status first to build progress map (Frontend-Side Join)
    fetchMarchesByDelayStatus(isBackground: true);
    fetchMarches();
  }

  /// Populate progress map from Delay Status API
  void _populateProgressMap(List<Map<String, dynamic>> items) {
    for (var item in items) {
      String? id = item['lotId']?.toString() ?? item['id']?.toString();
      if (id != null) {
        progressMap[id] = item['progressRate'] ?? 0;
      }
    }
    // Refresh to trigger updates
    marches.refresh();
    marchesEnCours.refresh();
    marchesEnArret.refresh();
  }

  /// Enrich a list of markets with progress from the map
  List<Map<String, dynamic>> _enrichWithProgress(
      List<Map<String, dynamic>> items) {
    return items.map((m) {
      var enriched = Map<String, dynamic>.from(m);
      String? id = enriched['id']?.toString() ?? enriched['lotId']?.toString();

      if (id != null && progressMap.containsKey(id)) {
        enriched['progress'] = progressMap[id];
      }
      return enriched;
    }).toList();
  }

  /// Update pagination info for local lists
  void _updateLocalPagination() {
    if (selectedFilter.value != 0) {
      int count = _getCurrentFullList().length;
      totalPages.value = (count / pageSize).ceil();
      if (totalPages.value == 0) totalPages.value = 1;

      // Ensure current page is valid
      if (currentPage.value >= totalPages.value) {
        currentPage.value = max(0, totalPages.value - 1);
      }
    }
  }

  /// Helper to get the full (unsliced) list for current filter + search
  List<Map<String, dynamic>> _getCurrentFullList() {
    List<Map<String, dynamic>> list;
    switch (selectedFilter.value) {
      case 1:
        list = marchesEnCours;
        break;
      case 2:
        list = marchesEnArret;
        break;
      case 3:
        list = marchesRisqueRetard;
        break;
      case 4:
        list = marchesEnRetard;
        break;
      default:
        list = marches;
        break;
    }

    // Apply local search
    if (searchQuery.isNotEmpty) {
      String q = searchQuery.value.toLowerCase();
      return list.where((m) {
        String name = (m['name'] ?? m['titled'] ?? '').toString().toLowerCase();
        String num = (m['numbMarch'] ?? '').toString().toLowerCase();
        return name.contains(q) || num.contains(q);
      }).toList();
    }
    return list;
  }

  /// Fetch marchés from API (Backend Pagination)
  Future<void> fetchMarches({int page = 0}) async {
    if (isLoading.value) return;

    isLoading.value = true;

    try {
      final url = ApiEndpoints.getAllLotsByName(
        page: page,
        size: pageSize,
        name: selectedFilter.value == 0 ? searchQuery.value : '',
      );

      log('Fetching marchés page $page: $url',
          name: 'DataMarchesAdminController');

      final response = await http
          .get(Uri.parse(url), headers: {'Content-Type': 'application/json'});

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        List<dynamic> content = [];
        if (data is Map) {
          content = data['content'] ?? [];
          totalElements.value = data['totalElements'] ?? 0;
          totalPages.value = data['totalPages'] ?? 1;
          currentPage.value = data['number'] ?? page;
        } else if (data is List) {
          content = data;
          totalElements.value = data.length;
          totalPages.value = (data.length / pageSize).ceil();
          currentPage.value = 0;
        }

        var mapped = content.map((e) => Map<String, dynamic>.from(e)).toList();
        marches.value = _enrichWithProgress(mapped);
      }
    } catch (e) {
      log('Exception fetching marchés: $e', name: 'DataMarchesAdminController');
    } finally {
      isLoading.value = false;
    }
  }

  /// Fetch marchés by Ordre de Service status
  Future<void> fetchMarchesByOsStatus(String status) async {
    if (isLoading.value) return;
    isLoading.value = true;
    try {
      final url = ApiEndpoints.getLotsByOsStatus(status);
      final response = await http
          .get(Uri.parse(url), headers: {'Content-Type': 'application/json'});

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        List<dynamic> content = (data is List) ? data : (data['content'] ?? []);

        var mapped = content.map((e) => Map<String, dynamic>.from(e)).toList();
        var enriched = _enrichWithProgress(mapped);

        if (status == 'ARRET')
          marchesEnArret.value = enriched;
        else if (status == '!ARRET') marchesEnCours.value = enriched;

        _updateLocalPagination();
      }
    } catch (e) {
      log('Exception fetching OS status: $e',
          name: 'DataMarchesAdminController');
    } finally {
      isLoading.value = false;
    }
  }

  /// Fetch marchés by Delay status
  Future<void> fetchMarchesByDelayStatus({bool isBackground = false}) async {
    if (isLoading.value && !isBackground) return;
    if (!isBackground) isLoading.value = true;

    try {
      final url = ApiEndpoints.getLotsByDelayStatus;
      final response = await http
          .get(Uri.parse(url), headers: {'Content-Type': 'application/json'});

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        List<dynamic> content = (data is List) ? data : (data['content'] ?? []);
        List<Map<String, dynamic>> allItems =
            content.map((e) => Map<String, dynamic>.from(e)).toList();

        _populateProgressMap(allItems);

        var retardItems =
            allItems.where((m) => m['status'] == 'EN_RETARD').toList();
        var risqueItems = allItems
            .where((m) => m['status'] == 'EN_RISQUE_DE_RETARD')
            .toList();

        marchesEnRetard.value = retardItems.map((m) {
          m['progress'] = m['progressRate'];
          return m;
        }).toList();
        marchesRisqueRetard.value = risqueItems.map((m) {
          m['progress'] = m['progressRate'];
          return m;
        }).toList();

        _updateLocalPagination();
      }
    } catch (e) {
      log('Exception fetching delay status: $e',
          name: 'DataMarchesAdminController');
    } finally {
      if (!isBackground) isLoading.value = false;
    }
  }

  /// Fetch from new Dashboard API
  Future<void> fetchDashboardCategories(
      String status, RxList<Map<String, dynamic>> targetList) async {
    isLoading.value = true;
    try {
      final url = ApiEndpoints.getMarchesByDashboardStatus(status);
      final response = await http
          .get(Uri.parse(url), headers: {'Content-Type': 'application/json'});

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        List<dynamic> content = (data is List) ? data : (data['content'] ?? []);

        // Map properties if needed (e.g. progressRate -> progress)
        var mapped = content.map((e) {
          var m = Map<String, dynamic>.from(e);
          if (m.containsKey('progressRate')) m['progress'] = m['progressRate'];
          return m;
        }).toList();

        targetList.value = mapped;
        _updateLocalPagination();
      }
    } catch (e) {
      log('Error fetching $status: $e', name: 'DataMarchesAdminController');
    } finally {
      isLoading.value = false;
    }
  }

  /// Handle filter change
  void onFilterChanged(int filterIndex) {
    selectedFilter.value = filterIndex;
    currentPage.value = 0;

    switch (filterIndex) {
      case 1: // En cours
        fetchDashboardCategories('EN_COURS', marchesEnCours);
        break;
      case 2: // Achevé (prev Arrêt)
        fetchDashboardCategories('ACHEVE', marchesEnArret);
        break;
      case 3: // Risque
        fetchDashboardCategories('EN_RISQUE', marchesRisqueRetard);
        break;
      case 4: // Retard
        fetchDashboardCategories('EN_RETARD', marchesEnRetard);
        break;
      case 0:
      default:
        fetchMarches(page: 0);
        break;
    }

    _updateLocalPagination();
  }

  /// Pagination methods
  Future<void> goToPage(int page) async {
    if (page >= 0 && page < totalPages.value) {
      if (selectedFilter.value == 0) {
        await fetchMarches(page: page);
      } else {
        currentPage.value = page; // Local pagination update
      }
    }
  }

  Future<void> nextPage() async {
    if (currentPage.value < totalPages.value - 1)
      goToPage(currentPage.value + 1);
  }

  Future<void> previousPage() async {
    if (currentPage.value > 0) goToPage(currentPage.value - 1);
  }

  /// Search logic
  Future<void> search(String query) async {
    searchQuery.value = query;
    currentPage.value = 0; // Reset page on search

    if (selectedFilter.value == 0) {
      await fetchMarches(page: 0);
    } else {
      // Local filter
      _updateLocalPagination();
      marches.refresh(); // Trigger Obx
      marchesEnCours.refresh();
      marchesEnArret.refresh();
      marchesRisqueRetard.refresh();
      marchesEnRetard.refresh();
    }
  }

  /// Refresh
  Future<void> refresh() async {
    switch (selectedFilter.value) {
      case 1:
        await fetchDashboardCategories('EN_COURS', marchesEnCours);
        break;
      case 2:
        await fetchDashboardCategories('ACHEVE', marchesEnArret);
        break;
      case 3:
        await fetchDashboardCategories('EN_RISQUE', marchesRisqueRetard);
        break;
      case 4:
        await fetchDashboardCategories('EN_RETARD', marchesEnRetard);
        break;
      case 0:
      default:
        await fetchMarchesByDelayStatus(isBackground: true);
        await fetchMarches(page: currentPage.value);
        break;
    }
  }

  /// Get validated count for display header
  int get displayCount {
    if (selectedFilter.value == 0) return totalElements.value;
    return _getCurrentFullList().length;
  }

  /// Get the currently visible list (sliced for pagination)
  List<Map<String, dynamic>> get filteredMarches {
    if (selectedFilter.value == 0) return marches;

    // Local pagination slicing
    List<Map<String, dynamic>> fullList = _getCurrentFullList();

    int start = currentPage.value * pageSize;
    if (start >= fullList.length) {
      // Safety fallback
      return [];
    }

    int end = min(start + pageSize, fullList.length);
    return fullList.sublist(start, end);
  }
}
