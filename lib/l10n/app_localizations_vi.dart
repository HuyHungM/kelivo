// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get avatarInputInvalid =>
      'Nhập tên biểu tượng hợp lệ hoặc URL hình ảnh HTTP(S).';

  @override
  String get modelAvatarTitle => 'Biểu tượng mô hình';

  @override
  String get avatarColor => 'Màu sắc';

  @override
  String get avatarMonochrome => 'Đơn sắc';

  @override
  String get settingsSearchHint => 'Tìm kiếm cài đặt';

  @override
  String get settingsSearchCancel => 'Hủy';

  @override
  String get settingsSearchClear => 'Xóa nội dung tìm kiếm';

  @override
  String get settingsSearchSuggestions => 'Truy cập nhanh';

  @override
  String get settingsSearchNoResults => 'Không tìm thấy cài đặt';

  @override
  String get settingsSearchNoResultsHint =>
      'Hãy thử tên khác hoặc từ khóa ngắn hơn.';

  @override
  String settingsSearchResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kết quả',
      one: '1 kết quả',
    );
    return '$_temp0';
  }

  @override
  String get helloWorld => 'Xin chào, thế giới!';

  @override
  String get settingsPageBackButton => 'Quay lại';

  @override
  String get settingsPageTitle => 'Cài đặt';

  @override
  String get settingsPageDarkMode => 'Tối';

  @override
  String get settingsPageLightMode => 'Sáng';

  @override
  String get settingsPageSystemMode => 'Theo hệ thống';

  @override
  String get settingsPageWarningMessage =>
      'Một số dịch vụ chưa được cấu hình; các tính năng có thể bị hạn chế.';

  @override
  String get settingsPageGeneralSection => 'Chung';

  @override
  String get settingsPageColorMode => 'Chế độ màu';

  @override
  String get settingsPageDisplay => 'Tùy chọn';

  @override
  String get settingsPageDisplaySubtitle =>
      'Tùy chọn giao diện, hành vi và tương tác';

  @override
  String get settingsPageAssistant => 'Trợ lý';

  @override
  String get settingsPageAssistantSubtitle => 'Trợ lý và phong cách mặc định';

  @override
  String get settingsPageModelsServicesSection => 'Mô hình & Dịch vụ';

  @override
  String get settingsPageDefaultModel => 'Mô hình mặc định';

  @override
  String get settingsPageProviders => 'Nhà cung cấp';

  @override
  String get settingsPageHotkeys => 'Phím tắt';

  @override
  String get settingsPageSearch => 'Tìm kiếm';

  @override
  String get settingsPageTts => 'TTS';

  @override
  String get settingsPageMcp => 'MCP';

  @override
  String get settingsPageQuickPhrase => 'Cụm từ nhanh';

  @override
  String get settingsPageInstructionInjection => 'Chèn chỉ dẫn';

  @override
  String get settingsPageDataSection => 'Dữ liệu';

  @override
  String get settingsPageBackup => 'Bản sao lưu';

  @override
  String get settingsPageChatStorage => 'Lưu trữ trò chuyện';

  @override
  String get settingsPageCalculating => 'Đang tính toán…';

  @override
  String get storageSpacePageTitle => 'Dung lượng lưu trữ';

  @override
  String get storageSpaceRefreshTooltip => 'Làm mới';

  @override
  String get storageSpaceLoadFailed =>
      'Không thể tải tệp hoặc kiểm tra hình ảnh nào đang được sử dụng. Vui lòng làm mới rồi thử lại.';

  @override
  String get storageSpaceCopyErrorDetails => 'Sao chép chi tiết lỗi';

  @override
  String get storageAttachmentChecking =>
      'Đang kiểm tra việc sử dụng tệp đính kèm…';

  @override
  String get storageAttachmentCheckFailed =>
      'Không thể kiểm tra việc sử dụng tệp đính kèm. Làm mới để thử lại.';

  @override
  String get storageSpaceCopyErrorFailed =>
      'Không thể sao chép chi tiết lỗi. Vui lòng thử lại.';

  @override
  String get storageSpaceTotalLabel => 'Đã dùng';

  @override
  String storageSpaceClearableLabel(String size) {
    return 'Có thể dọn: $size';
  }

  @override
  String storageSpaceClearableHint(String size) {
    return 'Có thể dọn an toàn: $size';
  }

  @override
  String get storageSpaceCategoryImages => 'Hình ảnh';

  @override
  String get storageSpaceCategoryFiles => 'Tệp';

  @override
  String get storageSpaceCategoryFonts => 'Phông chữ';

  @override
  String get storageSpaceCategoryLocalModels => 'Mô hình cục bộ';

  @override
  String get storageSpaceOtherHint =>
      'Phông chữ, mô hình cục bộ đã tải xuống và các tệp khác của ứng dụng.';

  @override
  String get storageSpaceSubOtherApp => 'Tệp ứng dụng';

  @override
  String get storageSpaceCategoryChatData => 'Bản ghi trò chuyện';

  @override
  String get storageSpaceCategoryLegacyChatData => 'Bản ghi trò chuyện (Cũ)';

  @override
  String get storageSpaceCategoryRestoreTraces => 'Dấu vết khôi phục';

  @override
  String get storageSpaceCategoryDisplacedDatabases =>
      'Cơ sở dữ liệu được tách ra';

  @override
  String get storageSpaceSubDisplacedDatabases =>
      'Được giữ lại trước khi tự động xây dựng lại';

  @override
  String get storageSpaceClearDisplacedDatabasesConfirmMessage =>
      'Xóa các cơ sở dữ liệu được tách ra này? Kelivo đã giữ chúng lại khi xây dựng lại cơ sở dữ liệu và chúng có thể là bản sao duy nhất còn tồn tại của các cuộc trò chuyện và cài đặt đó. Thao tác này không thể hoàn tác.';

  @override
  String get storageSpaceRestoreTracesHint =>
      'Các bản chụp dữ liệu trước đó được giữ lại sau khi khôi phục hoàn tất. Việc xóa chúng không ảnh hưởng đến dữ liệu hiện tại của ứng dụng.';

  @override
  String get storageSpaceClearRestoreTracesButton => 'Xóa dấu vết khôi phục';

  @override
  String get storageSpaceClearDisplacedDatabasesButton =>
      'Xóa cơ sở dữ liệu được tách ra';

  @override
  String get storageSpaceClearRestoreTracesConfirmMessage =>
      'Xóa các bản chụp khôi phục đã hoàn tất? Cơ sở dữ liệu, cài đặt và tệp hiện tại của bạn sẽ không bị ảnh hưởng.';

  @override
  String get storageSpaceSubCompletedRestoreRuns =>
      'Bản chụp khôi phục đã hoàn tất';

  @override
  String get storageSpaceCategoryCache => 'Bộ nhớ đệm';

  @override
  String get storageSpaceCategoryLogs => 'Nhật ký';

  @override
  String get storageSpaceCategoryOther => 'Khác';

  @override
  String get storageSpaceSafeToClearHint =>
      'Có thể dọn an toàn. Thao tác này sẽ không ảnh hưởng đến lịch sử trò chuyện của bạn.';

  @override
  String get storageSpaceLegacyChatDataHint =>
      'Đây là các tệp Hive được giữ lại từ trước khi di chuyển sang SQLite. Việc xóa chúng sẽ không xóa các bản ghi trò chuyện hiện tại của bạn.';

  @override
  String get storageSpaceNotSafeToClearHint =>
      'Có thể ảnh hưởng đến lịch sử trò chuyện của bạn. Hãy cẩn thận khi xóa.';

  @override
  String get storageSpaceBreakdownTitle => 'Chi tiết';

  @override
  String get storageSpaceSubChatMessages => 'Tin nhắn';

  @override
  String get storageSpaceSubChatConversations => 'Cuộc trò chuyện';

  @override
  String get storageSpaceSubChatToolEvents => 'Sự kiện công cụ';

  @override
  String get storageSpaceSubChatDatabase => 'Cơ sở dữ liệu trò chuyện';

  @override
  String get storageSpaceSubChatWriteAheadLog => 'Nhật ký ghi trước';

  @override
  String get storageSpaceSubChatSharedMemory => 'Chỉ mục bộ nhớ dùng chung';

  @override
  String get storageSpaceSubCacheAvatars => 'Bộ nhớ đệm ảnh đại diện';

  @override
  String get storageSpaceSubCacheOther => 'Bộ nhớ đệm khác';

  @override
  String get storageSpaceSubCacheSystem => 'Bộ nhớ đệm hệ thống';

  @override
  String get storageSpaceSubLogsContext => 'Nhật ký ngữ cảnh';

  @override
  String get storageSpaceSubLogsFlutter => 'Nhật ký Flutter';

  @override
  String get storageSpaceSubLogsRequests => 'Nhật ký mạng';

  @override
  String get storageSpaceSubLogsOther => 'Nhật ký khác';

  @override
  String get storageSpaceClearConfirmTitle => 'Xác nhận dọn dẹp';

  @override
  String storageSpaceClearConfirmMessage(String targetName) {
    return 'Dọn $targetName?';
  }

  @override
  String get storageSpaceClearButton => 'Dọn';

  @override
  String storageSpaceClearDone(String targetName) {
    return 'Đã dọn $targetName';
  }

  @override
  String storageSpaceClearFailed(String error) {
    return 'Không thể dọn: $error';
  }

  @override
  String get storageSpaceClearAvatarCacheButton =>
      'Xóa bộ nhớ đệm ảnh đại diện';

  @override
  String get storageSpaceClearCacheButton => 'Xóa bộ nhớ đệm';

  @override
  String get storageSpaceClearLogsButton => 'Xóa nhật ký';

  @override
  String get storageSpaceClearLegacyChatDataButton =>
      'Xóa bản ghi trò chuyện cũ';

  @override
  String get storageSpaceExportLegacyChatFileButton => 'Xuất';

  @override
  String storageSpaceExportDone(Object fileName) {
    return 'Đã xuất $fileName';
  }

  @override
  String storageSpaceExportFailed(Object error) {
    return 'Xuất không thành công: $error';
  }

  @override
  String get storageSpaceClearLegacyChatDataConfirmMessage =>
      'Xóa các tệp trò chuyện cũ được giữ lại? Các bản ghi trò chuyện SQLite hiện tại của bạn vẫn sẽ khả dụng.';

  @override
  String get storageSpaceViewLogsButton => 'Xem nhật ký';

  @override
  String get storageSpaceDeleteConfirmTitle => 'Xác nhận xóa';

  @override
  String storageSpaceDeleteUploadsConfirmMessage(int count) {
    return 'Xóa $count mục và các bản sao tệp đính kèm trong cuộc trò chuyện liên quan? Các tệp đính kèm này sẽ không còn khả dụng trong lịch sử trò chuyện.';
  }

  @override
  String storageSpaceDeletedUploadsDone(int count) {
    return 'Đã xóa $count mục';
  }

  @override
  String get storageSpaceNoUploads => 'Không có mục nào';

  @override
  String get storageSpaceSelectAll => 'Chọn tất cả';

  @override
  String get storageSpaceClearSelection => 'Xóa lựa chọn';

  @override
  String storageSpaceSelectedCount(int count) {
    return 'Đã chọn $count mục';
  }

  @override
  String storageSpaceUploadsCount(int count) {
    return '$count mục';
  }

  @override
  String get storageSpaceSortLabel => 'Sắp xếp';

  @override
  String get storageSpaceSortNewest => 'Mới nhất';

  @override
  String get storageSpaceSortOldest => 'Cũ nhất';

  @override
  String get storageSpaceSortLargest => 'Lớn nhất';

  @override
  String get storageSpaceSortSmallest => 'Nhỏ nhất';

  @override
  String get settingsPageAboutSection => 'Giới thiệu';

  @override
  String get settingsPageAbout => 'Giới thiệu';

  @override
  String get settingsPageStatistics => 'Thống kê';

  @override
  String get settingsPageDocs => 'Tài liệu';

  @override
  String get settingsPageLogs => 'Nhật ký';

  @override
  String get settingsPageSponsor => 'Tài trợ';

  @override
  String get settingsPageShare => 'Chia sẻ';

  @override
  String get statsPageTitle => 'Thống kê';

  @override
  String get statsPageRangeAllTime => 'Toàn bộ thời gian';

  @override
  String get statsPageRangeLast30Days => '30 ngày';

  @override
  String get statsPageRangeCustom => 'Tùy chỉnh';

  @override
  String get statsPageHeatmapTitle => 'Bản đồ nhiệt trò chuyện';

  @override
  String get statsPageHeatmapLess => 'Ít';

  @override
  String get statsPageHeatmapMore => 'Nhiều';

  @override
  String get statsPageModelColumn => 'Mô hình';

  @override
  String get statsPageAssistantColumn => 'Trợ lý';

  @override
  String get statsPageEmptyTitle => 'Chưa có dữ liệu sử dụng';

  @override
  String get statsPageUnknownProvider => 'Nhà cung cấp không xác định';

  @override
  String get statsPageUnknownAssistant => 'Trợ lý mặc định';

  @override
  String get statsPageUnknownModel => 'Mô hình không xác định';

  @override
  String get statsPageUnknownTopic => 'Chủ đề chưa có tiêu đề';

  @override
  String get statsPageCustomRangeTitle => 'Khoảng thời gian tùy chỉnh';

  @override
  String get statsPageCustomRangeStart => 'Bắt đầu';

  @override
  String get statsPageCustomRangeEnd => 'Kết thúc';

  @override
  String get statsPageCustomRangeCancel => 'Hủy';

  @override
  String get statsPageCustomRangeApply => 'Áp dụng';

  @override
  String get sponsorPageMethodsSectionTitle => 'Phương thức tài trợ';

  @override
  String get sponsorPageSponsorsSectionTitle => 'Người tài trợ';

  @override
  String get sponsorPageEmpty => 'Chưa có người tài trợ';

  @override
  String get sponsorPageAfdianTitle => 'Afdian';

  @override
  String get sponsorPageAfdianSubtitle => 'afdian.com/a/kelivo';

  @override
  String get sponsorPageWeChatTitle => 'Tài trợ qua WeChat';

  @override
  String get sponsorPageWeChatSubtitle => 'Mã tài trợ WeChat';

  @override
  String get sponsorPageScanQrHint => 'Quét mã QR để tài trợ';

  @override
  String get languageDisplaySimplifiedChinese => 'Tiếng Trung giản thể';

  @override
  String get languageDisplayEnglish => 'Tiếng Anh';

  @override
  String get languageDisplayTraditionalChinese => 'Tiếng Trung phồn thể';

  @override
  String get languageDisplayJapanese => 'Tiếng Nhật';

  @override
  String get languageDisplayKorean => 'Tiếng Hàn';

  @override
  String get languageDisplayFrench => 'Tiếng Pháp';

  @override
  String get languageDisplayGerman => 'Tiếng Đức';

  @override
  String get languageDisplayItalian => 'Tiếng Ý';

  @override
  String get languageDisplaySpanish => 'Tiếng Tây Ban Nha';

  @override
  String get languageSelectSheetTitle => 'Chọn ngôn ngữ dịch';

  @override
  String get languageSelectSheetClearButton => 'Xóa bản dịch';

  @override
  String get homePageClearContext => 'Xóa ngữ cảnh';

  @override
  String contextMessageCount(int count) {
    return '$count tin nhắn';
  }

  @override
  String contextMessageCountLimited(int actual, int configured) {
    return '$actual/$configured tin nhắn';
  }

  @override
  String get homePageDefaultAssistant => 'Trợ lý mặc định';

  @override
  String get mermaidExportPng => 'Xuất PNG';

  @override
  String get mermaidExportFailed => 'Xuất không thành công';

  @override
  String get mermaidImageTab => 'Hình ảnh';

  @override
  String get mermaidCodeTab => 'Mã';

  @override
  String get mermaidFullScreen => 'Toàn màn hình';

  @override
  String get mermaidGeneratingImage => 'Đang tạo hình ảnh';

  @override
  String get mermaidGenerationFailedHint =>
      'Tạo hình ảnh không thành công. Hãy thử hỏi theo cách khác.';

  @override
  String get mermaidPreviewOpen => 'Mở bản xem trước';

  @override
  String get mermaidPreviewOpenFailed => 'Không thể mở bản xem trước';

  @override
  String get assistantProviderDefaultAssistantName => 'Trợ lý mặc định';

  @override
  String get assistantProviderSampleAssistantName => 'Trợ lý mẫu';

  @override
  String get assistantProviderNewAssistantName => 'Trợ lý mới';

  @override
  String assistantProviderSampleAssistantSystemPrompt(String model_name) {
    return 'Bạn là $model_name, một trợ lý AI hữu ích. Hãy trả lời chính xác và ngắn gọn; nói rõ khi bạn không chắc chắn. Ưu tiên cấu trúc rõ ràng (đoạn văn ngắn hoặc danh sách) khi hữu ích. Theo mặc định, hãy trả lời bằng ngôn ngữ của người dùng.';
  }

  @override
  String get displaySettingsPageLanguageTitle => 'Ngôn ngữ ứng dụng';

  @override
  String get displaySettingsPageLanguageSubtitle => 'Chọn ngôn ngữ giao diện';

  @override
  String get assistantTagsManageTitle => 'Quản lý thẻ';

  @override
  String get assistantTagsCreateButton => 'Tạo';

  @override
  String get assistantTagsCreateDialogTitle => 'Tạo thẻ';

  @override
  String get assistantTagsCreateDialogOk => 'Tạo';

  @override
  String get assistantTagsCreateDialogCancel => 'Hủy';

  @override
  String get assistantTagsNameHint => 'Tên thẻ';

  @override
  String get assistantTagsRenameButton => 'Đổi tên';

  @override
  String get assistantTagsRenameDialogTitle => 'Đổi tên thẻ';

  @override
  String get assistantTagsRenameDialogOk => 'Đổi tên';

  @override
  String get assistantTagsDeleteButton => 'Xóa';

  @override
  String get assistantTagsDeleteConfirmTitle => 'Xóa thẻ';

  @override
  String get assistantTagsDeleteConfirmContent =>
      'Bạn có chắc muốn xóa thẻ này không?';

  @override
  String get assistantTagsDeleteConfirmOk => 'Xóa';

  @override
  String get assistantTagsDeleteConfirmCancel => 'Hủy';

  @override
  String get assistantTagsContextMenuEditAssistant => 'Chỉnh sửa trợ lý';

  @override
  String get assistantTagsContextMenuManageTags => 'Quản lý thẻ';

  @override
  String get mcpTransportOptionStdio => 'STDIO';

  @override
  String get mcpTransportTagStdio => 'STDIO';

  @override
  String get mcpTransportTagInmemory => 'Tích hợp sẵn';

  @override
  String get mcpTransportTagSse => 'SSE';

  @override
  String get mcpTransportTagHttp => 'HTTP';

  @override
  String get mcpServerEditSheetStdioCommandLabel => 'Lệnh';

  @override
  String get mcpServerEditSheetStdioArgumentsLabel => 'Đối số';

  @override
  String get mcpServerEditSheetStdioWorkingDirectoryLabel =>
      'Thư mục làm việc (tùy chọn)';

  @override
  String get mcpWorkspaceBindingLabel =>
      'Liên kết không gian làm việc (tùy chọn)';

  @override
  String get mcpFollowConversationWorkspace =>
      'Theo không gian làm việc của cuộc trò chuyện';

  @override
  String mcpFollowConversationWorkspaceHint(int limit) {
    return 'Gắn không gian làm việc của cuộc trò chuyện này tại /workspace. Cuộc trò chuyện chưa liên kết sẽ khởi động mà không gắn không gian làm việc. Tối đa $limit tiến trình được chia sẻ giữa các máy chủ ở chế độ này. Các tiến trình nhàn rỗi sẽ tự động đóng.';
  }

  @override
  String get mcpStatusOnDemand => 'Khởi động khi cần';

  @override
  String get mcpWorkspaceBindingHint =>
      'Máy chủ có thể truy cập không gian làm việc này tại /workspace. Để trống Thư mục làm việc để khởi động tại đó. Liên kết sẽ không thay đổi khi bạn chuyển cuộc trò chuyện.';

  @override
  String get mcpWorkspaceBindingMobileOnly =>
      'Liên kết không gian làm việc khả dụng trong môi trường Linux trên thiết bị di động. Hãy hủy liên kết để chạy máy chủ này trên máy tính để bàn.';

  @override
  String get mcpServerEditSheetStdioEnvironmentTitle => 'Môi trường';

  @override
  String get mcpServerEditSheetStdioEnvNameLabel => 'Tên';

  @override
  String get mcpServerEditSheetStdioEnvValueLabel => 'Giá trị';

  @override
  String get mcpServerEditSheetStdioAddEnv => 'Thêm biến môi trường';

  @override
  String get mcpServerEditSheetStdioCommandRequired =>
      'STDIO yêu cầu nhập lệnh';

  @override
  String get assistantTagsContextMenuDeleteAssistant => 'Xóa trợ lý';

  @override
  String get assistantTagsClearTag => 'Gỡ thẻ';

  @override
  String get displaySettingsPageLanguageChineseLabel => 'Tiếng Trung giản thể';

  @override
  String get displaySettingsPageLanguageEnglishLabel => 'Tiếng Anh';

  @override
  String get homePagePleaseSelectModel => 'Vui lòng chọn mô hình trước';

  @override
  String get homePagePleaseSetupTranslateModel =>
      'Vui lòng thiết lập mô hình dịch trước';

  @override
  String get homePageTranslating => 'Đang dịch...';

  @override
  String homePageTranslateFailed(String error) {
    return 'Dịch không thành công: $error';
  }

  @override
  String get chatServiceDefaultConversationTitle => 'Cuộc trò chuyện mới';

  @override
  String get userProviderDefaultUserName => 'Người dùng';

  @override
  String get homePageDeleteMessage => 'Xóa phiên bản này';

  @override
  String get homePageDeleteMessageConfirm =>
      'Bạn có chắc muốn xóa phiên bản này không? Thao tác này không thể hoàn tác.';

  @override
  String get homePageDeleteOtherVersions => 'Xóa các phiên bản khác';

  @override
  String homePageDeleteOtherVersionsConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sẽ xóa $count phiên bản khác.',
    );
    return 'Giữ phiên bản này của tin nhắn? $_temp0 Thao tác này không thể hoàn tác.';
  }

  @override
  String get homePageDeleteAllVersions => 'Xóa tất cả phiên bản';

  @override
  String get homePageDeleteAllVersionsConfirm =>
      'Bạn có chắc muốn xóa tất cả phiên bản của tin nhắn này không? Thao tác này không thể hoàn tác.';

  @override
  String get homePageCancel => 'Hủy';

  @override
  String get homePageDelete => 'Xóa';

  @override
  String get homePageSelectMessagesToShare =>
      'Vui lòng chọn tin nhắn để chia sẻ';

  @override
  String get homePageDone => 'Xong';

  @override
  String get homePageDropToUpload => 'Thả tệp để tải lên';

  @override
  String get assistantEditPageTitle => 'Trợ lý';

  @override
  String get assistantEditPageNotFound => 'Không tìm thấy trợ lý';

  @override
  String get assistantEditPageBasicTab => 'Cơ bản';

  @override
  String get assistantEditPagePromptsTab => 'Lời nhắc';

  @override
  String get assistantEditPageMcpTab => 'MCP';

  @override
  String get assistantEditPageQuickPhraseTab => 'Cụm từ nhanh';

  @override
  String get assistantEditPageCustomTab => 'Tùy chỉnh';

  @override
  String get assistantEditPageRegexTab => 'Thay thế Regex';

  @override
  String get assistantEditPageLocalToolsTab => 'Công cụ cục bộ';

  @override
  String get assistantEditTabLayoutTooltip => 'Tùy chỉnh tab';

  @override
  String get assistantEditTabLayoutTitle => 'Tùy chỉnh tab';

  @override
  String get assistantEditTabLayoutSubtitle =>
      'Kéo các tab để sắp xếp lại. Tắt những tab bạn không cần.';

  @override
  String get assistantEditOutlineModeTitle => 'Kiểu danh sách mục';

  @override
  String get assistantEditOutlineModeSubtitle =>
      'Hiển thị tổng quan trợ lý trước, sau đó mở từng phần cài đặt từ danh sách.';

  @override
  String get assistantEditTabLayoutResetTooltip => 'Đặt lại bố cục tab';

  @override
  String get assistantEditTabLayoutAtLeastOneVisible =>
      'Giữ ít nhất một tab hiển thị';

  @override
  String assistantEditTabLayoutDragHandle(String tab) {
    return 'Kéo để sắp xếp lại $tab';
  }

  @override
  String get assistantEditRegexDescription =>
      'Tạo quy tắc regex để viết lại hoặc điều chỉnh cách hiển thị tin nhắn của người dùng/trợ lý.';

  @override
  String get assistantEditAddRegexButton => 'Thêm quy tắc Regex';

  @override
  String get assistantRegexAddTitle => 'Thêm quy tắc Regex';

  @override
  String get assistantRegexEditTitle => 'Chỉnh sửa quy tắc Regex';

  @override
  String get assistantRegexNameLabel => 'Tên quy tắc';

  @override
  String get assistantRegexPatternLabel => 'Biểu thức chính quy';

  @override
  String get assistantRegexReplacementLabel => 'Chuỗi thay thế';

  @override
  String get assistantRegexScopeLabel => 'Phạm vi áp dụng';

  @override
  String get assistantRegexScopeUser => 'Người dùng';

  @override
  String get assistantRegexScopeAssistant => 'Trợ lý';

  @override
  String get assistantRegexScopeVisualOnly => 'Chỉ hiển thị';

  @override
  String get assistantRegexScopeReplaceOnly => 'Chỉ thay thế';

  @override
  String get assistantRegexAddAction => 'Thêm';

  @override
  String get assistantRegexSaveAction => 'Lưu';

  @override
  String get assistantRegexDeleteButton => 'Xóa';

  @override
  String get assistantRegexValidationError =>
      'Vui lòng nhập tên, regex và chọn ít nhất một phạm vi.';

  @override
  String get assistantRegexInvalidPattern => 'Biểu thức chính quy không hợp lệ';

  @override
  String get assistantRegexCancelButton => 'Hủy';

  @override
  String get assistantRegexUntitled => 'Quy tắc chưa có tên';

  @override
  String get assistantEditCustomHeadersTitle => 'Header tùy chỉnh';

  @override
  String get assistantEditCustomHeadersAdd => 'Thêm Header';

  @override
  String get assistantEditCustomHeadersEmpty => 'Chưa thêm Header nào';

  @override
  String get assistantEditCustomBodyTitle => 'Body tùy chỉnh';

  @override
  String get assistantEditCustomBodyAdd => 'Thêm Body';

  @override
  String get assistantEditCustomBodyEmpty => 'Chưa thêm mục Body nào';

  @override
  String get assistantEditHeaderNameLabel => 'Tên Header';

  @override
  String get assistantEditHeaderValueLabel => 'Giá trị Header';

  @override
  String get assistantEditBodyKeyLabel => 'Khóa Body';

  @override
  String get assistantEditBodyValueLabel => 'Giá trị Body (JSON)';

  @override
  String get assistantEditDeleteTooltip => 'Xóa';

  @override
  String get assistantEditAssistantNameLabel => 'Tên trợ lý';

  @override
  String get assistantEditUseAssistantAvatarTitle => 'Dùng ảnh đại diện trợ lý';

  @override
  String get assistantEditUseAssistantAvatarSubtitle =>
      'Dùng ảnh đại diện trợ lý thay cho ảnh đại diện mô hình';

  @override
  String get assistantEditUseAssistantNameTitle => 'Dùng tên trợ lý';

  @override
  String get assistantEditChatModelTitle => 'Mô hình trò chuyện';

  @override
  String get assistantEditChatModelSubtitle =>
      'Mô hình trò chuyện mặc định của trợ lý này (dùng mặc định toàn cục khi chưa thiết lập)';

  @override
  String get assistantEditTemperatureDescription =>
      'Kiểm soát tính ngẫu nhiên, phạm vi 0–2';

  @override
  String get assistantEditTopPDescription =>
      'Không thay đổi trừ khi bạn biết mình đang làm gì';

  @override
  String get assistantEditParameterDisabled =>
      'Đã tắt (dùng mặc định của nhà cung cấp)';

  @override
  String get assistantEditParameterDisabled2 => 'Đã tắt (không giới hạn)';

  @override
  String get assistantEditContextMessagesTitle => 'Tin nhắn ngữ cảnh';

  @override
  String get assistantEditContextMessagesDescription =>
      'Số lượng tin nhắn gần đây cần giữ trong ngữ cảnh';

  @override
  String get assistantEditStreamOutputTitle => 'Xuất theo luồng';

  @override
  String get assistantEditStreamOutputDescription => 'Bật phản hồi theo luồng';

  @override
  String get assistantEditThinkingBudgetTitle => 'Suy luận';

  @override
  String get assistantEditReasoningFollowDefault => 'Theo mặc định của mô hình';

  @override
  String get assistantEditReasoningClampedSubtitle =>
      'Mức thực tế được giới hạn theo khả năng của từng mô hình';

  @override
  String get assistantEditConfigureButton => 'Cấu hình';

  @override
  String get assistantEditMaxTokensTitle => 'Số token tối đa';

  @override
  String get assistantEditMaxTokensDescription => 'Để trống nếu không giới hạn';

  @override
  String get assistantEditMaxTokensHint => 'Không giới hạn';

  @override
  String get assistantEditChatBackgroundTitle => 'Nền trò chuyện';

  @override
  String get assistantEditChatBackgroundDescription =>
      'Đặt hình nền cho trò chuyện với trợ lý này';

  @override
  String get assistantEditChooseImageButton => 'Chọn hình ảnh';

  @override
  String get assistantEditClearButton => 'Xóa';

  @override
  String get desktopNavTranslateTooltip => 'Dịch';

  @override
  String get desktopNavStorageTooltip => 'Lưu trữ';

  @override
  String get desktopNavGlobalSearchTooltip => 'Tìm kiếm toàn cục';

  @override
  String get desktopNavSettingsTooltip => 'Cài đặt';

  @override
  String get cameraPermissionDeniedMessage =>
      'Không thể sử dụng máy ảnh: chưa được cấp quyền.';

  @override
  String get openSystemSettings => 'Mở Cài đặt';

  @override
  String get assistantEditAvatarChooseImage => 'Chọn hình ảnh';

  @override
  String get assistantEditAvatarChooseEmoji => 'Chọn emoji';

  @override
  String get assistantEditAvatarEnterLink => 'Nhập liên kết';

  @override
  String get assistantEditAvatarImportQQ => 'Nhập từ QQ';

  @override
  String get assistantEditAvatarReset => 'Đặt lại';

  @override
  String get displaySettingsPageChatMessageBackgroundTitle =>
      'Nền tin nhắn trò chuyện';

  @override
  String get displaySettingsPageChatMessageBackgroundDefault => 'Mặc định';

  @override
  String get displaySettingsPageChatMessageBackgroundFrosted => 'Kính mờ';

  @override
  String get displaySettingsPageChatMessageBackgroundSolid => 'Màu đơn sắc';

  @override
  String get displaySettingsPageAndroidBackgroundChatTitle =>
      'Tạo trong nền (Android)';

  @override
  String get displaySettingsPageIosBackgroundChatTitle => 'Tạo trong nền (iOS)';

  @override
  String get iosBackgroundStatusOn => 'Bật';

  @override
  String get iosBackgroundStatusOff => 'Tắt';

  @override
  String get iosLiveActivityTitle => 'Live Activity';

  @override
  String get iosLiveActivitySubtitle =>
      'Hiển thị phản hồi trong nền trên Màn hình khóa và Dynamic Island khi được hỗ trợ.';

  @override
  String get notificationChatCompletedTitle => 'Đã tạo xong';

  @override
  String get notificationChatCompletedBody => 'Phản hồi của trợ lý đã được tạo';

  @override
  String get assistantEditEmojiDialogTitle => 'Chọn emoji';

  @override
  String get assistantEditEmojiDialogHint => 'Nhập hoặc dán emoji bất kỳ';

  @override
  String get assistantEditEmojiDialogCancel => 'Hủy';

  @override
  String get assistantEditEmojiDialogSave => 'Lưu';

  @override
  String get assistantEditImageUrlDialogTitle => 'Nhập URL hình ảnh';

  @override
  String get assistantEditImageUrlDialogHint =>
      'Ví dụ: https://example.com/avatar.png';

  @override
  String get assistantEditImageUrlDialogCancel => 'Hủy';

  @override
  String get assistantEditImageUrlDialogSave => 'Lưu';

  @override
  String get assistantEditQQAvatarDialogTitle => 'Nhập từ QQ';

  @override
  String get assistantEditQQAvatarDialogHint => 'Nhập số QQ (5–12 chữ số)';

  @override
  String get assistantEditQQAvatarRandomButton => 'Chọn ngẫu nhiên';

  @override
  String get assistantEditQQAvatarFailedMessage =>
      'Không thể lấy ảnh đại diện QQ ngẫu nhiên. Vui lòng thử lại.';

  @override
  String get assistantEditQQAvatarDialogCancel => 'Hủy';

  @override
  String get assistantEditQQAvatarDialogSave => 'Lưu';

  @override
  String get assistantEditGalleryErrorMessage =>
      'Không thể mở thư viện. Hãy thử nhập URL hình ảnh.';

  @override
  String get assistantEditGeneralErrorMessage =>
      'Đã xảy ra lỗi. Hãy thử nhập URL hình ảnh.';

  @override
  String get providerDetailPageMultiKeyModeTitle => 'Chế độ nhiều khóa';

  @override
  String get providerDetailPageManageKeysButton => 'Quản lý khóa';

  @override
  String get multiKeyPageTitle => 'Trình quản lý nhiều khóa';

  @override
  String get multiKeyPageDetect => 'Kiểm tra';

  @override
  String get multiKeyPageAdd => 'Thêm';

  @override
  String get multiKeyPageAddHint =>
      'Nhập các khóa API, phân tách bằng dấu phẩy hoặc dấu cách';

  @override
  String multiKeyPageImportedSnackbar(int n) {
    return 'Đã nhập $n khóa';
  }

  @override
  String get multiKeyPagePleaseAddModel => 'Vui lòng thêm mô hình trước';

  @override
  String get multiKeyPageTotal => 'Tổng';

  @override
  String get multiKeyPageNormal => 'Bình thường';

  @override
  String get multiKeyPageError => 'Lỗi';

  @override
  String get multiKeyPageAccuracy => 'Tỷ lệ chính xác';

  @override
  String get multiKeyPageStrategyTitle => 'Chiến lược cân bằng tải';

  @override
  String get multiKeyPageStrategyRoundRobin => 'Luân phiên';

  @override
  String get multiKeyPageStrategyPriority => 'Ưu tiên';

  @override
  String get multiKeyPageStrategyLeastUsed => 'Ít được dùng nhất';

  @override
  String get multiKeyPageStrategyRandom => 'Ngẫu nhiên';

  @override
  String get multiKeyPageNoKeys => 'Không có khóa API';

  @override
  String get multiKeyPageStatusActive => 'Đang hoạt động';

  @override
  String get multiKeyPageStatusDisabled => 'Đã tắt';

  @override
  String get multiKeyPageStatusError => 'Lỗi';

  @override
  String get multiKeyPageStatusRateLimited => 'Bị giới hạn tốc độ';

  @override
  String get multiKeyPageEditAlias => 'Sửa bí danh';

  @override
  String get multiKeyPageEdit => 'Chỉnh sửa';

  @override
  String get multiKeyPageKey => 'Khóa API';

  @override
  String get multiKeyPagePriority => 'Mức ưu tiên (1–10)';

  @override
  String get multiKeyPageDuplicateKeyWarning => 'Khóa này đã tồn tại';

  @override
  String get multiKeyPageAlias => 'Bí danh';

  @override
  String get multiKeyPageCancel => 'Hủy';

  @override
  String get multiKeyPageSave => 'Lưu';

  @override
  String get multiKeyPageDelete => 'Xóa';

  @override
  String get assistantEditSystemPromptTitle => 'Lời nhắc hệ thống';

  @override
  String get assistantEditSystemPromptHint => 'Nhập lời nhắc hệ thống…';

  @override
  String get assistantEditSystemPromptImportButton => 'Nhập tệp';

  @override
  String get assistantEditSystemPromptImportSuccess =>
      'Đã cập nhật lời nhắc hệ thống từ tệp';

  @override
  String get assistantEditSystemPromptImportFailed => 'Không thể nhập tệp';

  @override
  String get assistantEditSystemPromptImportEmpty => 'Tệp trống';

  @override
  String get assistantEditAvailableVariables => 'Các biến khả dụng:';

  @override
  String get assistantEditVariableDate => 'Ngày';

  @override
  String get assistantEditVariableTime => 'Giờ';

  @override
  String get assistantEditVariableDatetime => 'Ngày giờ';

  @override
  String get assistantEditVariableModelId => 'ID mô hình';

  @override
  String get assistantEditVariableModelName => 'Tên mô hình';

  @override
  String get assistantEditVariableLocale => 'Ngôn ngữ và khu vực';

  @override
  String get assistantEditVariableTimezone => 'Múi giờ';

  @override
  String get assistantEditVariableSystemVersion => 'Phiên bản hệ thống';

  @override
  String get assistantEditVariableDeviceInfo => 'Thông tin thiết bị';

  @override
  String get assistantEditVariableBatteryLevel => 'Mức pin';

  @override
  String get assistantEditVariableNickname => 'Biệt danh';

  @override
  String get assistantEditVariableAssistantName => 'Tên trợ lý';

  @override
  String get assistantEditMessageTemplateTitle => 'Mẫu tin nhắn';

  @override
  String get assistantEditVariableRole => 'Vai trò';

  @override
  String get assistantEditVariableMessage => 'Tin nhắn';

  @override
  String get assistantEditPreviewTitle => 'Xem trước';

  @override
  String get assistantEditPromptTimeVarWarning =>
      'Dùng biến thời gian trong lời nhắc hệ thống sẽ làm phần đầu mỗi yêu cầu khác nhau, khiến bộ nhớ đệm lời nhắc không thể trùng khớp và làm tăng cả chi phí lẫn thời gian đến token đầu tiên. Nếu mô hình cần biết thời gian hiện tại, hãy dùng công tắc \"Thêm thời gian hiện tại\" bên dưới.';

  @override
  String get assistantEditPromptIso8601Title => 'Dùng định dạng ISO 8601';

  @override
  String get assistantEditPromptIso8601Subtitle =>
      'Bao gồm độ lệch múi giờ, ví dụ: 2026-08-08T14:30:05+08:00';

  @override
  String get assistantEditPromptAppendTimeTitle => 'Thêm thời gian hiện tại';

  @override
  String get assistantEditPromptAppendTimeSubtitle =>
      'Thêm thời điểm gửi vào cuối mỗi tin nhắn của người dùng. Thời gian nằm ở cuối yêu cầu nên không ảnh hưởng đến bộ nhớ đệm lời nhắc.';

  @override
  String get assistantEditPromptAppendTimeInfoTitle =>
      'Định dạng thời gian được thêm';

  @override
  String assistantEditPromptAppendTimeInfoBody(String example) {
    return 'Khi bật, một dòng trống rồi đến thẻ sau sẽ được thêm vào cuối mỗi tin nhắn của người dùng:\n\n$example\n\nDấu thời gian là thời điểm gửi của chính tin nhắn đó nên sẽ không thay đổi khi bạn thử lại.';
  }

  @override
  String get assistantEditPromptAppendTimeInfoClose => 'Đã hiểu';

  @override
  String get assistantEditPromptTimeVarDialogTitle =>
      'Lời nhắc hệ thống chứa biến thời gian';

  @override
  String assistantEditPromptTimeVarDialogBody(String variables) {
    return 'Lời nhắc hệ thống của bạn sử dụng $variables. Lời nhắc hệ thống được tạo lại cho mỗi yêu cầu, nên biến thời gian làm phần đầu mỗi yêu cầu khác nhau và khiến bộ nhớ đệm lời nhắc không thể trùng khớp. Hãy cân nhắc xóa các biến này và dùng \"Thêm thời gian hiện tại\" — tính năng này đặt thời gian ở cuối yêu cầu và không ảnh hưởng đến tiền tố.';
  }

  @override
  String get assistantEditPromptTimeVarDialogRemove => 'Xóa biến';

  @override
  String get assistantEditPromptTimeVarDialogKeep => 'Vẫn bật';

  @override
  String get codeBlockPreviewButton => 'Xem trước';

  @override
  String get codeBlockSaveAsButton => 'Lưu thành tệp';

  @override
  String get codeBlockCollapseButton => 'Thu gọn';

  @override
  String get codeBlockExpandButton => 'Mở rộng';

  @override
  String get codeBlockDefaultFileNameStem => 'mã';

  @override
  String get markdownTableLabel => 'Bảng';

  @override
  String get markdownTableExportCsvTooltip => 'Xuất CSV';

  @override
  String get markdownTableSaveImageTooltip => 'Lưu vào thư viện';

  @override
  String get markdownTableDefaultFileNameStem => 'bảng';

  @override
  String get markdownTableCopiedCsvSnackbar =>
      'Đã sao chép CSV. Nhấn giữ Sao chép để sao chép dưới dạng hình ảnh.';

  @override
  String get markdownTableCopiedMarkdownSnackbar => 'Đã sao chép bảng.';

  @override
  String codeBlockCollapsedLines(int n) {
    return '… đã thu gọn $n dòng';
  }

  @override
  String get htmlPreviewNotSupportedOnLinux =>
      'Linux không hỗ trợ xem trước HTML';

  @override
  String get assistantEditSampleUser => 'Người dùng';

  @override
  String get assistantEditSampleMessage => 'Xin chào';

  @override
  String get assistantEditSampleReply =>
      'Xin chào, tôi có thể giúp gì cho bạn?';

  @override
  String get assistantEditMcpNoServersMessage =>
      'Không có máy chủ MCP nào đang chạy';

  @override
  String get assistantEditMcpConnectedTag => 'Đã kết nối';

  @override
  String assistantEditMcpToolsCountTag(String enabled, String total) {
    return 'Công cụ: $enabled/$total';
  }

  @override
  String get assistantEditModelUseGlobalDefault => 'Dùng mặc định toàn cục';

  @override
  String get assistantSettingsPageTitle => 'Cài đặt trợ lý';

  @override
  String get assistantSettingsCopyButton => 'Sao chép';

  @override
  String get assistantSettingsCopySuccess => 'Đã sao chép trợ lý';

  @override
  String get assistantSettingsCopySuffix => 'Bản sao';

  @override
  String get assistantCopyTitle => 'Sao chép trợ lý';

  @override
  String get assistantCopyDefaultHint =>
      'Chọn nội dung cần sao chép hoặc sao chép tất cả.';

  @override
  String get assistantCopyConfiguration => 'Cấu hình trợ lý';

  @override
  String get assistantCopyConfigurationHint =>
      'Luôn bao gồm: tên, ảnh đại diện, lời nhắc, mô hình, tham số và tin nhắn mẫu.';

  @override
  String get assistantCopyMemories => 'Ký ức của trợ lý';

  @override
  String get assistantCopyMemoriesHint =>
      'Bao gồm ký ức hiện tại và cũ, giữ nguyên trạng thái lưu trữ. Ký ức toàn cục vẫn được dùng chung.';

  @override
  String get assistantCopyChooseMemories => 'Chọn ký ức';

  @override
  String get assistantCopyChooseEntries => 'Chọn mục';

  @override
  String get assistantCopyPhrasesHint =>
      'Sao chép các cụm từ của trợ lý này. Cụm từ toàn cục vẫn được dùng chung.';

  @override
  String get assistantCopyBindingsHint =>
      'Các tùy chọn này dùng lại tài nguyên hiện có; tệp trong không gian làm việc không được sao chép. Sách thế giới và nội dung chèn không được chọn sẽ dùng mặc định toàn cục.';

  @override
  String get assistantCopyWorldBooks => 'Liên kết sách thế giới';

  @override
  String get assistantCopySkills => 'Lựa chọn kỹ năng';

  @override
  String get assistantCopyTools => 'Cài đặt công cụ và tìm kiếm';

  @override
  String get assistantCopyWorkspace => 'Liên kết không gian làm việc mặc định';

  @override
  String get assistantCopyAll => 'Sao chép tất cả';

  @override
  String get assistantCopyInProgress => 'Đang sao chép…';

  @override
  String get assistantCopyFailed =>
      'Không thể sao chép trợ lý. Dữ liệu gốc của bạn không thay đổi. Vui lòng thử lại.';

  @override
  String get assistantCopyMemoryLoadFailed =>
      'Không thể tải ký ức. Vui lòng thử lại.';

  @override
  String get assistantCopyRetry => 'Thử lại';

  @override
  String get assistantCopyNoMemories =>
      'Trợ lý này không có ký ức riêng để sao chép.';

  @override
  String get assistantCopySelectAll => 'Chọn tất cả ký ức';

  @override
  String get assistantSettingsDeleteButton => 'Xóa';

  @override
  String get assistantSettingsEditButton => 'Chỉnh sửa';

  @override
  String get assistantSettingsAddSheetTitle => 'Tên trợ lý';

  @override
  String get assistantSettingsAddSheetHint => 'Nhập tên';

  @override
  String get assistantSettingsAddSheetCancel => 'Hủy';

  @override
  String get assistantSettingsAddSheetSave => 'Lưu';

  @override
  String get hotkeyToggleAppVisibility => 'Hiện/ẩn ứng dụng';

  @override
  String get hotkeyCloseWindow => 'Đóng cửa sổ';

  @override
  String get hotkeyOpenSettings => 'Mở Cài đặt';

  @override
  String get hotkeyNewTopic => 'Chủ đề mới';

  @override
  String get hotkeySwitchModel => 'Đổi mô hình';

  @override
  String get hotkeyToggleAssistantPanel => 'Hiện/ẩn bảng trợ lý';

  @override
  String get hotkeyToggleTopicPanel => 'Hiện/ẩn bảng chủ đề';

  @override
  String get hotkeysPressShortcut => 'Nhấn tổ hợp phím';

  @override
  String get hotkeysResetDefault => 'Đặt lại về mặc định';

  @override
  String get hotkeysClearShortcut => 'Xóa phím tắt';

  @override
  String get hotkeysResetAll => 'Đặt lại tất cả về mặc định';

  @override
  String hotkeysShortcutInUse(String action) {
    return 'Phím tắt này đã được gán cho $action.';
  }

  @override
  String get hotkeysTextEditing => 'Chỉnh sửa văn bản và di chuyển tiêu điểm';

  @override
  String get assistantEditTemperatureTitle => 'Nhiệt độ';

  @override
  String get assistantEditTopPTitle => 'Top-p';

  @override
  String get assistantSettingsDeleteDialogTitle => 'Xóa trợ lý';

  @override
  String get assistantSettingsDeleteDialogContent =>
      'Bạn có chắc muốn xóa trợ lý này không? Không thể hoàn tác hành động này.';

  @override
  String get assistantSettingsDeleteDialogCancel => 'Hủy';

  @override
  String get assistantSettingsDeleteDialogConfirm => 'Xóa';

  @override
  String get assistantSettingsAtLeastOneAssistantRequired =>
      'Cần giữ lại ít nhất một trợ lý';

  @override
  String get assistantConversationMcpTitle =>
      'Cho phép MCP theo từng cuộc trò chuyện';

  @override
  String get assistantConversationMcpHint =>
      'Cho phép mỗi cuộc trò chuyện chọn máy chủ MCP riêng. Cuộc trò chuyện sẽ dùng lựa chọn của trợ lý cho đến khi được tùy chỉnh.';

  @override
  String get mcpSelectionInherited => 'Theo trợ lý';

  @override
  String get mcpSelectionCustom => 'Tùy chỉnh cho cuộc trò chuyện này';

  @override
  String get mcpInheritAssistant => 'Dùng cài đặt của trợ lý';

  @override
  String get mcpAssistantSheetTitle => 'Máy chủ MCP';

  @override
  String get mcpAssistantSheetSubtitle => 'Các máy chủ được bật cho trợ lý này';

  @override
  String get mcpAssistantSheetSelectAll => 'Chọn tất cả';

  @override
  String get mcpAssistantSheetClearAll => 'Bỏ chọn tất cả';

  @override
  String get backupPageTitle => 'Sao lưu và khôi phục';

  @override
  String get backupPageWebDavTab => 'WebDAV';

  @override
  String get backupPageImportExportTab => 'Nhập/Xuất';

  @override
  String get backupPageWebDavServerUrl => 'URL máy chủ WebDAV';

  @override
  String get backupPageUsername => 'Tên người dùng';

  @override
  String get backupPagePassword => 'Mật khẩu';

  @override
  String get backupPagePath => 'Đường dẫn';

  @override
  String get backupPageChatsLabel => 'Cuộc trò chuyện';

  @override
  String get backupPageFilesDescription =>
      'Tệp đính kèm, ảnh đại diện, hình nền và phông chữ tùy chỉnh trong trò chuyện. Để khôi phục ảnh đại diện hoặc hình nền, hãy chọn cả trợ lý, nhà cung cấp hoặc cài đặt tương ứng.';

  @override
  String get backupPageChooseBackupFolder => 'Chọn thư mục sao lưu';

  @override
  String get backupPageChooseExternalFolder =>
      'Chọn iCloud Drive hoặc một thư mục bên ngoài On My iPhone > Kelivo. Các tệp trong thư mục Kelivo sẽ bị xóa cùng ứng dụng. Bản sao lưu chưa được lưu.';

  @override
  String get backupPageChooseNewFile =>
      'Chọn tên tệp mới hoặc thư mục khác để lưu bản sao lưu.';

  @override
  String backupArchiveFileSizeLimit(String name, String limit) {
    return 'Tệp “$name” trong bản sao lưu vượt quá giới hạn $limit cho mỗi tệp.';
  }

  @override
  String backupArchiveTotalSizeLimit(String limit) {
    return 'Bản sao lưu sau khi giải nén vượt quá giới hạn $limit.';
  }

  @override
  String get backupPageFilesLabel => 'Tệp và hình ảnh';

  @override
  String get backupPageSettingsSaveFailed =>
      'Không thể lưu cài đặt sao lưu. Vui lòng thử lại.';

  @override
  String get backupPageScopeTitle => 'Nội dung sao lưu và nhập';

  @override
  String backupPageScopeSelectedCount(int selected, int total) {
    return '$selected/$total';
  }

  @override
  String get backupPageBackupManagementDescription =>
      'Chọn nội dung cần sao lưu và nhập. Áp dụng cho bản sao lưu cục bộ, WebDAV và S3. Nội dung không được chọn sẽ giữ nguyên khi nhập. Kỹ năng và không gian làm việc bao gồm các tệp riêng.';

  @override
  String get backupPageAssistantsLabel => 'Trợ lý';

  @override
  String get backupPageProvidersLabel => 'Nhà cung cấp';

  @override
  String get backupPageMcpLabel => 'Máy chủ MCP';

  @override
  String get backupPageEnvironmentVariablesLabel => 'Biến môi trường';

  @override
  String get backupPageSkillsLabel => 'Kỹ năng';

  @override
  String get backupPageWorldBooksLabel => 'Sách thế giới';

  @override
  String get backupPageMemoriesLabel => 'Ký ức';

  @override
  String get backupPageQuickPhrasesLabel => 'Cụm từ nhanh';

  @override
  String get backupPageInstructionsLabel => 'Chèn lời nhắc';

  @override
  String get backupPageWorkspacesLabel => 'Không gian làm việc';

  @override
  String get backupPageSearchServicesLabel => 'Dịch vụ tìm kiếm';

  @override
  String get backupPageSpeechServicesLabel => 'Dịch vụ giọng nói';

  @override
  String get backupPageSettingsLabel => 'Cài đặt khác';

  @override
  String get backupPageTestDone => 'Đã kiểm tra xong';

  @override
  String get backupPageTestConnection => 'Kiểm tra';

  @override
  String get backupPageRestartRequired => 'Cần khởi động lại';

  @override
  String get backupPageRestartContent =>
      'Nhập thành công. Khởi động lại Kelivo để áp dụng một cách an toàn.';

  @override
  String backupPageRestartContentWithSkipped(int count) {
    return 'Đã nhập xong nhưng bỏ qua $count cuộc trò chuyện có thứ tự tin nhắn không hợp lệ. Khởi động lại Kelivo để áp dụng dữ liệu đã nhập một cách an toàn.';
  }

  @override
  String get restartAppFailedMessage =>
      'Kelivo không thể tự khởi động lại. Hãy đóng hoàn toàn rồi mở lại ứng dụng.';

  @override
  String get backupRestoreRolledBackTitle => 'Đã hoàn tác việc khôi phục';

  @override
  String get backupRestoreRolledBackContent =>
      'Không thể hoàn tất khôi phục. Kelivo đã xác minh và giữ nguyên dữ liệu trước đó của bạn.';

  @override
  String get backupRestoreDirectoryBlockedTitle =>
      'Khôi phục đang chờ giải phóng thư mục';

  @override
  String get backupRestoreDirectoryBlockedContent =>
      'Windows không thể di chuyển thư mục bên dưới. Hãy đóng các terminal, trình chỉnh sửa hoặc chương trình khác đang sử dụng thư mục này rồi tiếp tục khôi phục. Nếu vẫn bị chặn, hãy kiểm tra xem tài khoản của bạn có quyền di chuyển thư mục không. Tiến trình khôi phục của bạn đã được giữ lại.';

  @override
  String get backupRestoreContinueButton => 'Tiếp tục khôi phục';

  @override
  String get backupRestoreFailureTitle => 'Khôi phục cần được xử lý';

  @override
  String get backupRestoreFailureContent =>
      'Kelivo không thể xác minh một bộ dữ liệu cũ hoặc mới hoàn chỉnh nên chưa mở dữ liệu trò chuyện. Hãy đóng Kelivo rồi thử lại. Nếu lỗi lặp lại, hãy giữ mã chẩn đoán để được hỗ trợ.';

  @override
  String get backupRestoreBusinessLeaseUnavailableTitle =>
      'Kelivo đã đang chạy';

  @override
  String get backupRestoreBusinessLeaseUnavailableContent =>
      'Dữ liệu của Kelivo vẫn đang được một tiến trình ứng dụng khác sử dụng. Hãy đóng mọi cửa sổ Kelivo khác rồi khởi động lại. Tiến trình này chưa mở dữ liệu trò chuyện của bạn.';

  @override
  String get databaseUpgradeTitle => 'Đang cập nhật cơ sở dữ liệu trò chuyện';

  @override
  String get databaseUpgradeStageBackup => 'Đang sao lưu lịch sử trò chuyện';

  @override
  String get databaseUpgradeStageUpdate =>
      'Đang cập nhật bảng và chỉ mục cơ sở dữ liệu';

  @override
  String get databaseUpgradeStageCheck =>
      'Đang kiểm tra cơ sở dữ liệu trò chuyện';

  @override
  String get databaseUpgradeStageRestore =>
      'Đang khôi phục bản sao lưu trước khi cập nhật';

  @override
  String get databaseUpgradeStageOpen => 'Đang mở Kelivo';

  @override
  String get databaseUpgradeKeepOpen =>
      'Lịch sử trò chuyện lớn có thể cần nhiều thời gian. Vui lòng giữ Kelivo mở.';

  @override
  String get restoreProgressTitle => 'Đang khôi phục bản sao lưu';

  @override
  String get restoreProgressWarning =>
      'Giữ Kelivo mở cho đến khi hoàn tất. Nếu đóng ngay bây giờ, lần khởi động tiếp theo sẽ bắt đầu lại từ đầu.';

  @override
  String get restoreProgressStageCheckingBackup => 'Đang kiểm tra bản sao lưu';

  @override
  String get restoreProgressStagePreservingCurrentData =>
      'Đang bảo toàn dữ liệu hiện tại';

  @override
  String get restoreProgressStageInstallingBackup => 'Đang cài đặt bản sao lưu';

  @override
  String get restoreProgressStageVerifying =>
      'Đang kiểm tra dữ liệu đã khôi phục';

  @override
  String get restoreProgressStageRollingBack =>
      'Đang khôi phục dữ liệu trước đó';

  @override
  String get restoreProgressStageFinishing => 'Đang hoàn tất';

  @override
  String get backupRestoreFailureRestartButton => 'Khởi động lại Kelivo';

  @override
  String get backupRestoreFailureCopyButton => 'Sao chép mã chẩn đoán';

  @override
  String get backupRestoreFailureCopied => 'Đã sao chép mã chẩn đoán';

  @override
  String backupRestoreFailureDiagnostic(String code) {
    return 'Mã chẩn đoán: $code';
  }

  @override
  String get startupRecoveryMoreOptions => 'Tùy chọn khôi phục khác';

  @override
  String get startupRecoveryRepairButton => 'Sửa chữa và khởi động lại';

  @override
  String get safeLaunchTitle => 'Khởi động an toàn';

  @override
  String get safeLaunchHint =>
      'Bắt đầu cuộc trò chuyện mới hoặc quản lý dữ liệu mà không mở các cuộc trò chuyện trước.';

  @override
  String get safeLaunchNewChat => 'Bắt đầu cuộc trò chuyện mới';

  @override
  String get safeLaunchChooseAssistant => 'Bắt đầu với trợ lý khác';

  @override
  String get safeLaunchDeleteChat => 'Xóa một cuộc trò chuyện';

  @override
  String get safeLaunchExport => 'Xuất bản sao lưu đầy đủ';

  @override
  String get safeLaunchNoAssistants =>
      'Chưa có trợ lý nào. Bạn có thể bắt đầu cuộc trò chuyện mới từ Khởi động an toàn.';

  @override
  String get safeLaunchMore => 'Tải thêm';

  @override
  String get startupRecoveryExportButton => 'Xuất một bản sao dữ liệu của tôi';

  @override
  String get startupRecoveryResetButton =>
      'Bắt đầu với danh sách trò chuyện trống';

  @override
  String get startupRecoveryBusy => 'Đang xử lý…';

  @override
  String get startupRecoveryExportSucceeded =>
      'Đã lưu một bản sao dữ liệu của bạn.';

  @override
  String get startupRecoveryExportFailed =>
      'Không thể xuất bản sao dữ liệu của bạn.';

  @override
  String get startupRecoveryRepairFailed =>
      'Không thể hoàn tất sửa chữa. Dữ liệu của bạn đã được giữ lại; hãy chọn một bản sao đã được xác minh hoặc xuất dữ liệu để chẩn đoán thêm.';

  @override
  String get startupRecoveryResetFailed =>
      'Đặt lại thất bại. Hãy đóng hoàn toàn Kelivo rồi mở lại.';

  @override
  String get startupRecoveryResetDialogTitle =>
      'Bắt đầu với danh sách trò chuyện trống?';

  @override
  String get startupRecoveryResetDialogContent =>
      'Thao tác này sẽ không khôi phục các cuộc trò chuyện trước. Kelivo sẽ giữ cơ sở dữ liệu hiện tại và các bản sao hiện có, đồng thời tạo danh sách trò chuyện trống mới. Để lấy lại các cuộc trò chuyện, hãy hủy và chọn một bản sao cục bộ.';

  @override
  String get startupRecoveryResetDialogConfirm => 'Giữ bản sao và bắt đầu mới';

  @override
  String get startupRecoveryResetDialogCancel => 'Hủy';

  @override
  String get startupRecoveryWhatFailed => 'Nguyên nhân lỗi';

  @override
  String get startupRecoveryStageLabel => 'Giai đoạn';

  @override
  String get startupRecoveryStageRestore => 'Kiểm tra khôi phục';

  @override
  String get startupRecoveryStageDatabase => 'Khởi động cơ sở dữ liệu';

  @override
  String get startupRecoveryDiagnosticLabel => 'Mã chẩn đoán';

  @override
  String get startupRecoverySchemaLabel => 'Phiên bản cơ sở dữ liệu';

  @override
  String startupRecoverySchemaValue(String installed, int expected) {
    return '$installed trên đĩa · bản dựng này yêu cầu $expected';
  }

  @override
  String get startupRecoveryAppVersionLabel => 'Ứng dụng';

  @override
  String get startupRecoveryUnknownValue => 'không rõ';

  @override
  String get startupRecoveryCollecting => 'Đang thu thập thông tin chẩn đoán…';

  @override
  String get startupRecoveryShowDetails => 'Hiện chi tiết kỹ thuật';

  @override
  String get startupRecoveryHideDetails => 'Ẩn chi tiết kỹ thuật';

  @override
  String get startupRecoveryCopyReport => 'Sao chép toàn bộ báo cáo';

  @override
  String get startupRecoveryReportCopied => 'Đã sao chép toàn bộ báo cáo';

  @override
  String get startupRecoveryShareReport => 'Xuất báo cáo';

  @override
  String startupRecoveryReportStored(String path) {
    return 'Một bản sao của báo cáo này đã được lưu tại $path';
  }

  @override
  String startupRecoveryReportSaved(String path) {
    return 'Đã lưu báo cáo tại $path';
  }

  @override
  String get startupRecoveryReportShared => 'Đã xuất báo cáo.';

  @override
  String get startupRecoveryReportSaveFailed => 'Không thể xuất báo cáo.';

  @override
  String get startupRecoverySectionDataTitle => 'Dữ liệu của bạn';

  @override
  String get startupRecoverySectionDataBody =>
      'Bạn cũng có thể xuất dữ liệu còn lại và lưu ở nơi an toàn trước khi tiếp tục.';

  @override
  String startupRecoveryExportSavedTo(String path) {
    return 'Một bản sao dữ liệu của bạn đã được lưu tại $path';
  }

  @override
  String get startupRecoverySectionRepairTitle => 'Chẩn đoán và sửa chữa';

  @override
  String get startupRecoverySectionRepairBody =>
      'Kiểm tra tính toàn vẹn chỉ đọc cơ sở dữ liệu. Sửa chữa sẽ xóa siêu dữ liệu còn sót lại từ lần cập nhật bị gián đoạn và thử khởi động lại; thao tác này không bao giờ xóa các cuộc trò chuyện.';

  @override
  String get startupRecoveryIntegrityButton =>
      'Kiểm tra tính toàn vẹn của cơ sở dữ liệu';

  @override
  String get startupRecoveryIntegrityHealthy =>
      'SQLite không phát hiện hư hỏng trong tệp cơ sở dữ liệu.';

  @override
  String startupRecoveryIntegrityDamaged(String detail) {
    return 'SQLite đã báo cáo sự cố — $detail';
  }

  @override
  String get startupRecoveryIntegrityMissing =>
      'Không tìm thấy tệp cơ sở dữ liệu trong thư mục dữ liệu.';

  @override
  String get startupRecoveryIntegrityFailed =>
      'Không thể chạy kiểm tra tính toàn vẹn.';

  @override
  String get startupRecoveryDangerZone => 'Tùy chọn khác';

  @override
  String get startupRecoveryDangerBody =>
      'Bắt đầu lại từ đầu sẽ ẩn dữ liệu hiện tại. Kelivo sẽ giữ lại cơ sở dữ liệu cũ và các bản sao hiện có để phục hồi. Nếu có thể, hãy xuất một bản sao dữ liệu trước.';

  @override
  String get startupRecoveryResetAcknowledge =>
      'Tôi chọn tiếp tục với danh sách trò chuyện trống, tạm thời không khôi phục các cuộc trò chuyện của mình.';

  @override
  String get startupDatabaseUpdateRequiredTitle =>
      'Cập nhật Kelivo để tiếp tục';

  @override
  String get startupDatabaseUpdateRequiredContent =>
      'Cơ sở dữ liệu trò chuyện trên thiết bị này được tạo bởi phiên bản Kelivo mới hơn nên phiên bản này không thể mở. Dữ liệu của bạn chưa bị thay đổi. Hãy cài đặt phiên bản Kelivo mới nhất rồi mở lại ứng dụng.';

  @override
  String get startupDatabaseUpdateRequiredDowngradeTitle =>
      'Nếu bạn cần dùng phiên bản cũ';

  @override
  String get startupDatabaseUpdateRequiredDowngradeIntro =>
      'Phiên bản này không thể mở cơ sở dữ liệu trên thiết bị. Nếu bạn phải tiếp tục dùng phiên bản cũ, hãy làm theo các bước bên dưới. Không xóa hoặc ghi đè dữ liệu tại đây cho đến khi bạn có bản sao lưu.';

  @override
  String get startupDatabaseUpdateRequiredDowngradeStep1 =>
      'Cài đặt và mở Kelivo mới nhất, sau đó xuất bản sao lưu từ Cài đặt → Sao lưu.';

  @override
  String startupDatabaseUpdateRequiredDowngradeStep2(String url) {
    return 'Mở $url và chuyển đổi bản sao lưu đó sang phiên bản cũ mà bạn muốn dùng.';
  }

  @override
  String get startupDatabaseUpdateRequiredDowngradeStep3 =>
      'Sau khi xác nhận dữ liệu trên thiết bị này đã được sao lưu, hãy cài đặt phiên bản cũ và nhập bản sao lưu đã chuyển đổi.';

  @override
  String get startupDatabaseUpdateRequiredOpenTool => 'Mở công cụ chuyển đổi';

  @override
  String backupPageRestoreFailedMessage(String error) {
    return 'Khôi phục thất bại: $error';
  }

  @override
  String backupPageExportFailedMessage(String error) {
    return 'Xuất thất bại: $error';
  }

  @override
  String get backupPageOK => 'OK';

  @override
  String get backupPageCancel => 'Hủy';

  @override
  String get backupPageSelectImportMode => 'Chọn chế độ nhập';

  @override
  String get backupPageSelectImportModeDescription =>
      'Chọn chế độ khôi phục. Các công tắc trong Quản lý bản sao lưu cũng áp dụng cho lần nhập này.';

  @override
  String get backupPageOverwriteMode => 'Ghi đè hoàn toàn';

  @override
  String get backupPageOverwriteModeDescription =>
      'Thay thế các thành phần đã chọn; giữ nguyên các thành phần chưa chọn và cài đặt cục bộ không liên quan. Thay thế các cuộc trò chuyện cũng sẽ xóa bản nháp chưa gửi trên thiết bị.';

  @override
  String get backupPageMergeMode => 'Hợp nhất';

  @override
  String get backupPageMergeModeDescription =>
      'Giữ dữ liệu cục bộ và thêm dữ liệu sao lưu. Các cuộc trò chuyện giống hệt nhau sẽ bị bỏ qua, còn các cuộc trò chuyện xung đột sẽ nhận ID mới.';

  @override
  String get backupPageRestore => 'Khôi phục';

  @override
  String get backupPageForwardCompatTitle =>
      'Bản sao lưu đến từ phiên bản mới hơn';

  @override
  String backupPageForwardCompatBody(int backupVersion, int currentVersion) {
    return 'Bản sao lưu này được tạo bởi phiên bản Kelivo mới hơn (định dạng dữ liệu $backupVersion; phiên bản này hỗ trợ $currentVersion) và không nêu rõ các phiên bản cũ có thể đọc được hay không.\n\nBạn có thể tiếp tục: mọi nội dung phiên bản này không nhận ra sẽ bị bỏ qua và tệp sao lưu sẽ không bị sửa đổi. Tuy nhiên, nếu phiên bản mới hơn đã thay đổi cách lưu trữ dữ liệu hiện có, một số nội dung có thể được nhập không chính xác.\n\nCập nhật Kelivo trước là lựa chọn an toàn hơn.';
  }

  @override
  String get backupPageForwardCompatContinue => 'Vẫn nhập';

  @override
  String get backupPageForwardCompatCancel => 'Hủy';

  @override
  String get backupPageSchemaTooNewMessage =>
      'Bản sao lưu này được tạo bởi phiên bản Kelivo mới hơn nên phiên bản này không thể đọc. Vui lòng cập nhật Kelivo rồi thử lại.';

  @override
  String get backupPageBackupUploaded => 'Đã tải bản sao lưu lên';

  @override
  String get backupPageBackup => 'Sao lưu ngay';

  @override
  String get backupPageExporting => 'Đang xuất...';

  @override
  String get backupProgressCancel => 'Hủy';

  @override
  String get backupProgressCancelled => 'Đã hủy';

  @override
  String get backupProgressFailed => 'Thao tác thất bại';

  @override
  String backupProgressFailedAt(String phase) {
    return 'Thất bại trong giai đoạn: $phase';
  }

  @override
  String get backupProgressCopyError => 'Sao chép lỗi';

  @override
  String get backupProgressErrorCopied => 'Đã sao chép lỗi';

  @override
  String get backupProgressSkippedTitle =>
      'Đã hoàn tất sao lưu, một số mục bị bỏ qua';

  @override
  String backupProgressSkippedMessage(int count) {
    return 'Đã bỏ qua $count tệp hoặc thư mục không đọc được. Chúng không có trong bản sao lưu này.';
  }

  @override
  String get backupProgressPreparing => 'Đang chuẩn bị';

  @override
  String get backupProgressScanning => 'Đang quét tệp sao lưu';

  @override
  String backupProgressDiscoveredFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Đã tìm thấy $count tệp',
    );
    return '$_temp0';
  }

  @override
  String get backupProgressCheckingDatabase => 'Đang kiểm tra cơ sở dữ liệu';

  @override
  String get backupProgressChoosingDestination => 'Đang chọn nơi lưu';

  @override
  String get backupProgressSavingFile => 'Đang lưu tệp sao lưu';

  @override
  String backupProgressElapsed(String time) {
    return 'Đã trôi qua $time';
  }

  @override
  String get backupProgressSnapshotting => 'Đang tạo ảnh chụp cơ sở dữ liệu';

  @override
  String get backupProgressPacking => 'Đang đóng gói';

  @override
  String get backupProgressVerifying => 'Đang kiểm tra gói sao lưu';

  @override
  String get backupProgressUploading => 'Đang tải lên';

  @override
  String get backupProgressDownloading => 'Đang tải xuống';

  @override
  String get backupProgressExtracting => 'Đang giải nén';

  @override
  String get backupProgressValidating => 'Đang kiểm tra tệp khôi phục';

  @override
  String get backupProgressReadingSettings => 'Đang đọc cài đặt';

  @override
  String get backupProgressStaging => 'Đang chuẩn bị tệp khôi phục';

  @override
  String get backupProgressCommitting => 'Đang ghi dữ liệu';

  @override
  String get backupProgressImportingSessions =>
      'Đang nhập các phiên trò chuyện';

  @override
  String get backupProgressImportingMessages => 'Đang nhập tin nhắn';

  @override
  String get backupProgressMaterializingFiles => 'Đang ghi tệp';

  @override
  String get backupProgressListingRemote => 'Đang liệt kê bản sao lưu từ xa';

  @override
  String get backupProgressFinalizing => 'Đang hoàn tất';

  @override
  String backupProgressBytes(String done, String total) {
    return '$done / $total';
  }

  @override
  String backupProgressItems(String done, String total) {
    return '$done / $total';
  }

  @override
  String get backupPageExportToFile => 'Sao lưu ngay';

  @override
  String get backupPageExportToFileSubtitle =>
      'Lưu nội dung đã chọn thành tệp sao lưu';

  @override
  String get backupPageImportBackupFile => 'Nhập tệp sao lưu';

  @override
  String get backupPageImportBackupFileSubtitle => 'Nhập tệp sao lưu cục bộ';

  @override
  String get backupPageImportFromOtherApps => 'Nhập từ ứng dụng khác';

  @override
  String get backupPageImportFromOtherAppsSubtitle =>
      'Các bản sao lưu từ Chatbox phiên bản mới, Cherry Studio 2.x, cùng ChatGPT, Claude, DeepSeek, Gemini, Grok, Open WebUI, NextChat và LobeChat. Chuyển đổi cục bộ trong trình duyệt thành bản sao lưu Kelivo; tệp không được tải lên.';

  @override
  String get backupPageOpenImportToolbox => 'Mở bộ công cụ';

  @override
  String backupPageImportToolboxOpenFailed(String url) {
    return 'Không thể mở trình duyệt. Hãy tự mở URL này: $url';
  }

  @override
  String get backupPageToolboxImportMergeOnlyHint =>
      'Tệp này được chuyển đổi bằng bộ công cụ chính thức. Nội dung sẽ được hợp nhất vào dữ liệu hiện có và không thay thế các cuộc trò chuyện hoặc trợ lý đã có trên thiết bị này.';

  @override
  String get backupPageNotSupportedYet => 'Chưa được hỗ trợ';

  @override
  String get backupPageRemoteBackups => 'Bản sao lưu từ xa';

  @override
  String get backupPageNoBackups => 'Không có bản sao lưu';

  @override
  String get backupPageRestoreTooltip => 'Khôi phục';

  @override
  String get backupPageDeleteTooltip => 'Xóa';

  @override
  String get backupPageDeleteConfirmTitle => 'Xác nhận xóa';

  @override
  String backupPageDeleteConfirmContent(Object name) {
    return 'Bạn có chắc muốn xóa bản sao lưu từ xa \"$name\"? Không thể hoàn tác thao tác này.';
  }

  @override
  String get backupPageBackupManagement => 'Quản lý bản sao lưu';

  @override
  String get backupPageWebDavBackup => 'Sao lưu WebDAV';

  @override
  String get backupPageWebDavServerSettings => 'Cài đặt máy chủ WebDAV';

  @override
  String get backupPageS3Backup => 'Sao lưu S3';

  @override
  String get backupPageS3ServerSettings => 'Cài đặt S3';

  @override
  String get backupPageS3Endpoint => 'Điểm cuối';

  @override
  String get backupPageS3Region => 'Khu vực';

  @override
  String get backupPageS3Bucket => 'Bucket';

  @override
  String get backupPageS3AccessKeyId => 'ID khóa truy cập';

  @override
  String get backupPageS3SecretAccessKey => 'Khóa truy cập bí mật';

  @override
  String get backupPageS3SessionToken => 'Token phiên (tùy chọn)';

  @override
  String get backupPageS3Prefix => 'Tiền tố';

  @override
  String get backupPageS3PathStyle => 'Định địa chỉ theo kiểu đường dẫn';

  @override
  String get backupPageUserAgent => 'User-Agent';

  @override
  String get backupPageUserAgentHint => 'Tùy chọn';

  @override
  String get backupPageSave => 'Lưu';

  @override
  String get backupPageBackupNow => 'Sao lưu ngay';

  @override
  String get backupPageLocalBackup => 'Sao lưu cục bộ';

  @override
  String get backupPageIosSystemBackupNote =>
      'Dữ liệu cục bộ của Kelivo không được đưa vào bản sao lưu thiết bị trên iCloud. Trước khi đổi thiết bị hoặc xóa ứng dụng, hãy sao lưu vào iCloud Drive hoặc một thư mục khác bên ngoài Kelivo. Các tệp trong On My iPhone > Kelivo sẽ bị xóa cùng ứng dụng.';

  @override
  String get backupPageImportFromCherryStudio => 'Nhập từ Cherry Studio';

  @override
  String backupPageCherryStudioUnsupportedBackupVersion(String version) {
    return 'Đây là bản sao lưu Cherry Studio 2.x (phiên bản định dạng $version) và không thể nhập trực tiếp trong ứng dụng. Hãy dùng bộ công cụ chính thức để chuyển thành bản sao lưu Kelivo, sau đó chọn Nhập tệp sao lưu và Hợp nhất. Việc chuyển đổi diễn ra trong trình duyệt; tệp không được tải lên.';
  }

  @override
  String backupPageChatboxUnsupportedBackupVersion(String version) {
    return 'Đây là bản sao lưu Chatbox phiên bản mới (phiên bản định dạng $version) và không thể nhập trực tiếp trong ứng dụng. Hãy dùng bộ công cụ chính thức để chuyển thành bản sao lưu Kelivo, sau đó chọn Nhập tệp sao lưu và Hợp nhất. Việc chuyển đổi diễn ra trong trình duyệt; tệp không được tải lên.';
  }

  @override
  String get backupPageImportFromChatbox => 'Nhập từ Chatbox';

  @override
  String get backupReminderSectionTitle => 'Nhắc sao lưu';

  @override
  String get backupReminderEnableTitle => 'Nhắc tôi sao lưu';

  @override
  String get backupReminderFrequencyTitle => 'Tần suất';

  @override
  String get backupReminderTimeTitle => 'Thời gian nhắc';

  @override
  String get backupReminderTimeInputHint => 'HH:mm';

  @override
  String get backupReminderTimeInvalid => 'Nhập thời gian từ 00:00 đến 23:59.';

  @override
  String get backupReminderLastBackupTitle => 'Lần sao lưu gần nhất';

  @override
  String get backupReminderNextReminderTitle => 'Lần nhắc tiếp theo';

  @override
  String get backupReminderNever => 'Chưa từng';

  @override
  String get backupReminderDisabled => 'Tắt';

  @override
  String get backupReminderDueNow => 'Đến hạn ngay';

  @override
  String get backupReminderEveryDay => 'Mỗi ngày';

  @override
  String get backupReminderEveryThreeDays => 'Mỗi 3 ngày';

  @override
  String get backupReminderEveryWeek => 'Mỗi tuần';

  @override
  String get backupReminderEveryFourteenDays => 'Mỗi 14 ngày';

  @override
  String get backupReminderEveryMonth => 'Mỗi tháng';

  @override
  String backupReminderCustomDays(int days) {
    return 'Mỗi $days ngày';
  }

  @override
  String get backupReminderCustomOption => 'Tùy chỉnh...';

  @override
  String get backupReminderCustomDialogTitle => 'Tần suất tùy chỉnh';

  @override
  String get backupReminderCustomDialogDescription =>
      'Nhập số ngày chờ giữa các lần nhắc sao lưu.';

  @override
  String get backupReminderCustomDaysLabel => 'Số ngày';

  @override
  String get backupReminderCustomDaysInvalid => 'Nhập một số từ 1 đến 365.';

  @override
  String get backupReminderSidebarTitle => 'Nhắc sao lưu';

  @override
  String get backupReminderSidebarSubtitle =>
      'Đã đến thời điểm sao lưu theo chu kỳ của bạn.';

  @override
  String get backupReminderSidebarAction => 'Đi tới sao lưu';

  @override
  String get backupReminderSnoozeTooltip => 'Nhắc tôi sau';

  @override
  String get chatHistoryPageTitle => 'Lịch sử trò chuyện';

  @override
  String get chatHistoryPageSearchTooltip => 'Tìm kiếm';

  @override
  String get chatHistoryPageDeleteAllTooltip => 'Xóa mục chưa ghim';

  @override
  String get chatHistoryPageDeleteAllDialogTitle =>
      'Xóa các cuộc trò chuyện chưa ghim';

  @override
  String get chatHistoryPageDeleteAllDialogContent =>
      'Xóa mọi cuộc trò chuyện chưa ghim của trợ lý này? Các cuộc trò chuyện đã ghim sẽ được giữ nguyên.';

  @override
  String get chatHistoryPageCancel => 'Hủy';

  @override
  String get chatHistoryPageDelete => 'Xóa';

  @override
  String get chatHistoryPageDeletedAllSnackbar =>
      'Đã xóa các cuộc trò chuyện chưa ghim';

  @override
  String get chatHistoryPageSearchHint => 'Tìm kiếm cuộc trò chuyện';

  @override
  String get chatHistoryPageNoConversations => 'Không có cuộc trò chuyện';

  @override
  String get chatHistoryPagePinnedSection => 'Đã ghim';

  @override
  String get chatHistoryPagePin => 'Ghim';

  @override
  String get chatHistoryPagePinned => 'Đã ghim';

  @override
  String get messageEditPageTitle => 'Chỉnh sửa tin nhắn';

  @override
  String get messageEditPageSave => 'Lưu';

  @override
  String get messageEditPageSaveAndSend => 'Lưu và gửi';

  @override
  String get messageEditPageHint => 'Nhập tin nhắn…';

  @override
  String get userMessageEditSaveOnly => 'Chỉ lưu';

  @override
  String get userMessageEditUnsupportedSnackbar =>
      'Nội dung này không hỗ trợ chỉnh sửa';

  @override
  String get userMessageEditOverwriteTitle => 'Thông báo';

  @override
  String get userMessageEditOverwriteContent =>
      'Chỉnh sửa sẽ ghi đè nội dung nhập hiện có. Bạn có muốn ghi đè không?';

  @override
  String get selectCopyPageTitle => 'Chọn và sao chép';

  @override
  String get selectCopyPageCopyAll => 'Sao chép tất cả';

  @override
  String get selectCopyPageCopiedAll => 'Đã sao chép tất cả';

  @override
  String get bottomToolsSheetCamera => 'Máy ảnh';

  @override
  String get bottomToolsSheetPhotos => 'Ảnh';

  @override
  String get bottomToolsSheetUpload => 'Tải lên';

  @override
  String get bottomToolsSheetClearContext => 'Xóa ngữ cảnh';

  @override
  String get compressContext => 'Nén ngữ cảnh';

  @override
  String get compressContextDesc =>
      'Tóm tắt phần trò chuyện trước đó. Nội dung gốc vẫn được giữ trong cuộc trò chuyện và bạn có thể hoàn tác bất cứ lúc nào.';

  @override
  String get clearContextDesc =>
      'Bắt đầu lại từ đây: các tin nhắn trước vẫn nằm trong cuộc trò chuyện nhưng sẽ không được gửi tới mô hình.';

  @override
  String get contextManagement => 'Quản lý ngữ cảnh';

  @override
  String get compressContextFailed => 'Nén ngữ cảnh chưa hoàn tất';

  @override
  String get compressContextNoMessages =>
      'Không có nội dung nào trong cuộc trò chuyện này để nén.';

  @override
  String get compressContextNoConversation =>
      'Không có cuộc trò chuyện nào để nén.';

  @override
  String get compressContextNoModel =>
      'Chưa chọn mô hình để nén. Hãy chọn một mô hình nhanh trong Cài đặt.';

  @override
  String get compressContextEmptySummary =>
      'Mô hình không tạo ra bản tóm tắt. Hãy thử mô hình khác hoặc thay đổi tùy chọn rồi thử lại.';

  @override
  String get compressContextOptionsTitle => 'Nén ngữ cảnh';

  @override
  String get compressContextOptionsDesc =>
      'Tóm tắt các tin nhắn trước đó để lần tới mô hình sẽ thấy bản tóm tắt này. Cuộc trò chuyện gốc được giữ lại; bạn có thể chỉnh sửa hoặc hoàn tác bản tóm tắt.';

  @override
  String get compressContextKeepStart => 'Lịch sử trước đó';

  @override
  String get compressContextKeepRecent => 'Lịch sử gần đây';

  @override
  String get compressContextUnlimited => 'Toàn bộ lịch sử đang hoạt động';

  @override
  String get compressContextMaxCharsLabel => 'Số ký tự';

  @override
  String get compressContextInvalidLimit => 'Nhập số ký tự lớn hơn 0';

  @override
  String get compressContextStartButton => 'Nén';

  @override
  String get compressContextModelLabel => 'Mô hình';

  @override
  String get compressContextModelUnset => 'Chọn mô hình';

  @override
  String get compressContextKeepRecentMessages => 'Giữ các lượt gần đây';

  @override
  String get compressContextKeepCountLabel =>
      'Số tin nhắn người dùng gần đây cần giữ';

  @override
  String get compressContextKeepAllMessages =>
      'Số tin nhắn gần đây cần giữ đã bao phủ toàn bộ cuộc trò chuyện nên không còn nội dung để nén.';

  @override
  String compressContextEstimatePreview(
    int summarized,
    int kept,
    int minTokens,
    int maxTokens,
    int totalTokens,
  ) {
    return 'Sẽ tóm tắt $summarized ký tự và giữ nguyên $kept ký tự. Khoảng $minTokens–$maxTokens token sau khi nén (ban đầu khoảng $totalTokens token).';
  }

  @override
  String get bottomToolsSheetLearningMode => 'Chế độ học tập';

  @override
  String get bottomToolsSheetLearningModeDescription =>
      'Giúp bạn học từng bước';

  @override
  String get bottomToolsSheetConfigurePrompt => 'Cấu hình lời nhắc';

  @override
  String get bottomToolsSheetPrompt => 'Lời nhắc';

  @override
  String get bottomToolsSheetPromptHint => 'Nhập nội dung lời nhắc cần chèn';

  @override
  String get bottomToolsSheetResetDefault => 'Đặt lại về mặc định';

  @override
  String get bottomToolsSheetSave => 'Lưu';

  @override
  String get bottomToolsSheetOcr => 'OCR hình ảnh';

  @override
  String get messageMoreSheetTitle => 'Thao tác khác';

  @override
  String get messageMoreSheetSelectCopy => 'Chọn và sao chép';

  @override
  String get messageMoreSheetRenderWebView => 'Kết xuất chế độ xem web';

  @override
  String get messageMoreSheetNotImplemented => 'Chưa được triển khai';

  @override
  String get messageMoreSheetEdit => 'Chỉnh sửa';

  @override
  String get messageMoreSheetShare => 'Chia sẻ';

  @override
  String get messageMoreSheetSelectMessages => 'Chọn tin nhắn';

  @override
  String get messageMoreSheetCreateBranch => 'Tạo nhánh';

  @override
  String get messageMoreSheetDelete => 'Xóa phiên bản này';

  @override
  String get messageMoreSheetDeleteAllVersions => 'Xóa mọi phiên bản';

  @override
  String get reasoningBudgetSheetTitle => 'Cường độ chuỗi suy luận';

  @override
  String get reasoningLevelSheetTitle => 'Suy luận';

  @override
  String get reasoningLevelAuto => 'Tự động';

  @override
  String get reasoningLevelAutoSubtitle =>
      'Dùng mặc định của mô hình hoặc nhà cung cấp';

  @override
  String get reasoningLevelOff => 'Tắt';

  @override
  String get reasoningLevelOn => 'Bật';

  @override
  String get reasoningLevelOnSubtitle => 'Bật suy luận';

  @override
  String get reasoningLevelOffSubtitle => 'Tắt suy luận và trả lời trực tiếp';

  @override
  String get reasoningLevelMinimal => 'Tối thiểu';

  @override
  String get reasoningLevelMinimalSubtitle =>
      'Dùng mức suy luận nhẹ nhất để trả lời câu hỏi';

  @override
  String get reasoningLevelLow => 'Thấp';

  @override
  String get reasoningLevelLowSubtitle => 'Dùng ít suy luận để trả lời câu hỏi';

  @override
  String get reasoningLevelMedium => 'Trung bình';

  @override
  String get reasoningLevelMediumSubtitle =>
      'Dùng mức suy luận vừa phải để trả lời câu hỏi';

  @override
  String get reasoningLevelHigh => 'Cao';

  @override
  String get reasoningLevelHighSubtitle =>
      'Dùng suy luận sâu cho các câu hỏi phức tạp';

  @override
  String get reasoningLevelXhigh => 'Rất cao';

  @override
  String get reasoningLevelXhighSubtitle =>
      'Dùng độ sâu suy luận rất cao cho các vấn đề khó hơn';

  @override
  String get reasoningLevelMax => 'Tối đa';

  @override
  String get reasoningLevelMaxSubtitle =>
      'Dùng độ sâu suy luận tối đa cho các vấn đề khó nhất';

  @override
  String get reasoningLevelFollowModelDefaultSubtitle =>
      'Dùng mặc định của mô hình khi trợ lý không thiết lập mức suy luận';

  @override
  String get reasoningLevelNoReasoning => 'Mô hình này không hỗ trợ suy luận';

  @override
  String get reasoningLevelCustomBudget => 'Ngân sách suy luận tùy chỉnh';

  @override
  String get reasoningLevelCustomBudgetHint => 'Ngân sách token, ví dụ: 2048';

  @override
  String get reasoningLevelCompactMin => 'tối thiểu';

  @override
  String get reasoningLevelCompactLow => 'thấp';

  @override
  String get reasoningLevelCompactMid => 'vừa';

  @override
  String get reasoningLevelCompactHigh => 'cao';

  @override
  String get reasoningLevelCompactXhigh => 'rất cao';

  @override
  String get reasoningLevelCompactMax => 'tối đa';

  @override
  String reasoningLevelBudgetTokens(String budget) {
    return '$budget token';
  }

  @override
  String chatMessageWidgetFileNotFound(String fileName) {
    return 'Không tìm thấy tệp: $fileName';
  }

  @override
  String chatMessageWidgetCannotOpenFile(String message) {
    return 'Không thể mở tệp: $message';
  }

  @override
  String chatMessageWidgetOpenFileError(String error) {
    return 'Mở tệp thất bại: $error';
  }

  @override
  String get chatMessageWidgetCopiedToClipboard =>
      'Đã sao chép vào bảng nhớ tạm';

  @override
  String get chatMessageWidgetResendTooltip => 'Gửi lại';

  @override
  String get chatMessageWidgetMoreTooltip => 'Thêm';

  @override
  String get chatMessageWidgetThinking => 'Đang suy nghĩ...';

  @override
  String get chatMessageWidgetTranslation => 'Bản dịch';

  @override
  String get chatMessageWidgetTranslating => 'Đang dịch...';

  @override
  String get chatMessageWidgetCitationNotFound =>
      'Không tìm thấy nguồn trích dẫn';

  @override
  String chatMessageWidgetCannotOpenUrl(String url) {
    return 'Không thể mở liên kết: $url';
  }

  @override
  String get chatMessageWidgetOpenLinkError => 'Mở liên kết thất bại';

  @override
  String get chatMessageWidgetAttachmentUnavailable =>
      'Tệp đính kèm không khả dụng';

  @override
  String chatMessageWidgetCitationsTitle(int count) {
    return 'Trích dẫn ($count)';
  }

  @override
  String get chatMessageWidgetSearchResultsTitle => 'Kết quả tìm kiếm';

  @override
  String get chatMessageWidgetCitationSourcesTitle => 'Nguồn trích dẫn';

  @override
  String get chatMessageWidgetRegenerateTooltip => 'Tạo lại';

  @override
  String get chatMessageWidgetRegenerateConfirmTitle => 'Xác nhận tạo lại';

  @override
  String get chatMessageWidgetRegenerateConfirmContent =>
      'Tạo lại chỉ cập nhật tin nhắn này và giữ nguyên các tin nhắn bên dưới. Tiếp tục?';

  @override
  String get chatMessageWidgetRegenerateConfirmDeleteTrailingContent =>
      'Tạo lại sẽ xóa tất cả tin nhắn bên dưới tin nhắn này và không thể hoàn tác. Tiếp tục?';

  @override
  String get chatMessageWidgetRegenerateConfirmCancel => 'Hủy';

  @override
  String get chatMessageWidgetRegenerateConfirmOk => 'Tạo lại';

  @override
  String get chatMessageWidgetStopTooltip => 'Dừng';

  @override
  String get chatMessageWidgetSpeakTooltip => 'Đọc to';

  @override
  String get chatMessageWidgetTranslateTooltip => 'Dịch';

  @override
  String get chatMessageWidgetBuiltinSearchHideNote =>
      'Ẩn thẻ công cụ tìm kiếm tích hợp';

  @override
  String get chatMessageWidgetDeepThinking => 'Suy luận sâu';

  @override
  String chatMessageWidgetWebSearch(String query) {
    return 'Tìm kiếm web: $query';
  }

  @override
  String chatMessageWidgetWebFetch(String target) {
    return 'Đọc trang: $target';
  }

  @override
  String get chatMessageWidgetBuiltinSearch => 'Tìm kiếm tích hợp';

  @override
  String get chatMessageWidgetReadClipboard => 'Đọc bảng nhớ tạm';

  @override
  String get chatMessageWidgetWriteClipboard => 'Ghi vào bảng nhớ tạm';

  @override
  String get chatMessageWidgetSpeakingTitle => 'Đang đọc:';

  @override
  String chatMessageWidgetSpeakText(String text) {
    return 'Đang đọc: $text';
  }

  @override
  String get chatMessageWidgetMemoryRead => 'Đọc bộ nhớ';

  @override
  String get chatMessageWidgetMemoryUpdate => 'Cập nhật bộ nhớ';

  @override
  String get chatMessageWidgetMemorySearchProfile => 'Tìm kiếm bộ nhớ';

  @override
  String get chatMessageWidgetMemoryEdit => 'Chỉnh sửa bộ nhớ';

  @override
  String get chatMessageWidgetMemoryDelete => 'Xóa bộ nhớ';

  @override
  String get chatMessageWidgetUpdateUserProfile => 'Cập nhật hồ sơ người dùng';

  @override
  String get chatMessageWidgetChatSearch =>
      'Tìm kiếm các cuộc trò chuyện trước';

  @override
  String get chatMessageWidgetCreateMemory => 'Tạo bộ nhớ';

  @override
  String chatMessageWidgetToolCall(String name) {
    return 'Lời gọi công cụ: $name';
  }

  @override
  String chatMessageWidgetToolResult(String name) {
    return 'Kết quả công cụ: $name';
  }

  @override
  String get chatMessageWidgetNoResultYet => '(Chưa có kết quả)';

  @override
  String get chatMessageWidgetArguments => 'Tham số';

  @override
  String get chatMessageWidgetResult => 'Kết quả';

  @override
  String get chatMessageWidgetImages => 'Hình ảnh';

  @override
  String chatMessageWidgetCitationsCount(int count) {
    return '$count trích dẫn';
  }

  @override
  String chatSelectionSelectedCountTitle(int count) {
    return 'Đã chọn $count tin nhắn';
  }

  @override
  String get chatSelectionExportTxt => 'TXT';

  @override
  String get chatSelectionExportMd => 'MD';

  @override
  String get chatSelectionExportImage => 'Hình ảnh';

  @override
  String get chatSelectionThinkingTools => 'Công cụ suy nghĩ';

  @override
  String get chatSelectionThinkingContent => 'Nội dung suy nghĩ';

  @override
  String get chatSelectionDeleteSelected => 'Xóa mục đã chọn';

  @override
  String get chatSelectionSelectMessagesToDelete =>
      'Vui lòng chọn tin nhắn cần xóa';

  @override
  String chatSelectionDeleteSelectedConfirm(int count) {
    return 'Xóa $count phiên bản đã chọn? Không thể hoàn tác thao tác này.';
  }

  @override
  String chatSelectionDeleteSelectedAllVersionsConfirm(int count) {
    return 'Xóa tất cả phiên bản của $count tin nhắn đã chọn? Không thể hoàn tác thao tác này.';
  }

  @override
  String get messageExportSheetAssistant => 'Trợ lý';

  @override
  String get messageExportSheetDefaultTitle => 'Cuộc trò chuyện mới';

  @override
  String get messageExportSheetExporting => 'Đang xuất…';

  @override
  String messageExportSheetExportFailed(String error) {
    return 'Xuất thất bại: $error';
  }

  @override
  String messageExportSheetExportedAs(String filename) {
    return 'Đã xuất dưới tên $filename';
  }

  @override
  String get displaySettingsPageEnableDollarLatexTitle =>
      'Kết xuất \$...\$ nội dòng';

  @override
  String get displaySettingsPageEnableDollarLatexSubtitle =>
      'Kết xuất công thức toán nội dòng trong \$...\$';

  @override
  String get displaySettingsPageEnableMathTitle => 'Kết xuất công thức toán';

  @override
  String get displaySettingsPageEnableMathSubtitle =>
      'Kết xuất công thức toán LaTeX (nội dòng và khối)';

  @override
  String get displaySettingsPageMathFontTitle => 'Phông công thức toán';

  @override
  String displaySettingsPageMathFontName(String font) {
    String _temp0 = intl.Intl.selectLogic(font, {
      'stixTwo': 'STIX Two Math',
      'other': 'Mặc định',
    });
    return '$_temp0';
  }

  @override
  String get displaySettingsPageUseLegacyInlineCodeStyleTitle =>
      'Kiểu mã nội dòng cũ';

  @override
  String get displaySettingsPageUseLegacyInlineCodeStyleSubtitle =>
      'Dùng nền nhạt hơn, viền mỏng và giãn dòng rộng hơn cho mã nội dòng.';

  @override
  String get displaySettingsPageUseLegacyCodeBlockStyleTitle =>
      'Kiểu khối mã cũ';

  @override
  String get displaySettingsPageUseLegacyCodeBlockStyleSubtitle =>
      'Khôi phục màu sắc, góc bo và khoảng cách trước đây cho khối mã.';

  @override
  String get displaySettingsPageUseLegacyDetailsBlockStyleTitle =>
      'Kiểu khối thu gọn cũ';

  @override
  String get displaySettingsPageUseLegacyDetailsBlockStyleSubtitle =>
      'Dùng khoảng cách chặt hơn, viền mỏng hơn và nền nhẹ hơn cho các khối thu gọn Markdown.';

  @override
  String get displaySettingsPageEnableUserMarkdownTitle =>
      'Kết xuất tin nhắn người dùng bằng Markdown';

  @override
  String get displaySettingsPageEnableReasoningMarkdownTitle =>
      'Kết xuất suy luận (suy nghĩ) bằng Markdown';

  @override
  String get displaySettingsPageEnableAssistantMarkdownTitle =>
      'Kết xuất tin nhắn trợ lý bằng Markdown';

  @override
  String get displaySettingsPageMobileCodeBlockWrapTitle =>
      'Xuống dòng tự động trong khối mã trên di động';

  @override
  String get displaySettingsPageAutoCollapseCodeBlockTitle =>
      'Tự động thu gọn khối mã';

  @override
  String get displaySettingsPageAutoCollapseCodeBlockLinesTitle =>
      'Ngưỡng tự động thu gọn';

  @override
  String get displaySettingsPageAutoCollapseCodeBlockLinesUnit => 'dòng';

  @override
  String get displaySettingsPageCollapseLongUserMessagesTitle =>
      'Thu gọn tin nhắn dài';

  @override
  String get displaySettingsPageCollapseLongUserMessagesSubtitle =>
      'Thu gọn tin nhắn người dùng vượt ngưỡng và hiển thị nút mở rộng';

  @override
  String get displaySettingsPageCollapseLongUserMessagesCharsTitle =>
      'Ngưỡng thu gọn';

  @override
  String get displaySettingsPageCollapseLongUserMessagesCharsUnit => 'ký tự';

  @override
  String get chatMessageExpandLongText => 'Mở rộng';

  @override
  String get chatMessageCollapseLongText => 'Thu gọn';

  @override
  String get messageExportSheetFormatTitle => 'Định dạng xuất';

  @override
  String get messageExportSheetMarkdown => 'Markdown';

  @override
  String get messageExportSheetSingleMarkdownSubtitle =>
      'Xuất tin nhắn này thành tệp Markdown';

  @override
  String get messageExportSheetBatchMarkdownSubtitle =>
      'Xuất các tin nhắn đã chọn thành tệp Markdown';

  @override
  String get messageExportSheetPlainText => 'Văn bản thuần';

  @override
  String get messageExportSheetSingleTxtSubtitle =>
      'Xuất tin nhắn này thành tệp TXT';

  @override
  String get messageExportSheetBatchTxtSubtitle =>
      'Xuất các tin nhắn đã chọn thành tệp TXT';

  @override
  String get messageExportSheetExportImage => 'Xuất thành hình ảnh';

  @override
  String get messageExportSheetSingleExportImageSubtitle =>
      'Kết xuất tin nhắn này thành hình ảnh PNG';

  @override
  String get messageExportSheetBatchExportImageSubtitle =>
      'Kết xuất các tin nhắn đã chọn thành hình ảnh PNG';

  @override
  String get messageExportSheetShowThinkingAndToolCards =>
      'Hiển thị thẻ suy nghĩ sâu và thẻ công cụ';

  @override
  String get messageExportSheetExpandAllSteps => 'Mở rộng tất cả các bước';

  @override
  String get messageExportSheetShowThinkingContent =>
      'Hiển thị nội dung suy nghĩ';

  @override
  String get messageExportThinkingContentLabel => 'Nội dung suy nghĩ';

  @override
  String get messageExportSheetDateTimeWithSecondsPattern =>
      'yyyy-MM-dd HH:mm:ss';

  @override
  String get exportDisclaimerAiGenerated =>
      'Nội dung do AI tạo. Vui lòng kiểm tra kỹ.';

  @override
  String get imagePreviewSheetSaveImage => 'Lưu hình ảnh';

  @override
  String get imagePreviewSheetSaveSuccess => 'Đã lưu vào thư viện';

  @override
  String imagePreviewSheetSaveFailed(String error) {
    return 'Lưu thất bại: $error';
  }

  @override
  String get sideDrawerMenuRename => 'Đổi tên';

  @override
  String get sideDrawerMenuPin => 'Ghim';

  @override
  String get sideDrawerMenuUnpin => 'Bỏ ghim';

  @override
  String get sideDrawerMenuRegenerateTitle => 'Tạo lại tiêu đề';

  @override
  String get sideDrawerMenuCopy => 'Sao chép';

  @override
  String get sideDrawerCopySucceeded => 'Đã tạo bản sao cuộc trò chuyện';

  @override
  String get sideDrawerCopyFailed =>
      'Không thể tạo bản sao của cuộc trò chuyện này';

  @override
  String get sideDrawerMenuMoveTo => 'Di chuyển đến';

  @override
  String get sideDrawerMenuDelete => 'Xóa';

  @override
  String get sideDrawerMenuSelect => 'Chọn';

  @override
  String sideDrawerSelectionTitle(int count) {
    return 'Đã chọn $count mục';
  }

  @override
  String get sideDrawerSelectionSelectAll => 'Chọn tất cả';

  @override
  String get sideDrawerSelectionDeselectAll => 'Bỏ chọn tất cả';

  @override
  String get sideDrawerSelectionPin => 'Ghim';

  @override
  String get sideDrawerSelectionUnpin => 'Bỏ ghim';

  @override
  String get sideDrawerSelectionMove => 'Di chuyển';

  @override
  String get sideDrawerSelectionDelete => 'Xóa';

  @override
  String get sideDrawerSelectionDeleteConfirmTitle => 'Xóa cuộc trò chuyện';

  @override
  String sideDrawerSelectionDeleteConfirmContent(int count) {
    return 'Xóa $count cuộc trò chuyện?';
  }

  @override
  String sideDrawerDeleteSelectedSnackbar(int count) {
    return 'Đã xóa $count cuộc trò chuyện';
  }

  @override
  String sideDrawerMoveSelectedSnackbar(int count) {
    return 'Đã di chuyển $count cuộc trò chuyện';
  }

  @override
  String sideDrawerDeleteSnackbar(String title) {
    return 'Đã xóa \"$title\"';
  }

  @override
  String get sideDrawerRenameHint => 'Nhập tên mới';

  @override
  String get sideDrawerCancel => 'Hủy';

  @override
  String get sideDrawerOK => 'OK';

  @override
  String get sideDrawerSave => 'Lưu';

  @override
  String get sideDrawerGreetingMorning => 'Chào buổi sáng 👋';

  @override
  String get sideDrawerGreetingNoon => 'Chào buổi trưa 👋';

  @override
  String get sideDrawerGreetingAfternoon => 'Chào buổi chiều 👋';

  @override
  String get sideDrawerGreetingEvening => 'Chào buổi tối 👋';

  @override
  String get sideDrawerDateToday => 'Hôm nay';

  @override
  String get sideDrawerDateYesterday => 'Hôm qua';

  @override
  String get sideDrawerDateShortPattern => 'MMM d';

  @override
  String get sideDrawerDateFullPattern => 'MMM d, yyyy';

  @override
  String get sideDrawerSearchAssistantsHint => 'Tìm kiếm trợ lý';

  @override
  String get sideDrawerPinnedLabel => 'Đã ghim';

  @override
  String get sideDrawerHistory => 'Lịch sử';

  @override
  String get sideDrawerSettings => 'Cài đặt';

  @override
  String get sideDrawerChooseAssistantTitle => 'Chọn trợ lý';

  @override
  String get sideDrawerChooseImage => 'Chọn hình ảnh';

  @override
  String get sideDrawerChooseEmoji => 'Chọn emoji';

  @override
  String get sideDrawerEnterLink => 'Nhập liên kết';

  @override
  String get sideDrawerImportFromQQ => 'Nhập từ QQ';

  @override
  String get sideDrawerReset => 'Đặt lại';

  @override
  String get providerAvatarChooseBuiltInIcon => 'Chọn biểu tượng tích hợp';

  @override
  String get providerAvatarIconDialogTitle => 'Chọn biểu tượng tích hợp';

  @override
  String get providerAvatarIconSearchHint => 'Tìm kiếm biểu tượng';

  @override
  String get providerAvatarIconNoResults => 'Không tìm thấy biểu tượng';

  @override
  String get providerAvatarInputLobehubIcon => 'Nhập biểu tượng LobeHub';

  @override
  String get providerAvatarChooseLobehubIcon => 'Nhập biểu tượng LobeHub';

  @override
  String get providerAvatarLobehubDialogTitle => 'Nhập biểu tượng LobeHub';

  @override
  String get providerAvatarLobehubDialogHint =>
      'Nhập tên biểu tượng LobeHub, ví dụ: openai';

  @override
  String get sideDrawerEmojiDialogTitle => 'Chọn emoji';

  @override
  String get sideDrawerEmojiDialogHint => 'Nhập hoặc dán emoji bất kỳ';

  @override
  String get sideDrawerImageUrlDialogTitle => 'Nhập URL hình ảnh';

  @override
  String get sideDrawerImageUrlDialogHint =>
      'ví dụ: https://example.com/avatar.png';

  @override
  String get sideDrawerQQAvatarDialogTitle => 'Nhập từ QQ';

  @override
  String get sideDrawerQQAvatarInputHint => 'Nhập số QQ (5-12 chữ số)';

  @override
  String get sideDrawerQQAvatarFetchFailed =>
      'Không thể lấy ảnh đại diện QQ ngẫu nhiên. Vui lòng thử lại.';

  @override
  String get sideDrawerRandomQQ => 'QQ ngẫu nhiên';

  @override
  String get sideDrawerGalleryOpenError =>
      'Không thể mở thư viện. Hãy thử nhập URL hình ảnh.';

  @override
  String get sideDrawerGeneralImageError =>
      'Đã xảy ra lỗi. Hãy thử nhập URL hình ảnh.';

  @override
  String get sideDrawerSetNicknameTitle => 'Đặt biệt danh';

  @override
  String get sideDrawerProfileTitle => 'Hồ sơ';

  @override
  String get sideDrawerChangeAvatarHint => 'Nhấn để thay đổi ảnh đại diện';

  @override
  String get sideDrawerNicknameLabel => 'Biệt danh';

  @override
  String get sideDrawerNicknameHint => 'Nhập biệt danh mới';

  @override
  String get sideDrawerRename => 'Đổi tên';

  @override
  String get chatInputBarHint => 'Nhập tin nhắn cho AI';

  @override
  String get chatInputBarSelectModelTooltip => 'Chọn mô hình';

  @override
  String get chatInputBarOnlineSearchTooltip => 'Tìm kiếm trực tuyến';

  @override
  String get chatInputBarReasoningStrengthTooltip => 'Mức độ suy luận';

  @override
  String get chatInputBarMcpServersTooltip => 'Máy chủ MCP';

  @override
  String get chatInputBarToolsTooltip => 'Công cụ';

  @override
  String get chatInputBarMoreTooltip => 'Thêm';

  @override
  String get chatInputBarAttachmentsTooltip => 'Đính kèm';

  @override
  String get chatInputBarActionsMoreTooltip => 'Xem thêm';

  @override
  String get chatInputBarSendTooltip => 'Gửi tin nhắn';

  @override
  String get chatInputBarStopTooltip => 'Dừng tạo nội dung';

  @override
  String get chatInputBarQueueTooltip => 'Xếp tin nhắn vào hàng đợi';

  @override
  String get chatInputBarVoiceInputTooltip => 'Nhập bằng giọng nói';

  @override
  String get chatInputBarVoiceCancelTooltip => 'Hủy bản ghi';

  @override
  String get chatInputBarVoiceStopTooltip =>
      'Dừng và chuyển thành văn bản trong ô nhập';

  @override
  String get chatInputBarVoiceSendTooltip => 'Chuyển thành văn bản và gửi';

  @override
  String get chatInputBarVoiceTranscribing => 'Đang nhận dạng…';

  @override
  String get chatInputBarVoiceAttachAudioTooltip =>
      'Dừng và đính kèm dưới dạng âm thanh';

  @override
  String get chatInputBarVoiceSendAudioTooltip => 'Gửi bản ghi';

  @override
  String get chatInputBarVoiceSavingAudio => 'Đang lưu âm thanh…';

  @override
  String get audioClipPlayTooltip => 'Phát âm thanh';

  @override
  String get audioClipPauseTooltip => 'Tạm dừng';

  @override
  String get audioClipPlaybackFailed => 'Không thể phát âm thanh này';

  @override
  String get chatInputBarImageProcessing => 'Đang xử lý hình ảnh';

  @override
  String get chatInputBarQueuedPending => 'Đã xếp vào hàng đợi để gửi';

  @override
  String get chatInputBarQueuedCancel => 'Hủy xếp hàng';

  @override
  String get chatInputBarInsertNewline => 'Xuống dòng';

  @override
  String get chatInputBarExpand => 'Mở rộng';

  @override
  String get chatInputBarCollapse => 'Thu gọn';

  @override
  String get contextUsageTitle => 'Cửa sổ ngữ cảnh';

  @override
  String get contextUsageStateExact => 'Chính xác (từ phản hồi gần nhất)';

  @override
  String get contextUsageStateExactCalibrated =>
      'Tổng số chính xác; chi tiết được ước tính theo tỷ lệ';

  @override
  String get contextUsageStateEstimated => 'Ước tính';

  @override
  String get contextUsageStateStale => 'Lỗi thời, đang cập nhật…';

  @override
  String get contextUsageStateComputing => 'Đang tính…';

  @override
  String get contextUsageStateFailed =>
      'Không thể tính mức sử dụng. Vui lòng thử lại.';

  @override
  String get contextUsageStateFailedWithPrevious =>
      'Không thể làm mới. Đang hiển thị kết quả trước đó, có thể đã lỗi thời.';

  @override
  String get contextUsageUnavailable => 'Hiện không thể xem mức sử dụng.';

  @override
  String contextUsagePartialSummary(String tokens) {
    return 'Ước tính $tokens, cộng với mức sử dụng phía máy chủ chưa rõ';
  }

  @override
  String get contextUsageBucketNativeCompaction => 'Nén phía máy chủ';

  @override
  String get contextUsageUnknownTokens => 'Không rõ';

  @override
  String contextUsageLastRequestInput(String tokens) {
    return 'Lượng thực tế đã gửi đến mô hình lần gần nhất: $tokens';
  }

  @override
  String get contextUsageStateNone => 'Chưa có dữ liệu';

  @override
  String get contextUsageBucketSystem => 'Lời nhắc hệ thống';

  @override
  String get contextUsageBucketInjections => 'Chỉ thị chèn';

  @override
  String get contextUsageBucketHistory => 'Tin nhắn';

  @override
  String get contextUsageBucketTools => 'Công cụ tích hợp';

  @override
  String get contextUsageBucketMemory => 'Bộ nhớ';

  @override
  String get contextUsageBucketWorldBook => 'Sách thế giới';

  @override
  String get contextUsageBucketSkills => 'Kỹ năng';

  @override
  String get contextUsageBucketWorkspace => 'Không gian làm việc';

  @override
  String get contextUsageBucketSearch => 'Lời nhắc tìm kiếm';

  @override
  String get contextUsageBucketMcpTools => 'Công cụ MCP';

  @override
  String get contextUsageBucketAttachments => 'Tệp đính kèm';

  @override
  String get contextUsageBucketDraft => 'Bản nháp';

  @override
  String get contextUsageBucketUsed => 'Đã dùng';

  @override
  String get contextUsageFreeSpace => 'Dung lượng trống';

  @override
  String contextUsageUsedWindow(String used, String window, int percent) {
    return '$used / $window ($percent%)';
  }

  @override
  String get contextUsageNoWindow => 'Chưa đặt giới hạn ngữ cảnh.';

  @override
  String get contextUsageSetWindow => 'Đặt cửa sổ ngữ cảnh';

  @override
  String get contextUsageRefresh => 'Làm mới';

  @override
  String get mcpPageBackTooltip => 'Quay lại';

  @override
  String get mcpPageAddMcpTooltip => 'Thêm MCP';

  @override
  String get mcpPageNoServers => 'Không có máy chủ MCP';

  @override
  String get mcpPageErrorDialogTitle => 'Lỗi kết nối';

  @override
  String get mcpPageErrorNoDetails => 'Không có chi tiết';

  @override
  String get mcpPageClose => 'Đóng';

  @override
  String get mcpPageReconnect => 'Kết nối lại';

  @override
  String get mcpPageStatusConnected => 'Đã kết nối';

  @override
  String get mcpPageStatusConnecting => 'Đang kết nối…';

  @override
  String get mcpPageStatusDisconnected => 'Đã ngắt kết nối';

  @override
  String get mcpPageStatusAuthorizationRequired => 'Yêu cầu ủy quyền';

  @override
  String get mcpPageStatusAuthorizing => 'Đang ủy quyền…';

  @override
  String get mcpPageStatusDisabled => 'Đã tắt';

  @override
  String get mcpPageOAuthRequired => 'Yêu cầu đăng nhập bằng OAuth';

  @override
  String get mcpPageOAuthSignIn => 'Đăng nhập bằng OAuth';

  @override
  String mcpPageToolsCount(int enabled, int total) {
    return 'Công cụ: $enabled/$total';
  }

  @override
  String get mcpPageConnectionFailed => 'Kết nối thất bại';

  @override
  String get mcpPageDetails => 'Chi tiết';

  @override
  String get mcpPageDelete => 'Xóa';

  @override
  String get mcpPageConfirmDeleteTitle => 'Xác nhận xóa';

  @override
  String get mcpPageConfirmDeleteContent =>
      'Có thể khôi phục bằng tính năng Hoàn tác. Xóa?';

  @override
  String get mcpPageServerDeleted => 'Đã xóa máy chủ';

  @override
  String get mcpPageUndo => 'Hoàn tác';

  @override
  String get mcpPageCancel => 'Hủy';

  @override
  String get mcpConversationSheetTitle => 'Máy chủ MCP';

  @override
  String get mcpConversationSheetSubtitle =>
      'Chọn máy chủ được bật cho cuộc trò chuyện này';

  @override
  String get mcpConversationSheetSelectAll => 'Chọn tất cả';

  @override
  String get mcpConversationSheetClearAll => 'Bỏ chọn tất cả';

  @override
  String get mcpConversationSheetNoRunning =>
      'Không có máy chủ MCP nào đang chạy';

  @override
  String get mcpConversationSheetConnected => 'Đã kết nối';

  @override
  String mcpConversationSheetToolsCount(int enabled, int total) {
    return 'Công cụ: $enabled/$total';
  }

  @override
  String get mcpServerEditSheetEnabledLabel => 'Đã bật';

  @override
  String get mcpServerEditSheetNameLabel => 'Tên';

  @override
  String get mcpServerEditSheetTransportLabel => 'Phương thức truyền';

  @override
  String get mcpServerEditSheetUrlLabel => 'URL máy chủ';

  @override
  String get mcpServerEditSheetCustomHeadersTitle => 'Header tùy chỉnh';

  @override
  String get mcpServerEditSheetHeaderNameLabel => 'Tên header';

  @override
  String get mcpServerEditSheetHeaderNameHint => 'ví dụ: Authorization';

  @override
  String get mcpServerEditSheetHeaderValueLabel => 'Giá trị header';

  @override
  String get mcpServerEditSheetHeaderValueHint => 'ví dụ: Bearer xxxxxx';

  @override
  String get mcpServerEditSheetRemoveHeaderTooltip => 'Xóa';

  @override
  String get mcpServerEditSheetAddHeader => 'Thêm header';

  @override
  String get mcpServerEditSheetTitleEdit => 'Chỉnh sửa MCP';

  @override
  String get mcpServerEditSheetTitleAdd => 'Thêm MCP';

  @override
  String get mcpServerEditSheetSyncToolsTooltip => 'Đồng bộ công cụ';

  @override
  String get mcpServerEditSheetTabBasic => 'Cơ bản';

  @override
  String get mcpServerEditSheetTabTools => 'Công cụ';

  @override
  String get mcpServerEditSheetNoToolsHint =>
      'Không có công cụ, nhấn làm mới để đồng bộ';

  @override
  String get mcpServerEditSheetCancel => 'Hủy';

  @override
  String get mcpServerEditSheetSave => 'Lưu';

  @override
  String get mcpServerEditSheetUrlRequired => 'Vui lòng nhập URL máy chủ';

  @override
  String get defaultModelPageBackTooltip => 'Quay lại';

  @override
  String get defaultModelPageTitle => 'Mô hình mặc định';

  @override
  String get defaultModelPageChatModelTitle => 'Mô hình trò chuyện';

  @override
  String get defaultModelPageChatModelSubtitle =>
      'Mô hình trò chuyện mặc định toàn cục';

  @override
  String get defaultModelPageTitleModelTitle => 'Mô hình tóm tắt tiêu đề';

  @override
  String get defaultModelPageTitleModelSubtitle =>
      'Tóm tắt tiêu đề cuộc trò chuyện bằng mô hình trò chuyện hiện tại theo mặc định hoặc một mô hình đã chọn. Tính năng tạo cũng dùng mô hình này để tự động đặt tên chủ đề.';

  @override
  String get titleModelAutoTiming => 'Thời điểm tạo tiêu đề';

  @override
  String get titleModelAfterFirstMessage => 'Sau tin nhắn đầu tiên';

  @override
  String get titleModelAfterFirstReply => 'Sau phản hồi đầu tiên';

  @override
  String get titleModelThinkingTitle => 'Bật suy nghĩ';

  @override
  String get defaultModelPageSummaryModelTitle => 'Mô hình tóm tắt';

  @override
  String get defaultModelPageSummaryModelSubtitle =>
      'Dùng để tạo bản tóm tắt cuộc trò chuyện; nên chọn mô hình nhanh và rẻ';

  @override
  String get defaultModelPageSuggestionModelTitle => 'Mô hình gợi ý trò chuyện';

  @override
  String get defaultModelPageSuggestionModelSubtitle =>
      'Tạo bong bóng gợi ý tiếp theo bằng mô hình trò chuyện hiện tại hoặc mô hình đã chọn. Tắt theo mặc định.';

  @override
  String get assistantEditRecentChatsSummaryFrequencyTitle =>
      'Tần suất làm mới bản tóm tắt';

  @override
  String get assistantEditRecentChatsSummaryFrequencyDescription =>
      'Làm mới bản tóm tắt các cuộc trò chuyện gần đây sau số tin nhắn mới đã chọn.';

  @override
  String assistantEditRecentChatsSummaryFrequencyOption(int count) {
    return 'Mỗi $count tin nhắn';
  }

  @override
  String get assistantEditRecentChatsSummaryFrequencyCustomButton =>
      'Tùy chỉnh';

  @override
  String get assistantEditRecentChatsSummaryFrequencyCustomTitle =>
      'Tần suất tóm tắt tùy chỉnh';

  @override
  String get assistantEditRecentChatsSummaryFrequencyCustomDescription =>
      'Nhập số tin nhắn mới cần tích lũy trước khi làm mới bản tóm tắt các cuộc trò chuyện gần đây.';

  @override
  String get assistantEditRecentChatsSummaryFrequencyCustomLabel =>
      'Số tin nhắn mới';

  @override
  String get assistantEditRecentChatsSummaryFrequencyCustomHint =>
      'Nhập số nguyên lớn hơn 0';

  @override
  String get assistantEditRecentChatsSummaryFrequencyCustomInvalid =>
      'Vui lòng nhập số nguyên lớn hơn 0';

  @override
  String get defaultModelPageTranslateModelTitle => 'Mô hình dịch';

  @override
  String get defaultModelPageTranslateModelSubtitle =>
      'Dùng để dịch nội dung tin nhắn; nên chọn mô hình nhanh và chính xác';

  @override
  String get defaultModelPageOcrModelTitle => 'Mô hình OCR';

  @override
  String backgroundTaskFailed(String task, String error) {
    return '$task thất bại: $error';
  }

  @override
  String get defaultModelPageOcrModelSubtitle =>
      'Dùng để trích xuất văn bản và mô tả từ hình ảnh';

  @override
  String get defaultModelPageOcrModelRequiresImageInput =>
      'Chọn mô hình có gắn thẻ đầu vào hình ảnh cho OCR';

  @override
  String get defaultModelPagePromptLabel => 'Lời nhắc';

  @override
  String get defaultModelPageTitlePromptHint =>
      'Nhập mẫu lời nhắc để tóm tắt tiêu đề';

  @override
  String get defaultModelPageSummaryPromptHint =>
      'Nhập mẫu lời nhắc để tạo bản tóm tắt';

  @override
  String get defaultModelPageSuggestionPromptHint =>
      'Nhập mẫu lời nhắc cho gợi ý trò chuyện';

  @override
  String get defaultModelPageTranslatePromptHint => 'Nhập mẫu lời nhắc để dịch';

  @override
  String get defaultModelPageOcrPromptHint =>
      'Nhập mẫu lời nhắc để hiểu hình ảnh bằng OCR';

  @override
  String get defaultModelPageResetDefault => 'Đặt lại về mặc định';

  @override
  String get defaultModelPageDisable => 'Tắt';

  @override
  String get defaultModelPageSave => 'Lưu';

  @override
  String defaultModelPageTitleVars(String contentVar, String localeVar) {
    return 'Biến: nội dung: $contentVar, ngôn ngữ: $localeVar';
  }

  @override
  String defaultModelPageSummaryVars(
    String previousSummaryVar,
    String userMessagesVar,
  ) {
    return 'Biến: bản tóm tắt trước: $previousSummaryVar, tin nhắn mới: $userMessagesVar';
  }

  @override
  String defaultModelPageSuggestionVars(String contentVar, String localeVar) {
    return 'Biến: cuộc trò chuyện: $contentVar, ngôn ngữ: $localeVar';
  }

  @override
  String get defaultModelPageCompressModelTitle => 'Mô hình nén';

  @override
  String get defaultModelPageCompressModelSubtitle =>
      'Mô hình dùng để tóm tắt các cuộc trò chuyện dài. Thường chỉ cần mô hình nhanh.';

  @override
  String get defaultModelPageCompressPromptHint =>
      'Nhập lời nhắc dùng khi nén.';

  @override
  String defaultModelPageCompressVars(String contentVar, String localeVar) {
    return 'Biến: cuộc trò chuyện $contentVar, ngôn ngữ $localeVar';
  }

  @override
  String defaultModelPageTranslateVars(String sourceVar, String targetVar) {
    return 'Biến: văn bản nguồn: $sourceVar, ngôn ngữ đích: $targetVar';
  }

  @override
  String get defaultModelPageUseCurrentModel =>
      'Dùng mô hình trò chuyện hiện tại';

  @override
  String get defaultModelPageNotEnabled => 'Chưa bật';

  @override
  String get translatePagePasteButton => 'Dán';

  @override
  String get translatePageCopyResult => 'Sao chép kết quả';

  @override
  String get translatePageClearAll => 'Xóa tất cả';

  @override
  String get translatePageInputHint => 'Nhập văn bản cần dịch…';

  @override
  String get translatePageOutputHint => 'Kết quả dịch sẽ hiển thị tại đây…';

  @override
  String get modelDetailSheetAddModel => 'Thêm mô hình';

  @override
  String get modelDetailSheetEditModel => 'Chỉnh sửa mô hình';

  @override
  String get modelDetailSheetBasicTab => 'Cơ bản';

  @override
  String get modelDetailSheetAdvancedTab => 'Nâng cao';

  @override
  String get modelDetailSheetBuiltinToolsTab => 'Công cụ tích hợp';

  @override
  String get modelDetailSheetModelIdLabel => 'ID mô hình';

  @override
  String get modelDetailSheetModelIdHint =>
      'Bắt buộc, nên dùng chữ thường/chữ số/dấu gạch ngang';

  @override
  String get modelDetailSheetModelNameLabel => 'Tên mô hình';

  @override
  String get modelDetailSheetModelTypeLabel => 'Loại mô hình';

  @override
  String get modelDetailSheetChatType => 'Trò chuyện';

  @override
  String get modelDetailSheetEmbeddingType => 'Nhúng';

  @override
  String get modelDetailSheetInputModesLabel => 'Chế độ đầu vào';

  @override
  String get modelDetailSheetOutputModesLabel => 'Chế độ đầu ra';

  @override
  String get modelDetailSheetAbilitiesLabel => 'Khả năng';

  @override
  String get modelDetailSheetTextMode => 'Văn bản';

  @override
  String get modelDetailSheetImageMode => 'Hình ảnh';

  @override
  String get modelDetailSheetToolsAbility => 'Công cụ';

  @override
  String get modelDetailSheetReasoningAbility => 'Suy luận';

  @override
  String get modelDetailSheetCustomHeadersTitle => 'Header tùy chỉnh';

  @override
  String get modelDetailSheetAddHeader => 'Thêm header';

  @override
  String get modelDetailSheetCustomBodyTitle => 'Body tùy chỉnh';

  @override
  String get modelFetchTitle => 'Lấy danh sách mô hình';

  @override
  String get modelFetchSearchHint => 'Tìm tên mô hình hoặc ID API';

  @override
  String get modelFetchAdded => 'Đã thêm';

  @override
  String get modelTypeDecision => 'Ra quyết định';

  @override
  String get modelFetchNotAdded => 'Chưa thêm';

  @override
  String get modelFetchRefresh => 'Lấy lại';

  @override
  String get modelFetchFailed => 'Không thể lấy danh sách mô hình';

  @override
  String get modelFetchFailureHint =>
      'Hãy kiểm tra khóa API, URL của nhà cung cấp và kết nối của bạn.';

  @override
  String modelFetchSummary(int added, int total) {
    return 'Đã thêm $added / $total';
  }

  @override
  String modelFetchDesktopSummary(int added, int total) {
    return 'Đã thêm $added / $total mô hình · Thay đổi được lưu ngay';
  }

  @override
  String modelFetchFilteredSummary(int added, int total) {
    return '$total kết quả · Đã thêm $added';
  }

  @override
  String get modelFetchRemoveAll => 'Xóa tất cả';

  @override
  String get modelFetchInvertTooltip => 'Đảo lựa chọn';

  @override
  String get modelDetailSheetSaveFailedMessage =>
      'Lưu thất bại. Vui lòng thử lại.';

  @override
  String get modelDetailSheetAddBody => 'Thêm body';

  @override
  String get modelDetailSheetBuiltinToolsDescription =>
      'Các công cụ tích hợp phụ thuộc vào nhà cung cấp và chế độ API.';

  @override
  String get modelDetailSheetUrlContextTool => 'Ngữ cảnh URL';

  @override
  String get modelDetailSheetUrlContextToolDescription =>
      'Cho phép nhập nội dung từ URL';

  @override
  String get modelDetailSheetCodeExecutionTool => 'Thực thi mã';

  @override
  String get modelDetailSheetCodeExecutionToolDescription =>
      'Bật công cụ thực thi mã';

  @override
  String get modelDetailSheetYoutubeTool => 'YouTube';

  @override
  String get modelDetailSheetYoutubeToolDescription =>
      'Cho phép nhập nội dung từ URL YouTube (tự động phát hiện liên kết trong lời nhắc)';

  @override
  String get modelDetailSheetOpenaiBuiltinToolsResponsesOnlyHint =>
      'Yêu cầu OpenAI Responses API.';

  @override
  String get modelDetailSheetWebFetchTool => 'Truy xuất web';

  @override
  String get modelDetailSheetOpenrouterWebFetchToolDescription =>
      'Bật công cụ truy xuất web phía máy chủ của OpenRouter';

  @override
  String get modelDetailSheetClaudeWebFetchToolDescription =>
      'Cho phép Claude truy xuất trang web và PDF từ các URL trong cuộc trò chuyện';

  @override
  String get modelDetailSheetClaudeCodeExecutionToolDescription =>
      'Cho phép Claude chạy Python và Bash trong hộp cát của Anthropic';

  @override
  String get modelDetailSheetOpenrouterShellTool => 'Shell';

  @override
  String get modelDetailSheetOpenrouterShellToolDescription =>
      'Chạy lệnh Shell trong hộp cát được lưu trữ và cô lập';

  @override
  String get modelDetailSheetOpenaiCodeInterpreterTool => 'Code Interpreter';

  @override
  String get modelDetailSheetOpenaiCodeInterpreterToolDescription =>
      'Bật công cụ thông dịch mã (container tự động, giới hạn bộ nhớ 4g)';

  @override
  String get modelDetailSheetOpenaiImageGenerationTool => 'Tạo hình ảnh';

  @override
  String get modelDetailSheetOpenaiImageGenerationToolDescription =>
      'Bật công cụ tạo hình ảnh';

  @override
  String get modelDetailSheetCancelButton => 'Hủy';

  @override
  String get modelDetailSheetAddButton => 'Thêm';

  @override
  String get modelDetailSheetConfirmButton => 'Xác nhận';

  @override
  String get modelDetailSheetInvalidIdError =>
      'Vui lòng nhập ID mô hình hợp lệ (>=2 ký tự)';

  @override
  String get modelDetailSheetHeaderKeyHint => 'Khóa header';

  @override
  String get modelDetailSheetHeaderValueHint => 'Giá trị header';

  @override
  String get modelDetailSheetBodyKeyHint => 'Khóa body';

  @override
  String get modelDetailSheetBodyJsonHint => 'JSON body';

  @override
  String get modelSpecFormSourceCustom => 'Tùy chỉnh';

  @override
  String get modelSpecFormSourceCatalog => 'Danh mục';

  @override
  String get modelSpecFormSourceInferred => 'Suy ra';

  @override
  String get modelSpecFormSourceDefault => 'Mặc định';

  @override
  String get modelSpecFormReset => 'Đặt lại về mặc định';

  @override
  String get modelSpecFormModalitiesSection => 'Phương thức và khả năng';

  @override
  String get modelSpecFormImageType => 'Hình ảnh';

  @override
  String get modelSpecFormAudioMode => 'Âm thanh';

  @override
  String get modelSpecFormVideoMode => 'Video';

  @override
  String get modelSpecFormPdfMode => 'PDF';

  @override
  String get modelSpecFormStructuredOutputAbility => 'Đầu ra có cấu trúc';

  @override
  String get modelSpecFormReasoningSection => 'Suy luận';

  @override
  String get modelSpecFormDialect => 'Định dạng suy luận';

  @override
  String get modelSpecFormDialectNone => 'Không có';

  @override
  String get modelSpecFormDialectNoneSubtitle => 'Không có trường suy luận';

  @override
  String get modelSpecFormDialectOpenaiReasoningEffort =>
      'Mức độ suy luận OpenAI';

  @override
  String get modelSpecFormDialectOpenaiReasoningEffortSubtitle =>
      'reasoning_effort';

  @override
  String get modelSpecFormDialectOpenaiResponsesReasoning =>
      'Suy luận OpenAI Responses';

  @override
  String get modelSpecFormDialectOpenaiResponsesReasoningSubtitle =>
      'reasoning.effort';

  @override
  String get modelSpecFormDialectOpenrouterReasoning => 'Suy luận OpenRouter';

  @override
  String get modelSpecFormDialectOpenrouterReasoningSubtitle => 'reasoning';

  @override
  String get modelSpecFormDialectAnthropicBudget => 'Ngân sách Anthropic';

  @override
  String get modelSpecFormDialectAnthropicBudgetSubtitle =>
      'thinking.budget_tokens';

  @override
  String get modelSpecFormDialectAnthropicAdaptiveEffort =>
      'Mức nỗ lực thích ứng Anthropic';

  @override
  String get modelSpecFormDialectAnthropicAdaptiveEffortSubtitle =>
      'thinking + output_config.effort';

  @override
  String get modelSpecFormDialectAnthropicBetweenTools =>
      'Anthropic adaptive / between_tools';

  @override
  String get modelSpecFormDialectAnthropicBetweenToolsSubtitle =>
      'Suy luận thích ứng; khi tắt sẽ dùng between_tools';

  @override
  String get modelSpecFormDialectAnthropicEffort => 'Mức nỗ lực Anthropic';

  @override
  String get modelSpecFormDialectAnthropicEffortSubtitle =>
      'thinking + output_config.effort';

  @override
  String get modelSpecFormDialectGeminiThinkingBudget =>
      'Ngân sách suy luận Gemini';

  @override
  String get modelSpecFormDialectGeminiThinkingBudgetSubtitle =>
      'thinkingConfig.thinkingBudget';

  @override
  String get modelSpecFormDialectGeminiThinkingLevel => 'Mức suy luận Gemini';

  @override
  String get modelSpecFormDialectGeminiThinkingLevelSubtitle =>
      'thinkingConfig.thinkingLevel';

  @override
  String get modelSpecFormDialectQwenEnableThinking => 'Bật suy luận Qwen';

  @override
  String get modelSpecFormDialectQwenEnableThinkingSubtitle =>
      'enable_thinking';

  @override
  String get modelSpecFormDialectThinkingType => 'Loại suy luận';

  @override
  String get modelSpecFormDialectThinkingTypeSubtitle => 'thinking.type';

  @override
  String get modelSpecFormDialectSiliconflowEnableThinking =>
      'Bật suy luận SiliconFlow';

  @override
  String get modelSpecFormDialectSiliconflowEnableThinkingSubtitle =>
      'enable_thinking';

  @override
  String get modelSpecFormDialectInternThinkingMode => 'Chế độ suy luận Intern';

  @override
  String get modelSpecFormDialectInternThinkingModeSubtitle => 'thinking_mode';

  @override
  String get modelSpecFormDialectChatTemplateKwargs => 'Kwargs của mẫu chat';

  @override
  String get modelSpecFormDialectChatTemplateKwargsSubtitle =>
      'chat_template_kwargs.enable_thinking';

  @override
  String get modelSpecFormDialectKimiThinking => 'Suy luận Kimi';

  @override
  String get modelSpecFormDialectKimiThinkingSubtitle => 'thinking';

  @override
  String get modelSpecFormDialectCustom => 'JSON tùy chỉnh';

  @override
  String get modelSpecFormDialectCustomSubtitle => 'Bản vá JSON theo từng mức';

  @override
  String get modelSpecFormLevels => 'Các mức được hỗ trợ';

  @override
  String get modelSpecFormCanDisable => 'Cho phép tắt';

  @override
  String get modelSpecFormDefaultLevel => 'Mức mặc định';

  @override
  String get modelSpecFormBudgets => 'Ngân sách token';

  @override
  String modelSpecFormBudgetPlaceholder(String tokens) {
    return '$tokens';
  }

  @override
  String modelSpecFormCustomPatch(String level) {
    return 'Bản vá JSON ($level)';
  }

  @override
  String get modelSpecFormCustomPatchHint => 'ví dụ: reasoning_effort: high';

  @override
  String get modelSpecFormInvalidJson =>
      'Bản vá suy luận tùy chỉnh phải là một đối tượng JSON hợp lệ';

  @override
  String get modelSpecFormInvalidNumber => 'Vui lòng nhập một số hợp lệ';

  @override
  String get modelSpecFormStrategySection => 'Chiến lược';

  @override
  String get modelSpecFormSampling => 'Lấy mẫu';

  @override
  String get modelSpecFormRequestQuirks => 'Tương thích yêu cầu';

  @override
  String get modelSpecFormDynamicWebSearch => 'Công cụ tìm kiếm có lọc động';

  @override
  String get modelSpecFormDynamicWebSearchSubtitle =>
      'Khi bật lọc động, gửi các công cụ tìm kiếm và truy xuất web phiên bản 2026-03-18';

  @override
  String get modelSpecFormRemoteImageUrls => 'Liên kết hình ảnh từ xa';

  @override
  String get modelSpecFormRemoteImageUrlsSubtitle =>
      'Gửi nguyên liên kết hình ảnh http(s); khi tắt, các liên kết từ xa sẽ bị bỏ qua và chỉ hình ảnh cục bộ được gửi';

  @override
  String get modelSpecFormResponseSpeedTiers => 'Các mức tốc độ phản hồi';

  @override
  String get modelSpecFormResponseSpeedTiersSubtitle =>
      'Tùy chỉnh các mức tăng tốc mà mô hình này cung cấp trong cuộc trò chuyện. Bỏ chọn cả hai để chỉ cung cấp mức Tiêu chuẩn.';

  @override
  String get modelSpecFormPromptCacheControl => 'Đánh dấu bộ nhớ đệm lời nhắc';

  @override
  String get modelSpecFormPromptCacheControlSubtitle =>
      'Khi bật bộ nhớ đệm lời nhắc, thêm cache_control vào các yêu cầu OpenRouter';

  @override
  String get modelSpecFormSamplingAlways => 'Luôn luôn';

  @override
  String get modelSpecFormSamplingAlwaysSubtitle =>
      'Giữ temperature và các trường lấy mẫu khác';

  @override
  String get modelSpecFormSamplingOnlyWhenReasoningOff =>
      'Chỉ khi tắt suy luận';

  @override
  String get modelSpecFormSamplingOnlyWhenReasoningOffSubtitle =>
      'Loại bỏ các trường lấy mẫu khi mô hình đang suy luận';

  @override
  String get modelSpecFormSamplingNever => 'Không bao giờ';

  @override
  String get modelSpecFormSamplingNeverSubtitle =>
      'Luôn loại bỏ các trường lấy mẫu';

  @override
  String get modelSpecFormReplay => 'Phát lại suy luận';

  @override
  String get modelSpecFormReplayNone => 'Không có';

  @override
  String get modelSpecFormReplayNoneSubtitle =>
      'Không gửi suy luận trước đó về mô hình';

  @override
  String get modelSpecFormReplayToolTurns => 'Các lượt công cụ';

  @override
  String get modelSpecFormReplayToolTurnsSubtitle =>
      'Phát lại suy luận trong các lượt gọi công cụ';

  @override
  String get modelSpecFormReplayAll => 'Tất cả';

  @override
  String get modelSpecFormReplayAllSubtitle =>
      'Phát lại suy luận trong mọi lượt tiếp theo';

  @override
  String get modelSpecFormReplayField => 'Trường phát lại';

  @override
  String get modelSpecFormReplayFieldReasoningContent => 'reasoning_content';

  @override
  String get modelSpecFormReplayFieldReasoning => 'reasoning';

  @override
  String get modelSpecFormReplayFieldReasoningDetails => 'reasoning_details';

  @override
  String get modelSpecFormLimitsSection => 'Giới hạn';

  @override
  String get modelSpecFormLimitsPricingSection => 'Giới hạn và giá';

  @override
  String get modelSpecFormContextWindow => 'Cửa sổ ngữ cảnh';

  @override
  String get modelSpecFormMaxOutput => 'Đầu ra tối đa';

  @override
  String get modelSpecFormPricingSection => 'Định giá';

  @override
  String get modelSpecFormPerRequestHint =>
      'Mỗi yêu cầu mô hình có cùng chi phí. Một câu trả lời sử dụng công cụ có thể cần nhiều yêu cầu.';

  @override
  String get modelSpecFormPricingInput => 'Đầu vào';

  @override
  String get modelSpecFormPricingOutput => 'Đầu ra';

  @override
  String get modelSpecFormPricingCacheRead => 'Đọc bộ nhớ đệm';

  @override
  String get modelSpecFormPricingCacheWrite => 'Ghi bộ nhớ đệm';

  @override
  String get modelSpecFormAddPriceTier => 'Thêm mức giá';

  @override
  String get modelSpecFormRemovePriceTier => 'Xóa mức giá';

  @override
  String get modelSpecFormTierThreshold => 'Đầu vào vượt quá (token)';

  @override
  String get modelSpecFormTierHint =>
      'Mỗi yêu cầu áp dụng mức giá của ngưỡng cao nhất mà nó vượt qua. Đầu vào bao gồm việc đọc và ghi bộ nhớ đệm. Để trống giá bộ nhớ đệm để ước tính theo giá đầu vào của mức này.';

  @override
  String get modelSpecFormInvalidPriceTier =>
      'Dùng một số nguyên dương khác nhau cho mỗi ngưỡng. Nhập giá đầu vào và đầu ra không âm cho mọi mức, kể cả mức giá cơ bản.';

  @override
  String get tokenUsagePriceTier => 'Mức giá';

  @override
  String get tokenUsageBaseTier => 'Cơ bản';

  @override
  String get modelSpecFormCurrency => 'Tiền tệ';

  @override
  String get modelSpecFormAdvancedSection => 'Yêu cầu';

  @override
  String get modelSelectSheetDesktopSearchHint =>
      'Tìm tên mô hình, ID hoặc nhà cung cấp…';

  @override
  String get modelSelectSheetCollapseAll => 'Thu gọn tất cả nhóm';

  @override
  String get modelSelectSheetExpandAll => 'Mở rộng tất cả nhóm';

  @override
  String get modelSelectSheetSort => 'Sắp xếp';

  @override
  String get modelSelectSheetDragToReorder => 'Kéo để sắp xếp lại';

  @override
  String get modelSelectSheetNoMatches => 'Không có mô hình phù hợp';

  @override
  String get modelSelectSheetNoMatchesHint =>
      'Hãy thử xóa nội dung tìm kiếm hoặc thay đổi bộ lọc khả năng.';

  @override
  String get modelSelectSheetResetFilters => 'Xóa bộ lọc';

  @override
  String get modelSelectSheetKeyMove => 'Di chuyển';

  @override
  String get modelSelectSheetKeyFold => 'Thu gọn nhóm';

  @override
  String get modelSelectSheetRightClick => 'Nhấp chuột phải';

  @override
  String get modelSelectSheetEditParameters => 'Chỉnh sửa tham số';

  @override
  String modelSelectSheetAssistantModel(String model) {
    return 'Trợ lý: $model';
  }

  @override
  String get modelSelectSheetSearchHint => 'Tìm mô hình hoặc nhà cung cấp';

  @override
  String get modelSelectSheetFavoritesSection => 'Yêu thích';

  @override
  String get modelSelectSheetFollowAssistant =>
      'Dùng mô hình mặc định của trợ lý';

  @override
  String get modelSelectSheetFavoriteTooltip => 'Yêu thích';

  @override
  String get modelSelectSheetChatType => 'Trò chuyện';

  @override
  String get modelSelectSheetEmbeddingType => 'Embedding';

  @override
  String get providerDetailPageShareTooltip => 'Chia sẻ';

  @override
  String get providerDetailPageDeleteProviderTooltip => 'Xóa nhà cung cấp';

  @override
  String get providerDetailPageDeleteProviderTitle => 'Xóa nhà cung cấp';

  @override
  String get providerDetailPageDeleteProviderContent =>
      'Bạn có chắc muốn xóa nhà cung cấp này không? Thao tác này không thể hoàn tác.';

  @override
  String get providerDetailPageCancelButton => 'Hủy';

  @override
  String get providerDetailPageDeleteButton => 'Xóa';

  @override
  String get providerDetailPageProviderDeletedSnackbar => 'Đã xóa nhà cung cấp';

  @override
  String get providerDetailPageConfigTab => 'Cấu hình';

  @override
  String get providerDetailPageModelsTab => 'Mô hình';

  @override
  String get providerDetailWebsite => 'Trang web';

  @override
  String get providerDetailBuy => 'Mua';

  @override
  String get providerDetailEditName => 'Chỉnh sửa tên';

  @override
  String get providerDetailChangeAvatar => 'Đổi biểu tượng';

  @override
  String get providerDetailEnabled => 'Đã bật';

  @override
  String get providerDetailDisabled => 'Đã tắt';

  @override
  String get providerDetailBalanceOff => 'Tắt';

  @override
  String get providerDetailBalanceFailed => 'Truy vấn thất bại';

  @override
  String get providerDetailConnection => 'Kết nối';

  @override
  String get providerDetailInterface => 'API';

  @override
  String get providerDetailResponsesTitle => 'Response API';

  @override
  String get providerDetailResponsesHint => 'Gửi yêu cầu đến /responses';

  @override
  String get providerDetailCacheKeyHint =>
      'Thêm prompt_cache_key nếu được hỗ trợ';

  @override
  String get providerDetailVertexHint =>
      'Dùng khu vực, ID dự án và JSON tài khoản dịch vụ';

  @override
  String get providerDetailClaudeCacheHint =>
      'Thêm cache_control vào các yêu cầu Claude';

  @override
  String get providerDetailMultiKeyHint =>
      'Xoay vòng khóa theo chiến lược cân bằng tải';

  @override
  String get providerDetailMoreHint =>
      'Cửa sổ ngữ cảnh, ngân sách yêu cầu, proxy, yêu cầu tùy chỉnh và giá';

  @override
  String get providerDetailTestHeading => 'Kiểm tra kết nối';

  @override
  String get providerDetailUntested => 'Chưa kiểm tra';

  @override
  String get providerDetailTestHint =>
      'Gửi một yêu cầu tối thiểu để kiểm tra khóa và URL';

  @override
  String get providerDetailAwaiting => 'Đang chờ nhà cung cấp';

  @override
  String get providerDetailTestFailed => 'Kiểm tra thất bại';

  @override
  String get providerDetailModified => 'Cấu hình đã thay đổi';

  @override
  String get providerDetailRetestHint => 'Các thay đổi chưa được kiểm tra';

  @override
  String get providerDetailTestModel => 'Mô hình kiểm tra';

  @override
  String get providerDetailRequestDetails => 'Chi tiết yêu cầu';

  @override
  String get providerDetailResponse => 'Phản hồi';

  @override
  String get providerDetailSearch => 'Tìm mô hình';

  @override
  String providerDetailMatches(int count) {
    return '$count kết quả phù hợp';
  }

  @override
  String providerDetailNoMatch(String query) {
    return 'Không có ID mô hình nào chứa “$query”';
  }

  @override
  String providerDetailEmptyHint(String provider) {
    return 'Lấy các mô hình khả dụng từ $provider hoặc nhập ID mô hình thủ công.';
  }

  @override
  String get providerDetailManualAdd => 'Thêm thủ công';

  @override
  String get providerDetailStream => 'Truyền trực tuyến';

  @override
  String providerDetailRemoved(String model) {
    return 'Đã xóa $model';
  }

  @override
  String get providerDetailRestored => 'Đã khôi phục';

  @override
  String get providerDetailPageMore => 'Thêm';

  @override
  String get providerDetailPageCustomRequestTitle => 'Yêu cầu tùy chỉnh';

  @override
  String get providerDetailPageCustomRequestDescription =>
      'Áp dụng cho mọi mô hình từ nhà cung cấp này. Cài đặt mô hình ghi đè các giá trị này; các giá trị này ghi đè cài đặt trợ lý.';

  @override
  String get providerDetailPageNetworkTab => 'Mạng';

  @override
  String get providerDetailPageEnabledTitle => 'Đã bật';

  @override
  String get providerDetailPageManageSectionTitle => 'Quản lý';

  @override
  String get providerDetailPageNameLabel => 'Tên';

  @override
  String get providerDetailPageApiKeyHint => 'Để trống để dùng mặc định';

  @override
  String get providerSponsorSeanAiDescription =>
      'Bắt đầu trò chuyện ngay với 20 lượt dùng thử miễn phí, không cần đăng ký hay khóa API. Gói tháng trên trang web chính thức cho phép trò chuyện không giới hạn mà không cần theo dõi tín dụng. Đăng ký và điểm danh hằng ngày để nhận tín dụng miễn phí. Các mô hình phổ biến như Rumeng (入梦), DeepSeek, Gemini và Claude sẵn sàng đồng hành, sáng tác và trò chuyện hằng ngày.';

  @override
  String get providerSponsorLaysoAiDescription =>
      'Dùng một khóa API cho Claude, GPT, Gemini, DeepSeek, Grok, Codex và nhiều mô hình khác. LAYSO AI hoàn toàn tương thích với OpenAI API và dùng định tuyến thông minh để kết nối với Kelivo cùng các ứng dụng AI khác. Trả tiền theo mức sử dụng, không cần đăng ký thuê bao. Một số mô hình có giá dưới 10% giá chính thức. Đăng ký để nhận 1🍪. Khi bạn bè đăng ký qua lời mời của bạn, mỗi người nhận 1🍪 và bạn nhận hoa hồng mỗi khi họ nạp tiền.';

  @override
  String get providerSponsorX6AiDescription =>
      'Một khóa API cho Claude, GPT, Gemini, DeepSeek, Grok và nhiều mô hình khác, hoàn toàn tương thích với OpenAI. Gói chỉ từ \$5 mỗi tháng, khoảng 1 RMB mỗi ngày. Có ứng dụng cho Windows, Mac, Android, iPhone và HarmonyOS — không cần thiết lập, dùng ngay, thân thiện với người mới. Đăng ký và nhận giảm 20% cho lần nạp đầu tiên.';

  @override
  String get providerSponsorMumuApiDescription =>
      'Mumu API cung cấp truy cập trực tiếp, ổn định đến các mô hình GPT, Claude, Gemini chính hãng và các mô hình hàng đầu khác, với quy đổi tín dụng minh bạch 1:1 và không lưu trữ cuộc trò chuyện.\nNhập kelivo để nhận tín dụng độc quyền trong thời gian có hạn!';

  @override
  String get providerSponsorXinyunDescription =>
      '芯云 tự triển khai mô hình cho dịch vụ đồng hành cảm xúc bằng AI. Mô hình giàu đồng cảm nhất của họ, deepseek v3.2-wj, vượt qua Gemini về khả năng đồng hành cảm xúc.';

  @override
  String get providerDetailPageHideTooltip => 'Ẩn';

  @override
  String get providerDetailPageShowTooltip => 'Hiện';

  @override
  String get providerDetailPageApiPathLabel => 'Đường dẫn API';

  @override
  String get providerDetailPageResponseApiTitle => 'Response API (/responses)';

  @override
  String get providerDetailPagePromptCacheKeyTitle =>
      'Gửi khóa bộ nhớ đệm cuộc trò chuyện';

  @override
  String get providerDetailPagePromptCacheKeyHelp =>
      'Thêm prompt_cache_key ổn định cho mỗi cuộc trò chuyện vào các yêu cầu tương thích OpenAI. Chỉ bật nếu nhà cung cấp của bạn hỗ trợ. Giá trị Body tùy chỉnh được ưu tiên; không đảm bảo trúng bộ nhớ đệm.';

  @override
  String get providerDetailPageAihubmixAppCodeLabel => 'APP-Code (giảm 10%)';

  @override
  String get providerDetailPageAihubmixAppCodeHelp =>
      'Thêm header APP-Code vào yêu cầu để được giảm 10%. Chỉ áp dụng cho AIhubmix.';

  @override
  String get providerDetailPageClaudePromptCachingTitle =>
      'Bộ nhớ đệm lời nhắc Claude';

  @override
  String get providerDetailPageClaudePromptCachingHelp =>
      'Thêm cache_control vào các yêu cầu Claude qua Anthropic hoặc OpenRouter.';

  @override
  String get providerDetailPageClaudePromptCachingTtlTitle => 'TTL bộ nhớ đệm';

  @override
  String get providerDetailPageClaudePromptCachingTtlHelp =>
      'Mặc định là 5 phút. 1 giờ có chi phí ghi cao hơn nhưng có thể giảm số lần tạo lại bộ nhớ đệm trong các cuộc trò chuyện dài.';

  @override
  String get providerDetailPageClaudePromptCachingTtl5m => '5 phút';

  @override
  String get providerDetailPageClaudePromptCachingTtl1h => '1 giờ';

  @override
  String get providerBalanceAutoRefresh => 'Tự động làm mới số dư';

  @override
  String get providerBalanceScopeProvider => 'Nhà cung cấp này';

  @override
  String get providerBalanceScopeGlobal => 'Mặc định toàn cục';

  @override
  String get providerBalanceInterval => 'Làm mới theo thời gian';

  @override
  String get providerBalanceFalPermissionHint =>
      'Truy vấn số dư cần khóa fal có quyền billing:usage:read. Để dùng khóa thanh toán riêng, hãy thêm header Authorization tại đây với giá trị Key, theo sau là một dấu cách và khóa.';

  @override
  String get providerBalanceRefreshAfterGeneration => 'Làm mới sau khi tạo';

  @override
  String get providerBalanceRefreshOnReply => 'Làm mới sau câu trả lời';

  @override
  String providerBalanceFollowDefault(String value) {
    return 'Mặc định · $value';
  }

  @override
  String get providerBalanceRefreshOff => 'Tắt';

  @override
  String get providerBalanceRefreshOn => 'Bật';

  @override
  String providerBalanceRefreshMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count phút',
      one: '1 phút',
    );
    return '$_temp0';
  }

  @override
  String get providerBalanceRefreshHour => '1 giờ';

  @override
  String get providerBalanceCustomInterval => 'Khoảng thời gian tùy chỉnh…';

  @override
  String get providerBalanceIntervalMinutes =>
      'Khoảng thời gian tính bằng phút';

  @override
  String get providerBalanceRefreshNow => 'Làm mới số dư ngay';

  @override
  String providerBalanceLastUpdated(String date, String time) {
    return 'Cập nhật lần cuối $date lúc $time';
  }

  @override
  String get providerDetailPageBalanceTitle => 'Số dư tài khoản';

  @override
  String get providerDetailPageBalanceInfo => 'Lấy số dư tài khoản';

  @override
  String get providerDetailPageBalanceApiPathLabel =>
      'Đường dẫn hoặc URL API số dư';

  @override
  String get providerDetailPageBalanceMethodLabel => 'Phương thức HTTP';

  @override
  String providerDetailPageBalanceRequestHint(String apiKeyPlaceholder) {
    return 'Các cài đặt này chỉ áp dụng cho truy vấn số dư. Dùng $apiKeyPlaceholder trong header hoặc body để chèn khóa API hiện tại. Xác thực mặc định là Bearer; giá trị header để trống sẽ xóa header đó.';
  }

  @override
  String get providerDetailPageBalanceBodyLabel => 'Body yêu cầu (tùy chọn)';

  @override
  String get providerDetailPageBalanceBodyHint =>
      'Chỉ gửi cùng POST. Để trống để không gửi body. Content-Type mặc định là application/json; thêm header để dùng định dạng khác.';

  @override
  String get providerDetailPageBalanceResultPathLabel => 'Giá trị số dư';

  @override
  String providerDetailPageBalanceResultPathHint(String example) {
    return 'Để quy đổi điểm, dùng $example.';
  }

  @override
  String get providerDetailPageBalanceQueryButton => 'Kiểm tra số dư';

  @override
  String get providerDetailPageBalanceQuerying => 'Đang kiểm tra...';

  @override
  String get providerDetailPageBalanceResetDefaultsButton =>
      'Khôi phục cài đặt số dư mặc định';

  @override
  String get providerDetailPageBalanceResetConfirmMessage =>
      'Thao tác này sẽ thay thế cài đặt yêu cầu số dư tùy chỉnh của nhà cung cấp, khôi phục trạng thái mặc định của công tắc số dư và đặt tự động làm mới theo cài đặt toàn cục.';

  @override
  String get providerDetailPageBalanceResetConfirmButton =>
      'Khôi phục mặc định';

  @override
  String providerDetailPageBalanceResult(String value) {
    return 'Số dư: $value';
  }

  @override
  String providerDetailPageBalanceError(String message) {
    return 'Truy vấn số dư thất bại: $message';
  }

  @override
  String get providerDetailPageVertexAiTitle => 'Vertex AI';

  @override
  String get providerDetailPageLocationLabel => 'Khu vực';

  @override
  String get providerDetailPageProjectIdLabel => 'ID dự án';

  @override
  String get providerDetailPageServiceAccountJsonLabel =>
      'JSON tài khoản dịch vụ (dán hoặc nhập)';

  @override
  String get providerDetailPageImportJsonButton => 'Nhập JSON';

  @override
  String get providerDetailPageImportJsonReadFailedMessage =>
      'Không thể đọc tệp';

  @override
  String get providerDetailPageTestButton => 'Kiểm tra';

  @override
  String get providerDetailPageSaveButton => 'Lưu';

  @override
  String get providerDetailPageProviderRemovedMessage => 'Đã xóa nhà cung cấp';

  @override
  String get providerDetailPageNoModelsTitle => 'Không có mô hình';

  @override
  String get providerDetailPageNoModelsSubtitle =>
      'Nhấn các nút bên dưới để thêm mô hình';

  @override
  String get providerDetailPageDeleteModelButton => 'Xóa';

  @override
  String get providerDetailPageConfirmDeleteTitle => 'Xác nhận xóa';

  @override
  String get providerDetailPageConfirmDeleteContent =>
      'Bạn có thể khôi phục bằng Hoàn tác. Xóa?';

  @override
  String get providerDetailPageModelDeletedSnackbar => 'Đã xóa mô hình';

  @override
  String get providerDetailPageUndoButton => 'Hoàn tác';

  @override
  String get providerDetailPageAddNewModelButton => 'Thêm mô hình';

  @override
  String get providerDetailPageFetchModelsButton => 'Lấy';

  @override
  String get providerDetailPageEnableProxyTitle => 'Bật proxy';

  @override
  String get providerDetailPageHostLabel => 'Máy chủ';

  @override
  String get providerDetailPagePortLabel => 'Cổng';

  @override
  String get providerDetailPageUsernameOptionalLabel =>
      'Tên người dùng (tùy chọn)';

  @override
  String get providerDetailPagePasswordOptionalLabel => 'Mật khẩu (tùy chọn)';

  @override
  String get providerDetailPageSavedSnackbar => 'Đã lưu';

  @override
  String get providerDetailPageEmbeddingsGroupTitle => 'Embeddings';

  @override
  String get providerDetailPageOtherModelsGroupTitle => 'Khác';

  @override
  String get providerDetailPageRemoveGroupTooltip => 'Xóa nhóm';

  @override
  String get providerDetailPageAddGroupTooltip => 'Thêm nhóm';

  @override
  String get providerDetailPageFilterHint => 'Nhập tên mô hình để lọc';

  @override
  String get providerDetailPageDeleteText => 'Xóa';

  @override
  String get providerDetailPageEditTooltip => 'Chỉnh sửa';

  @override
  String get providerDetailPageTestConnectionTitle => 'Kiểm tra kết nối';

  @override
  String get providerDetailPageSelectModelButton => 'Chọn mô hình';

  @override
  String get providerDetailPageChangeButton => 'Thay đổi';

  @override
  String get providerDetailPageUseStreamingLabel => 'Dùng phản hồi trực tuyến';

  @override
  String get providerDetailPageTestingMessage => 'Đang kiểm tra…';

  @override
  String get providerDetailPageTestSuccessMessage => 'Thành công';

  @override
  String get providersPageTitle => 'Nhà cung cấp';

  @override
  String get providersPageImportTooltip => 'Nhập';

  @override
  String get providersPageAddTooltip => 'Thêm';

  @override
  String get providersPageSearchHint => 'Tìm nhà cung cấp hoặc nhóm';

  @override
  String get providersPageProviderAddedSnackbar => 'Đã thêm nhà cung cấp';

  @override
  String get modelCatalogTitle => 'Danh mục mô hình';

  @override
  String modelCatalogSourceBundled(String date) {
    return 'Ảnh chụp đi kèm · $date';
  }

  @override
  String modelCatalogSourceRemote(String date) {
    return 'models.dev · cập nhật $date';
  }

  @override
  String get modelCatalogAutoUpdate => 'Tự động cập nhật mỗi 24 giờ';

  @override
  String get modelCatalogRefresh => 'Cập nhật ngay';

  @override
  String get modelCatalogUpdated => 'Đã cập nhật danh mục mô hình';

  @override
  String modelCatalogRefreshFailed(String error) {
    return 'Cập nhật thất bại: $error';
  }

  @override
  String modelCatalogProviderCount(int count) {
    return '$count nhà cung cấp';
  }

  @override
  String modelCatalogModelCount(int count) {
    return '$count mô hình';
  }

  @override
  String get providerGroupsGroupLabel => 'Nhóm';

  @override
  String get providerGroupsOther => 'Khác';

  @override
  String get providerGroupsOtherUngroupedOption => 'Khác (Chưa phân nhóm)';

  @override
  String get providerGroupsPickerTitle => 'Chọn nhóm';

  @override
  String get providerGroupsManageTitle => 'Quản lý nhóm';

  @override
  String get providerGroupsManageAction => 'Quản lý nhóm';

  @override
  String get providerGroupsCreateNewGroupAction => 'Nhóm mới…';

  @override
  String get providerGroupsCreateDialogTitle => 'Nhóm mới';

  @override
  String get providerGroupsNameHint => 'Tên nhóm';

  @override
  String get providerGroupsCreateDialogCancel => 'Hủy';

  @override
  String get providerGroupsCreateDialogOk => 'Tạo';

  @override
  String get providerGroupsCreateFailedToast => 'Không thể tạo nhóm';

  @override
  String get providerGroupsDeleteConfirmTitle => 'Xóa nhóm?';

  @override
  String get providerGroupsDeleteConfirmContent =>
      'Các nhà cung cấp trong nhóm này sẽ được chuyển sang “Khác”.';

  @override
  String get providerGroupsDeleteConfirmCancel => 'Hủy';

  @override
  String get providerGroupsDeleteConfirmOk => 'Xóa';

  @override
  String get providerGroupsDeletedToast => 'Đã xóa nhóm';

  @override
  String get providerGroupsEmptyState => 'Chưa có nhóm nào.';

  @override
  String get providerGroupsExpandToMoveToast => 'Vui lòng mở rộng nhóm trước.';

  @override
  String get providersPageSiliconFlowName => 'SiliconFlow';

  @override
  String get providersPageAliyunName => 'Aliyun';

  @override
  String get providersPageZhipuName => 'Zhipu AI';

  @override
  String get providersPageByteDanceName => 'ByteDance';

  @override
  String get providersPageEnabledStatus => 'BẬT';

  @override
  String get providersPageDisabledStatus => 'TẮT';

  @override
  String get providersPageModelsCountSuffix => ' mô hình';

  @override
  String get providersPageModelsCountSingleSuffix => ' mô hình';

  @override
  String get addProviderSheetTitle => 'Thêm nhà cung cấp';

  @override
  String get addProviderSheetEnabledLabel => 'Đã bật';

  @override
  String get addProviderSheetNameLabel => 'Tên';

  @override
  String get addProviderSheetApiPathLabel => 'Đường dẫn API';

  @override
  String get addProviderSheetVertexAiLocationLabel => 'Vị trí';

  @override
  String get addProviderSheetVertexAiProjectIdLabel => 'ID dự án';

  @override
  String get addProviderSheetVertexAiServiceAccountJsonLabel =>
      'JSON tài khoản dịch vụ (dán hoặc nhập)';

  @override
  String get addProviderSheetImportJsonButton => 'Nhập JSON';

  @override
  String get addProviderSheetCancelButton => 'Hủy';

  @override
  String get addProviderSheetAddButton => 'Thêm';

  @override
  String get importProviderSheetTitle => 'Nhập nhà cung cấp';

  @override
  String get importProviderSheetScanQrTooltip => 'Quét mã QR';

  @override
  String get importProviderSheetFromGalleryTooltip => 'Từ thư viện ảnh';

  @override
  String importProviderSheetImportSuccessMessage(int count) {
    return 'Đã nhập $count nhà cung cấp';
  }

  @override
  String importProviderSheetImportFailedMessage(String error) {
    return 'Nhập thất bại: $error';
  }

  @override
  String get importProviderSheetDescription =>
      'Dán chuỗi chia sẻ (hỗ trợ nhiều dòng) hoặc JSON ChatBox';

  @override
  String get importProviderSheetInputHint => 'ai-provider:v1:... hoặc JSON';

  @override
  String get importProviderSheetCancelButton => 'Hủy';

  @override
  String get importProviderSheetImportButton => 'Nhập';

  @override
  String get shareProviderSheetTitle => 'Chia sẻ nhà cung cấp';

  @override
  String get shareProviderSheetDescription =>
      'Sao chép hoặc chia sẻ qua mã QR.';

  @override
  String get shareProviderSheetCopiedMessage => 'Đã sao chép';

  @override
  String get shareProviderSheetCopyButton => 'Sao chép';

  @override
  String get shareProviderSheetShareButton => 'Chia sẻ';

  @override
  String get providerDetailPageApiBaseUrlLabel => 'URL cơ sở API';

  @override
  String get providerDetailPageModelsTitle => 'Mô hình';

  @override
  String get providerDetailPageReorderModels => 'Sắp xếp lại mô hình';

  @override
  String get providerModelsGetButton => 'Lấy';

  @override
  String get providerDetailPageCapsVision => 'Thị giác';

  @override
  String get providerDetailPageCapsImage => 'Hình ảnh';

  @override
  String get providerDetailPageCapsTool => 'Công cụ';

  @override
  String get providerDetailPageCapsReasoning => 'Suy luận';

  @override
  String get qrScanPageTitle => 'Quét mã QR';

  @override
  String get qrScanPageInstruction => 'Căn mã QR vào trong khung';

  @override
  String get searchServicesPageBackTooltip => 'Quay lại';

  @override
  String get searchServicesPageTitle => 'Dịch vụ tìm kiếm';

  @override
  String get searchServicesPageDone => 'Xong';

  @override
  String get searchServicesPageEdit => 'Chỉnh sửa';

  @override
  String get searchServicesPageAddProvider => 'Thêm nhà cung cấp';

  @override
  String get searchServicesPageSearchProviders => 'Nhà cung cấp tìm kiếm';

  @override
  String get searchServicesPageGeneralOptions => 'Tùy chọn chung';

  @override
  String get searchServicesPageAutoTestTitle =>
      'Tự động kiểm tra kết nối khi khởi động';

  @override
  String get searchServicesPageWebFetchSection => 'Đọc trang web';

  @override
  String get searchServicesPageWebFetchModeTitle => 'Đọc trang bằng';

  @override
  String get searchServicesPageWebFetchFollow => 'Theo dịch vụ tìm kiếm';

  @override
  String searchServicesPageWebFetchFollowValue(String name) {
    return 'Theo tìm kiếm · $name';
  }

  @override
  String searchServicesPageWebFetchFollowSubtitle(String name) {
    return 'Hiện tại là $name';
  }

  @override
  String get searchServicesPageWebFetchLocal => 'Cục bộ';

  @override
  String get searchServicesPageWebFetchLocalSubtitle =>
      'Miễn phí. Thiết bị này trực tiếp yêu cầu trang.';

  @override
  String get searchServicesPageWebFetchProviderSubtitle =>
      'Dùng khóa API và hạn mức của dịch vụ này';

  @override
  String get searchServicesPageWebFetchOff => 'Tắt';

  @override
  String get searchServicesPageWebFetchOffSubtitle =>
      'Chỉ tìm kiếm, không đọc trang';

  @override
  String get searchServicesPageWebFetchFooter =>
      'Khi bật tìm kiếm web, mô hình cũng có thể đọc toàn bộ trang. Khi dịch vụ tìm kiếm không thể đọc trang, tính năng đọc cục bộ sẽ được dùng, nhưng không xử lý được các trang cần JavaScript hoặc chặn bot.\n\nNếu bạn dùng trình đọc trang được cấu hình tại đây, hãy tắt @kelivo/fetch tích hợp trong Cài đặt → MCP để tránh trùng lặp công cụ. Trình đọc trang được cấu hình tại đây vẫn sẽ hoạt động.';

  @override
  String get searchServicesPageWebFetchSupported => 'Có thể đọc trang web';

  @override
  String get searchServicesPageMaxResults => 'Số kết quả tối đa';

  @override
  String get searchServicesPageTimeoutSeconds => 'Thời gian chờ (giây)';

  @override
  String get searchServicesPageAtLeastOneServiceRequired =>
      'Cần ít nhất một dịch vụ tìm kiếm';

  @override
  String get searchServicesPageTestingStatus => 'Đang kiểm tra…';

  @override
  String get searchServicesPageConnectedStatus => 'Đã kết nối';

  @override
  String get searchServicesPageFailedStatus => 'Thất bại';

  @override
  String get searchServicesPageNotTestedStatus => 'Chưa kiểm tra';

  @override
  String get searchServicesPageEditServiceTooltip => 'Chỉnh sửa dịch vụ';

  @override
  String get searchServicesPageTestConnectionTooltip => 'Kiểm tra kết nối';

  @override
  String get searchServicesPageDeleteServiceTooltip => 'Xóa dịch vụ';

  @override
  String get searchServicesPageConfiguredStatus => 'Đã cấu hình';

  @override
  String get miniMapTitle => 'Bản đồ thu nhỏ';

  @override
  String get miniMapTooltip => 'Bản đồ thu nhỏ';

  @override
  String get miniMapScrollToBottomTooltip => 'Cuộn xuống cuối';

  @override
  String get miniMapSearchHint => 'Tìm trong bản đồ thu nhỏ';

  @override
  String miniMapSearchMatchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kết quả trùng khớp',
    );
    return '$_temp0';
  }

  @override
  String get miniMapSearchNoResults => 'Không có tin nhắn phù hợp';

  @override
  String get miniMapSearchFailed => 'Không thể tìm kiếm tin nhắn';

  @override
  String get conversationFindHint => 'Tìm';

  @override
  String get conversationFindPrevious => 'Kết quả trước';

  @override
  String get conversationFindNext => 'Kết quả tiếp theo';

  @override
  String get conversationFindOptions => 'Tùy chọn tìm kiếm';

  @override
  String conversationFindMatchPosition(int current, int total) {
    return '$current/$total';
  }

  @override
  String get conversationFindCaseSensitive => 'Phân biệt chữ hoa chữ thường';

  @override
  String get conversationFindWholeWord => 'Toàn bộ từ';

  @override
  String get conversationFindWholeWordTooltip =>
      'Khớp toàn bộ từ với các hệ chữ có ranh giới từ (ví dụ: tiếng Anh). Truy vấn chứa ký tự Trung, Nhật hoặc Hàn vẫn dùng khớp chuỗi con.';

  @override
  String get conversationFindIncludeThinking => 'Bao gồm suy luận';

  @override
  String get conversationFindOpenTooltip => 'Tìm trong cuộc trò chuyện';

  @override
  String get searchServicesPageApiKeyRequiredStatus => 'Cần khóa API';

  @override
  String get searchServicesPageUrlRequiredStatus => 'Cần URL';

  @override
  String get searchServicesAddDialogTitle => 'Thêm dịch vụ tìm kiếm';

  @override
  String get searchServicesAddDialogServiceType => 'Loại dịch vụ';

  @override
  String get searchServicesAddDialogBingLocal => 'Cục bộ';

  @override
  String get searchServicesAddDialogCancel => 'Hủy';

  @override
  String get searchServicesAddDialogAdd => 'Thêm';

  @override
  String get searchServicesAddDialogApiKeyRequired =>
      'Bắt buộc phải có khóa API';

  @override
  String get searchServicesFieldCustomUrlOptional => 'URL tùy chỉnh (tùy chọn)';

  @override
  String get searchServicesDialogApiKey => 'Khóa API';

  @override
  String get searchServicesDialogApiKeyOptional => 'Khóa API (tùy chọn)';

  @override
  String get searchServicesDialogModel => 'Mô hình';

  @override
  String get searchServicesDialogSystemPrompt => 'Lời nhắc hệ thống';

  @override
  String get searchServicesAddDialogInstanceUrl => 'URL phiên bản';

  @override
  String get searchServicesAddDialogUrlRequired => 'Bắt buộc phải có URL';

  @override
  String get searchServicesAddDialogEnginesOptional =>
      'Công cụ tìm kiếm (tùy chọn)';

  @override
  String get searchServicesAddDialogLanguageOptional => 'Ngôn ngữ (tùy chọn)';

  @override
  String get searchServicesAddDialogUsernameOptional =>
      'Tên người dùng (tùy chọn)';

  @override
  String get searchServicesAddDialogPasswordOptional => 'Mật khẩu (tùy chọn)';

  @override
  String get searchServicesAddDialogRegionOptional =>
      'Khu vực (tùy chọn, mặc định: us-en)';

  @override
  String get searchServicesEditDialogEdit => 'Chỉnh sửa';

  @override
  String get searchServicesEditDialogCancel => 'Hủy';

  @override
  String get searchServicesEditDialogSave => 'Lưu';

  @override
  String get searchServicesEditDialogBingLocalNoConfig =>
      'Tìm kiếm Bing cục bộ không cần cấu hình.';

  @override
  String get searchServicesEditDialogApiKeyRequired =>
      'Bắt buộc phải có khóa API';

  @override
  String get searchServicesEditDialogInstanceUrl => 'URL phiên bản';

  @override
  String get searchServicesEditDialogUrlRequired => 'Bắt buộc phải có URL';

  @override
  String get searchServicesEditDialogEnginesOptional =>
      'Công cụ tìm kiếm (tùy chọn)';

  @override
  String get searchServicesEditDialogLanguageOptional => 'Ngôn ngữ (tùy chọn)';

  @override
  String get searchServicesEditDialogUsernameOptional =>
      'Tên người dùng (tùy chọn)';

  @override
  String get searchServicesEditDialogPasswordOptional => 'Mật khẩu (tùy chọn)';

  @override
  String get searchServicesEditDialogRegionOptional =>
      'Khu vực (tùy chọn, mặc định: us-en)';

  @override
  String get searchServicesFourGetUrlInvalid =>
      'Nhập URL cơ sở HTTP hoặc HTTPS.';

  @override
  String get searchServicesFourGetScraperOptional =>
      'Công cụ tìm kiếm thượng nguồn (tùy chọn)';

  @override
  String get searchServicesFourGetPassOptional => 'Cookie pass (tùy chọn)';

  @override
  String get searchServicesFourGetPassHelp =>
      'Nếu phiên bản yêu cầu CAPTCHA, hãy hoàn thành CAPTCHA rồi dán giá trị của cookie pass.';

  @override
  String get searchServiceEditorProviderTypeTitle => 'Nhà cung cấp tìm kiếm';

  @override
  String get searchServiceEditorConfigurationTitle => 'Cấu hình';

  @override
  String get searchServiceEditorChangeIcon => 'Đổi biểu tượng';

  @override
  String get searchServiceEditorIconFailed =>
      'Không thể dùng biểu tượng này. Hãy chọn hình ảnh hoặc biểu tượng khác.';

  @override
  String get searchServiceEditorNoConfiguration =>
      'Nhà cung cấp này không cần cấu hình thêm.';

  @override
  String get searchServiceEditorMultiKeyTitle => 'Xoay vòng nhiều khóa';

  @override
  String get searchServiceEditorMultiKeyNone => 'Chưa cấu hình';

  @override
  String get searchApiKeysPageDescription =>
      'Các khóa được xoay vòng theo thứ tự trong danh sách; khóa đầu tiên là khóa chính. Không truy vấn mức sử dụng để tránh bị nhà cung cấp giới hạn tốc độ.';

  @override
  String get searchApiKeysPagePrimaryBadge => 'Chính';

  @override
  String get searchApiKeysPageBatchHint =>
      'Dán một hoặc nhiều khóa — mỗi dòng một khóa hoặc phân tách bằng dấu phẩy';

  @override
  String searchApiKeysPageBatchResult(String added, String skipped) {
    return 'Đã thêm $added, bỏ qua $skipped khóa trùng lặp';
  }

  @override
  String get searchApiKeysPageAdd => 'Thêm';

  @override
  String get searchApiKeysPageEmpty => 'Chưa cấu hình khóa nào.';

  @override
  String searchServiceEditorMultiKeyCount(String count) {
    return '$count khóa';
  }

  @override
  String get searchServiceEditorUsageTitle => 'Mức sử dụng tài khoản';

  @override
  String get searchServiceEditorUsageNotQueried => 'Chưa truy vấn mức sử dụng.';

  @override
  String get searchServiceEditorUsageQuery => 'Kiểm tra mức sử dụng';

  @override
  String get searchServiceEditorUsageQuerying => 'Đang kiểm tra…';

  @override
  String searchServiceEditorUsageRemaining(String remaining) {
    return 'Còn $remaining tín dụng';
  }

  @override
  String searchServiceEditorUsageBalance(String balance) {
    return 'Số dư: $balance';
  }

  @override
  String searchServiceEditorUsageUsed(String used, String limit) {
    return 'Đã dùng $used/$limit tín dụng';
  }

  @override
  String searchServiceEditorUsageFailed(String message) {
    return 'Không thể truy vấn mức sử dụng: $message';
  }

  @override
  String get searchServiceEditorTestTitle => 'Tìm kiếm thử';

  @override
  String get searchServiceEditorTestQueryHint => 'Nhập truy vấn';

  @override
  String get searchServiceEditorTestRun => 'Chạy tìm kiếm thử';

  @override
  String get searchServiceEditorTestRunning => 'Đang tìm kiếm…';

  @override
  String get searchServiceEditorTestNoResults =>
      'Nhà cung cấp không trả về kết quả nào.';

  @override
  String searchServiceEditorTestFailed(String message) {
    return 'Tìm kiếm thất bại: $message';
  }

  @override
  String get searchServiceEditorTestModeSearch => 'Tìm kiếm';

  @override
  String get searchServiceEditorTestModeFetch => 'Đọc trang';

  @override
  String get searchServiceEditorTestUrlHint => 'Nhập URL';

  @override
  String get searchServiceEditorTestFetchRun => 'Chạy thử tải trang';

  @override
  String get searchServiceEditorTestFetchRunning => 'Đang đọc…';

  @override
  String searchServiceEditorTestFetchFailed(String message) {
    return 'Tải trang thất bại: $message';
  }

  @override
  String searchServiceEditorTestFetchStats(String characters, String seconds) {
    return '$characters ký tự · $seconds giây';
  }

  @override
  String get searchServiceEditorResultOpenTooltip => 'Mở kết quả';

  @override
  String get searchServiceEditorDeleteTooltip => 'Xóa dịch vụ tìm kiếm';

  @override
  String get searchServiceEditorDeleteTitle => 'Xóa dịch vụ tìm kiếm?';

  @override
  String searchServiceEditorDeleteMessage(String provider) {
    return 'Xóa $provider? Không thể hoàn tác thao tác này.';
  }

  @override
  String get searchServiceEditorDeleteConfirm => 'Xóa';

  @override
  String get searchServiceEditorDiscardTitle => 'Hủy bỏ thay đổi?';

  @override
  String get searchServiceEditorDiscardMessage =>
      'Các cài đặt dịch vụ tìm kiếm chưa lưu sẽ bị mất.';

  @override
  String get searchServiceEditorKeepEditing => 'Tiếp tục chỉnh sửa';

  @override
  String get searchServiceEditorDiscard => 'Hủy bỏ';

  @override
  String get searchSettingsSheetTitle => 'Cài đặt tìm kiếm';

  @override
  String get searchSettingsSheetBuiltinSearchTitle => 'Tìm kiếm tích hợp';

  @override
  String get searchSettingsSheetBuiltinSearchDescription =>
      'Bật tính năng tìm kiếm tích hợp của mô hình';

  @override
  String get searchSettingsSheetClaudeDynamicSearchTitle => 'Lọc động';

  @override
  String get searchSettingsSheetClaudeDynamicSearchDescription =>
      'Lọc kết quả để tiết kiệm token';

  @override
  String get searchSettingsSheetWebSearchTitle => 'Tìm kiếm web';

  @override
  String get searchSettingsSheetWebSearchDescription =>
      'Bật tìm kiếm web trong trò chuyện';

  @override
  String get searchSettingsSheetOpenSearchServicesTooltip =>
      'Mở dịch vụ tìm kiếm';

  @override
  String get searchSettingsSheetNoServicesMessage =>
      'Không có dịch vụ nào. Hãy thêm từ Dịch vụ tìm kiếm.';

  @override
  String get aboutPageEasterEggMessage =>
      'Cảm ơn bạn đã khám phá! \n (Chưa có trứng Phục sinh đâu)';

  @override
  String get aboutPageEasterEggButton => 'Tuyệt!';

  @override
  String get aboutPageKelivoSearchUnlocked =>
      'Một cánh cửa vô danh đã hé mở. Bạn có thể tìm thấy nó trong Cài đặt.';

  @override
  String get aboutPageKelivoSearchAlreadyUnlocked =>
      'Bạn đã từng đi qua cánh cửa này rồi.';

  @override
  String get aboutPageAppName => 'Kelivo';

  @override
  String get aboutPageAppDescription => 'Trợ lý AI mã nguồn mở';

  @override
  String get aboutPageNoQQGroup => 'Chưa có nhóm QQ';

  @override
  String get aboutPageVersion => 'Phiên bản';

  @override
  String aboutPageVersionDetail(String version, String buildNumber) {
    return '$version / $buildNumber';
  }

  @override
  String get aboutPageSystem => 'Hệ thống';

  @override
  String get aboutPageLoadingPlaceholder => '...';

  @override
  String get aboutPageUnknownPlaceholder => '-';

  @override
  String get aboutPagePlatformMacos => 'macOS';

  @override
  String get aboutPagePlatformWindows => 'Windows';

  @override
  String get aboutPagePlatformLinux => 'Linux';

  @override
  String get aboutPagePlatformAndroid => 'Android';

  @override
  String get aboutPagePlatformIos => 'iOS';

  @override
  String aboutPagePlatformOther(String os) {
    return 'Khác ($os)';
  }

  @override
  String get aboutPageWebsite => 'Trang web';

  @override
  String get aboutPageGithub => 'GitHub';

  @override
  String get aboutPageLicense => 'Giấy phép';

  @override
  String get aboutPageJoinQQGroup => 'Tham gia nhóm QQ của chúng tôi';

  @override
  String get aboutPageQQGroupOne => 'Nhóm Kelivo 1';

  @override
  String get aboutPageQQGroupTwo => 'Nhóm Kelivo 2';

  @override
  String get aboutPageQQGroupThree => 'Nhóm Kelivo 3';

  @override
  String get aboutPageJoinDiscord => 'Tham gia Discord của chúng tôi';

  @override
  String get displaySettingsPageShowUserAvatarTitle =>
      'Hiển thị ảnh đại diện người dùng';

  @override
  String get displaySettingsPageShowUserAvatarSubtitle =>
      'Hiển thị ảnh đại diện người dùng trong tin nhắn trò chuyện';

  @override
  String get displaySettingsPageShowUserNameTimestampTitle =>
      'Hiển thị tên người dùng và dấu thời gian';

  @override
  String get displaySettingsPageShowUserNameTimestampSubtitle =>
      'Hiển thị tên người dùng và dấu thời gian bên dưới trong tin nhắn trò chuyện';

  @override
  String get displaySettingsPageShowUserNameTitle => 'Hiển thị tên người dùng';

  @override
  String get displaySettingsPageShowUserTimestampTitle =>
      'Hiển thị dấu thời gian của người dùng';

  @override
  String get displaySettingsPageShowUserMessageActionsTitle =>
      'Hiển thị thao tác với tin nhắn người dùng';

  @override
  String get displaySettingsPageShowUserMessageActionsSubtitle =>
      'Hiển thị các nút sao chép, gửi lại và thêm bên dưới tin nhắn của bạn';

  @override
  String get displaySettingsPageShowModelNameTimestampTitle =>
      'Hiển thị tên mô hình và dấu thời gian';

  @override
  String get displaySettingsPageShowModelNameTimestampSubtitle =>
      'Hiển thị tên mô hình và dấu thời gian bên dưới trong tin nhắn trò chuyện';

  @override
  String get displaySettingsPageShowModelNameTitle => 'Hiển thị tên mô hình';

  @override
  String get displaySettingsPageShowModelTimestampTitle =>
      'Hiển thị dấu thời gian của mô hình';

  @override
  String get displaySettingsPageShowProviderInChatMessageTitle =>
      'Hiển thị nhà cung cấp sau tên mô hình';

  @override
  String get displaySettingsPageShowProviderInChatMessageSubtitle =>
      'Hiển thị tên nhà cung cấp sau ID mô hình trong tin nhắn trò chuyện (ví dụ: mô hình | nhà cung cấp)';

  @override
  String get displaySettingsPageChatModelIconTitle =>
      'Biểu tượng mô hình trò chuyện';

  @override
  String get displaySettingsPageChatModelIconSubtitle =>
      'Hiển thị biểu tượng mô hình trong tin nhắn trò chuyện';

  @override
  String get displaySettingsPageShowTokenStatsTitle =>
      'Hiển thị thống kê token và ngữ cảnh';

  @override
  String get displaySettingsPageShowTotalTokensTitle =>
      'Hiển thị tổng cả lượt khi có nhiều yêu cầu';

  @override
  String get displaySettingsPageShowTotalTokensSubtitle =>
      'Cộng tất cả các yêu cầu khi dùng công cụ. Tắt để chỉ hiển thị yêu cầu cuối cùng.';

  @override
  String get displaySettingsPageShowTokenStatsSubtitle =>
      'Hiển thị mức sử dụng token và số lượng tin nhắn';

  @override
  String get displaySettingsPageShowThinkingCardsTitle =>
      'Hiển thị thẻ suy luận';

  @override
  String get displaySettingsPageShowThinkingCardsSubtitle =>
      'Khi tắt, các thẻ quá trình suy luận sẽ bị ẩn trong trò chuyện.';

  @override
  String get displaySettingsPageShowToolCardsTitle => 'Hiển thị thẻ công cụ';

  @override
  String get displaySettingsPageShowToolCardsSubtitle =>
      'Khi tắt, các thẻ sử dụng công cụ sẽ bị ẩn trong trò chuyện.';

  @override
  String get displaySettingsShowReasoningLevelBadge =>
      'Hiển thị mức suy luận trên nút';

  @override
  String get displaySettingsShowReasoningLevelBadgeSubtitle =>
      'Hiển thị mức hiện tại bên cạnh biểu tượng suy luận trên thanh nhập';

  @override
  String get displaySettingsPageAutoCollapseThinkingTitle =>
      'Tự động thu gọn suy luận';

  @override
  String get displaySettingsPageAutoCollapseThinkingSubtitle =>
      'Thu gọn phần suy luận sau khi hoàn tất';

  @override
  String get displaySettingsPageCollapseThinkingStepsTitle =>
      'Thu gọn các bước suy luận';

  @override
  String get displaySettingsPageCollapseThinkingStepsSubtitle =>
      'Chỉ hiển thị các bước mới nhất cho đến khi mở rộng';

  @override
  String get displaySettingsPageShowToolResultSummaryTitle =>
      'Hiển thị tóm tắt kết quả công cụ';

  @override
  String get displaySettingsPageInsertSuggestionOnlyTitle =>
      'Chèn gợi ý mà không gửi';

  @override
  String get displaySettingsPageShowToolResultSummarySubtitle =>
      'Hiển thị văn bản tóm tắt bên dưới các bước công cụ';

  @override
  String get displaySettingsPageHideToolResultImagesTitle =>
      'Ẩn hình ảnh trong kết quả công cụ';

  @override
  String get displaySettingsPageRegenerateDeleteTrailingMessagesTitle =>
      'Xóa các tin nhắn bên dưới khi tạo lại';

  @override
  String get displaySettingsPageShowRegenerateConfirmDialogTitle =>
      'Xác nhận trước khi tạo lại';

  @override
  String get displaySettingsPageForkKeepMessageVersionsTitle =>
      'Giữ các phiên bản tin nhắn khi tạo nhánh';

  @override
  String get displaySettingsPageEditAssistantKeepThinkingToolCardsTitle =>
      'Giữ thẻ suy luận và công cụ khi chỉnh sửa trợ lý';

  @override
  String get displaySettingsPageEditAssistantKeepThinkingToolCardsSubtitle =>
      'Khi tắt, phiên bản đã chỉnh sửa chỉ giữ văn bản của trợ lý. Khi chuyển lại, các thẻ suy luận và công cụ trước đó vẫn hiển thị.';

  @override
  String chainOfThoughtExpandSteps(Object count) {
    return 'Hiển thị thêm $count bước';
  }

  @override
  String get chainOfThoughtCollapse => 'Thu gọn';

  @override
  String get displaySettingsPageShowChatListDateTitle =>
      'Hiển thị ngày trong danh sách trò chuyện';

  @override
  String get displaySettingsPageShowChatListDateSubtitle =>
      'Hiển thị nhãn nhóm ngày trong danh sách cuộc trò chuyện';

  @override
  String get displaySettingsPageEnableImageCropperTitle => 'Bật cắt ảnh';

  @override
  String get displaySettingsPageEnableImageCropperSubtitle =>
      'Cắt ảnh sau khi chọn từ thư viện hoặc máy ảnh';

  @override
  String get displaySettingsPageKeepSidebarOpenOnAssistantTapTitle =>
      'Giữ thanh bên mở sau khi chọn trợ lý';

  @override
  String get displaySettingsPageKeepSidebarOpenOnTopicTapTitle =>
      'Giữ thanh bên mở khi chọn chủ đề';

  @override
  String get displaySettingsPageKeepAssistantListExpandedOnSidebarCloseTitle =>
      'Không thu gọn danh sách trợ lý khi đóng thanh bên';

  @override
  String get displaySettingsPageShowUpdatesSubtitle =>
      'Hiển thị thông báo cập nhật ứng dụng';

  @override
  String get displaySettingsPageKeepScreenOnDuringGenerationTitle =>
      'Giữ màn hình bật khi đang tạo';

  @override
  String get displaySettingsPageKeepScreenOnDuringGenerationSubtitle =>
      'Ngăn màn hình khóa làm gián đoạn quá trình tạo. Tăng mức tiêu thụ pin.';

  @override
  String get displaySettingsPageMessageNavButtonsTitle =>
      'Nút điều hướng tin nhắn';

  @override
  String get displaySettingsPageMessageNavButtonsSubtitle =>
      'Chọn thời điểm hiển thị các nút chuyển nhanh';

  @override
  String get displaySettingsPageMessageNavButtonsModeAlways => 'Luôn hiển thị';

  @override
  String get displaySettingsPageMessageNavButtonsModeScroll =>
      'Hiển thị khi cuộn';

  @override
  String get displaySettingsPageMessageNavButtonsModeHover =>
      'Hiển thị khi di chuột qua';

  @override
  String get displaySettingsPageMessageNavButtonsModeScrollAndHover =>
      'Hiển thị khi cuộn hoặc di chuột qua';

  @override
  String get displaySettingsPageMessageNavButtonsModeNever =>
      'Không bao giờ hiển thị';

  @override
  String get displaySettingsPageUseNewAssistantAvatarUxTitle =>
      'Hiển thị ảnh đại diện trợ lý trên thanh tiêu đề trò chuyện';

  @override
  String get displaySettingsPageHapticsOnSidebarTitle =>
      'Phản hồi xúc giác trên thanh bên';

  @override
  String get displaySettingsPageHapticsOnSidebarSubtitle =>
      'Bật phản hồi xúc giác khi mở/đóng thanh bên';

  @override
  String get displaySettingsPageHapticsGlobalTitle =>
      'Phản hồi xúc giác toàn cục';

  @override
  String get displaySettingsPageHapticsIosSwitchTitle =>
      'Phản hồi xúc giác trên công tắc';

  @override
  String get displaySettingsPageHapticsOnListItemTapTitle =>
      'Phản hồi xúc giác trên mục danh sách';

  @override
  String get displaySettingsPageHapticsOnCardTapTitle =>
      'Phản hồi xúc giác trên thẻ';

  @override
  String get displaySettingsPageHapticsOnGenerateTitle =>
      'Phản hồi xúc giác khi tạo';

  @override
  String get displaySettingsPageHapticsOnGenerateSubtitle =>
      'Bật phản hồi xúc giác trong quá trình tạo';

  @override
  String get displaySettingsPageNewChatAfterDeleteTitle =>
      'Tạo cuộc trò chuyện mới sau khi xóa chủ đề';

  @override
  String get displaySettingsPageNewChatOnAssistantSwitchTitle =>
      'Tạo cuộc trò chuyện mới khi chuyển trợ lý';

  @override
  String get displaySettingsPageNewChatOnLaunchTitle =>
      'Tạo cuộc trò chuyện mới khi khởi động';

  @override
  String get displaySettingsPageEnterToSendTitle => 'Nhấn Enter để gửi';

  @override
  String get displaySettingsPageLongPasteAsFileTitle =>
      'Dán văn bản dài dưới dạng tệp';

  @override
  String get displaySettingsPageLongPasteAsFileThresholdTitle =>
      'Ngưỡng chuyển đổi';

  @override
  String get displaySettingsPageLongPasteAsFileThresholdUnit => 'ký tự';

  @override
  String get textAttachmentReadLimitTitle =>
      'Giới hạn đọc tệp đính kèm văn bản (MiB)';

  @override
  String get textAttachmentReadLimitHint =>
      'Nhập một số nguyên dương. Với tệp lớn hơn, chỉ phần đầu được gửi.';

  @override
  String get displaySettingsPageSendShortcutTitle => 'Phím tắt gửi';

  @override
  String get displaySettingsPageSendShortcutEnter => 'Enter';

  @override
  String get displaySettingsPageSendShortcutCtrlEnter => 'Ctrl/Cmd + Enter';

  @override
  String get displaySettingsPageAutoSwitchTopicsTitle =>
      'Tự động chuyển sang Chủ đề';

  @override
  String get displaySettingsPageNewChatOnLaunchSubtitle =>
      'Tự động tạo cuộc trò chuyện mới khi khởi động';

  @override
  String get displaySettingsPageChatFontSizeTitle => 'Cỡ chữ trò chuyện';

  @override
  String get displaySettingsPageCodeFontSizeTitle => 'Cỡ chữ mã';

  @override
  String get displaySettingsPageCodeFontSizeFollow => 'Theo cỡ chữ trò chuyện';

  @override
  String get displaySettingsPageAutoScrollEnableTitle =>
      'Tự động theo dõi cuối trang';

  @override
  String get displaySettingsPageAutoScrollDisabledLabel => 'Tắt';

  @override
  String get displaySettingsPageChatFontSampleText =>
      'Đây là văn bản trò chuyện mẫu';

  @override
  String get displaySettingsPageChatBackgroundMaskTitle =>
      'Độ mờ của lớp phủ nền trò chuyện';

  @override
  String get displaySettingsPageChatInputBackgroundOpacityTitle =>
      'Độ mờ của nền hộp nhập';

  @override
  String get displaySettingsPageThemeSettingsTitle => 'Cài đặt chủ đề';

  @override
  String get displaySettingsPageThemeColorTitle => 'Màu chủ đề';

  @override
  String get linuxHideTitleBarTitle => 'Ẩn thanh tiêu đề hệ thống';

  @override
  String get macosDockIconFollowsAppearance =>
      'Đồng bộ biểu tượng Dock với giao diện hệ thống';

  @override
  String get macosDockIconFollowsAppearanceDescription =>
      'Khi Kelivo đang chạy, biểu tượng Dock sẽ chuyển giữa sáng và tối theo macOS.';

  @override
  String get desktopShowWindowPinButton => 'Hiển thị nút ghim cửa sổ';

  @override
  String get linuxHideTitleBarDescription =>
      'Các nút cửa sổ cũng sẽ bị ẩn. Hãy dùng trình quản lý cửa sổ để di chuyển, đổi kích thước và đóng cửa sổ.';

  @override
  String get linuxHideTitleBarError =>
      'Không thể thay đổi thanh tiêu đề. Vui lòng thử lại.';

  @override
  String get displaySettingsPageTrayTitle => 'Khay hệ thống';

  @override
  String get displaySettingsPageTrayShowTrayTitle =>
      'Hiển thị biểu tượng khay hệ thống';

  @override
  String get displaySettingsPageTrayMinimizeOnCloseTitle =>
      'Thu nhỏ xuống khay hệ thống khi đóng';

  @override
  String get desktopFontFamilySystemDefault => 'Mặc định hệ thống';

  @override
  String get desktopFontFamilyMonospaceDefault => 'Phông đơn cách';

  @override
  String get displaySettingsPageAppFontTitle => 'Phông chữ ứng dụng';

  @override
  String get displaySettingsPageCodeFontTitle => 'Phông chữ mã';

  @override
  String get displaySettingsPageTerminalFontTitle =>
      'Phông chữ thiết bị đầu cuối';

  @override
  String get fontPickerChooseLocalFile => 'Chọn tệp cục bộ';

  @override
  String get fontPickerImportFailed =>
      'Không thể áp dụng phông chữ này. Hãy chọn tệp TTF hoặc OTF hợp lệ.';

  @override
  String get displaySettingsPageFontLocalFileLabel => 'Tệp cục bộ';

  @override
  String get displaySettingsPageFontResetLabel => 'Đặt lại cài đặt phông chữ';

  @override
  String get displaySettingsPageOtherSettingsTitle => 'Cài đặt khác';

  @override
  String get themeSettingsPageDynamicColorSection => 'Màu động';

  @override
  String get themeSettingsPageUseDynamicColorTitle => 'Màu động của hệ thống';

  @override
  String get themeSettingsPageUseDynamicColorSubtitle =>
      'Đồng bộ với bảng màu hệ thống (Android 12+)';

  @override
  String get themeSettingsPageUsePureBackgroundTitle => 'Nền đơn sắc';

  @override
  String get themeSettingsPageUsePureBackgroundSubtitle =>
      'Bong bóng và màu nhấn theo chủ đề.';

  @override
  String get themeAdvancedSettingsPageTitle => 'Chủ đề nâng cao';

  @override
  String get themeAdvancedSettingsPageUseLayeredSurfacesTitle =>
      'Bề mặt phân lớp (thử nghiệm)';

  @override
  String get themeAdvancedSettingsPageUseLayeredSurfacesSubtitle =>
      'Trang tối hơn, thẻ sáng hơn; cả hai đều giữ tông màu chủ đề. Tắt để khôi phục giao diện trước đó.';

  @override
  String get themeAdvancedSettingsPageUseLayeredSheetTilesTitle =>
      'Ô phân lớp trong bảng';

  @override
  String get themeAdvancedSettingsPageUseLayeredSheetTilesSubtitle =>
      'Theo mặc định, các ô có màu giống nền bảng.';

  @override
  String get themeSettingsPageColorPalettesSection => 'Bảng màu';

  @override
  String get themeSettingsPageCustomPaletteName => 'Tùy chỉnh';

  @override
  String get themeSettingsPageCustomColorReset => 'Đặt lại';

  @override
  String get themeSettingsPageCustomThemesSection => 'Chủ đề tùy chỉnh';

  @override
  String get customThemeNewTheme => 'Chủ đề mới';

  @override
  String get customThemeEditTheme => 'Chỉnh sửa chủ đề';

  @override
  String get customThemeImportTheme => 'Nhập chủ đề';

  @override
  String get customThemeNameLabel => 'Tên chủ đề';

  @override
  String get customThemePrimaryColor => 'Màu chính';

  @override
  String get customThemeSecondaryColor => 'Màu phụ';

  @override
  String get customThemeTertiaryColor => 'Màu thứ ba';

  @override
  String get customThemeColorAuto => 'Tự động';

  @override
  String get customThemeSave => 'Lưu';

  @override
  String get customThemeCancel => 'Hủy';

  @override
  String get customThemeDelete => 'Xóa';

  @override
  String get customThemeDeleteConfirm => 'Xóa chủ đề này?';

  @override
  String get customThemeCopied => 'Đã sao chép JSON chủ đề vào bộ nhớ tạm';

  @override
  String get customThemeCopyAction => 'Sao chép';

  @override
  String get customThemeImportHint => 'Dán JSON chủ đề vào đây';

  @override
  String get customThemeImportInvalid => 'JSON chủ đề không hợp lệ';

  @override
  String get customThemeHexLabel => 'Hex';

  @override
  String get ttsServicesPageBackButton => 'Quay lại';

  @override
  String get ttsServicesPageTitle => 'Dịch vụ giọng nói';

  @override
  String get ttsServicesSectionTitle => 'Chuyển văn bản thành giọng nói';

  @override
  String get ttsServicesPageSettingsTooltip => 'Cài đặt TTS';

  @override
  String get ttsServicesPageAddTooltip => 'Thêm';

  @override
  String get asrServicesSectionTitle => 'Nhận dạng giọng nói';

  @override
  String get asrServicesSectionDescription =>
      'Chuyển giọng nói thành văn bản bằng dịch vụ trên thiết bị, hệ thống hoặc đám mây.';

  @override
  String get asrServicesAddTooltip => 'Thêm dịch vụ nhận dạng giọng nói';

  @override
  String get asrServicesEmptyTitle => 'Chưa có dịch vụ nhận dạng giọng nói';

  @override
  String get asrServicesEmptySubtitle =>
      'Thêm một dịch vụ để hiển thị micrô trong hộp nhập trò chuyện.';

  @override
  String get asrServicesOnDeviceGroup => 'Trên thiết bị';

  @override
  String get asrServicesCloudGroup => 'Đám mây';

  @override
  String get asrServicesSystemTitle => 'Hệ thống';

  @override
  String get asrServicesSystemSubtitle =>
      'Sử dụng bộ nhận dạng tích hợp của thiết bị';

  @override
  String get asrServicesLocalTitle => 'Mô hình ngoại tuyến';

  @override
  String get asrServicesLocalSubtitle =>
      'Chạy ngoại tuyến trên thiết bị này sau khi tải xuống';

  @override
  String get asrServicesOpenAiTitle => 'OpenAI Realtime';

  @override
  String get asrServicesOpenAiSubtitle => 'Chép lời trực tuyến với độ trễ thấp';

  @override
  String get asrServicesDeepSeekSubtitle =>
      'Chép lời bản ghi và tự động nhận dạng ngôn ngữ';

  @override
  String get asrServicesGroqSubtitle => 'Chép lời theo đoạn bằng Whisper';

  @override
  String get asrServicesMistralSubtitle => 'Chép lời theo đoạn bằng Voxtral';

  @override
  String get asrServicesElevenLabsSubtitle => 'Chép lời theo đoạn bằng Scribe';

  @override
  String get asrServicesDashScopeTitle => 'DashScope';

  @override
  String get asrServicesDashScopeSubtitle =>
      'Chép lời thời gian thực bằng Qwen';

  @override
  String get asrServicesVolcengineTitle => 'Volcengine';

  @override
  String get asrServicesVolcengineSubtitle => 'Chép lời trực tuyến bằng Doubao';

  @override
  String get asrServicesMimoTitle => 'MiMo';

  @override
  String get asrServicesMimoSubtitle => 'Chép lời đám mây theo đoạn';

  @override
  String get asrServicesStepTitle => 'Step';

  @override
  String get asrServicesStepSubtitle => 'Chép lời theo đoạn bằng Step Audio';

  @override
  String get asrServicesAddTitle => 'Thêm nhận dạng giọng nói';

  @override
  String get asrServicesEditTitle => 'Chỉnh sửa nhận dạng giọng nói';

  @override
  String get asrServicesSelectedLabel => 'Đã chọn';

  @override
  String get asrServicesUnavailableLabel => 'Không khả dụng';

  @override
  String get asrServicesEditAction => 'Chỉnh sửa';

  @override
  String get asrServicesDeleteAction => 'Xóa';

  @override
  String get asrServicesCancelAction => 'Hủy';

  @override
  String get asrServicesAddAction => 'Thêm';

  @override
  String get asrServicesSaveAction => 'Lưu';

  @override
  String get asrServicesNameLabel => 'Tên';

  @override
  String get asrServicesApiKeyLabel => 'API Key';

  @override
  String get asrServicesEndpointLabel => 'Điểm cuối';

  @override
  String get asrServicesRecognitionModeLabel => 'Chế độ nhận dạng';

  @override
  String get asrServicesRealtimeMode => 'Thời gian thực';

  @override
  String get asrServicesRecordedMode => 'Âm thanh đã ghi';

  @override
  String get asrServicesQwenAudioSubtitle =>
      'Chép lời âm thanh thời gian thực hoặc đã ghi';

  @override
  String get asrServicesQwenTokenPlanHint =>
      'Với Token Plan, hãy chọn Âm thanh đã ghi, nhập token-plan làm ID không gian làm việc và chọn khu vực cho khóa của bạn.';

  @override
  String get asrServicesWorkspaceIdHint => 'ví dụ: token-plan';

  @override
  String get asrServicesEndpointOverrideLabel =>
      'Điểm cuối tùy chỉnh (tùy chọn)';

  @override
  String get asrServicesWorkspaceIdInvalid =>
      'Nhập ID không gian làm việc, không phải URL.';

  @override
  String get asrServicesWebSocketEndpointInvalid =>
      'Nhập điểm cuối ws:// hoặc wss:// đầy đủ, không chứa thông tin xác thực hoặc phân đoạn.';

  @override
  String get asrServicesHttpEndpointInvalid =>
      'Nhập điểm cuối http:// hoặc https:// đầy đủ, không chứa thông tin xác thực hoặc phân đoạn.';

  @override
  String get asrServicesModelLabel => 'Mô hình';

  @override
  String get asrServicesResourceIdLabel => 'ID tài nguyên';

  @override
  String get asrServicesLanguageLabel => 'Ngôn ngữ';

  @override
  String get asrServicesAutomaticLabel => 'Tự động';

  @override
  String get asrServicesApiKeyRequired =>
      'Nhập API key để sử dụng dịch vụ này.';

  @override
  String get asrServicesChooseModelTitle => 'Mô hình';

  @override
  String get asrServicesModelDownloadAction => 'Tải xuống';

  @override
  String get asrServicesModelUseAction => 'Sử dụng mô hình';

  @override
  String get asrServicesModelDeleteAction => 'Xóa bản tải xuống';

  @override
  String get asrServicesModelDownloadedLabel => 'Đã tải xuống';

  @override
  String get asrServicesModelDownloadingLabel => 'Đang tải xuống…';

  @override
  String get asrServicesModelNotDownloadedLabel => 'Chưa tải xuống';

  @override
  String asrServicesDownloadFailed(String error) {
    return 'Tải mô hình xuống thất bại: $error';
  }

  @override
  String get asrServicesSystemChecking => 'Đang kiểm tra…';

  @override
  String get asrServicesSystemAvailable => 'Khả dụng';

  @override
  String get asrServicesSystemCheckFailed =>
      'Nhận dạng giọng nói hệ thống không khả dụng trên thiết bị này.';

  @override
  String get asrServicesMicrophonePermissionDenied =>
      'Chưa được cấp quyền sử dụng micrô.';

  @override
  String get asrServicesNoSpeechDetected => 'Không phát hiện giọng nói.';

  @override
  String asrServicesRecognitionFailed(String error) {
    return 'Nhận dạng giọng nói thất bại: $error';
  }

  @override
  String get ttsServicesPageAddNotImplemented =>
      'Chức năng thêm dịch vụ TTS chưa được triển khai';

  @override
  String get ttsServicesPageSystemTtsTitle => 'TTS hệ thống';

  @override
  String get ttsServicesPageSystemTtsAvailableSubtitle =>
      'Sử dụng TTS tích hợp của hệ thống';

  @override
  String ttsServicesPageSystemTtsUnavailableSubtitle(String error) {
    return 'Không khả dụng: $error';
  }

  @override
  String get ttsServicesPageSystemTtsUnavailableNotInitialized =>
      'chưa khởi tạo';

  @override
  String get ttsServicesPageTestSpeechText =>
      'Xin chào, đây là bài kiểm tra giọng nói.';

  @override
  String get ttsServicesPageConfigureTooltip => 'Cấu hình';

  @override
  String get ttsServicesPageTestVoiceTooltip => 'Thử giọng nói';

  @override
  String get ttsServicesPageStopTooltip => 'Dừng';

  @override
  String get ttsServicesPageDeleteTooltip => 'Xóa';

  @override
  String get ttsServicesPageSystemTtsSettingsTitle => 'Cài đặt TTS hệ thống';

  @override
  String get ttsServicesPageEngineLabel => 'Công cụ';

  @override
  String get ttsServicesPageAutoLabel => 'Tự động';

  @override
  String get ttsServicesPageLanguageLabel => 'Ngôn ngữ';

  @override
  String get ttsServicesPageSpeechRateLabel => 'Tốc độ đọc';

  @override
  String get ttsServicesPagePitchLabel => 'Cao độ';

  @override
  String get ttsServicesPageSettingsSavedMessage => 'Đã lưu cài đặt.';

  @override
  String get ttsServicesPageDoneButton => 'Xong';

  @override
  String get ttsServicesPageNetworkSectionTitle => 'TTS qua mạng';

  @override
  String get ttsServicesPageNoNetworkServices => 'Không có dịch vụ TTS.';

  @override
  String get ttsServicesDialogAddTitle => 'Thêm dịch vụ TTS';

  @override
  String get ttsServicesDialogEditTitle => 'Chỉnh sửa dịch vụ TTS';

  @override
  String get ttsServicesDialogProviderType => 'Nhà cung cấp';

  @override
  String get ttsServicesDialogCancelButton => 'Hủy';

  @override
  String get ttsServicesDialogAddButton => 'Thêm';

  @override
  String get ttsServicesDialogSaveButton => 'Lưu';

  @override
  String get ttsServicesFieldNameLabel => 'Tên';

  @override
  String get ttsServicesFieldApiKeyLabel => 'API Key';

  @override
  String get ttsServicesFieldBaseUrlLabel => 'URL cơ sở API';

  @override
  String get ttsServicesFieldModelLabel => 'Mô hình';

  @override
  String get ttsServicesFieldVoiceLabel => 'Giọng nói';

  @override
  String ttsServicesDeepSeekVoice(String voiceId) {
    String _temp0 = intl.Intl.selectLogic(voiceId, {
      'stella': 'Stella (nữ)',
      'tide': 'Tide (nam)',
      'other': '$voiceId',
    });
    return '$_temp0';
  }

  @override
  String get ttsServicesVolcengineApiKeyLabel => 'API Key cho Doubao Speech';

  @override
  String get ttsServicesVolcengineApiKeyHint => 'Chỉ X-Api-Key';

  @override
  String ttsServicesVolcengineVoice(String voice) {
    String _temp0 = intl.Intl.selectLogic(voice, {
      'tuanzi': 'Tuanzi',
      'xiaotian': 'Xiaotian',
      'yunzhou': 'Yunzhou',
      'marcus': 'Marcus',
      'vivi': 'Vivi',
      'xiaohe': 'Xiaohe',
      'other': 'Tùy chỉnh',
    });
    return '$_temp0';
  }

  @override
  String get ttsServicesBaseUrlInvalid =>
      'Nhập URL cơ sở HTTP hoặc HTTPS không chứa thông tin xác thực hoặc phân đoạn.';

  @override
  String get ttsServicesVoiceIdInvalid =>
      'Nhập ID giọng nói hợp lệ cho mô hình đã chọn.';

  @override
  String get ttsServicesFieldVoiceIdLabel => 'ID giọng nói';

  @override
  String get ttsServicesFieldEmotionLabel => 'Cảm xúc';

  @override
  String get ttsServicesFieldSpeedLabel => 'Tốc độ';

  @override
  String get ttsServicesFieldLanguageTypeLabel => 'Loại ngôn ngữ';

  @override
  String get ttsServicesFieldLanguageLabel => 'Ngôn ngữ';

  @override
  String get ttsServicesFieldWorkspaceIdLabel => 'ID không gian làm việc';

  @override
  String get ttsServicesFieldRegionLabel => 'Khu vực';

  @override
  String get ttsServicesFieldFormatLabel => 'Định dạng âm thanh';

  @override
  String get ttsServicesFieldOutputFormatLabel => 'Định dạng đầu ra';

  @override
  String get ttsServicesFieldSampleRateLabel => 'Tần số lấy mẫu';

  @override
  String get ttsServicesFieldVolumeLabel => 'Âm lượng';

  @override
  String get ttsServicesFieldPitchLabel => 'Cao độ';

  @override
  String get ttsServicesFieldLanguageBoostLabel => 'Tăng cường ngôn ngữ';

  @override
  String get ttsServicesFieldBitrateLabel => 'Tốc độ bit';

  @override
  String get ttsServicesFieldChannelLabel => 'Kênh';

  @override
  String get ttsServicesFieldSubtitlesLabel => 'Tạo phụ đề';

  @override
  String get ttsServicesFieldPronunciationDictionaryLabel =>
      'Từ điển phát âm (mỗi dòng một mục)';

  @override
  String get ttsServicesFieldInstructionLabel => 'Mô tả phong cách / giọng nói';

  @override
  String get ttsServicesFieldStreamingLabel => 'Phát trực tuyến';

  @override
  String get ttsServicesFieldOptimizeTextPreviewLabel =>
      'Tối ưu văn bản xem trước';

  @override
  String get ttsServicesFieldReferenceAudioLabel =>
      'Âm thanh tham chiếu (URI dữ liệu WAV/MP3)';

  @override
  String get ttsServicesFieldChooseReferenceAudioButton =>
      'Chọn âm thanh tham chiếu';

  @override
  String get ttsServicesFieldTemperatureLabel => 'Độ ngẫu nhiên';

  @override
  String get ttsServicesFieldTopPLabel => 'Top P';

  @override
  String get ttsServicesFieldLatencyLabel => 'Độ trễ';

  @override
  String get ttsServicesEmotionAutoLabel => 'Tự động khớp';

  @override
  String get ttsServicesValidationApiKeyRequired => 'API Key là bắt buộc';

  @override
  String get ttsServicesValidationReferenceIdRequired =>
      'ID giọng nói/tham chiếu là bắt buộc';

  @override
  String get ttsServicesValidationInstructionRequired =>
      'Mô tả giọng nói là bắt buộc';

  @override
  String ttsServicesValidationSampleRate(String format, String rates) {
    return '$format yêu cầu $rates Hz.';
  }

  @override
  String get ttsServicesViewDetailsButton => 'Xem chi tiết';

  @override
  String get ttsServicesDialogErrorTitle => 'Chi tiết lỗi';

  @override
  String get ttsServicesCloseButton => 'Đóng';

  @override
  String get ttsSettingsPageTitle => 'Cài đặt TTS';

  @override
  String get ttsSettingsPlaybackSection => 'Phát lại';

  @override
  String get ttsSettingsAutoPlayTitle => 'Tự động phát câu trả lời của trợ lý';

  @override
  String get ttsSettingsAutoPlayDescription =>
      'Tự động bắt đầu TTS sau khi câu trả lời của trợ lý hoàn tất.';

  @override
  String get ttsSettingsCacheReplayTitle => 'Tái sử dụng âm thanh khi phát lại';

  @override
  String get ttsSettingsCacheReplayDescription =>
      'Phát lại âm thanh mạng đã tạo mà không cần yêu cầu dịch vụ TTS lần nữa.';

  @override
  String get ttsSettingsTextSelectionSection => 'Lựa chọn văn bản';

  @override
  String get ttsSettingsTextSelectionFallbackDescription =>
      'Nếu không tìm thấy văn bản phù hợp, toàn bộ câu trả lời sẽ được phát.';

  @override
  String get ttsSettingsTextSelectionFullTextTitle => 'Toàn văn';

  @override
  String get ttsSettingsTextSelectionFullTextDescription =>
      'Phát toàn bộ câu trả lời của trợ lý.';

  @override
  String get ttsSettingsTextSelectionQuotedOnlyTitle =>
      'Chỉ văn bản trong dấu ngoặc kép';

  @override
  String get ttsSettingsTextSelectionQuotedOnlyDescription =>
      'Phát văn bản trong “”, ‘’, \"\", \'\', 「」 hoặc 『』.';

  @override
  String get ttsSettingsTextSelectionOutsideParenthesesTitle =>
      'Văn bản ngoài dấu ngoặc đơn';

  @override
  String get ttsSettingsTextSelectionOutsideParenthesesDescription =>
      'Bỏ qua văn bản trong () và （）.';

  @override
  String get ttsSettingsTextSelectionItalicOnlyTitle =>
      'Chỉ văn bản in nghiêng';

  @override
  String get ttsSettingsTextSelectionItalicOnlyDescription =>
      'Phát văn bản in nghiêng Markdown hoặc HTML.';

  @override
  String get ttsSettingsTextSelectionNonItalicTitle =>
      'Chỉ văn bản không in nghiêng';

  @override
  String get ttsSettingsTextSelectionNonItalicDescription =>
      'Bỏ qua văn bản in nghiêng Markdown hoặc HTML.';

  @override
  String get ttsFloatingPlayerLabel => 'Trình phát TTS';

  @override
  String get ttsFloatingPauseTooltip => 'Tạm dừng';

  @override
  String get ttsFloatingResumeTooltip => 'Tiếp tục phát';

  @override
  String get ttsFloatingReplayTooltip => 'Phát lại';

  @override
  String get ttsFloatingRewind15Tooltip => 'Lùi 15 giây';

  @override
  String get ttsFloatingForward15Tooltip => 'Tới 15 giây';

  @override
  String get ttsFloatingSpeedTooltip => 'Tốc độ phát';

  @override
  String get ttsFloatingCloseTooltip => 'Đóng trình phát';

  @override
  String get ttsFloatingExpandTooltip => 'Mở rộng điều khiển phát';

  @override
  String get ttsFloatingCollapseTooltip => 'Thu gọn điều khiển phát';

  @override
  String get ttsFloatingSaveTooltip => 'Lưu âm thanh';

  @override
  String get ttsSaveDialogTitle => 'Lưu âm thanh TTS';

  @override
  String get ttsSaveSuccess => 'Đã lưu âm thanh thành công.';

  @override
  String get ttsSaveNothing => 'Không có âm thanh để lưu.';

  @override
  String ttsSaveFailed(String message) {
    return 'Không thể lưu âm thanh: $message';
  }

  @override
  String imageViewerPageShareFailedOpenFile(String message) {
    return 'Không thể chia sẻ, đã thử mở tệp: $message';
  }

  @override
  String imageViewerPageShareFailed(String error) {
    return 'Chia sẻ thất bại: $error';
  }

  @override
  String get imageViewerPageShareButton => 'Chia sẻ hình ảnh';

  @override
  String get imageViewerPageCloseButton => 'Đóng bản xem trước';

  @override
  String get imageViewerPageSaveButton => 'Lưu hình ảnh';

  @override
  String get imageViewerPageCopyButton => 'Sao chép hình ảnh';

  @override
  String get imageViewerPagePreviousButton => 'Hình ảnh trước';

  @override
  String get imageViewerPageNextButton => 'Hình ảnh tiếp theo';

  @override
  String imageViewerPageCounter(int index, int total) {
    return '$index/$total';
  }

  @override
  String imageViewerPageImageLabel(int index, int total) {
    return 'Hình ảnh $index/$total';
  }

  @override
  String get imageViewerPageImageLoadFailed => 'Không thể tải hình ảnh';

  @override
  String get imageViewerPageSaveSuccess => 'Đã lưu vào thư viện';

  @override
  String imageViewerPageSaveFailed(String error) {
    return 'Lưu thất bại: $error';
  }

  @override
  String get settingsShare => 'Kelivo - Trợ lý AI mã nguồn mở';

  @override
  String get searchProviderBingLocalDescription =>
      'Dùng web scraping để lấy kết quả Bing. Không cần khóa API; có thể không ổn định.';

  @override
  String get searchProviderDuckDuckGoDescription =>
      'Tìm kiếm DuckDuckGo tập trung vào quyền riêng tư qua DDGS. Không cần khóa API; hỗ trợ chọn khu vực.';

  @override
  String get searchProviderBraveDescription =>
      'Công cụ tìm kiếm độc lập của Brave. Tập trung vào quyền riêng tư, không theo dõi hoặc lập hồ sơ người dùng.';

  @override
  String get searchProviderExaDescription =>
      'Tìm kiếm bằng mạng nơ-ron với khả năng hiểu ngữ nghĩa. Phù hợp để nghiên cứu và tìm nội dung cụ thể.';

  @override
  String get searchProviderExaMcpDescription =>
      'Tìm kiếm Exa qua MCP. Khóa API là tùy chọn khi sử dụng miễn phí trong giới hạn.';

  @override
  String get searchProviderLinkUpDescription =>
      'API tìm kiếm với câu trả lời có nguồn. Cung cấp cả kết quả và bản tóm tắt do AI tạo.';

  @override
  String get searchProviderMetasoDescription =>
      'Tìm kiếm tiếng Trung của Metaso. Tối ưu cho nội dung tiếng Trung với khả năng AI.';

  @override
  String get searchProviderSearXNGDescription =>
      'Công cụ siêu tìm kiếm tôn trọng quyền riêng tư. Yêu cầu phiên bản tự triển khai; không theo dõi.';

  @override
  String get searchProviderFourGetDescription =>
      'Tìm kiếm web qua phiên bản 4get công khai hoặc tự triển khai đã bật API.';

  @override
  String get searchProviderTavilyDescription =>
      'API tìm kiếm AI tối ưu cho LLMs. Cung cấp kết quả chất lượng cao và phù hợp.';

  @override
  String get searchProviderZhipuDescription =>
      'Tìm kiếm AI tiếng Trung của Zhipu AI. Được tối ưu hóa cho nội dung và truy vấn tiếng Trung.';

  @override
  String get searchProviderOllamaDescription =>
      'API tìm kiếm web của Ollama. Bổ sung thông tin mới nhất cho các mô hình.';

  @override
  String get searchProviderDeepSeekDescription =>
      'API tìm kiếm web và truy xuất trang chính thức của DeepSeek. Sử dụng khóa API DeepSeek.';

  @override
  String get searchProviderJinaDescription =>
      'Nền tảng tìm kiếm AI với embeddings, rerankers, trình đọc web, deepsearch và các mô hình ngôn ngữ nhỏ. Hỗ trợ đa ngôn ngữ và đa phương thức.';

  @override
  String get searchServiceNameBingLocal => 'Bing (Cục bộ)';

  @override
  String get searchServiceNameDuckDuckGo => 'DuckDuckGo';

  @override
  String get searchServiceNameTavily => 'Tavily';

  @override
  String get searchServiceNameExa => 'Exa';

  @override
  String get searchServiceNameExaMcp => 'Exa MCP';

  @override
  String get searchServiceNameZhipu => 'Zhipu AI';

  @override
  String get searchServiceNameSearXNG => 'SearXNG';

  @override
  String get searchServiceNameFourGet => '4get';

  @override
  String get searchServiceNameLinkUp => 'LinkUp';

  @override
  String get searchServiceNameBrave => 'Brave Search';

  @override
  String get searchServiceNameMetaso => 'Metaso';

  @override
  String get searchServiceNameOllama => 'Ollama';

  @override
  String get searchServiceNameDeepSeek => 'DeepSeek';

  @override
  String get searchServiceNameJina => 'Jina';

  @override
  String get searchServiceNamePerplexity => 'Perplexity';

  @override
  String get searchProviderPerplexityDescription =>
      'Perplexity Search API. Kết quả web được xếp hạng với bộ lọc theo khu vực và tên miền.';

  @override
  String get searchServiceNameBocha => 'Bocha';

  @override
  String get searchProviderBochaDescription =>
      'API tìm kiếm web của Bocha. Kết quả web chính xác với bản tóm tắt tùy chọn.';

  @override
  String get searchServiceNameDoubao => 'Doubao';

  @override
  String get searchProviderDoubaoDescription =>
      'API tìm kiếm web Doubao của Volcano Engine.';

  @override
  String get searchServiceNameSerper => 'Serper';

  @override
  String get searchProviderSerperDescription =>
      'Serper Google Search API. Kết quả web nhanh với bộ lọc tùy chọn theo quốc gia, ngôn ngữ, thời gian và trang.';

  @override
  String get searchServiceNameQuerit => 'Querit';

  @override
  String get searchProviderQueritDescription =>
      'Querit Search API dành cho ứng dụng LLM. Trả về kết quả web theo thời gian thực với bộ lọc theo trang web, thời gian, quốc gia và ngôn ngữ.';

  @override
  String get searchServiceNameGrok => 'Grok';

  @override
  String get searchProviderGrokDescription =>
      'Tìm kiếm Grok qua xAI Responses API. Sử dụng các công cụ tìm kiếm web và X, đồng thời trả về các nguồn có trích dẫn.';

  @override
  String get searchServiceNameStepFun => 'StepFun';

  @override
  String get searchProviderStepFunDescription =>
      'Tìm kiếm web StepFun qua POST /v1/search.';

  @override
  String get searchServiceNameFirecrawl => 'Firecrawl';

  @override
  String get searchProviderFirecrawlDescription =>
      'Firecrawl Search API v2. Khóa API là tùy chọn. Không hỗ trợ Scrape tại đây.';

  @override
  String get searchServiceNameTinyFish => 'TinyFish';

  @override
  String get searchProviderTinyFishDescription =>
      'TinyFish Search API với bộ lọc theo khu vực/ngôn ngữ. Yêu cầu khóa API. Không hỗ trợ Fetch/Scrape tại đây.';

  @override
  String get searchServiceNameAnySearch => 'AnySearch';

  @override
  String get searchProviderAnySearchDescription =>
      'Tìm kiếm hợp nhất cho tác nhân AI, tự động định tuyến giữa web và các nguồn dữ liệu chuyên biệt. Khóa API là tùy chọn.';

  @override
  String get searchServiceNameKagi => 'Kagi';

  @override
  String get searchProviderKagiDescription =>
      'Kagi Search API. Trả về kết quả tìm kiếm web cao cấp từ Kagi.';

  @override
  String get searchServiceNameKimi => 'Kimi';

  @override
  String get searchProviderKimiDescription =>
      'Kimi Search API. Pro trả về các đoạn nội dung web liên quan; Basic trả về tiêu đề, liên kết và đoạn trích.';

  @override
  String get searchServiceNameParallel => 'Parallel';

  @override
  String get searchProviderParallelDescription =>
      'Parallel Search API. Trả về các đoạn trích web được tối ưu hóa cho LLM với các chế độ turbo, fast, basic và advanced.';

  @override
  String get searchServicesDialogSearchMode => 'Chế độ tìm kiếm';

  @override
  String get searchServiceNameYou => 'You.com';

  @override
  String get searchProviderYouDescription =>
      'You.com Search API. Trả về kết quả web và tin tức với highlights hoặc snippets.';

  @override
  String get searchServiceNameKeenable => 'Keenable';

  @override
  String get searchProviderKeenableDescription =>
      'Keenable Search. Khóa API là tùy chọn; nếu không có, các yêu cầu sẽ sử dụng điểm cuối công khai.';

  @override
  String get searchServicesDialogContentMode => 'Chế độ nội dung';

  @override
  String get searchServicesDialogHighlights => 'Highlights';

  @override
  String get searchServicesDialogSnippets => 'Snippets';

  @override
  String get searchServicesDialogWebSearch => 'Tìm kiếm web';

  @override
  String get searchServicesDialogLlmContext => 'Ngữ cảnh LLM';

  @override
  String get searchServicesDialogMaximumTokens => 'Số token tối đa';

  @override
  String get searchServicesDialogMaximumTokensInvalid =>
      'Số token tối đa phải nằm trong khoảng từ 1024 đến 32768.';

  @override
  String get searchServiceNameKelivo => 'Kelivo';

  @override
  String get searchServicesDialogCountryOptional =>
      'Quốc gia/khu vực (tùy chọn)';

  @override
  String get searchServicesDialogLanguageOptional => 'Ngôn ngữ (tùy chọn)';

  @override
  String get searchServicesDialogTimeFilterOptional =>
      'Bộ lọc thời gian (tùy chọn)';

  @override
  String get searchServicesDialogPageOptional => 'Trang (tùy chọn)';

  @override
  String get searchServicesDialogPageInvalid =>
      'Trang phải là một số nguyên dương.';

  @override
  String get searchServicesDialogSitesIncludeOptional =>
      'Bao gồm các trang web (tùy chọn)';

  @override
  String get searchServicesDialogSitesExcludeOptional =>
      'Loại trừ các trang web (tùy chọn)';

  @override
  String get searchServicesDialogTimeRangeOptional =>
      'Khoảng thời gian (tùy chọn)';

  @override
  String get searchServicesDialogCountriesOptional => 'Các quốc gia (tùy chọn)';

  @override
  String get searchServicesDialogLanguagesOptional => 'Các ngôn ngữ (tùy chọn)';

  @override
  String get searchServicesDialogSitesHint => 'example.com, docs.example.com';

  @override
  String get searchServicesDialogTimeRangeHint => 'd7';

  @override
  String get searchServicesDialogCountriesHint => 'united states, japan';

  @override
  String get searchServicesDialogLanguagesHint => 'english, japanese';

  @override
  String get generationInterrupted => 'Quá trình tạo bị gián đoạn';

  @override
  String get titleForLocale => 'Cuộc trò chuyện mới';

  @override
  String get temporaryChatTitle => 'Cuộc trò chuyện tạm thời';

  @override
  String get temporaryChatEmptyMessage =>
      'Các cuộc trò chuyện tạm thời không xuất hiện trong lịch sử và sẽ bị xóa hoàn toàn sau khi bạn thoát.';

  @override
  String get temporaryChatToggleTooltip => 'Bật/tắt cuộc trò chuyện tạm thời';

  @override
  String get quickPhraseBackTooltip => 'Quay lại';

  @override
  String get quickPhraseGlobalTitle => 'Cụm từ nhanh';

  @override
  String get quickPhraseAssistantTitle => 'Cụm từ nhanh của trợ lý';

  @override
  String get quickPhraseAddTooltip => 'Thêm cụm từ nhanh';

  @override
  String get quickPhraseEmptyMessage => 'Chưa có cụm từ nhanh nào';

  @override
  String get quickPhraseAddTitle => 'Thêm cụm từ nhanh';

  @override
  String get quickPhraseEditTitle => 'Chỉnh sửa cụm từ nhanh';

  @override
  String get quickPhraseTitleLabel => 'Tiêu đề';

  @override
  String get quickPhraseContentLabel => 'Nội dung';

  @override
  String get quickPhraseCancelButton => 'Hủy';

  @override
  String get quickPhraseSaveButton => 'Lưu';

  @override
  String get instructionInjectionTitle => 'Chèn chỉ dẫn';

  @override
  String get instructionInjectionBackTooltip => 'Quay lại';

  @override
  String get instructionInjectionAddTooltip => 'Thêm chỉ dẫn';

  @override
  String get instructionInjectionImportTooltip => 'Nhập từ tệp';

  @override
  String get instructionInjectionEmptyMessage => 'Chưa có thẻ chèn chỉ dẫn nào';

  @override
  String get instructionInjectionDefaultTitle => 'Chế độ học tập';

  @override
  String get instructionInjectionAddTitle => 'Thêm chỉ dẫn chèn';

  @override
  String get instructionInjectionEditTitle => 'Chỉnh sửa chỉ dẫn chèn';

  @override
  String get instructionInjectionNameLabel => 'Tên';

  @override
  String get instructionInjectionPromptLabel => 'Prompt';

  @override
  String get instructionInjectionUngroupedGroup => 'Chưa phân nhóm';

  @override
  String get instructionInjectionGroupLabel => 'Nhóm';

  @override
  String get instructionInjectionGroupHint => 'Tùy chọn';

  @override
  String instructionInjectionImportSuccess(int count) {
    return 'Đã nhập $count chỉ dẫn';
  }

  @override
  String get instructionInjectionSheetSubtitle =>
      'Chọn một prompt để áp dụng trước khi trò chuyện';

  @override
  String get mcpJsonEditButtonTooltip => 'Chỉnh sửa JSON';

  @override
  String get mcpJsonEditTitle => 'Chỉnh sửa JSON';

  @override
  String get mcpJsonEditParseFailed => 'Không thể phân tích cú pháp JSON';

  @override
  String get mcpJsonEditSavedApplied => 'Đã lưu và áp dụng';

  @override
  String get mcpTimeoutSettingsTooltip => 'Đặt thời gian chờ gọi công cụ';

  @override
  String get mcpTimeoutDialogTitle => 'Thời gian chờ gọi công cụ';

  @override
  String get mcpTimeoutSecondsLabel => 'Thời gian chờ gọi công cụ (giây)';

  @override
  String get mcpTimeoutInvalid => 'Nhập một số giây dương';

  @override
  String get quickPhraseEditButton => 'Chỉnh sửa';

  @override
  String get quickPhraseDeleteButton => 'Xóa';

  @override
  String get quickPhraseMenuTitle => 'Cụm từ nhanh';

  @override
  String get chatInputBarQuickPhraseTooltip => 'Cụm từ nhanh';

  @override
  String get assistantEditQuickPhraseDescription =>
      'Quản lý các cụm từ nhanh cho trợ lý này. Nhấp vào nút bên dưới để thêm cụm từ.';

  @override
  String get assistantEditManageQuickPhraseButton => 'Quản lý cụm từ nhanh';

  @override
  String get assistantEditPageMemoryTab => 'Bộ nhớ';

  @override
  String get assistantEditLocalToolTimeInfoTitle => 'Thông tin thời gian';

  @override
  String get assistantEditLocalToolTimeInfoSubtitle =>
      'Đọc ngày, thứ, giờ, múi giờ, độ lệch UTC và dấu thời gian của thiết bị.';

  @override
  String get assistantEditLocalToolClipboardTitle => 'Bảng nhớ tạm';

  @override
  String get assistantEditLocalToolClipboardSubtitle =>
      'Đọc hoặc ghi văn bản thuần từ bảng nhớ tạm của thiết bị khi được yêu cầu rõ ràng.';

  @override
  String get assistantEditLocalToolTextToSpeechTitle =>
      'Chuyển văn bản thành giọng nói';

  @override
  String get assistantEditLocalToolTextToSpeechSubtitle =>
      'Cho phép trợ lý đọc văn bản thành tiếng bằng tính năng phát TTS đã cấu hình.';

  @override
  String get assistantEditLocalToolAskUserTitle => 'Hỏi người dùng';

  @override
  String get assistantEditLocalToolAskUserSubtitle =>
      'Cho phép trợ lý đặt câu hỏi ngắn và tiếp tục sau khi bạn trả lời.';

  @override
  String get assistantEditLocalToolCalculateTitle => 'Máy tính';

  @override
  String get assistantEditLocalToolCalculateSubtitle =>
      'Tính giá trị biểu thức toán học, hỗ trợ + - * / power sqrt sin cos, v.v.';

  @override
  String get assistantEditLocalToolScreenTimeTitle =>
      'Thời gian sử dụng màn hình';

  @override
  String get assistantEditLocalToolScreenTimeSubtitle =>
      'Truy vấn thời gian sử dụng ứng dụng trên thiết bị này, yêu cầu quyền truy cập dữ liệu sử dụng.';

  @override
  String get chatMessageWidgetScreenTimeTotal =>
      'Tổng thời gian sử dụng màn hình';

  @override
  String get chatMessageWidgetScreenTimePermissionRequired =>
      'Chưa cấp quyền truy cập dữ liệu sử dụng. Vui lòng bật quyền này trong cài đặt hệ thống rồi thử lại.';

  @override
  String get assistantEditLocalToolCalendarQueryTitle => 'Truy vấn lịch';

  @override
  String get assistantEditLocalToolCalendarQuerySubtitle =>
      'Đọc các sự kiện lịch trên thiết bị này, yêu cầu quyền truy cập lịch.';

  @override
  String get assistantEditLocalToolCalendarCreateTitle => 'Tạo sự kiện';

  @override
  String get assistantEditLocalToolCalendarCreateSubtitle =>
      'Tạo sự kiện lịch trên thiết bị này sau khi bạn xác nhận, yêu cầu quyền truy cập lịch.';

  @override
  String get assistantEditLocalToolLocationTitle => 'Vị trí hiện tại';

  @override
  String get assistantEditLocalToolLocationSubtitle =>
      'Đọc vị trí một lần từ thiết bị này, yêu cầu quyền truy cập vị trí.';

  @override
  String get assistantEditLocalToolWeatherTitle => 'Thời tiết';

  @override
  String get assistantEditLocalToolWeatherSubtitle =>
      'Nhận thông tin Apple Weather cho vị trí hiện tại hoặc vị trí được chỉ định. Kết quả hiển thị thông tin ghi nguồn WeatherKit.';

  @override
  String get assistantEditLocalToolHealthTitle => 'Tóm tắt sức khỏe';

  @override
  String get assistantEditLocalToolHealthSubtitle =>
      'Đọc bản tóm tắt hoạt động bảo vệ quyền riêng tư từ Apple Health, yêu cầu quyền truy cập Sức khỏe.';

  @override
  String assistantEditLocalToolHealthSelectedCount(int selected, int total) {
    return 'Đã chọn $selected/$total';
  }

  @override
  String get healthDataSettingsTitle => 'Dữ liệu sức khỏe';

  @override
  String get healthDataSettingsDescription =>
      'Các tín hiệu HealthKit mà trợ lý hiện tại có thể sử dụng trong cuộc trò chuyện hằng ngày. Các công tắc kiểm soát những gì Kelivo có thể thử đọc; iOS vẫn quản lý quyền truy cập Sức khỏe thực tế.';

  @override
  String healthDataSettingsBadge(int selected, int total) {
    return '$selected/$total bật';
  }

  @override
  String get healthDataSettingsIosReadTitle => 'Đọc dữ liệu Sức khỏe trên iOS';

  @override
  String get healthDataSettingsIosReadSubtitle =>
      'Thiết bị khả dụng, phạm vi đọc do iOS quản lý';

  @override
  String get healthDataSettingsOpenSystemSettings => 'Mở cài đặt hệ thống';

  @override
  String get healthDataSettingsEnableAll => 'Bật tất cả';

  @override
  String get healthDataSettingsDisableAll => 'Tắt tất cả';

  @override
  String get healthDataSettingsCategoryActivity => 'Hoạt động';

  @override
  String get healthDataSettingsCategoryRest => 'Nghỉ ngơi';

  @override
  String get healthDataSettingsCategoryHeart => 'Tim';

  @override
  String get healthDataSettingsCategoryBody => 'Cơ thể';

  @override
  String get healthDataSettingsTypeStepsTitle => 'Số bước';

  @override
  String get healthDataSettingsTypeStepsSubtitle => 'Tóm tắt số bước đi bộ';

  @override
  String get healthDataSettingsTypeDaylightTitle => 'Ánh sáng mặt trời';

  @override
  String get healthDataSettingsTypeDaylightSubtitle =>
      'Thời gian tiếp xúc ánh sáng ban ngày ngoài trời';

  @override
  String get healthDataSettingsTypeActiveEnergyTitle => 'Năng lượng';

  @override
  String get healthDataSettingsTypeActiveEnergySubtitle =>
      'Năng lượng tiêu hao khi hoạt động';

  @override
  String get healthDataSettingsTypeExerciseMinutesTitle => 'Tập luyện';

  @override
  String get healthDataSettingsTypeExerciseMinutesSubtitle =>
      'Số phút tập luyện Apple';

  @override
  String get healthDataSettingsTypeStandTimeTitle => 'Đứng';

  @override
  String get healthDataSettingsTypeStandTimeSubtitle => 'Thời gian đứng';

  @override
  String get healthDataSettingsTypeDistanceTitle => 'Quãng đường';

  @override
  String get healthDataSettingsTypeDistanceSubtitle =>
      'Quãng đường đi bộ và chạy';

  @override
  String get healthDataSettingsTypeWorkoutsTitle => 'Buổi tập luyện';

  @override
  String get healthDataSettingsTypeWorkoutsSubtitle =>
      'Bản ghi tập luyện: loại, thời lượng, quãng đường và năng lượng';

  @override
  String get healthDataSettingsTypeSleepTitle => 'Giấc ngủ';

  @override
  String get healthDataSettingsTypeSleepSubtitle =>
      '24 giờ qua: thời gian ngủ, thời gian nằm trên giường, thời gian thức và các giai đoạn ngủ';

  @override
  String get healthDataSettingsTypeMindfulnessTitle => 'Nghỉ ngơi';

  @override
  String get healthDataSettingsTypeMindfulnessSubtitle =>
      'Các khoảng thời gian chánh niệm hoặc nghỉ ngơi';

  @override
  String get healthDataSettingsTypeHeartRateTitle => 'Nhịp tim';

  @override
  String get healthDataSettingsTypeHeartRateSubtitle => 'Mẫu nhịp tim mới nhất';

  @override
  String get healthDataSettingsTypeRestingHeartRateTitle => 'Nhịp tim lúc nghỉ';

  @override
  String get healthDataSettingsTypeRestingHeartRateSubtitle =>
      'Mẫu nhịp tim lúc nghỉ';

  @override
  String get healthDataSettingsTypeBloodOxygenTitle => 'Oxy trong máu';

  @override
  String get healthDataSettingsTypeBloodOxygenSubtitle =>
      'Độ bão hòa oxy trong máu';

  @override
  String get healthDataSettingsTypeDietaryEnergyTitle =>
      'Năng lượng từ thực phẩm';

  @override
  String get healthDataSettingsTypeDietaryEnergySubtitle =>
      'Bản ghi calo từ thức ăn';

  @override
  String get healthDataSettingsTypeWaterTitle => 'Nước';

  @override
  String get healthDataSettingsTypeWaterSubtitle => 'Bản ghi lượng nước uống';

  @override
  String get healthDataSettingsTypeWeightTitle => 'Cân nặng';

  @override
  String get healthDataSettingsTypeWeightSubtitle => 'Mẫu cân nặng';

  @override
  String get healthDataSettingsTypeBmiTitle => 'BMI';

  @override
  String get healthDataSettingsTypeBmiSubtitle => 'Chỉ số khối cơ thể';

  @override
  String get healthDataSettingsTypeBloodGlucoseTitle => 'Glucose trong máu';

  @override
  String get healthDataSettingsTypeBloodGlucoseSubtitle =>
      'Mẫu glucose trong máu';

  @override
  String get assistantEditLocalToolRemindersQueryTitle => 'Truy vấn lời nhắc';

  @override
  String get assistantEditLocalToolRemindersQuerySubtitle =>
      'Đọc lời nhắc trên thiết bị này, yêu cầu quyền truy cập đầy đủ vào lời nhắc.';

  @override
  String get assistantEditLocalToolRemindersCreateTitle => 'Tạo lời nhắc';

  @override
  String get assistantEditLocalToolRemindersCreateSubtitle =>
      'Tạo lời nhắc trên thiết bị này sau khi bạn xác nhận, yêu cầu quyền truy cập đầy đủ vào lời nhắc.';

  @override
  String get assistantEditLocalToolRemindersCompleteTitle =>
      'Hoàn thành lời nhắc';

  @override
  String get assistantEditLocalToolRemindersCompleteSubtitle =>
      'Đánh dấu lời nhắc là đã hoàn thành sau khi bạn xác nhận, yêu cầu quyền truy cập đầy đủ vào lời nhắc.';

  @override
  String get assistantEditMemorySwitchDescription =>
      'Cho phép trợ lý tạo và sử dụng bộ nhớ giữa các cuộc trò chuyện.';

  @override
  String get assistantEditRecentChatsSwitchTitle =>
      'Tham chiếu cuộc trò chuyện gần đây';

  @override
  String get assistantEditRecentChatsSwitchDescription =>
      'Bao gồm tiêu đề các cuộc trò chuyện gần đây để hỗ trợ ngữ cảnh.';

  @override
  String get assistantEditAddMemoryButton => 'Thêm bộ nhớ';

  @override
  String get assistantEditMemoryEmpty => 'Chưa có bộ nhớ nào';

  @override
  String get assistantEditMemoryDialogTitle => 'Bộ nhớ';

  @override
  String get assistantEditMemoryDialogHint => 'Nhập nội dung bộ nhớ';

  @override
  String get assistantEditAddQuickPhraseButton => 'Thêm cụm từ nhanh';

  @override
  String get multiKeyPageDeleteSnackbarDeletedOne => 'Đã xóa 1 khóa';

  @override
  String get multiKeyPageUndo => 'Hoàn tác';

  @override
  String get multiKeyPageUndoRestored => 'Đã khôi phục';

  @override
  String get multiKeyPageDeleteErrorsTooltip => 'Xóa các khóa lỗi';

  @override
  String get multiKeyPageDeleteErrorsConfirmTitle => 'Xóa tất cả khóa bị lỗi?';

  @override
  String get multiKeyPageDeleteErrorsConfirmContent =>
      'Thao tác này sẽ xóa tất cả các khóa được đánh dấu là lỗi.';

  @override
  String multiKeyPageDeletedErrorsSnackbar(int n) {
    return 'Đã xóa $n khóa lỗi';
  }

  @override
  String get providerDetailPageProviderTypeTitle => 'Loại nhà cung cấp';

  @override
  String get displaySettingsPageChatItemDisplayTitle =>
      'Hiển thị mục trò chuyện';

  @override
  String get displaySettingsPageRenderingSettingsTitle => 'Cài đặt kết xuất';

  @override
  String get displaySettingsPageBehaviorStartupTitle => 'Hành vi và khởi động';

  @override
  String get displaySettingsPageHapticsSettingsTitle => 'Phản hồi xúc giác';

  @override
  String get assistantSettingsNoPromptPlaceholder => 'Chưa có prompt';

  @override
  String get providersPageMultiSelectTooltip => 'Chọn nhiều mục';

  @override
  String get providersPageDeleteSelectedConfirmContent =>
      'Xóa các nhà cung cấp đã chọn? Không thể hoàn tác hành động này.';

  @override
  String get providersPageDeleteSelectedSnackbar =>
      'Đã xóa các nhà cung cấp đã chọn';

  @override
  String providersPageExportSelectedTitle(int count) {
    return 'Xuất $count nhà cung cấp';
  }

  @override
  String get providersPageExportCopyButton => 'Sao chép';

  @override
  String get providersPageExportShareButton => 'Chia sẻ';

  @override
  String get providersPageExportCopiedSnackbar => 'Đã sao chép mã xuất';

  @override
  String get providersPageDeleteAction => 'Xóa';

  @override
  String get providersPageExportAction => 'Xuất';

  @override
  String get assistantEditPresetTitle => 'Cuộc trò chuyện đặt trước';

  @override
  String get assistantEditPresetAddUser =>
      'Thêm tin nhắn đặt trước của người dùng';

  @override
  String get assistantEditPresetAddAssistant =>
      'Thêm tin nhắn đặt trước của trợ lý';

  @override
  String get assistantEditPresetInputHintUser =>
      'Nhập tin nhắn của người dùng…';

  @override
  String get assistantEditPresetInputHintAssistant =>
      'Nhập tin nhắn của trợ lý…';

  @override
  String get assistantEditPresetEmpty => 'Chưa có tin nhắn đặt trước nào';

  @override
  String get assistantEditPresetEditDialogTitle =>
      'Chỉnh sửa tin nhắn đặt trước';

  @override
  String get assistantEditPresetRoleUser => 'Người dùng';

  @override
  String get assistantEditPresetRoleAssistant => 'Trợ lý';

  @override
  String get settingsPageNetworkProxy => 'Proxy mạng';

  @override
  String get networkProxyEnableLabel => 'Bật proxy';

  @override
  String get networkProxySettingsHeader => 'Cài đặt proxy';

  @override
  String get networkProxyType => 'Loại proxy';

  @override
  String get networkProxyTypeHttp => 'HTTP';

  @override
  String get networkProxyTypeHttps => 'HTTPS';

  @override
  String get networkProxyTypeSocks5 => 'SOCKS5';

  @override
  String get networkProxyServerHost => 'Máy chủ';

  @override
  String get networkProxyPort => 'Cổng';

  @override
  String get networkProxyUsername => 'Tên người dùng';

  @override
  String get networkProxyPassword => 'Mật khẩu';

  @override
  String get networkProxyBypassLabel => 'Danh sách bỏ qua proxy';

  @override
  String get networkProxyBypassHint =>
      'Các máy chủ/CIDR phân cách bằng dấu phẩy, ví dụ: localhost,127.0.0.1,192.168.0.0/16,*.local';

  @override
  String get networkProxyOptionalHint => 'Tùy chọn';

  @override
  String get networkProxyTestHeader => 'Kiểm tra kết nối';

  @override
  String get networkProxyTestUrlHint => 'URL kiểm tra';

  @override
  String get networkProxyTestButton => 'Kiểm tra';

  @override
  String get networkProxyTesting => 'Đang kiểm tra…';

  @override
  String get networkProxyTestSuccess => 'Kết nối thành công';

  @override
  String networkProxyTestFailed(String error) {
    return 'Kiểm tra thất bại: $error';
  }

  @override
  String get networkProxyNoUrl => 'Vui lòng nhập URL';

  @override
  String get networkProxyPriorityNote =>
      'Khi cả proxy toàn cục và proxy của nhà cung cấp đều được bật, proxy ở cấp nhà cung cấp sẽ được ưu tiên.';

  @override
  String get settingsPageAutoRetry => 'Tự động thử lại';

  @override
  String get autoRetryEnableLabel => 'Bật tự động thử lại';

  @override
  String get autoRetryMaxRetries => 'Số lần thử lại tối đa';

  @override
  String get autoRetryInitialDelay => 'Độ trễ ban đầu (ms)';

  @override
  String get autoRetryMultiplier => 'Hệ số backoff';

  @override
  String get autoRetryMaxDelay => 'Độ trễ tối đa (ms)';

  @override
  String get autoRetryJitter => 'Jitter';

  @override
  String get autoRetryJitterSubtitle =>
      'Ngẫu nhiên hóa mỗi khoảng chờ trong phạm vi ±20%';

  @override
  String get autoRetryOnNetworkError => 'Thử lại khi lỗi mạng';

  @override
  String get autoRetryStatusCodes => 'Mã trạng thái cần thử lại';

  @override
  String get autoRetryKeywords => 'Từ khóa kích hoạt thử lại';

  @override
  String get autoRetryStopKeywords => 'Từ khóa dừng thử lại';

  @override
  String get autoRetryAddHint => 'Thêm';

  @override
  String get autoRetryRestoreDefaults => 'Khôi phục mặc định';

  @override
  String get autoRetryFooter =>
      'Tự động thử lại chỉ chạy nếu phản hồi hiện tại của mô hình chưa tạo ra bất kỳ đầu ra nào.';

  @override
  String autoRetryCountdown(int seconds, int attempt, int maxRetries) {
    return 'Thử lại sau $seconds giây ($attempt/$maxRetries)';
  }

  @override
  String get messageWebViewOpenInBrowser => 'Mở trong trình duyệt';

  @override
  String get messageWebViewConsoleLogs => 'Nhật ký bảng điều khiển';

  @override
  String get messageWebViewNoConsoleMessages =>
      'Không có thông báo bảng điều khiển';

  @override
  String get messageWebViewRefreshTooltip => 'Làm mới';

  @override
  String get messageWebViewForwardTooltip => 'Đi tới';

  @override
  String get chatInputBarOcrTooltip => 'OCR hình ảnh';

  @override
  String get providerDetailPageMultiSelectButton => 'Chọn nhiều mục';

  @override
  String get providerDetailPageBatchDetectButton => 'Kiểm tra';

  @override
  String get providerDetailPageBatchDetecting => 'Đang kiểm tra...';

  @override
  String get providerDetailPageBatchDetectStart => 'Bắt đầu kiểm tra';

  @override
  String get providerDetailPageDetectSuccess => 'Kiểm tra thành công';

  @override
  String get providerDetailPageDetectFailed => 'Kiểm tra thất bại';

  @override
  String get providerDetailPageDeleteSelectedModelsButton => 'Xóa';

  @override
  String get providerDetailPageDeleteSelectedModelsTooltip =>
      'Xóa các mô hình đã chọn';

  @override
  String providerDetailPageDeleteSelectedModelsConfirm(int count) {
    return 'Xóa $count mô hình đã chọn? Không thể hoàn tác hành động này.';
  }

  @override
  String get providerDetailPageDeleteFailedDetectedModelsButton =>
      'Xóa mô hình không khả dụng';

  @override
  String get providerDetailPageDeleteFailedDetectedModelsTooltip =>
      'Xóa các mô hình không kiểm tra được';

  @override
  String providerDetailPageDeleteFailedDetectedModelsConfirm(int count) {
    return 'Xóa $count mô hình không kiểm tra được? Không thể hoàn tác hành động này.';
  }

  @override
  String providerDetailPageSelectedModelsDeletedSnackbar(int count) {
    return 'Đã xóa $count mô hình';
  }

  @override
  String get providerDetailPageDeleteAllModelsTooltip => 'Xóa tất cả mô hình';

  @override
  String get providerDetailPageDeleteAllModelsWarning =>
      'Không thể hoàn tác hành động này.';

  @override
  String get requestLogSettingTitle => 'Ghi nhật ký yêu cầu';

  @override
  String get requestLogSettingSubtitle =>
      'Khi được bật, chi tiết yêu cầu/phản hồi sẽ được ghi vào logs/logs.txt (xoay vòng hằng ngày).';

  @override
  String get flutterLogSettingTitle => 'Ghi nhật ký Flutter';

  @override
  String get flutterLogSettingSubtitle =>
      'Khi được bật, lỗi Flutter và đầu ra print sẽ được ghi vào logs/flutter_logs.txt (xoay vòng hằng ngày).';

  @override
  String get contextLogSettingTitle => 'Ghi nhật ký ngữ cảnh';

  @override
  String get contextLogSettingSubtitle =>
      'Khi được bật, các tin nhắn chính xác được gửi đến mô hình sẽ được ghi vào logs/context_logs.txt (xoay vòng hằng ngày).';

  @override
  String get contextLogViewerTitle => 'Ngữ cảnh';

  @override
  String contextLogSnapshotMessages(int count) {
    return '$count tin nhắn';
  }

  @override
  String contextLogSnapshotTokens(int count) {
    return '$count token';
  }

  @override
  String get contextLogSourceSystemPrompt => 'Lời nhắc hệ thống';

  @override
  String get contextLogSourceMemoryRules => 'Quy tắc ký ức';

  @override
  String get contextLogSourceSearchPrompt => 'Lời nhắc tìm kiếm';

  @override
  String get contextLogSourceInstructionInjection => 'Chỉ dẫn';

  @override
  String get contextLogSourceWorldBook => 'Sách thế giới';

  @override
  String get contextLogSourceMemorySnapshot => 'Ảnh chụp ký ức';

  @override
  String get contextLogSourceChatHistory => 'Lịch sử trò chuyện';

  @override
  String get contextLogSourceToolCall => 'Lệnh gọi công cụ';

  @override
  String get contextLogSourceToolResult => 'Kết quả công cụ';

  @override
  String get contextLogTokensEstimateHint =>
      'Số token chỉ là ước tính; hãy lấy mức sử dụng thực tế của mô hình làm chuẩn.';

  @override
  String contextLogSnapshotsCount(int count) {
    return '$count ảnh chụp';
  }

  @override
  String get contextLogSnapshotFallbackTitle => 'Ảnh chụp';

  @override
  String get contextLogKindFull => 'Ảnh chụp đầy đủ';

  @override
  String get contextLogKindUpdate => 'Cập nhật gia tăng';

  @override
  String get contextLogSectionComposition => 'Thành phần';

  @override
  String get contextLogLoadOlder => 'Tải nhật ký cũ hơn';

  @override
  String get contextLogLoading => 'Đang tải...';

  @override
  String get contextLogAllLoaded => 'Đã tải toàn bộ nhật ký';

  @override
  String get logViewerTitle => 'Nhật ký yêu cầu';

  @override
  String get logViewerEmpty => 'Chưa có nhật ký';

  @override
  String get logViewerCurrentLog => 'Nhật ký hiện tại';

  @override
  String get logViewerExport => 'Xuất';

  @override
  String get logViewerOpenFolder => 'Mở thư mục nhật ký';

  @override
  String logViewerRequestsCount(int count) {
    return 'Đã tải $count yêu cầu';
  }

  @override
  String get logViewerFieldId => 'ID';

  @override
  String get logViewerFieldMethod => 'Phương thức';

  @override
  String get logViewerFieldStatus => 'Trạng thái';

  @override
  String get logViewerFieldStarted => 'Bắt đầu';

  @override
  String get logViewerFieldEnded => 'Kết thúc';

  @override
  String get logViewerFieldDuration => 'Thời gian';

  @override
  String get logViewerSectionSummary => 'Tổng quan';

  @override
  String get logViewerSectionParameters => 'Tham số';

  @override
  String get logViewerSectionRequestHeaders => 'Header yêu cầu';

  @override
  String get logViewerSectionRequestBody => 'Nội dung yêu cầu';

  @override
  String get logViewerSectionResponseHeaders => 'Header phản hồi';

  @override
  String get logViewerSectionResponseBody => 'Nội dung phản hồi';

  @override
  String get logViewerSectionWarnings => 'Cảnh báo';

  @override
  String get logViewerErrorTitle => 'Lỗi';

  @override
  String logViewerMoreCount(int count) {
    return '+$count mục nữa';
  }

  @override
  String get logViewerSectionAttachments => 'Tệp đính kèm';

  @override
  String get logViewerPayloadOmitted => 'đã lược bỏ';

  @override
  String get logViewerShowMore => 'Xem thêm';

  @override
  String get logSettingsTitle => 'Cài đặt nhật ký';

  @override
  String get logSettingsSaveOutput => 'Lưu đầu ra phản hồi';

  @override
  String get logSettingsSaveOutputSubtitle =>
      'Ghi lại từng phần của phản hồi streaming (có thể làm chậm quá trình tạo). Nội dung lỗi HTTP luôn được ghi lại.';

  @override
  String get logSettingsElidePayloads => 'Lược bỏ payload lớn';

  @override
  String get logSettingsElidePayloadsSubtitle =>
      'Thay hình ảnh và tệp base64 nội tuyến bằng phần giữ chỗ. Giúp nhật ký gọn nhẹ và trình xem phản hồi nhanh hơn.';

  @override
  String get logSettingsAutoDelete => 'Tự động xóa';

  @override
  String get logSettingsAutoDeleteSubtitle =>
      'Xóa nhật ký cũ hơn số ngày đã chỉ định';

  @override
  String get logSettingsAutoDeleteDisabled => 'Đã tắt';

  @override
  String logSettingsAutoDeleteDays(int count) {
    return '$count ngày';
  }

  @override
  String get logSettingsMaxSize => 'Dung lượng nhật ký tối đa';

  @override
  String get logSettingsMaxSizeSubtitle =>
      'Xóa nhật ký cũ nhất khi vượt quá giới hạn';

  @override
  String get logSettingsMaxSizeUnlimited => 'Không giới hạn';

  @override
  String get assistantEditManageSummariesTitle => 'Quản lý bản tóm tắt';

  @override
  String get assistantEditSummaryEmpty => 'Chưa có bản tóm tắt';

  @override
  String get assistantEditSummaryDialogTitle => 'Chỉnh sửa bản tóm tắt';

  @override
  String get assistantEditSummaryDialogHint => 'Nhập nội dung bản tóm tắt';

  @override
  String get assistantEditDeleteSummaryTitle => 'Xóa bản tóm tắt';

  @override
  String get assistantEditDeleteSummaryContent =>
      'Bạn có chắc muốn xóa bản tóm tắt này không?';

  @override
  String get homePageProcessingFiles => 'Đang xử lý tệp...';

  @override
  String get settingsPageWorldBook => 'Sách thế giới';

  @override
  String get settingsPageMemory => 'Ký ức';

  @override
  String get memorySettingsPageTitle => 'Ký ức';

  @override
  String get memorySettingsGlobalSubtitle =>
      'Chế độ, mô hình và lời nhắc ký ức';

  @override
  String get memorySettingsModeSection => 'Chế độ ký ức';

  @override
  String get memorySettingsModelSection => 'Mô hình ký ức';

  @override
  String get memorySettingsModelTitle => 'Mô hình xử lý';

  @override
  String get memorySettingsModelUnset => 'Chưa chọn';

  @override
  String get memorySettingsModelTip =>
      'Sau khi bật Tự động sắp xếp ký ức, mô hình này sẽ thường xuyên được gọi trong nền. Nên chọn mô hình rẻ và nhanh.';

  @override
  String get memorySettingsAboutTitle => 'Giới thiệu về ký ức';

  @override
  String get memorySettingsAboutSubtitle =>
      'Cách ký ức hoạt động và khi nào chạy';

  @override
  String get memoryAboutQuickstartTitle => 'Bắt đầu';

  @override
  String get memoryAboutQuickstartBody =>
      '1. Trong Cài đặt → Ký ức, chọn mô hình xử lý.\n2. Trong thẻ Ký ức của trợ lý, bật ký ức dài hạn và Tự động sắp xếp.\n3. Trò chuyện vài lượt hoặc nhấn Sắp xếp, rồi mở Tất cả ký ức để xem nội dung đã lưu.';

  @override
  String get memoryAboutTypesTitle => 'Các loại ký ức';

  @override
  String get memoryAboutTypesBody =>
      'Danh tính: các thông tin ổn định về người dùng, như cách xưng hô, vai trò, ngôn ngữ và sở thích lâu dài. Viết thành câu khẳng định hoàn chỉnh ở ngôi thứ ba.\n\nQuy trình làm việc: cách họ muốn hoàn thành công việc — công cụ, định dạng và thói quen rà soát.\n\nGiọng văn: cách họ muốn trợ lý trò chuyện — giọng điệu, độ dài và phong cách ngôn ngữ.\n\nChỉ dẫn: các quy tắc lâu dài mà trợ lý cần tuân theo, không phải tác vụ một lần trong cuộc trò chuyện này.';

  @override
  String get memoryAboutScopeTitle => 'Toàn cục và theo trợ lý';

  @override
  String get memoryAboutScopeBody =>
      'Ký ức toàn cục được chèn cho mọi trợ lý. Ký ức thuộc phạm vi trợ lý chỉ hiển thị với trợ lý đó. Dùng phạm vi toàn cục cho thông tin cần đồng hành với người dùng ở mọi nơi; dùng phạm vi trợ lý cho quy tắc hoặc ngữ cảnh chỉ thuộc về một persona.';

  @override
  String get memoryAboutInjectionTitle => 'Cách chèn ký ức';

  @override
  String get memoryAboutInjectionBody =>
      'Khi bắt đầu trò chuyện, các mục mới nhất của từng loại được đưa vào ngữ cảnh mô hình. Nếu một loại vượt quá giới hạn chèn, khối đó được đánh dấu mode=\"summary\" kèm số lượng total và shown; phần còn lại có thể được truy xuất bằng memory_search_profile. Tăng giới hạn trong Cài đặt → Ký ức để có nội dung đầy đủ hơn nhưng tốn nhiều token hơn. Trong cài đặt ký ức của từng trợ lý, hãy chọn các loại cần luôn chèn đầy đủ.';

  @override
  String get memoryAboutPipelineTitle => 'Quy trình nền';

  @override
  String get memoryAboutPipelineBody =>
      'Tự động sắp xếp chạy sau các cuộc trò chuyện: quyết định có điều gì đáng ghi nhớ, trích xuất ứng viên, loại trùng và hợp nhất, rồi chắt lọc các mục danh tính vào hồ sơ người dùng khi cần. Bạn cũng có thể nhấn Sắp xếp trong thẻ Ký ức của trợ lý. Đó là lý do mô hình xử lý được gọi thường xuyên.';

  @override
  String get memoryAboutCacheTitle => 'Duy trì bộ nhớ đệm hiệu quả';

  @override
  String get memoryAboutCacheBody =>
      'Tiền tố ký ức được chèn được giữ ổn định để các cuộc trò chuyện không thay đổi có thể tái sử dụng bộ nhớ đệm lời nhắc, giúp giảm chi phí và độ trễ. Tránh chỉnh sửa hoặc sắp xếp lại hàng loạt không cần thiết. Việc chỉnh sửa từng mục hằng ngày thường ít ảnh hưởng.';

  @override
  String get memoryAboutFaqTitle => 'Câu hỏi thường gặp';

  @override
  String get memoryAboutFaqWhyNotRememberedTitle =>
      'Tại sao nội dung này không được ghi nhớ?';

  @override
  String get memoryAboutFaqWhyNotRememberedBody =>
      'Quá trình sắp xếp sẽ bị bỏ qua khi chưa đủ tin nhắn mới để sắp xếp, không có tin nhắn mới để sắp xếp hoặc chưa chọn mô hình xử lý ký ức. Các cuộc trò chuyện tạm thời không được lưu vào ký ức. Bạn cũng có thể tắt ký ức hoặc Tự động sắp xếp cho từng trợ lý.';

  @override
  String get memorySettingsThinkingTitle => 'Bật suy luận';

  @override
  String get memorySettingsThinkingSubtitle =>
      'Cho phép mô hình ký ức sử dụng suy luận khi được hỗ trợ';

  @override
  String get memorySettingsInjectionSection => 'Chèn ký ức';

  @override
  String get memorySettingsInjectionMaxItemsTitle =>
      'Số mục được chèn cho mỗi loại';

  @override
  String get memorySettingsInjectionMaxItemsSubtitle =>
      'Giới hạn này áp dụng cho các loại không được chọn để chèn đầy đủ trong cài đặt ký ức của trợ lý. Khi một loại vượt quá giới hạn, chỉ các mục mới nhất được chèn. Phần còn lại có thể được truy xuất bằng memory_search_profile. Số lượng lớn hơn sẽ đầy đủ hơn nhưng dùng nhiều token hơn. Nếu bạn đã tùy chỉnh lời nhắc quy tắc, hãy cập nhật hoặc khôi phục mặc định.';

  @override
  String get assistantEditMemoryFullInjectionTypesTitle =>
      'Các loại chèn đầy đủ';

  @override
  String get assistantEditMemoryFullInjectionTypesNone => 'Không có';

  @override
  String assistantEditMemoryFullInjectionTypesSelected(int count) {
    return 'Đã chọn $count';
  }

  @override
  String get assistantEditMemoryFullInjectionTypesSubtitle =>
      'Chỉ áp dụng cho trợ lý này. Chọn các loại cần chèn toàn bộ ký ức toàn cục và ký ức trợ lý đang hoạt động, bỏ qua giới hạn số mục. Sẽ sử dụng nhiều ngữ cảnh và token hơn.';

  @override
  String memorySettingsInjectionMaxItemsOption(int n) {
    return '$n';
  }

  @override
  String get memorySettingsInjectionMaxItemsCustomButton => 'Tùy chỉnh';

  @override
  String get memorySettingsInjectionMaxItemsCustomTitle =>
      'Số mục chèn tùy chỉnh';

  @override
  String get memorySettingsInjectionMaxItemsCustomDescription =>
      'Nhập một số từ 1 đến 100.';

  @override
  String get memorySettingsInjectionMaxItemsCustomLabel => 'Số lượng';

  @override
  String get memorySettingsInjectionMaxItemsCustomHint => '1–100';

  @override
  String get memorySettingsInjectionMaxItemsCustomInvalid =>
      'Nhập một số từ 1 đến 100';

  @override
  String get memorySettingsPromptLangSection => 'Ngôn ngữ lời nhắc';

  @override
  String get memorySettingsPromptLangAuto => 'Tự động';

  @override
  String get memorySettingsPromptLangAutoSubtitle =>
      'Theo ngôn ngữ giao diện (tiếng Trung → zh, ngôn ngữ khác → en)';

  @override
  String get memorySettingsPromptLangZh => 'Tiếng Trung';

  @override
  String get memorySettingsPromptLangZhSubtitle =>
      'Luôn dùng lời nhắc ký ức và mô tả công cụ bằng tiếng Trung';

  @override
  String get memorySettingsPromptLangEn => 'Tiếng Anh';

  @override
  String get memorySettingsPromptLangEnSubtitle =>
      'Luôn dùng lời nhắc ký ức và mô tả công cụ bằng tiếng Anh';

  @override
  String get memorySettingsPromptsSection => 'Mẫu lời nhắc';

  @override
  String get memorySettingsLegacyPromptTitle => 'Quy tắc ký ức cũ';

  @override
  String get memoryPromptEditRulesTitle => 'Quy tắc ký ức';

  @override
  String get memoryPromptEditRulesSubtitle =>
      'Được chèn vào lời nhắc hệ thống của cuộc trò chuyện chính';

  @override
  String get memoryPromptEditGateTitle => 'Gatekeeper';

  @override
  String get memoryPromptEditGateSubtitle =>
      'Quyết định một lượt trò chuyện có đáng ghi nhớ hay không';

  @override
  String get memoryPromptEditExtractTitle => 'Extract';

  @override
  String get memoryPromptEditExtractSubtitle =>
      'Trích xuất các mục ký ức ứng viên từ cuộc trò chuyện';

  @override
  String get memoryPromptEditSmartAddTitle => 'Smart Add';

  @override
  String get memoryPromptEditSmartAddSubtitle =>
      'Đánh giá loại trùng NEW / MERGE / CONFLICT / SKIP';

  @override
  String get memoryPromptEditDistillTitle => 'Profile Distiller';

  @override
  String get memoryPromptEditDistillSubtitle =>
      'Chắt lọc ký ức danh tính thành các trường hồ sơ';

  @override
  String get memoryPromptEditMigrateTitle => 'Di chuyển ký ức cũ';

  @override
  String get memoryPromptEditMigrateSubtitle =>
      'Dùng khi quá trình di chuyển viết lại cách diễn đạt ký ức';

  @override
  String get memoryPromptEditReset => 'Khôi phục mặc định';

  @override
  String get memoryPromptEditSave => 'Lưu';

  @override
  String get memoryPromptEditSectionPerItem => 'Lời nhắc cho từng mục';

  @override
  String get memoryPromptEditSectionBatch => 'Lời nhắc theo lô';

  @override
  String get memorySettingsEntriesSection => 'Tất cả ký ức';

  @override
  String get memorySettingsLegacySection => 'Ký ức cũ';

  @override
  String get memorySettingsEntriesTitle => 'Danh sách ký ức';

  @override
  String get memorySettingsEntriesSubtitle =>
      'Duyệt, chỉnh sửa, lưu trữ và xóa ký ức';

  @override
  String get memorySettingsProfileTitle => 'Hồ sơ người dùng';

  @override
  String get memorySettingsProfileSubtitle =>
      'Các trường danh tính có cấu trúc cho mô hình';

  @override
  String get memorySettingsLegacyTitle => 'Ký ức cũ';

  @override
  String get memorySettingsLegacySubtitle => 'Ký ức từ các phiên bản trước';

  @override
  String get memoryEntryTypeIdentity => 'Danh tính';

  @override
  String get memoryEntryTypeWorkflow => 'Quy trình làm việc';

  @override
  String get memoryEntryTypeVoice => 'Giọng văn';

  @override
  String get memoryEntryTypeInstruction => 'Chỉ dẫn';

  @override
  String get memoryEntryScopeGlobal => 'Toàn cục';

  @override
  String get memoryEntryScopeAssistant => 'Trợ lý này';

  @override
  String memoryEntryScopeAssistantNamed(String name) {
    return '$name';
  }

  @override
  String get memoryEntrySourceManual => 'Thủ công';

  @override
  String get memoryEntrySourceTool => 'Công cụ';

  @override
  String get memoryEntrySourceExtracted => 'Đã trích xuất';

  @override
  String get memoryEntrySourceDistilled => 'Đã chắt lọc';

  @override
  String get memoryEntryStatusActive => 'Đang hoạt động';

  @override
  String get memoryEntryStatusArchived => 'Đã lưu trữ';

  @override
  String memoryEntryUpdatedAt(String date) {
    return 'Đã cập nhật $date';
  }

  @override
  String get memoryEntryActionEdit => 'Chỉnh sửa';

  @override
  String get memoryEntryActionDelete => 'Xóa';

  @override
  String get memoryEntryActionArchive => 'Lưu trữ';

  @override
  String get memoryEntryActionRestore => 'Khôi phục';

  @override
  String get memoryEntryActionSwitchScope => 'Thay đổi phạm vi';

  @override
  String get memoryEntryActionBatchDelete => 'Xóa mục đã chọn';

  @override
  String get memoryEntryActionAdd => 'Thêm ký ức';

  @override
  String get memoryEntryDeleteConfirmTitle => 'Xóa ký ức?';

  @override
  String get memoryEntryDeleteConfirmContent =>
      'Thao tác này sẽ xóa vĩnh viễn ký ức. Không thể hoàn tác.';

  @override
  String memoryEntryBatchDeleteConfirmTitle(int count) {
    return 'Xóa $count ký ức?';
  }

  @override
  String get memoryEntryBatchDeleteConfirmContent =>
      'Các ký ức đã chọn sẽ bị xóa vĩnh viễn.';

  @override
  String get memoryEntrySwitchScopeConfirmTitle => 'Thay đổi phạm vi ký ức?';

  @override
  String get memoryEntrySwitchScopeToGlobal =>
      'Đặt ký ức này ở phạm vi toàn cục (chia sẻ giữa các trợ lý)?';

  @override
  String get memoryEntrySwitchScopeToAssistant =>
      'Chỉ giới hạn ký ức này cho trợ lý hiện tại?';

  @override
  String get memoryEntryArchivedSection => 'Đã lưu trữ';

  @override
  String get memoryEntryEmpty => 'Chưa có ký ức';

  @override
  String get memoryEntryEmptyDisabled =>
      'Ký ức dài hạn đang tắt cho trợ lý này';

  @override
  String get memoryEntryEditTitle => 'Chỉnh sửa ký ức';

  @override
  String get memoryEntryCreateTitle => 'Ký ức mới';

  @override
  String get memoryEntryContentHint => 'Nhập nội dung ký ức';

  @override
  String get memoryEntryTypeLabel => 'Loại';

  @override
  String get memoryEntryScopeLabel => 'Phạm vi';

  @override
  String get memoryFilterScopeAll => 'Tất cả phạm vi';

  @override
  String get memoryFilterScopeGlobal => 'Chỉ toàn cục';

  @override
  String get memoryFilterScopeAssistant => 'Trợ lý';

  @override
  String get memoryFilterTypeAll => 'Tất cả loại';

  @override
  String get memoryFilterStatusAll => 'Tất cả trạng thái';

  @override
  String get memoryFilterStatusActive => 'Đang hoạt động';

  @override
  String get memoryFilterStatusArchived => 'Đã lưu trữ';

  @override
  String get memorySearchHint => 'Tìm kiếm ký ức';

  @override
  String get memorySearchEmpty => 'Không có ký ức phù hợp';

  @override
  String memoryOrphanBanner(int count) {
    return '$count ký ức trợ lý mồ côi (trợ lý đã bị xóa)';
  }

  @override
  String get memoryOrphanCleanupButton => 'Dọn dẹp';

  @override
  String get memoryOrphanConfirmTitle => 'Dọn dẹp ký ức mồ côi?';

  @override
  String memoryOrphanConfirmContent(int count) {
    return 'Xóa vĩnh viễn $count ký ức có trợ lý không còn tồn tại.';
  }

  @override
  String get memoryOrganizeButton => 'Sắp xếp';

  @override
  String get memoryOrganizeNeedsConversation =>
      'Mở cuộc trò chuyện với trợ lý này để sắp xếp ký ức';

  @override
  String get memoryOrganizeNeedsModel =>
      'Trước tiên, hãy chọn mô hình ký ức trong Cài đặt → Ký ức';

  @override
  String get memoryOrganizeStatusNever => 'Chưa sắp xếp';

  @override
  String memoryOrganizeStatusLast(String when) {
    return 'Sắp xếp lần cuối: $when';
  }

  @override
  String memoryOrganizeStatusExtracted(int count) {
    return 'đã trích xuất $count';
  }

  @override
  String get memoryOrganizeStatusSkipped => 'không có gì cần ghi nhớ';

  @override
  String memoryOrganizeStatusFailed(String reason) {
    return 'Thất bại: $reason';
  }

  @override
  String memoryOrganizeStatusSkippedReason(String reason) {
    return 'đã bỏ qua: $reason';
  }

  @override
  String get memoryOutcomeTemporaryConversation =>
      'Các cuộc trò chuyện tạm thời không được lưu vào ký ức';

  @override
  String get memoryOutcomeMemoryDisabled => 'Ký ức đang tắt cho trợ lý này';

  @override
  String get memoryOutcomeAutoOrganizeOff => 'Tự động sắp xếp đang tắt';

  @override
  String get memoryOutcomeStreaming =>
      'Đã bỏ qua khi phản hồi vẫn đang được truyền';

  @override
  String get memoryOutcomeBelowThreshold => 'Chưa đủ tin nhắn mới để sắp xếp';

  @override
  String get memoryOutcomeEmptyWindow => 'Không có tin nhắn mới để sắp xếp';

  @override
  String get memoryOutcomeMemoryModelUnset => 'Chưa chọn mô hình xử lý ký ức';

  @override
  String get memoryOutcomeMemoryModelMissing =>
      'Mô hình ký ức đã chọn không còn khả dụng';

  @override
  String get memoryOutcomeAssistantMissing => 'Không tìm thấy trợ lý';

  @override
  String get memoryOutcomeConversationMissing =>
      'Không tìm thấy cuộc trò chuyện';

  @override
  String get memoryOutcomeQueueOverflow =>
      'Hàng đợi sắp xếp đã đầy nên lần chạy này bị hủy';

  @override
  String get memoryOutcomeGateRequestFailed =>
      'Không thể kết nối với mô hình ký ức để kiểm tra nên ghi nhớ hay bỏ qua';

  @override
  String get memoryOutcomeGateParseFailed =>
      'Lượt kiểm tra ghi nhớ/bỏ qua đã trả về phản hồi không đọc được';

  @override
  String get memoryOutcomeExtractRequestFailed =>
      'Không thể kết nối với mô hình ký ức để trích xuất ký ức';

  @override
  String get memoryOutcomeExtractParseFailed =>
      'Không thể phân tích phản hồi trích xuất ký ức';

  @override
  String get memoryOutcomeDistillFailed =>
      'Không thể chắt lọc hồ sơ người dùng';

  @override
  String get memoryOutcomeMemoryExecutionError =>
      'Không thể chạy công cụ ký ức';

  @override
  String get memoryOutcomeUnsupportedTool => 'Công cụ ký ức không được hỗ trợ';

  @override
  String get memoryOutcomeInvalidMemoryType => 'Loại ký ức không hợp lệ';

  @override
  String get memoryOutcomeInvalidMemoryContent => 'Nội dung ký ức không hợp lệ';

  @override
  String get memoryOutcomeInvalidQuery => 'Truy vấn tìm kiếm không hợp lệ';

  @override
  String get memoryOutcomeInvalidMemoryId => 'ID ký ức không hợp lệ';

  @override
  String get memoryOutcomeMemoryNotFound => 'Không tìm thấy ký ức';

  @override
  String get memoryOutcomeInvalidProfileFields =>
      'Các trường hồ sơ không hợp lệ';

  @override
  String get memoryOutcomeChatSearchUnavailable =>
      'Tìm kiếm trò chuyện không khả dụng';

  @override
  String get memoryOrganizeJustNow => 'vừa xong';

  @override
  String memoryOrganizeMinutesAgo(int n) {
    return '$n phút trước';
  }

  @override
  String memoryOrganizeHoursAgo(int n) {
    return '$n giờ trước';
  }

  @override
  String memoryOrganizeDaysAgo(int n) {
    return '$n ngày trước';
  }

  @override
  String get memoryModelMissingNotice =>
      'Trước tiên, hãy chọn mô hình xử lý ký ức trong Cài đặt → Ký ức.';

  @override
  String get memoryModelMissingGoSelect => 'Chọn mô hình';

  @override
  String get memoryEntriesPageTitle => 'Tất cả ký ức';

  @override
  String get userProfilePageTitle => 'Hồ sơ người dùng';

  @override
  String get userProfilePreferredName => 'Tên ưa thích';

  @override
  String get userProfilePreferredNameHint =>
      'Cách mô hình nên xưng hô với bạn — không liên quan đến tên hiển thị trên thanh bên';

  @override
  String get userProfileGender => 'Giới tính';

  @override
  String get userProfilePronouns => 'Đại từ';

  @override
  String get userProfilePreferredLanguage => 'Ngôn ngữ ưa thích';

  @override
  String get userProfileTimezone => 'Múi giờ';

  @override
  String get userProfileOccupation => 'Nghề nghiệp';

  @override
  String get userProfileLocation => 'Vị trí';

  @override
  String get userProfileCustomSection => 'Trường tùy chỉnh';

  @override
  String get userProfileAddCustom => 'Thêm trường tùy chỉnh';

  @override
  String get userProfileCustomKeyHint => 'Khóa (custom.name)';

  @override
  String get userProfileCustomValueHint => 'Giá trị';

  @override
  String get userProfileInvalidKey =>
      'Khóa phải là custom. theo sau là 1–32 chữ cái, chữ số, _ hoặc -';

  @override
  String get userProfileClear => 'Xóa';

  @override
  String get userProfileSave => 'Lưu';

  @override
  String get userProfileEmptyValue => 'Chưa đặt';

  @override
  String get legacyMemoryPageTitle => 'Ký ức cũ';

  @override
  String get legacyMemoryBanner =>
      'Bạn có thể xuất ký ức từ phiên bản cũ hoặc di chuyển chúng sang hệ thống ký ức hiện tại. Nếu một trợ lý đã bị xóa, bạn cũng có thể dọn dẹp ký ức của trợ lý đó tại đây.';

  @override
  String get legacyMemoryEmpty => 'Không có ký ức cũ';

  @override
  String get legacyMemoryCopy => 'Sao chép';

  @override
  String get legacyMemoryCopied => 'Đã sao chép';

  @override
  String get legacyMemoryExport => 'Xuất';

  @override
  String get legacyMemoryExportTitle => 'Xuất ký ức cũ của Kelivo';

  @override
  String legacyMemoryAssistantHeader(String name) {
    return 'Trợ lý: $name';
  }

  @override
  String legacyMemoryDeletedAssistantHeader(String id) {
    return 'Trợ lý đã xóa ($id)';
  }

  @override
  String legacyMemoryGroupCleanupConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Thao tác này sẽ xóa vĩnh viễn toàn bộ $count ký ức cũ trong nhóm này.',
    );
    return '$_temp0';
  }

  @override
  String get legacyMemoryGroupCleanupFailed =>
      'Không thể xóa nhóm ký ức cũ này.';

  @override
  String get legacyMemorySearchHint => 'Tìm kiếm ký ức cũ';

  @override
  String get legacyMemoryMigrate => 'Di chuyển';

  @override
  String get legacyMemoryMigrationTitle => 'Di chuyển ký ức cũ';

  @override
  String legacyMemoryMigrationSubtitle(int count) {
    return 'Dùng mô hình để phân loại và dọn dẹp $count ký ức cũ. Bản gốc vẫn giữ nguyên.';
  }

  @override
  String get legacyMemoryMigrationModel => 'Mô hình di chuyển';

  @override
  String get legacyMemoryMigrationChooseModel => 'Chọn một mô hình';

  @override
  String get legacyMemoryMigrationTarget => 'Lưu vào';

  @override
  String get legacyMemoryMigrationTargetGlobal => 'Toàn cục';

  @override
  String get legacyMemoryMigrationTargetAssistant => 'Trợ lý hiện tại';

  @override
  String get legacyMemoryMigrationTargetOriginalAssistants => 'Trợ lý ban đầu';

  @override
  String get legacyMemoryMigrationTargetGlobalDescription =>
      'Khả dụng cho mọi trợ lý';

  @override
  String get legacyMemoryMigrationTargetAssistantDescription =>
      'Chỉ khả dụng cho trợ lý này';

  @override
  String get legacyMemoryMigrationTargetOriginalDescription =>
      'Giữ mỗi ký ức với trợ lý ban đầu của nó';

  @override
  String get legacyMemoryMigrationStart => 'Bắt đầu di chuyển';

  @override
  String get legacyMemoryMigrationAnalyzing => 'Đang phân tích bằng mô hình';

  @override
  String get legacyMemoryMigrationWriting => 'Đang lưu ký ức';

  @override
  String legacyMemoryMigrationProgress(int current, int total) {
    return '$current / $total';
  }

  @override
  String get legacyMemoryMigrationComplete => 'Di chuyển hoàn tất';

  @override
  String legacyMemoryMigrationResult(int created, int skipped) {
    return 'Đã di chuyển $created · $skipped đã tồn tại';
  }

  @override
  String get legacyMemoryMigrationFailed =>
      'Quá trình di chuyển đã dừng. Bạn có thể thử lại; các ký ức đã lưu sẽ được bỏ qua.';

  @override
  String get legacyMemoryMigrationRetry => 'Thử lại';

  @override
  String get legacyMemoryMigrationClose => 'Xong';

  @override
  String get legacyMemoryMigrationContentMode => 'Nội dung';

  @override
  String get legacyMemoryMigrationContentPreserve => 'Giữ nguyên bản';

  @override
  String get legacyMemoryMigrationContentOrganize => 'Viết lại bằng mô hình';

  @override
  String get legacyMemoryMigrationContentPreserveDescription =>
      'Mô hình chỉ chỉ định loại. Cách diễn đạt ban đầu được lưu nguyên trạng.';

  @override
  String get legacyMemoryMigrationContentOrganizeDescription =>
      'Mô hình phân loại và viết lại từng ký ức bằng lời nhắc di chuyển có thể chỉnh sửa.';

  @override
  String get legacyMemoryMigrationBatchSize => 'Kích thước lô';

  @override
  String legacyMemoryMigrationPartial(int created, int skipped, int failed) {
    return 'Đã di chuyển $created · Đã bỏ qua $skipped · Thất bại $failed';
  }

  @override
  String get legacyMemoryMigrationContinue => 'Tiếp tục di chuyển';

  @override
  String get legacyMemoryMigrationErrorNetwork =>
      'Lỗi mạng. Kiểm tra kết nối rồi thử lại.';

  @override
  String get legacyMemoryMigrationErrorFormat =>
      'Mô hình đã trả về phản hồi không hợp lệ.';

  @override
  String get legacyMemoryMigrationErrorAuth =>
      'Xác thực thất bại. Kiểm tra khóa API.';

  @override
  String legacyMemoryMigrationErrorOther(String message) {
    return 'Di chuyển thất bại: $message';
  }

  @override
  String get legacyMemoryModeTitle => 'Sử dụng ký ức cũ';

  @override
  String get legacyMemoryModeSubtitle => 'Cài đặt toàn cục cho tất cả trợ lý';

  @override
  String legacyMemoryModeCacheWarning(String token) {
    return 'Nếu mẫu vẫn chứa $token, phần này sẽ bị loại bỏ khi chèn và không còn được điền bằng thời gian hiện tại. Nếu mô hình cần biết thời gian hiện tại, hãy bật \"Thêm thời gian hiện tại\" trong cài đặt trợ lý.';
  }

  @override
  String get memoryUiContentLabel => 'Nội dung';

  @override
  String get memoryUiValueLabel => 'Giá trị';

  @override
  String get memoryUiCustomKeyLabel => 'Khóa';

  @override
  String get memoryUiStatusLabel => 'Trạng thái';

  @override
  String get memoryUiAssistantLabel => 'Trợ lý';

  @override
  String get memoryUiAssistantAll => 'Tất cả trợ lý';

  @override
  String get memoryUiSearchClear => 'Xóa tìm kiếm';

  @override
  String get memoryUiAssistantLegacyTitle => 'Bộ nhớ cũ (chỉ đọc)';

  @override
  String get memoryUiAssistantLegacySubtitle =>
      'Bộ nhớ cũ của trợ lý này từ các phiên bản trước';

  @override
  String get assistantEditMemorySwitchTitle => 'Dùng bộ nhớ dài hạn';

  @override
  String get assistantEditMemorySwitchSubtitle =>
      'Đưa bộ nhớ đã lưu vào cuộc trò chuyện và cho phép trợ lý này ghi bộ nhớ mới';

  @override
  String get assistantEditUseUserProfileTitle => 'Dùng hồ sơ người dùng';

  @override
  String get assistantEditUseUserProfileSubtitle =>
      'Cho phép trợ lý này đọc và cập nhật hồ sơ người dùng dùng chung của bạn trong cuộc trò chuyện và khi sắp xếp bộ nhớ.';

  @override
  String get assistantEditAutoOrganizeTitle => 'Tự động sắp xếp bộ nhớ';

  @override
  String get assistantEditAutoOrganizeSubtitle =>
      'Chạy quy trình xử lý bộ nhớ sau các cuộc trò chuyện';

  @override
  String get assistantEditAllowPastRecallTitle =>
      'Cho phép nhớ lại các cuộc trò chuyện trước';

  @override
  String get assistantEditAllowPastRecallSubtitle =>
      'Cho phép tìm kiếm trong các cuộc trò chuyện trước';

  @override
  String get assistantEditGenerateSummaryTitle => 'Tạo tóm tắt cuộc trò chuyện';

  @override
  String get assistantEditGenerateSummarySubtitle =>
      'Bản tóm tắt chỉ được dùng để tìm kiếm cuộc trò chuyện';

  @override
  String get assistantEditManageMemoryTitle => 'Bộ nhớ trợ lý này có thể xem';

  @override
  String get assistantEditWriteScopeTitle => 'Phạm vi ghi bộ nhớ';

  @override
  String get assistantEditWriteScopeSubtitle =>
      'Nơi lưu bộ nhớ mới theo mặc định';

  @override
  String get assistantEditWriteScopeAlwaysGlobal => 'Luôn toàn cục';

  @override
  String get assistantEditWriteScopeAlwaysGlobalSubtitle =>
      'Bộ nhớ mới được chia sẻ với mọi trợ lý';

  @override
  String get assistantEditWriteScopeAlwaysAssistant =>
      'Luôn dành cho trợ lý này';

  @override
  String get assistantEditWriteScopeAlwaysAssistantSubtitle =>
      'Bộ nhớ mới chỉ dành riêng cho trợ lý này';

  @override
  String get assistantEditWriteScopeToolDefaultGlobal =>
      'Mô hình tự chọn (mặc định toàn cục)';

  @override
  String get assistantEditWriteScopeToolDefaultGlobalSubtitle =>
      'Mô hình có thể chọn toàn cục hoặc trợ lý này; mặc định là toàn cục';

  @override
  String get assistantEditWriteScopeToolDefaultAssistant =>
      'Mô hình tự chọn (mặc định trợ lý này)';

  @override
  String get assistantEditWriteScopeToolDefaultAssistantSubtitle =>
      'Mô hình có thể chọn toàn cục hoặc trợ lý này; mặc định là trợ lý này';

  @override
  String get assistantEditDedupeModeTitle => 'Chế độ loại trùng';

  @override
  String get assistantEditDedupeModeSubtitle =>
      'Cách so sánh các mục đề xuất với bộ nhớ hiện có';

  @override
  String get assistantEditDedupeModeBatched => 'Theo lô';

  @override
  String get assistantEditDedupeModeBatchedSubtitle =>
      'Đánh giá tất cả mục đề xuất mới trong một yêu cầu. Nhanh và tiết kiệm hơn; kém chính xác khi có nhiều mục cùng lúc.';

  @override
  String get assistantEditDedupeModePerItem => 'Từng mục';

  @override
  String get assistantEditDedupeModePerItemSubtitle =>
      'Đánh giá từng mục đề xuất trong một yêu cầu riêng. Chính xác hơn nhưng tốn nhiều lượt gọi mô hình hơn.';

  @override
  String get assistantEditOrganizeFrequencyTitle => 'Sắp xếp sau mỗi N lượt';

  @override
  String get assistantEditOrganizeFrequencySubtitle =>
      'Tự động sắp xếp sau số lượt trợ lý trả lời này';

  @override
  String assistantEditOrganizeFrequencyOption(int n) {
    return 'Mỗi $n lượt';
  }

  @override
  String get assistantEditOrganizeFrequencyCustomButton => 'Tùy chỉnh';

  @override
  String get assistantEditOrganizeFrequencyCustomTitle => 'Tần suất tùy chỉnh';

  @override
  String get assistantEditOrganizeFrequencyCustomDescription =>
      'Nhập một số từ 1 đến 20.';

  @override
  String get assistantEditOrganizeFrequencyCustomLabel => 'Số lượt';

  @override
  String get assistantEditOrganizeFrequencyCustomHint => '1–20';

  @override
  String get assistantEditOrganizeFrequencyCustomInvalid =>
      'Nhập một số từ 1 đến 20';

  @override
  String get worldBookTitle => 'Sách thế giới';

  @override
  String get worldBookAdd => 'Thêm Sách thế giới';

  @override
  String get worldBookEmptyMessage => 'Chưa có Sách thế giới nào';

  @override
  String get worldBookUnnamed => 'Sách thế giới chưa đặt tên';

  @override
  String get worldBookDisabledTag => 'Đã tắt';

  @override
  String get worldBookAlwaysOnTag => 'Luôn bật';

  @override
  String get worldBookAddEntry => 'Thêm mục';

  @override
  String get worldBookExport => 'Chia sẻ / Xuất';

  @override
  String get worldBookConfig => 'Cấu hình';

  @override
  String get worldBookDeleteTitle => 'Xóa Sách thế giới';

  @override
  String worldBookDeleteMessage(String name) {
    return 'Xóa “$name”? Không thể hoàn tác thao tác này.';
  }

  @override
  String get worldBookCancel => 'Hủy';

  @override
  String get worldBookDelete => 'Xóa';

  @override
  String worldBookExportFailed(String error) {
    return 'Xuất thất bại: $error';
  }

  @override
  String get worldBookNoEntriesHint => 'Chưa có mục nào';

  @override
  String get worldBookUnnamedEntry => 'Mục chưa đặt tên';

  @override
  String worldBookKeywordsLine(String keywords) {
    return 'Từ khóa: $keywords';
  }

  @override
  String get worldBookEditEntry => 'Chỉnh sửa mục';

  @override
  String get worldBookDeleteEntry => 'Xóa mục';

  @override
  String get worldBookNameLabel => 'Tên';

  @override
  String get worldBookDescriptionLabel => 'Mô tả';

  @override
  String get worldBookEnabledLabel => 'Đã bật';

  @override
  String get worldBookSave => 'Lưu';

  @override
  String get worldBookEntryNameLabel => 'Tên mục';

  @override
  String get worldBookEntryEnabledLabel => 'Bật mục';

  @override
  String get worldBookEntryPriorityLabel => 'Mức ưu tiên';

  @override
  String get worldBookEntryKeywordsLabel => 'Từ khóa';

  @override
  String get worldBookEntryKeywordsHint => 'Nhập từ khóa rồi nhấn + để thêm.';

  @override
  String get worldBookEntryKeywordInputHint => 'Nhập từ khóa';

  @override
  String get worldBookEntryKeywordAddTooltip => 'Thêm từ khóa';

  @override
  String get worldBookEntryUseRegexLabel => 'Dùng regex';

  @override
  String get worldBookEntryCaseSensitiveLabel => 'Phân biệt chữ hoa chữ thường';

  @override
  String get worldBookEntryAlwaysOnLabel => 'Luôn hoạt động';

  @override
  String get worldBookEntryAlwaysOnHint =>
      'Luôn chèn mà không cần khớp từ khóa';

  @override
  String get worldBookEntryScanDepthLabel => 'Độ sâu quét';

  @override
  String get worldBookEntryContentLabel => 'Nội dung';

  @override
  String get worldBookEntryInjectionPositionLabel => 'Vị trí chèn';

  @override
  String get worldBookEntryInjectionRoleLabel => 'Vai trò khi chèn';

  @override
  String get worldBookEntryInjectDepthLabel => 'Độ sâu chèn';

  @override
  String get worldBookInjectionPositionBeforeSystemPrompt =>
      'Trước lời nhắc hệ thống';

  @override
  String get worldBookInjectionPositionAfterSystemPrompt =>
      'Sau lời nhắc hệ thống';

  @override
  String get worldBookInjectionPositionTopOfChat => 'Đầu cuộc trò chuyện';

  @override
  String get worldBookInjectionPositionBottomOfChat => 'Cuối cuộc trò chuyện';

  @override
  String get worldBookInjectionPositionAtDepth => 'Ở độ sâu chỉ định';

  @override
  String worldBookImportUnsupportedEntries(int count) {
    return 'Đã nhập. $count mục dùng tính năng SillyTavern chưa được hỗ trợ (như macro, regex, thời gian, bộ lọc hoặc quy tắc chèn). Nội dung của các mục này đã được giữ lại và các mục đã bị tắt. Hãy kiểm tra trước khi bật.';
  }

  @override
  String get worldBookInjectionRoleUser => 'Người dùng';

  @override
  String get worldBookInjectionRoleAssistant => 'Trợ lý';

  @override
  String get mcpToolNeedsApproval => 'Yêu cầu phê duyệt';

  @override
  String get toolApprovalPending => 'Đang chờ phê duyệt';

  @override
  String get toolApprovalDeny => 'Từ chối';

  @override
  String get toolApprovalDenyTitle => 'Từ chối lượt gọi công cụ';

  @override
  String get toolApprovalDenyHint => 'Lý do (không bắt buộc)';

  @override
  String toolApprovalDeniedMessage(Object reason, Object toolName) {
    return 'Lượt gọi công cụ \"$toolName\" đã bị người dùng từ chối. Lý do: $reason';
  }

  @override
  String get askUserCardSubmit => 'Gửi câu trả lời';

  @override
  String get askUserCardCustomHint => 'Nhập câu trả lời của bạn';

  @override
  String get askUserCardSomethingElse => 'Khác';

  @override
  String get askUserCardSkip => 'Bỏ qua';

  @override
  String get askUserCardSkipped => 'Đã bỏ qua';

  @override
  String get askUserCardAnswered => 'Đã trả lời';

  @override
  String get askUserCardInactive =>
      'Câu hỏi này không còn hiệu lực. Hãy tạo lại hoặc tiếp tục cuộc trò chuyện.';

  @override
  String get askUserCardCancelled => 'Đã hủy câu hỏi';

  @override
  String askUserCardQuestionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hỏi $count câu',
      one: 'Hỏi 1 câu',
    );
    return '$_temp0';
  }

  @override
  String tokenDetailSpeed(String value) {
    return '$value tok/s';
  }

  @override
  String tokenDetailDuration(String value) {
    return '${value}s';
  }

  @override
  String tokenDetailTotalTokens(String count) {
    return '$count token';
  }

  @override
  String get debugPageTitle => 'Gỡ lỗi';

  @override
  String get debugPageConversationToolsTitle => 'Công cụ cuộc trò chuyện';

  @override
  String get debugPageCreateOversizedConversationButton =>
      'Tạo cuộc trò chuyện quá lớn (30 MB)';

  @override
  String get debugPageCreateManyMessagesConversationButton =>
      'Tạo cuộc trò chuyện 1024 tin nhắn';

  @override
  String get debugPageCreateDailyMixedMarkdownConversationButton =>
      'Tạo 3000 tin nhắn Markdown hỗn hợp thường ngày';

  @override
  String get debugPageCreateLongReasoningConversationButton =>
      'Tạo cuộc trò chuyện suy luận dài (128 tin nhắn)';

  @override
  String get debugPageCreatingButton => 'Đang tạo...';

  @override
  String get debugPageCreatingOversizedConversation =>
      'Đang tạo cuộc trò chuyện quá lớn 30 MB...';

  @override
  String get debugPageCreatingManyMessagesConversation =>
      'Đang tạo cuộc trò chuyện 1024 tin nhắn...';

  @override
  String get debugPageCreatingDailyMixedMarkdownConversation =>
      'Đang tạo cuộc trò chuyện 3000 tin nhắn Markdown hỗn hợp thường ngày...';

  @override
  String get debugPageCreatingLongReasoningConversation =>
      'Đang tạo cuộc trò chuyện gỡ lỗi suy luận dài...';

  @override
  String get debugPageNoCurrentAssistant =>
      'Chưa có trợ lý hiện tại. Hãy tạo hoặc chọn một trợ lý trước.';

  @override
  String debugPageConversationCreated(int count) {
    return 'Đã tạo cuộc trò chuyện gỡ lỗi với $count tin nhắn.';
  }

  @override
  String debugPageCreateConversationFailed(String error) {
    return 'Không thể tạo cuộc trò chuyện gỡ lỗi: $error';
  }

  @override
  String debugPageOversizedConversationTitle(int sizeMB) {
    return 'Kiểm thử cuộc trò chuyện quá lớn ($sizeMB MB)';
  }

  @override
  String debugPageManyMessagesConversationTitle(int count) {
    return 'Kiểm thử cuộc trò chuyện $count tin nhắn';
  }

  @override
  String debugPageDailyMixedMarkdownConversationTitle(int count) {
    return 'Kiểm thử $count tin nhắn Markdown hỗn hợp thường ngày';
  }

  @override
  String debugPageLongReasoningConversationTitle(int count) {
    return 'Kiểm thử suy luận dài $count tin nhắn';
  }

  @override
  String get debugPageOversizedConversationSeedText =>
      'Đây là văn bản gỡ lỗi dài dùng để tái hiện tình trạng kết xuất chậm trong các cuộc trò chuyện quá lớn. Văn bản gồm nội dung lặp lại kiểu Markdown, dấu câu, nội dung CJK và từ thông thường để đánh giá hiệu năng kết xuất, lưu trữ và cuộn trong cuộc trò chuyện.';

  @override
  String debugPageManyMessagesSeedText(String role, int index) {
    return 'Tin nhắn $role #$index: mẫu gỡ lỗi ngẫu nhiên nhanh để kiểm tra kết xuất danh sách, độ ổn định khi cuộn, nhóm tin nhắn và hiệu năng lịch sử cuộc trò chuyện.';
  }

  @override
  String get migrationIntroTitle => 'Nâng cấp kho lưu trữ trò chuyện';

  @override
  String get migrationIntroSubtitle =>
      'Kelivo đang chuyển lịch sử trò chuyện sang cơ sở dữ liệu SQLite nhanh hơn. Quá trình nâng cấp chạy trước khi ứng dụng mở để dữ liệu của bạn luôn nhất quán.';

  @override
  String get migrationBackupNote =>
      'Trước khi di chuyển, Kelivo xuất một bản sao lưu ZIP gồm cài đặt, lịch sử trò chuyện và tệp cục bộ.';

  @override
  String get migrationPerformanceNote =>
      'Sau khi di chuyển, việc khởi động, tải lịch sử và tìm kiếm sẽ dùng chỉ mục SQLite để các cuộc trò chuyện dài hoạt động mượt hơn.';

  @override
  String get migrationSourceDatabaseLabel => 'Hive';

  @override
  String get migrationTargetDatabaseLabel => 'SQLite';

  @override
  String get migrationChooseFolderButton => 'Chọn thư mục và sao lưu';

  @override
  String get migrationSaveBackupButton => 'Lưu tệp ZIP sao lưu';

  @override
  String get migrationStartWithoutBackupButton => 'Di chuyển mà không sao lưu';

  @override
  String get migrationSkipChatsJsonOption => 'Bỏ qua chats.json';

  @override
  String get migrationSkipChatsJsonDescription =>
      'Vẫn sao lưu các tệp Hive gốc, cài đặt và tệp cục bộ. Nên dùng với lịch sử trò chuyện rất lớn.';

  @override
  String get migrationSkipBackupOption => 'Bỏ qua bản sao lưu này';

  @override
  String get migrationSkipBackupDescription =>
      'Chỉ chọn nếu bạn đã có bản sao lưu đã được xác minh. Quá trình di chuyển sẽ bắt đầu ngay.';

  @override
  String get migrationBackingUpTitle => 'Đang sao lưu';

  @override
  String get migrationBackingUpSubtitle =>
      'Đang xuất cài đặt, lịch sử trò chuyện, tệp đã tải lên, hình ảnh và phông chữ. Giữ Kelivo mở cho đến khi hoàn tất.';

  @override
  String get migrationMigratingTitle => 'Đang di chuyển sang SQLite';

  @override
  String get migrationMigratingSubtitle =>
      'Đang ghi cuộc trò chuyện và tin nhắn theo lô để lịch sử lớn không làm quá tải bộ nhớ. Giữ Kelivo ở nền trước cho đến khi di chuyển xong.';

  @override
  String migrationBackingUpDetail(String fileName) {
    return 'Đang sao lưu $fileName';
  }

  @override
  String migrationMigratingDetail(int count) {
    return 'Đã di chuyển $count tin nhắn';
  }

  @override
  String get migrationMigratingPrepareDetail =>
      'Đang chuẩn bị cơ sở dữ liệu SQLite';

  @override
  String get migrationMigratingToolEventsDetail =>
      'Đang di chuyển bản ghi công cụ';

  @override
  String get migrationMigratingValidateDetail =>
      'Đang xác thực dữ liệu đã di chuyển';

  @override
  String get migrationBackupReadyDetail => 'Tệp ZIP sao lưu đã sẵn sàng';

  @override
  String get migrationSavingBackupZipDetail => 'Đang lưu tệp ZIP sao lưu';

  @override
  String get migrationBackupFileSavedTitle => 'Đã lưu tệp ZIP sao lưu';

  @override
  String get migrationChecklistBackupFiles => 'Xuất tệp ZIP sao lưu Hive';

  @override
  String get migrationChecklistPrepareSqlite => 'Chuẩn bị cơ sở dữ liệu SQLite';

  @override
  String get migrationChecklistMigrateMessages =>
      'Di chuyển cuộc trò chuyện và tin nhắn';

  @override
  String get migrationChecklistMigrateToolEvents => 'Di chuyển bản ghi công cụ';

  @override
  String get migrationChecklistValidate => 'Xác thực dữ liệu đã di chuyển';

  @override
  String get migrationStepBackup => 'Bản sao lưu';

  @override
  String get migrationStepMigrate => 'Di chuyển';

  @override
  String get migrationStepComplete => 'Hoàn tất';

  @override
  String get migrationCompleteTitle => 'Nâng cấp hoàn tất';

  @override
  String get migrationCompleteSubtitle =>
      'Lịch sử trò chuyện của bạn hiện được lưu trong SQLite. Khởi động lại Kelivo để vào ứng dụng đã nâng cấp.';

  @override
  String get migrationConversationCount => 'Cuộc trò chuyện';

  @override
  String get migrationMessageCount => 'Tin nhắn';

  @override
  String get migrationConvertedCount => 'Đã chuyển đổi';

  @override
  String get migrationMalformedCount => 'Sai định dạng';

  @override
  String get migrationMissingFilesCount => 'Tệp bị thiếu';

  @override
  String get migrationRestartButton => 'Khởi động lại Kelivo';

  @override
  String get migrationFailedTitle => 'Di chuyển thất bại';

  @override
  String get migrationFailedSubtitle =>
      'Dữ liệu Hive gốc vẫn nguyên vẹn. Mọi bản sao lưu đã hoàn tất trước đó vẫn không thay đổi. Xem lý do bên dưới rồi thử lại.';

  @override
  String get migrationUnknownError => 'Lỗi di chuyển không xác định.';

  @override
  String get migrationFailureLogTitle => 'Nhật ký lỗi';

  @override
  String get migrationRetryButton => 'Thử di chuyển lại';

  @override
  String get migrationSkipButton => 'Bỏ qua di chuyển và bắt đầu mới';

  @override
  String get migrationSkipDialogTitle => 'Bỏ qua di chuyển?';

  @override
  String get migrationSkipDialogMessage =>
      'Kelivo sẽ khởi động với cơ sở dữ liệu trò chuyện trống. Lịch sử trò chuyện cũ vẫn nằm trên đĩa (được đổi tên với hậu tố .retired) nhưng sẽ KHÔNG được di chuyển và sẽ không xuất hiện trong ứng dụng. Hãy dùng tệp ZIP sao lưu nếu cần khôi phục sau này.';

  @override
  String get migrationSkipDialogCancel => 'Hủy';

  @override
  String get migrationSkipDialogConfirm => 'Bỏ qua và bắt đầu mới';

  @override
  String get migrationChatsExportDegradedNote =>
      'Đã bỏ qua việc xuất chats.json do lỗi. Tệp ZIP sao lưu vẫn chứa các tệp Hive thô với toàn bộ lịch sử trò chuyện của bạn.';

  @override
  String get timelineJumpToLatest => 'Chuyển đến mới nhất';

  @override
  String largeContentShowMore(int count) {
    return 'Hiện thêm $count dòng';
  }

  @override
  String get largeContentCollapse => 'Thu gọn';

  @override
  String get imageSettingsPageTitle => 'Xử lý hình ảnh';

  @override
  String get imageSettingsPageEditSectionTitle => 'Chỉnh sửa';

  @override
  String get imageSettingsPageQualitySectionTitle => 'Chất lượng ảnh tải lên';

  @override
  String get imageSettingsPageQualityOriginal => 'Ảnh gốc';

  @override
  String get imageSettingsPageQualityOriginalSubtitle =>
      'Không nén; tải lên nguyên bản';

  @override
  String get imageSettingsPageQualityHigh => 'Chất lượng cao';

  @override
  String get imageSettingsPageQualityHighSubtitle =>
      'Cạnh dài 2048 px · chất lượng 90';

  @override
  String get imageSettingsPageQualityBalanced => 'Cân bằng';

  @override
  String get imageSettingsPageQualityBalancedSubtitle =>
      'Cạnh dài 1568 px · chất lượng 85';

  @override
  String get imageSettingsPageQualitySaver => 'Tiết kiệm dữ liệu';

  @override
  String get imageSettingsPageQualitySaverSubtitle =>
      'Cạnh dài 1024 px · chất lượng 70';

  @override
  String get imageSettingsPageQualityCustom => 'Tùy chỉnh';

  @override
  String get imageSettingsPageQualityCustomSubtitle => 'Chọn chất lượng nén';

  @override
  String get imageSettingsPageCustomQualityTitle => 'Chất lượng nén';

  @override
  String get imageSettingsPageCompressTransparentTitle =>
      'Nén ảnh trong suốt và ảnh động';

  @override
  String get imageSettingsPageCompressTransparentSubtitle =>
      'Khi bật, ảnh PNG trong suốt, GIF và các định dạng tương tự sẽ được nén; vùng trong suốt chuyển thành màu trắng và ảnh động chỉ giữ lại khung hình đầu tiên.';

  @override
  String get imageSettingsPageFooter =>
      'Ảnh được nén khi thêm vào. Ảnh đã lưu hoặc đã gửi trước đó không bị ảnh hưởng. Ảnh nén được gửi dưới dạng tệp JPEG.';

  @override
  String get imageSettingsPageSendSectionTitle => 'Gửi';

  @override
  String get imageSettingsPageMarkdownImageLinksTitle =>
      'Gửi liên kết ảnh Markdown dưới dạng ảnh';

  @override
  String get imageSettingsPageMarkdownImageLinksSubtitle =>
      'Khi bật, liên kết ![alt](url) trong nội dung tin nhắn sẽ được gửi tới mô hình thị giác dưới dạng ảnh. Khi tắt, liên kết vẫn là văn bản thuần túy. Ảnh bạn tự đính kèm luôn được gửi dưới dạng ảnh.';

  @override
  String get memoryTraceSettingsTitle => 'Theo dõi quy trình';

  @override
  String get memoryTraceSettingsSubtitle =>
      'Kiểm tra từng bước của mỗi lượt xử lý bộ nhớ nền';

  @override
  String get memoryTracePageTitle => 'Theo dõi quy trình bộ nhớ';

  @override
  String get memoryTraceRecordingSection => 'Ghi lại';

  @override
  String get memoryTraceToggleTitle => 'Ghi lại quá trình xử lý';

  @override
  String get memoryTraceToggleSubtitle =>
      'Chỉ giữ lời nhắc, phản hồi và thay đổi của các lượt chạy nền gần đây trong bộ nhớ';

  @override
  String get memoryTraceRunsSection => 'Lượt chạy gần đây';

  @override
  String get memoryTraceEmptyTitle => 'Chưa có bản ghi theo dõi';

  @override
  String get memoryTraceEmptySubtitle =>
      'Bản ghi theo dõi sẽ xuất hiện ở đây sau khi quy trình bộ nhớ nền chạy.';

  @override
  String get memoryTraceDisabledTitle => 'Đã tắt ghi';

  @override
  String get memoryTraceDisabledSubtitle =>
      'Bật ghi để ghi lại lượt xử lý bộ nhớ nền tiếp theo.';

  @override
  String get memoryTraceClearAction => 'Xóa';

  @override
  String get memoryTraceClearSheetTitle => 'Xóa bản ghi theo dõi';

  @override
  String get memoryTraceClearSheetMessage =>
      'Thao tác này xóa mọi bản ghi theo dõi đã lưu. Các bản ghi không bao giờ được ghi vào đĩa, nên không dữ liệu nào khác bị ảnh hưởng.';

  @override
  String get memoryTraceClearConfirm => 'Xóa bản ghi theo dõi';

  @override
  String get memoryTraceCancel => 'Hủy';

  @override
  String get memoryTraceClearedToast => 'Đã xóa bản ghi theo dõi';

  @override
  String get memoryTraceCopyAction => 'Sao chép';

  @override
  String get memoryTraceCopiedToast => 'Đã sao chép vào bộ nhớ tạm';

  @override
  String get memoryTraceTriggerAuto => 'Tự động';

  @override
  String get memoryTraceTriggerManual => 'Thủ công';

  @override
  String get memoryTraceTriggerTool => 'Lượt gọi công cụ';

  @override
  String get memoryTraceTriggerSummary => 'Tóm tắt';

  @override
  String get memoryTraceScopeAssistant => 'Trợ lý';

  @override
  String get memoryTraceScopeGlobal => 'Toàn cục';

  @override
  String get memoryTraceStepGatekeeper => 'Kiểm tra điều kiện';

  @override
  String get memoryTraceStepExtract => 'Trích xuất';

  @override
  String get memoryTraceStepSmartAdd => 'Thêm thông minh';

  @override
  String get memoryTraceStepDistiller => 'Chắt lọc hồ sơ';

  @override
  String get memoryTraceStepSummary => 'Tóm tắt cuộc trò chuyện';

  @override
  String get memoryTraceStepChatSearch => 'Nhớ lại cuộc trò chuyện trước';

  @override
  String get memoryTraceStepTool => 'Công cụ bộ nhớ';

  @override
  String get memoryTraceStatusSuccess => 'Thành công';

  @override
  String get memoryTraceStatusFailed => 'Thất bại';

  @override
  String get memoryTraceStatusSkipped => 'Đã bỏ qua';

  @override
  String get memoryTraceStatusRunning => 'Đang chạy';

  @override
  String get memoryTraceOutcomeAdvanced => 'Đã tăng mốc xử lý';

  @override
  String get memoryTraceOutcomeHeld => 'Giữ nguyên mốc xử lý';

  @override
  String get memoryTraceOutcomeForced => 'Buộc tăng mốc xử lý';

  @override
  String get memoryTraceDetailTitle => 'Chi tiết bản ghi theo dõi';

  @override
  String get memoryTraceSectionOverview => 'Tổng quan';

  @override
  String get memoryTraceSectionPrompt => 'Lời nhắc';

  @override
  String get memoryTraceSectionResponse => 'Phản hồi thô';

  @override
  String get memoryTraceSectionParsed => 'Kết quả đã phân tích';

  @override
  String get memoryTraceSectionMutations => 'Thay đổi đã áp dụng';

  @override
  String get memoryTraceFieldTime => 'Bắt đầu';

  @override
  String get memoryTraceFieldDuration => 'Thời lượng';

  @override
  String get memoryTraceFieldTrigger => 'Trình kích hoạt';

  @override
  String get memoryTraceFieldScope => 'Phạm vi';

  @override
  String get memoryTraceFieldConversation => 'Cuộc trò chuyện';

  @override
  String get memoryTraceFieldAssistant => 'Trợ lý';

  @override
  String get memoryTraceFieldWindow => 'Cửa sổ';

  @override
  String get memoryTraceFieldWatermark => 'Mốc xử lý';

  @override
  String get memoryTraceFieldOutcome => 'Kết quả';

  @override
  String get memoryTraceFieldError => 'Lỗi';

  @override
  String get memoryTraceMutationCreated => 'Đã tạo';

  @override
  String get memoryTraceMutationMerged => 'Đã hợp nhất';

  @override
  String get memoryTraceMutationEdited => 'Đã chỉnh sửa';

  @override
  String get memoryTraceMutationArchived => 'Đã lưu trữ';

  @override
  String get memoryTraceMutationLinked => 'Đã liên kết';

  @override
  String get memoryTraceMutationProfileWritten => 'Đã ghi trường hồ sơ';

  @override
  String get memoryTraceMutationProfileCleared => 'Đã xóa trường hồ sơ';

  @override
  String get memoryTraceMutationSummary => 'Đã ghi tóm tắt cuộc trò chuyện';

  @override
  String get memoryTraceBefore => 'Trước';

  @override
  String get memoryTraceAfter => 'Sau';

  @override
  String get memoryTraceEmptyValue => '(trống)';

  @override
  String memoryTraceStepsCount(int count) {
    return '$count bước';
  }

  @override
  String memoryTraceMutationsCount(int count) {
    return '$count thay đổi';
  }

  @override
  String memoryTraceRepeatCount(int count) {
    return 'lặp lại $count×';
  }

  @override
  String memoryTraceWindowValue(int size, int start, int end) {
    return '$size tin nhắn · #$start–#$end';
  }

  @override
  String get memoryTraceShowMore => 'Hiện toàn bộ văn bản';

  @override
  String get memoryTraceShowLess => 'Thu gọn';

  @override
  String get messageStyleSettingsPageTitle => 'Kiểu tin nhắn';

  @override
  String get messageStyleSettingsPageReset => 'Đặt lại';

  @override
  String get messageStyleSettingsPageResetConfirm =>
      'Đặt lại mọi tùy chỉnh kiểu tin nhắn?';

  @override
  String get messageStyleSettingsPageCancel => 'Hủy';

  @override
  String get messageStyleSettingsPageLight => 'Sáng';

  @override
  String get messageStyleSettingsPageDark => 'Tối';

  @override
  String get messageStyleSettingsPageDefaultHint =>
      'Kiểu mặc định theo chủ đề hiện tại và không có tùy chọn bổ sung.';

  @override
  String get messageStyleSettingsPageStyleDefaultSubtitle =>
      'Theo chủ đề; không thể tùy chỉnh';

  @override
  String get messageStyleSettingsPageShowAssistantBodyBubble =>
      'Hiển thị bong bóng trả lời của trợ lý';

  @override
  String get messageStyleSettingsPageShowAssistantBodyBubbleSubtitle =>
      'Tắt để hiển thị nội dung trả lời trực tiếp trên nền cuộc trò chuyện';

  @override
  String get messageStyleSettingsPageAssistantFitContent =>
      'Bong bóng trợ lý vừa với nội dung';

  @override
  String get messageStyleSettingsPageAssistantFitContentSubtitle =>
      'Bong bóng trợ lý vừa theo văn bản thay vì chiếm hết chiều ngang hàng';

  @override
  String get messageStyleSettingsPageAssistantSplitParagraphs =>
      'Chia đoạn thành nhiều bong bóng';

  @override
  String get messageStyleSettingsPageAssistantSplitParagraphsSubtitle =>
      'Dòng trống chia câu trả lời của trợ lý thành một bong bóng cho mỗi đoạn';

  @override
  String get messageStyleSettingsPageCustomizeThinkingToolCards =>
      'Tùy chỉnh thẻ suy luận và công cụ';

  @override
  String get messageStyleSettingsPageCustomizeThinkingToolCardsSubtitle =>
      'Tạo giao diện riêng cho suy luận và lượt gọi công cụ';

  @override
  String get messageStyleSettingsPageStyleFrostedSubtitle =>
      'Kính mờ bán trong suốt';

  @override
  String get messageStyleSettingsPageStyleSolidSubtitle =>
      'Nền đặc không trong suốt';

  @override
  String get messageStyleSettingsPageBlur => 'Độ mờ';

  @override
  String get messageStyleSettingsPageBlurHint =>
      'Hiệu ứng mờ áp dụng cho nội dung phía sau bong bóng. Hiệu ứng khó thấy nếu không có hình nền trò chuyện.';

  @override
  String get messageStyleSettingsPageBackgroundColor => 'Nền';

  @override
  String get messageStyleSettingsPageBackgroundOpacity => 'Độ mờ nền';

  @override
  String get messageStyleSettingsPageBorderColor => 'Viền';

  @override
  String get messageStyleSettingsPageBorderOpacity => 'Độ mờ viền';

  @override
  String get messageStyleSettingsPageBorderWidth => 'Độ rộng viền';

  @override
  String get messageStyleSettingsPageTextColor => 'Văn bản';

  @override
  String get messageStyleSettingsPageCornerRadius => 'Bán kính góc bo';

  @override
  String get messageStyleSettingsPagePreviewUser =>
      'Đây là tin nhắn của người dùng';

  @override
  String get messageStyleSettingsPagePreviewAssistant =>
      'Đây là câu trả lời của trợ lý.';

  @override
  String get messageStyleSettingsPagePreviewThinking => 'Đang suy nghĩ';

  @override
  String get messageStyleSettingsPageRoleUser => 'Người dùng';

  @override
  String get messageStyleSettingsPageRoleAssistant => 'Trợ lý';

  @override
  String get messageStyleSettingsPageRoleThinkingTool => 'Thẻ';

  @override
  String get messageStyleSettingsPageRoleAssistantHint =>
      'Các thẻ dịch dùng kiểu của trợ lý. Theo mặc định, các thẻ suy nghĩ và công cụ cũng dùng kiểu này.';

  @override
  String get localSnapshotSectionTitle => 'Bản sao cục bộ';

  @override
  String get localSnapshotEnabledTitle => 'Giữ bản sao cục bộ';

  @override
  String get localSnapshotEnabledSubtitle =>
      'Kelivo định kỳ lưu bản sao cơ sở dữ liệu trên thiết bị này để không chỉ có một bản duy nhất.';

  @override
  String get localSnapshotIntervalTitle => 'Tần suất';

  @override
  String get localSnapshotIntervalAutomatic => 'Tự động';

  @override
  String get localSnapshotIntervalAutomaticDetail =>
      'Mỗi ngày, giảm tần suất khi cơ sở dữ liệu lớn hơn';

  @override
  String localSnapshotIntervalDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Mỗi $days ngày',
      one: 'Mỗi ngày',
    );
    return '$_temp0';
  }

  @override
  String get localSnapshotKeepTitle => 'Số bản sao cần giữ';

  @override
  String localSnapshotKeepValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bản sao',
      one: '1 bản sao',
    );
    return '$_temp0';
  }

  @override
  String get localSnapshotKeepSubtitle =>
      'Thêm một bản của tuần trước và một bản của tháng trước để vẫn có thể khôi phục khi phát hiện sự cố muộn.';

  @override
  String get localSnapshotKeepWeekly => 'Giữ một bản của tuần trước';

  @override
  String get localSnapshotKeepMonthly => 'Giữ một bản của tháng trước';

  @override
  String get localSnapshotKeepProtectedNote =>
      'Dù đặt giới hạn nào, bản sao gần nhất vẫn còn dữ liệu cũng không bao giờ bị xóa tự động.';

  @override
  String get localSnapshotMaximumTitle => 'Giới hạn dung lượng';

  @override
  String get localSnapshotMaximumUnlimited => 'Không giới hạn';

  @override
  String get localSnapshotAnnounceTitle => 'Thông báo khi đã lưu bản sao';

  @override
  String get localSnapshotAnnounceSubtitle =>
      'Mọi lỗi đều được thông báo. Tùy chọn này chỉ thêm thông báo ngắn khi thành công.';

  @override
  String get localSnapshotTakeNow => 'Lưu bản sao ngay';

  @override
  String get localSnapshotManageCopies => 'Quản lý bản sao';

  @override
  String localSnapshotUsage(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bản sao',
      one: '1 bản sao',
      zero: 'Chưa có bản sao',
    );
    return '$_temp0 · $size';
  }

  @override
  String get localSnapshotStatusNever => 'Chưa lưu bản sao nào';

  @override
  String localSnapshotStatusSuccess(String when) {
    return 'Bản sao gần nhất $when';
  }

  @override
  String localSnapshotStatusFailure(String when, String reason) {
    return 'Lần thử gần nhất thất bại $when: $reason';
  }

  @override
  String get localSnapshotStatusSkippedSpace =>
      'Đã bỏ qua: thiết bị này không đủ dung lượng trống';

  @override
  String get localSnapshotStatusUnchanged =>
      'Không có thay đổi nào kể từ bản sao gần nhất';

  @override
  String get localSnapshotCopiesTitle => 'Bản sao cục bộ';

  @override
  String get localSnapshotCopiesEmpty => 'Chưa có bản sao cục bộ';

  @override
  String get localSnapshotCopiesEmptyHint =>
      'Bản sao được tự động lưu khi dữ liệu thay đổi và luôn được lưu trước khi khôi phục.';

  @override
  String get localSnapshotCopiesScopeNote =>
      'Bản sao cục bộ chỉ nằm trên thiết bị này. Chúng chỉ bảo vệ dữ liệu trong ứng dụng khỏi hư hỏng, không bảo vệ khi mất thiết bị hoặc gỡ cài đặt Kelivo — hãy dùng bản sao lưu WebDAV hoặc S3 cho các trường hợp đó.';

  @override
  String get localSnapshotOriginAutomatic => 'Tự động';

  @override
  String get localSnapshotOriginManual => 'Do bạn lưu';

  @override
  String get localSnapshotOriginBeforeRestore => 'Trước khi khôi phục';

  @override
  String get localSnapshotKindRecovered => 'Được giữ lại khi phục hồi';

  @override
  String localSnapshotCopyContents(int conversations, int messages) {
    String _temp0 = intl.Intl.pluralLogic(
      conversations,
      locale: localeName,
      other: '$conversations cuộc trò chuyện',
      one: '1 cuộc trò chuyện',
    );
    String _temp1 = intl.Intl.pluralLogic(
      messages,
      locale: localeName,
      other: '$messages tin nhắn',
      one: '1 tin nhắn',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get localSnapshotViewChats => 'Xem các cuộc trò chuyện';

  @override
  String get localSnapshotSearchTitles => 'Tìm tiêu đề cuộc trò chuyện';

  @override
  String get localSnapshotChooseChat =>
      'Chọn một cuộc trò chuyện để đọc tin nhắn';

  @override
  String get localSnapshotEmptyChat => 'Cuộc trò chuyện này không có tin nhắn';

  @override
  String get localSnapshotNoText => 'Không có văn bản để xem trước';

  @override
  String get localSnapshotPreviewTooNew =>
      'Cập nhật Kelivo để xem bản sao này.';

  @override
  String get localSnapshotPreviewInvalid => 'Không thể xác minh bản sao này.';

  @override
  String get localSnapshotCopyPinned => 'Đã giữ';

  @override
  String get localSnapshotActionRestore => 'Khôi phục';

  @override
  String get localSnapshotRestoreAll => 'Khôi phục toàn bộ';

  @override
  String get localSnapshotActionExport => 'Xuất';

  @override
  String get localSnapshotActionDelete => 'Xóa';

  @override
  String get localSnapshotActionPin => 'Giữ bản sao này';

  @override
  String get localSnapshotActionUnpin => 'Ngừng giữ';

  @override
  String get localSnapshotRestoreTitle => 'Khôi phục bản sao này?';

  @override
  String localSnapshotRestoreMessage(String when) {
    return 'Các cuộc trò chuyện và cài đặt hiện tại sẽ bị thay thế bằng bản sao từ $when. Hệ thống sẽ lưu một bản sao của các cuộc trò chuyện và cài đặt hiện tại trước. Bản nháp chưa gửi không nằm trong bản sao và sẽ bị xóa.';
  }

  @override
  String get localSnapshotRestorePreparing => 'Đang chuẩn bị bản sao';

  @override
  String get localSnapshotDeleteTitle => 'Xóa bản sao này?';

  @override
  String get localSnapshotDeleteMessage =>
      'Bản sao này sẽ bị xóa vĩnh viễn khỏi thiết bị. Mọi dữ liệu trong bản sao mà cơ sở dữ liệu hiện tại không có sẽ bị mất.';

  @override
  String get localSnapshotDeleteLastWarning =>
      'Đây là bản sao duy nhất vẫn còn dữ liệu.';

  @override
  String get localSnapshotExportPreparing => 'Đang chuẩn bị xuất';

  @override
  String get localSnapshotExportDone => 'Đã xuất bản sao';

  @override
  String localSnapshotExportFailed(String reason) {
    return 'Không thể xuất bản sao: $reason';
  }

  @override
  String get localSnapshotTakeDone => 'Đã lưu bản sao';

  @override
  String localSnapshotTakeFailed(String reason) {
    return 'Không thể lưu bản sao: $reason';
  }

  @override
  String get localSnapshotDeleteDone => 'Đã xóa bản sao';

  @override
  String get localSnapshotBusyMessage => 'Một tác vụ sao lưu khác đang chạy';

  @override
  String get localSnapshotRunInBackground => 'Tiếp tục ở chế độ nền';

  @override
  String get localSnapshotRunningInBackground =>
      'Đang lưu bản sao ở chế độ nền';

  @override
  String startupRecoveryLocalCopiesAvailable(int count, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bản sao cục bộ',
      one: '1 bản sao cục bộ',
    );
    return 'Thiết bị này vẫn còn $_temp0, bản gần nhất từ $when. Đặt lại sẽ không xóa chúng — sau khi khởi động lại, bạn có thể khôi phục một bản từ Cài đặt › Sao lưu › Bản sao cục bộ.';
  }

  @override
  String startupRecoveryRecoveredCopiesDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bản sao cơ sở dữ liệu',
      one: '1 bản sao cơ sở dữ liệu',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'những bản sao đó',
      one: 'bản sao đó',
    );
    String _temp2 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'những bản sao này',
      one: 'bản sao này',
    );
    return 'Thiết bị cũng còn $_temp0 được tách ra trong lần sửa chữa trước, và việc đặt lại SẼ xóa vĩnh viễn $_temp1. Hãy xuất dữ liệu trước nếu bạn muốn giữ $_temp2.';
  }

  @override
  String get toolSchemaSettingsPageTitle => 'Mô tả công cụ';

  @override
  String get toolSchemaSettingsGroupSearch => 'Tìm kiếm';

  @override
  String get toolSchemaSettingsGroupImages => 'Hình ảnh';

  @override
  String get toolSchemaSettingsGroupMemory => 'Bộ nhớ';

  @override
  String get toolSchemaSettingsGroupLocal => 'Công cụ thiết bị';

  @override
  String get toolSchemaSettingsModified => 'Đã sửa';

  @override
  String get toolSchemaSettingsResetDefault => 'Khôi phục mặc định';

  @override
  String get toolSchemaSettingsResetAll => 'Khôi phục tất cả về mặc định';

  @override
  String get toolSchemaSettingsResetAllTitle => 'Khôi phục tất cả về mặc định?';

  @override
  String get toolSchemaSettingsResetAllMessage =>
      'Thao tác này khôi phục mọi mô tả công cụ tích hợp về mặc định của ứng dụng. Nội dung tùy chỉnh của bạn sẽ bị mất.';

  @override
  String get toolSchemaSettingsResetAllConfirm => 'Khôi phục';

  @override
  String toolSchemaSettingsParamDescriptions(int count) {
    return 'Mô tả tham số ($count)';
  }

  @override
  String get toolSchemaSettingsMemoryLangNote =>
      'Mô tả mặc định của công cụ bộ nhớ thay đổi theo ngôn ngữ lời nhắc bộ nhớ. Mô tả tùy chỉnh chỉ được lưu một lần cho mỗi công cụ và sẽ không đổi khi bạn thay đổi ngôn ngữ đó.';

  @override
  String get toolSchemaSettingsDescriptionLabel => 'Mô tả';

  @override
  String get toolSchemaSettingsToolName => 'Tên công cụ';

  @override
  String get toolSchemaEditorPageTitle => 'Chỉnh sửa mô tả';

  @override
  String get toolSchemaSettingsCancel => 'Hủy';

  @override
  String get workspaceFileNotAvailable => 'Tệp không khả dụng';

  @override
  String get workspaceTerminalNotAvailable => 'Terminal không khả dụng';

  @override
  String get workspacePreviewCopyPath => 'Sao chép đường dẫn';

  @override
  String get workspacePreviewShare => 'Chia sẻ';

  @override
  String get workspacePreviewOpenExternally => 'Mở bằng ứng dụng bên ngoài';

  @override
  String get workspacePreviewOpenWith => 'Mở bằng…';

  @override
  String get workspacePreviewFileTooLarge =>
      'Tệp này quá lớn để xem trước. Hãy mở bằng ứng dụng bên ngoài.';

  @override
  String get workspacePreviewEdit => 'Chỉnh sửa';

  @override
  String get workspaceEditorUnsaved => 'Có thay đổi chưa lưu';

  @override
  String workspaceEditorLeavePrompt(String name) {
    return 'Lưu các thay đổi trong $name trước khi rời đi?';
  }

  @override
  String get workspaceEditorKeepEditing => 'Tiếp tục chỉnh sửa';

  @override
  String get workspaceEditorDiscard => 'Bỏ thay đổi';

  @override
  String get workspaceEditorConflict => 'Tệp trên đĩa đã thay đổi';

  @override
  String get workspaceEditorConflictMessage =>
      'Bản nháp của bạn vẫn an toàn. Hãy lưu một bản sao riêng hoặc tải tệp hiện tại và bỏ các thay đổi của bạn.';

  @override
  String get workspaceEditorSaveCopy => 'Lưu bản sao';

  @override
  String get workspaceEditorReload => 'Tải phiên bản mới nhất';

  @override
  String get workspaceEditorLargePreview =>
      'Tệp lớn và văn bản dài chỉ có thể xem trước.';

  @override
  String get workspaceEditorEncoding =>
      'Văn bản có kiểu mã hóa này chỉ hỗ trợ xem trước.';

  @override
  String get workspaceEditorReadOnly => 'Vị trí chỉ đọc';

  @override
  String get workspacePreviewSource => 'Mã nguồn';

  @override
  String get workspacePreviewRendered => 'Đã kết xuất';

  @override
  String get workspacePreviewFileName => 'Tên';

  @override
  String get workspacePreviewFileSize => 'Kích thước';

  @override
  String get workspacePreviewFileModified => 'Thời gian sửa';

  @override
  String get workspacePreviewPathCopied => 'Đã sao chép đường dẫn';

  @override
  String workspacePreviewLineCount(int count) {
    return '$count dòng';
  }

  @override
  String get workspaceFilesSort => 'Sắp xếp';

  @override
  String get workspaceFilesSortName => 'Tên';

  @override
  String get workspaceFilesSortModified => 'Thời gian sửa';

  @override
  String get workspaceFilesSortSize => 'Kích thước';

  @override
  String get workspaceFilesSortAscending => 'Tăng dần';

  @override
  String get workspaceFilesSortDescending => 'Giảm dần';

  @override
  String get workspaceFilesShowHidden => 'Hiện các tệp ẩn';

  @override
  String get workspaceFilesHideHidden => 'Ẩn các tệp ẩn';

  @override
  String get workspaceFilesRefresh => 'Làm mới';

  @override
  String get workspaceFilesNewFolder => 'Thư mục mới';

  @override
  String get workspaceFilesNewFile => 'Tệp mới';

  @override
  String get workspaceFilesImport => 'Nhập';

  @override
  String get workspaceFilesExport => 'Xuất';

  @override
  String get workspaceFilesExportFolder => 'Xuất thư mục';

  @override
  String get workspaceFilesEmpty => 'Thư mục này trống';

  @override
  String get workspaceFilesError => 'Không thể tải các tệp này';

  @override
  String get workspaceFilesRetry => 'Thử lại';

  @override
  String get workspaceFilesPreview => 'Xem trước';

  @override
  String get workspaceFilesRename => 'Đổi tên';

  @override
  String get workspaceFilesMove => 'Di chuyển';

  @override
  String get workspaceFilesDelete => 'Xóa';

  @override
  String get workspaceFilesShare => 'Chia sẻ';

  @override
  String get workspaceFilesCopyPath => 'Sao chép đường dẫn';

  @override
  String get workspaceFilesExportItem => 'Xuất';

  @override
  String get workspaceFilesNameLabel => 'Tên';

  @override
  String get workspaceFilesNameHint => 'Nhập tên';

  @override
  String get workspaceFilesCreate => 'Tạo';

  @override
  String get workspaceFilesCancel => 'Hủy';

  @override
  String get workspaceFilesConfirm => 'Xác nhận';

  @override
  String get workspaceFilesSave => 'Lưu';

  @override
  String get workspaceFilesDeleteTitle => 'Xóa mục này?';

  @override
  String workspaceFilesDeleteMessage(String name) {
    return 'Xóa $name?';
  }

  @override
  String workspaceFilesDeleteFolderMessage(String name) {
    return 'Xóa thư mục $name và toàn bộ nội dung bên trong?';
  }

  @override
  String get workspaceFilesMoveTitle => 'Di chuyển vào thư mục';

  @override
  String get workspaceFilesMoveHere => 'Di chuyển vào đây';

  @override
  String get workspaceFilesPathCopied => 'Đã sao chép đường dẫn';

  @override
  String get workspaceFilesInvalidName => 'Tên này không hợp lệ';

  @override
  String get workspaceFilesInvalidPath => 'Đường dẫn đó nằm ngoài thư mục này';

  @override
  String workspaceFilesOperationFailed(String error) {
    return 'Không thể hoàn tất thao tác: $error';
  }

  @override
  String get workspaceFilesActions => 'Thao tác';

  @override
  String get workspaceFilesMore => 'Thêm';

  @override
  String get workspaceFilesJustNow => 'Vừa xong';

  @override
  String workspaceFilesMinutesAgo(int count) {
    return '$count phút trước';
  }

  @override
  String workspaceFilesHoursAgo(int count) {
    return '$count giờ trước';
  }

  @override
  String workspaceFilesDaysAgo(int count) {
    return '$count ngày trước';
  }

  @override
  String get workspaceFilesPanelTitle => 'Tệp của cuộc trò chuyện';

  @override
  String get workspaceFilesTabAttachments => 'Tệp đính kèm';

  @override
  String get workspaceFilesTabOutputs => 'Đầu ra';

  @override
  String get workspaceFilesTabWorkspace => 'Không gian làm việc';

  @override
  String get workspaceFilesNoWorkspaceBound =>
      'Chưa liên kết không gian làm việc';

  @override
  String get workspaceFilesKindManaged => 'Được quản lý';

  @override
  String get workspaceFilesKindLinked => 'Đã liên kết';

  @override
  String get workspaceFilesMissingWorkspace =>
      'Không tìm thấy không gian làm việc';

  @override
  String get workspaceFilesClose => 'Đóng';

  @override
  String get workspacesTitle => 'Không gian làm việc';

  @override
  String get workspacesCreate => 'Tạo';

  @override
  String get workspacesCreateTitle => 'Không gian làm việc mới';

  @override
  String get workspacesNameLabel => 'Tên';

  @override
  String get workspacesNameHint => 'Tên không gian làm việc';

  @override
  String get workspacesLinkFolder => 'Liên kết thư mục';

  @override
  String get workspacesEmpty => 'Chưa có không gian làm việc nào';

  @override
  String get workspacesEmptyCta => 'Tạo không gian làm việc';

  @override
  String get workspacesSettings => 'Cài đặt';

  @override
  String get workspacesOpenFiles => 'Mở tệp';

  @override
  String get workspacesLastUsedNever => 'Chưa từng sử dụng';

  @override
  String workspacesLastUsed(String when) {
    return 'Dùng lần cuối $when';
  }

  @override
  String get workspacesDeleteTitle => 'Xóa không gian làm việc này?';

  @override
  String workspacesDeleteMessage(String name) {
    return 'Xóa không gian làm việc $name?';
  }

  @override
  String get workspacesDeleteAlsoFiles => 'Xóa cả tệp';

  @override
  String get workspacesUnlinkTitle => 'Hủy liên kết không gian làm việc này?';

  @override
  String workspacesUnlinkMessage(String name) {
    return 'Hủy liên kết $name? Các tệp trên đĩa sẽ được giữ lại.';
  }

  @override
  String get workspacesSettingsTitle => 'Cài đặt không gian làm việc';

  @override
  String get workspacesShellNeedsApproval => 'Hỏi trước khi chạy lệnh shell';

  @override
  String get workspacesDefaultCwd => 'Thư mục làm việc mặc định';

  @override
  String get workspacesDefaultCwdHint => 'Đường dẫn tương đối, ví dụ: src';

  @override
  String get workspacesDefaultCwdInvalid =>
      'Dùng đường dẫn tương đối không chứa ..';

  @override
  String get workspacesCreateManaged => 'Tạo không gian làm việc';

  @override
  String get workspacesLinkExisting => 'Liên kết thư mục hiện có';

  @override
  String get workspacesUnlink => 'Hủy liên kết';

  @override
  String get workspacesItemMore => 'Thao tác với không gian làm việc';

  @override
  String get workspaceToolDenied => 'Đã từ chối';

  @override
  String get workspaceToolTimeout => 'hết thời gian chờ';

  @override
  String get workspaceToolCancelled => 'đã dừng';

  @override
  String get workspaceToolInterrupted => 'đã gián đoạn';

  @override
  String get workspaceToolEnvironmentNotReady =>
      'Chưa cài đặt môi trường sandbox';

  @override
  String get workspaceToolInstall => 'Cài đặt';

  @override
  String get workspaceToolFuzzy => 'gần đúng';

  @override
  String get workspaceToolCreated => 'đã tạo';

  @override
  String get workspaceToolUpdated => 'đã cập nhật';

  @override
  String get workspaceToolTruncated => 'đã cắt ngắn';

  @override
  String get workspaceToolImageTag => 'hình ảnh';

  @override
  String get workspaceToolStdout => 'stdout';

  @override
  String get workspaceToolStderr => 'stderr';

  @override
  String get workspaceToolOpenFullOutput => 'Mở toàn bộ đầu ra';

  @override
  String get workspaceToolChangedFiles => 'Tệp đã thay đổi';

  @override
  String get workspaceToolCancel => 'Hủy';

  @override
  String get workspaceToolCopyCommand => 'Sao chép lệnh';

  @override
  String get workspaceToolCopyOutput => 'Sao chép đầu ra';

  @override
  String get workspaceToolCopyDiff => 'Sao chép diff';

  @override
  String get workspaceToolCopied => 'Đã sao chép';

  @override
  String get workspaceToolDiffTruncated => 'Diff đã bị cắt ngắn';

  @override
  String get workspaceToolOpenPreview => 'Mở bản xem trước';

  @override
  String get workspaceToolNoOutput => 'Không có đầu ra';

  @override
  String get workspaceToolNotAvailable => 'Không khả dụng';

  @override
  String get workspaceToolClose => 'Đóng';

  @override
  String get workspaceToolTitleShell => 'Chạy lệnh';

  @override
  String get workspaceToolTitleReadFile => 'Đọc tệp';

  @override
  String get workspaceToolTitleViewImage => 'Xem hình ảnh';

  @override
  String get workspaceToolTitleWriteFile => 'Ghi tệp';

  @override
  String get workspaceToolTitleEditFile => 'Chỉnh sửa tệp';

  @override
  String get workspaceToolTitleListDir => 'Liệt kê thư mục';

  @override
  String get workspaceToolTitleGlob => 'Tìm tệp';

  @override
  String get workspaceToolTitleGrep => 'Tìm trong tệp';

  @override
  String workspaceToolStepRead(String name) {
    return 'Đọc $name';
  }

  @override
  String workspaceToolStepView(String name) {
    return 'Xem $name';
  }

  @override
  String workspaceToolStepWrite(String name) {
    return 'Ghi $name';
  }

  @override
  String workspaceToolStepEdit(String name) {
    return 'Chỉnh sửa $name';
  }

  @override
  String workspaceToolStepList(String path) {
    return 'Liệt kê $path';
  }

  @override
  String workspaceToolStepGlob(String pattern) {
    return 'Tìm $pattern';
  }

  @override
  String workspaceToolStepGrep(String pattern) {
    return 'Tìm “$pattern”';
  }

  @override
  String get workspaceToolGroupTitle => 'Xem tệp';

  @override
  String workspaceToolGroupSteps(int count) {
    return '$count bước';
  }

  @override
  String get workspaceToolStop => 'Dừng lệnh này';

  @override
  String get workspaceToolWaitingOutput => 'Đang chờ đầu ra…';

  @override
  String workspaceToolShowHiddenLines(int count) {
    return 'Hiện $count dòng bị ẩn';
  }

  @override
  String get workspaceToolApprovalMore => 'Tùy chọn khác';

  @override
  String workspaceToolDurationMin(int minutes) {
    return '$minutes phút';
  }

  @override
  String workspaceToolDurationMinSec(int minutes, int seconds) {
    return '$minutes phút $seconds giây';
  }

  @override
  String workspaceToolCount(int count) {
    return '$count';
  }

  @override
  String workspaceToolMoreFiles(int count) {
    return '+$count';
  }

  @override
  String workspaceToolDurationMs(int ms) {
    return '$ms ms';
  }

  @override
  String workspaceToolDurationSec(String sec) {
    return '$sec giây';
  }

  @override
  String get workspaceEnvTitle => 'Môi trường';

  @override
  String workspaceEnvEngineUbuntu(String version) {
    return 'Ubuntu $version (PRoot)';
  }

  @override
  String workspaceEnvEngineAlpine(String version) {
    return 'Alpine $version (iSH)';
  }

  @override
  String get workspaceEnvEngineNative => 'Shell hệ thống';

  @override
  String get workspaceEnvPhaseNotInstalled => 'Chưa cài đặt';

  @override
  String get workspaceEnvPhaseDownloading => 'Đang tải xuống';

  @override
  String get workspaceEnvPhaseVerifying => 'Đang xác minh';

  @override
  String get workspaceEnvPhaseExtracting => 'Đang giải nén';

  @override
  String get workspaceEnvPhasePatching => 'Đang cấu hình';

  @override
  String get workspaceEnvPhaseReady => 'Sẵn sàng';

  @override
  String get workspaceEnvPhaseError => 'Lỗi';

  @override
  String get workspaceEnvPhaseNeedsRestart => 'Cần khởi động lại';

  @override
  String workspaceEnvMetaLine(String version, String arch) {
    return '$version · $arch';
  }

  @override
  String workspaceEnvInstalledAt(String date) {
    return 'Cài đặt vào $date';
  }

  @override
  String workspaceEnvDiskUsage(String size) {
    return 'Dung lượng sử dụng $size';
  }

  @override
  String workspaceEnvRuntimeReason(String reason) {
    return '$reason';
  }

  @override
  String get workspaceEnvInstall => 'Cài đặt';

  @override
  String get workspaceEnvInstallSubtitleAndroid =>
      'Chọn Ubuntu, Alpine, Debian hoặc nhập ảnh rootfs cục bộ.';

  @override
  String get workspaceEnvInstallSubtitleIos =>
      'Đi kèm sẵn, không cần tải xuống';

  @override
  String get workspaceEnvCancel => 'Hủy';

  @override
  String get workspaceEnvRetry => 'Thử lại';

  @override
  String get workspaceEnvRepair => 'Sửa chữa';

  @override
  String get workspaceEnvReset => 'Đặt lại';

  @override
  String get workspaceEnvResetConfirmTitle => 'Đặt lại môi trường?';

  @override
  String get workspaceEnvResetConfirmBody =>
      'Thao tác này sẽ xóa các gói đã cài đặt và hệ thống tệp sandbox.';

  @override
  String get workspaceEnvCheckForUpdate => 'Kiểm tra bản cập nhật';

  @override
  String get workspaceEnvUpdate => 'Cập nhật';

  @override
  String workspaceEnvAvailableVersion(String version) {
    return 'Có phiên bản $version';
  }

  @override
  String get workspaceEnvUpToDate => 'Bạn đang dùng phiên bản mới nhất';

  @override
  String get workspaceEnvRestartBanner => 'Khởi động lại Kelivo để hoàn tất';

  @override
  String get workspaceEnvDetectingMirrors =>
      'Đang tìm máy chủ nhân bản nhanh nhất…';

  @override
  String workspaceEnvApplyingMirror(String category) {
    return 'Đang áp dụng máy chủ nhân bản $category…';
  }

  @override
  String get workspaceEnvMirrorsSection => 'Máy chủ nhân bản';

  @override
  String get workspaceEnvUseMirror => 'Dùng máy chủ nhân bản';

  @override
  String get workspaceEnvDetect => 'Đo tốc độ';

  @override
  String get workspaceEnvOfficial => 'Chính thức';

  @override
  String get workspaceEnvMirrorsDisabled =>
      'Các thay đổi về máy chủ nhân bản được thực hiện trong sandbox và chỉ khả dụng khi sandbox sẵn sàng.';

  @override
  String workspaceEnvMirrorsDisabledReason(String reason) {
    return 'Các thay đổi về máy chủ nhân bản được thực hiện trong sandbox và hiện không khả dụng: $reason';
  }

  @override
  String get workspaceEnvMirrorDetectTitle => 'Tốc độ máy chủ nhân bản';

  @override
  String workspaceEnvMirrorLatency(int ms) {
    return '$ms ms';
  }

  @override
  String workspaceEnvMirrorFailed(String reason) {
    return '$reason';
  }

  @override
  String get workspaceEnvErrorUnsupportedAbi =>
      'Kiến trúc thiết bị này không được hỗ trợ.';

  @override
  String get workspaceEnvErrorArchitectureMismatch =>
      'Kiến trúc sandbox đã cài đặt không khớp với ứng dụng này. Hãy cài đặt lại sandbox để tiếp tục. Các tệp sandbox hiện có của bạn đã được giữ lại.';

  @override
  String get workspaceEnvErrorProotMissing => 'Thiếu tệp thực thi PRoot.';

  @override
  String get workspaceEnvErrorInsufficientDisk =>
      'Không đủ dung lượng trống để cài đặt sandbox.';

  @override
  String get workspaceEnvErrorInsufficientDiskHint =>
      'Hãy giải phóng thêm dung lượng cho ảnh đã chọn rồi thử lại.';

  @override
  String get workspaceEnvErrorNetwork =>
      'Tải xuống thất bại. Kiểm tra kết nối rồi thử lại.';

  @override
  String get workspaceEnvErrorChecksumMismatch =>
      'Tệp tải xuống đã bị hỏng. Hãy thử lại.';

  @override
  String get workspaceEnvErrorExtractFailed =>
      'Không thể giải nén ảnh sandbox.';

  @override
  String get workspaceEnvErrorCleanupFailed =>
      'Không thể xóa các tệp sandbox cũ. Vui lòng thử lại.';

  @override
  String get workspaceEnvCleanupIncomplete =>
      'Sandbox đã sẵn sàng, nhưng không thể xóa một số tệp cũ. Các tệp này vẫn chiếm dung lượng lưu trữ.';

  @override
  String get workspaceEnvErrorResetFailed =>
      'Không thể hoàn tất đặt lại sandbox. Vui lòng thử lại.';

  @override
  String get workspaceEnvErrorPatchFailed =>
      'Không thể hoàn tất thiết lập sandbox.';

  @override
  String get workspaceEnvErrorRepairInterrupted =>
      'Quá trình sửa chữa sandbox đã bị gián đoạn. Sandbox hiện có vẫn được giữ lại. Hãy thử lại để hoàn tất sửa chữa.';

  @override
  String get workspaceEnvErrorRepairTimeout =>
      'Quá trình sửa chữa sandbox đã hết thời gian chờ. Kiểm tra kết nối mạng rồi thử lại. Sandbox hiện có vẫn được giữ lại.';

  @override
  String get workspaceEnvRepairRestartBanner =>
      'Không thể xác nhận quá trình sửa hộp cát đã dừng trong thời gian quy định. Hãy đóng hoàn toàn rồi mở lại Kelivo trước khi thử lại. Hộp cát hiện có vẫn được giữ nguyên.';

  @override
  String get workspaceEnvErrorCancelled => 'Đã hủy cài đặt.';

  @override
  String get workspaceEnvErrorGeneric => 'Đã xảy ra lỗi khi cài đặt hộp cát.';

  @override
  String get workspaceEnvChipInstall => 'Cài đặt hộp cát';

  @override
  String workspaceEnvChipInstalling(int percent) {
    return 'Đang cài đặt… $percent %';
  }

  @override
  String get workspaceEnvChipInstallingIndeterminate => 'Đang cài đặt…';

  @override
  String get workspaceEnvChipError => 'Lỗi hộp cát';

  @override
  String get workspaceEnvChipRestart => 'Cần khởi động lại';

  @override
  String get workspaceEnvNativeExplanation =>
      'Trên máy tính để bàn, Kelivo dùng shell hệ thống thay vì hộp cát Linux.';

  @override
  String workspaceEnvNativeShellPath(String path) {
    return 'Shell: $path';
  }

  @override
  String get workspaceEnvNativeShellApproval =>
      'Công cụ shell cần được phê duyệt ở chế độ Yêu cầu phê duyệt.';

  @override
  String workspaceEnvDownloadProgress(
    String downloaded,
    String total,
    int percent,
  ) {
    return '$downloaded / $total MB ($percent%)';
  }

  @override
  String get workspaceEnvMirrorsFailed => 'Không thể phát hiện mirror';

  @override
  String get workspaceEnvCategoryApt => 'APT';

  @override
  String get workspaceEnvCategoryApk => 'APK';

  @override
  String get workspaceEnvCategoryPip => 'pip';

  @override
  String get workspaceEnvCategoryNpm => 'npm';

  @override
  String get skillsTitle => 'Kỹ năng';

  @override
  String get skillsTab => 'Kỹ năng';

  @override
  String get skillsSearchHint => 'Tìm kiếm kỹ năng';

  @override
  String get skillsEmptyTitle => 'Chưa có kỹ năng nào';

  @override
  String get skillsEmptyBody =>
      'Kỹ năng là một thư mục chứa tệp SKILL.md. Hãy nhập Markdown, tệp .md hoặc .zip, hoặc URL GitHub.';

  @override
  String get skillsEmptyFormat =>
      '---\nname: my-skill\ndescription: Kỹ năng này dùng để làm gì\n---\n\n# Hướng dẫn';

  @override
  String get skillsImport => 'Nhập';

  @override
  String get skillsImportPaste => 'Dán Markdown';

  @override
  String get skillsImportFile => 'Từ tệp';

  @override
  String get skillsImportGitHub => 'Từ GitHub';

  @override
  String get skillsImportPasteLabel => 'SKILL.md';

  @override
  String get skillsImportPasteHint =>
      'Dán nội dung SKILL.md có frontmatter YAML';

  @override
  String get skillsImportGitHubLabel => 'URL GitHub';

  @override
  String get skillsImportGitHubHint =>
      'github.com/owner/repo hoặc github.com/owner/repo/tree/ref/path';

  @override
  String get skillsImportConfirm => 'Nhập';

  @override
  String get skillsCancel => 'Hủy';

  @override
  String get skillsSave => 'Lưu';

  @override
  String skillsUsedCount(int count) {
    return 'đã dùng $count lần';
  }

  @override
  String get skillsEnabled => 'Đã bật';

  @override
  String get skillsBrowseFiles => 'Duyệt tệp';

  @override
  String get skillsEdit => 'Chỉnh sửa';

  @override
  String get skillsExport => 'Xuất';

  @override
  String get skillsDelete => 'Xóa';

  @override
  String get skillsDeleteTitle => 'Xóa kỹ năng này?';

  @override
  String skillsDeleteMessage(String name) {
    return 'Xóa $name? Không thể hoàn tác thao tác này.';
  }

  @override
  String get skillsUseAll => 'Dùng tất cả kỹ năng';

  @override
  String get skillsUseAllSubtitle =>
      'Trợ lý này có thể dùng mọi kỹ năng đã bật.';

  @override
  String get skillsDisabledHint =>
      'Hãy bật kỹ năng này trong mục Kỹ năng để dùng tại đây.';

  @override
  String get skillsOpenPage => 'Quản lý kỹ năng';

  @override
  String get skillsInheritAssistant => 'Kế thừa từ trợ lý';

  @override
  String get skillsInheritAssistantSubtitle =>
      'Dùng cùng các kỹ năng với trợ lý của cuộc trò chuyện này.';

  @override
  String get skillsActiveLabel => 'Đang hoạt động';

  @override
  String get skillsSessionTitle => 'Kỹ năng cho cuộc trò chuyện này';

  @override
  String get skillsEditTitle => 'Chỉnh sửa kỹ năng';

  @override
  String get skillsDetailKindLabel => 'Kỹ năng';

  @override
  String get skillsNoEnabled => 'Không có kỹ năng nào được bật';

  @override
  String get terminalTitle => 'Terminal';

  @override
  String get terminalBindWorkspaceFirst =>
      'Hãy liên kết một không gian làm việc trước';

  @override
  String get terminalNotAvailable => 'Không khả dụng';

  @override
  String get terminalRuntimeUnavailable => 'Môi trường terminal chưa sẵn sàng';

  @override
  String get terminalRename => 'Đổi tên';

  @override
  String get terminalClose => 'Đóng';

  @override
  String get terminalClear => 'Xóa màn hình';

  @override
  String get terminalCloseSession => 'Đóng phiên';

  @override
  String get terminalCopy => 'Sao chép';

  @override
  String get terminalPaste => 'Dán';

  @override
  String get terminalNewSession => 'Phiên mới';

  @override
  String get terminalMore => 'Thêm';

  @override
  String get terminalNameLabel => 'Tên';

  @override
  String get terminalCancel => 'Hủy';

  @override
  String get terminalSave => 'Lưu';

  @override
  String get workspaceDeskMenuWorkspace => 'Không gian làm việc';

  @override
  String get workspaceDeskMenuSkills => 'Kỹ năng';

  @override
  String get workspaceDeskBarTitle => 'Không gian làm việc';

  @override
  String get workspaceDeskBarNoWorkspace => 'Không có không gian làm việc';

  @override
  String get workspaceDeskBarEmptyHint =>
      'Liên kết không gian làm việc từ thanh công cụ để duyệt tệp tại đây';

  @override
  String get workspaceDeskBarToggle => 'Tệp không gian làm việc';

  @override
  String get workspaceDeskOpenSystemTerminal => 'Mở trong terminal hệ thống';

  @override
  String get workspaceDeskReveal => 'Hiển thị trong trình quản lý tệp';

  @override
  String get workspaceDeskBarClose => 'Đóng thanh không gian làm việc';

  @override
  String get workspaceEntryBind => 'Liên kết không gian làm việc';

  @override
  String get workspaceEntryUnbind => 'Hủy liên kết';

  @override
  String get workspaceEntryChange => 'Thay đổi';

  @override
  String get workspaceEntrySetAssistantDefault => 'Đặt làm mặc định của trợ lý';

  @override
  String get workspaceEntryLocked => 'Đã khóa';

  @override
  String get workspaceEntryChangeConfirmTitle =>
      'Thay đổi không gian làm việc?';

  @override
  String get workspaceEntryUnbindConfirmTitle => 'Hủy liên kết?';

  @override
  String get workspaceEntryChangeConfirmBody =>
      'Cuộc trò chuyện này đã dùng các công cụ không gian làm việc. Các liên kết tệp trong tin nhắn trước có thể không còn hoạt động.';

  @override
  String get workspaceEntryCwd => 'Thư mục làm việc';

  @override
  String get workspaceEntryCwdHint =>
      'Tương đối với thư mục gốc của không gian làm việc';

  @override
  String get workspaceEntryCwdInvalid =>
      'Đường dẫn không hợp lệ hoặc nằm ngoài không gian làm việc';

  @override
  String get workspaceEntryCwdMissing => 'Thư mục đó không tồn tại';

  @override
  String get workspaceEntryCwdCreate => 'Tạo thư mục';

  @override
  String get workspaceEntryFiles => 'Tệp';

  @override
  String get workspaceEntryTerminal => 'Terminal';

  @override
  String get workspaceEntryOpenSystemTerminal => 'Mở trong terminal hệ thống';

  @override
  String get workspaceEntryReveal => 'Hiển thị trong trình quản lý tệp';

  @override
  String get workspaceEntrySessionSkills => 'Kỹ năng';

  @override
  String get workspaceEntryEnvironment => 'Môi trường';

  @override
  String get workspaceEntryManage => 'Quản lý không gian làm việc';

  @override
  String get workspaceEntryCreate => 'Tạo không gian làm việc mới…';

  @override
  String get workspaceEntryDefaultWorkspace => 'Không gian làm việc mặc định';

  @override
  String get workspaceEntryDefaultWorkspaceSubtitle =>
      'Các cuộc trò chuyện mới dùng không gian làm việc này. Các cuộc trò chuyện hiện có không thay đổi.';

  @override
  String get workspaceEntryDefaultWorkspaceUnset => 'Chưa đặt';

  @override
  String get workspaceEntryDefaultWorkspaceAutomaticSubtitle =>
      'Không gian làm việc đầu tiên bạn liên kết với một cuộc trò chuyện sẽ được ghi nhớ cho các cuộc trò chuyện mới.';

  @override
  String workspaceBindingRememberedDefault(String assistant) {
    return 'Đã ghi nhớ làm không gian làm việc mặc định cho “$assistant”. Các cuộc trò chuyện mới sẽ sử dụng không gian này.';
  }

  @override
  String workspaceBindingSuggestDefault(String assistant) {
    return 'Dùng không gian làm việc này cho cả các cuộc trò chuyện sau này với “$assistant”?';
  }

  @override
  String get workspaceBindingUndoDefault => 'Hoàn tác';

  @override
  String get workspaceBindingUseAsDefault => 'Đặt làm mặc định';

  @override
  String get workspaceEntryNone => 'Không có';

  @override
  String get workspaceEntryStartConversationFirst =>
      'Hãy bắt đầu một cuộc trò chuyện trước';

  @override
  String get workspaceEntryTooltip => 'Không gian làm việc';

  @override
  String get workspaceEntryPickerTitle => 'Chọn không gian làm việc';

  @override
  String get settingsPageWorkspace => 'Không gian làm việc và môi trường';

  @override
  String get settingsPageSkills => 'Kỹ năng';

  @override
  String get commonClose => 'Đóng';

  @override
  String get terminalCopyAllOutput => 'Sao chép toàn bộ đầu ra';

  @override
  String get terminalFontDecrease => 'Cỡ chữ −';

  @override
  String get terminalFontIncrease => 'Cỡ chữ +';

  @override
  String get terminalCloseSessionConfirmMessage =>
      'Phiên này vẫn đang chạy. Đóng phiên sẽ kết thúc tiến trình.';

  @override
  String get terminalCopiedAll => 'Đã sao chép toàn bộ đầu ra';

  @override
  String get terminalConfirm => 'Xác nhận';

  @override
  String terminalExitCode(int code) {
    return 'mã thoát $code';
  }

  @override
  String get workspaceMgmtNewWorkspace => 'Không gian làm việc mới';

  @override
  String get workspaceMgmtEmptyHint =>
      'Tạo không gian làm việc để lưu các tệp dự án cùng nhau.';

  @override
  String get workspaceMgmtKindManagedTitle =>
      'Không gian làm việc được quản lý';

  @override
  String get workspaceMgmtKindManagedSubtitle =>
      'Thư mục do ứng dụng quản lý, hộp cát có thể đọc/ghi';

  @override
  String get workspaceMgmtKindLinkedTitle => 'Thư mục liên kết';

  @override
  String get workspaceMgmtKindLinkedSubtitle =>
      'Dùng một thư mục trên máy tính này';

  @override
  String get workspaceMgmtImportFromFolder => 'Nhập từ thư mục';

  @override
  String get workspaceMgmtImportFromFolderSubtitle =>
      'Sao chép thư mục vào không gian làm việc được quản lý mới';

  @override
  String get workspaceMgmtKindSection => 'Loại';

  @override
  String get workspaceMgmtCreate => 'Tạo';

  @override
  String get workspaceMgmtShellApprovalSubtitle => 'Hỏi trước mỗi lệnh';

  @override
  String get workspaceMgmtDefaultCwdRoot => '/';

  @override
  String get workspaceMgmtPickCwdTitle => 'Thư mục làm việc mặc định';

  @override
  String get workspaceMgmtFolderPickerUnavailable =>
      'Trình chọn thư mục không khả dụng.';

  @override
  String get workspaceMgmtImportProgressTitle => 'Đang nhập thư mục';

  @override
  String get workspaceMgmtImportProgressPhase => 'Đang sao chép tệp…';

  @override
  String get workspaceMgmtImportFailed => 'Không thể nhập thư mục đó.';

  @override
  String workspaceMgmtImportDone(String name) {
    return 'Đã nhập $name';
  }

  @override
  String get workspaceMgmtLastUsedJustNow => 'vừa xong';

  @override
  String workspaceMgmtLastUsedMinutesAgo(int n) {
    return '$n phút trước';
  }

  @override
  String workspaceMgmtLastUsedHoursAgo(int n) {
    return '$n giờ trước';
  }

  @override
  String workspaceMgmtLastUsedDaysAgo(int n) {
    return '$n ngày trước';
  }

  @override
  String workspaceMgmtRowDetail(String kind, String when) {
    return '$kind · Lần dùng cuối: $when';
  }

  @override
  String workspaceMgmtRowDetailNever(String kind) {
    return '$kind · Chưa từng dùng';
  }

  @override
  String get workspacePreviewBack => 'Quay lại';

  @override
  String get workspacePreviewWrap => 'Ngắt dòng';

  @override
  String get workspacePreviewFontDecrease => 'Chữ nhỏ hơn';

  @override
  String get workspacePreviewFontIncrease => 'Chữ lớn hơn';

  @override
  String get workspacePreviewCopy => 'Sao chép';

  @override
  String get workspacePreviewRetry => 'Thử lại';

  @override
  String get workspacePreviewLoadError => 'Không thể tải tệp này.';

  @override
  String get workspacePreviewRevealInFinder => 'Hiển thị trong Finder';

  @override
  String get workspacePreviewOpenInSystemApp => 'Mở bằng ứng dụng hệ thống';

  @override
  String get workspacePreviewOpenInBrowser => 'Mở trong trình duyệt';

  @override
  String get workspacePreviewTable => 'Bảng';

  @override
  String get workspacePreviewPlainLanguage => 'Mã';

  @override
  String get workspacePreviewOpen => 'Mở';

  @override
  String get workspacePreviewRevealFailed =>
      'Không thể hiển thị tệp này trong trình quản lý tệp.';

  @override
  String get workspacePreviewEmptyTable => 'Bảng này trống.';

  @override
  String get workspaceFilesNew => 'Mới';

  @override
  String get workspaceFilesFoldersFirst => 'Thư mục trước';

  @override
  String get workspaceFilesSelectDirectory => 'Chọn thư mục này';

  @override
  String get workspaceFilesEmptyHint => 'Dùng Mới hoặc Nhập để thêm tệp';

  @override
  String get workspaceFilesEmptyAttachments => 'Chưa có tệp đính kèm';

  @override
  String get workspaceFilesEmptyOutputs => 'Trợ lý chưa tạo tệp nào';

  @override
  String get workspaceFilesMoveTo => 'Di chuyển đến…';

  @override
  String workspaceFilesItemCount(int count) {
    return '$count mục';
  }

  @override
  String get skillsImportTooltip => 'Nhập kỹ năng';

  @override
  String get skillsImportPasteSubtitle => 'Dán SKILL.md có frontmatter YAML';

  @override
  String get skillsImportFileSubtitle => 'Chọn tệp .md hoặc .zip';

  @override
  String get skillsImportGitHubSubtitle => 'Nhập SKILL.md từ một kho lưu trữ';

  @override
  String get skillsImportResolving => 'Đang phân giải kho lưu trữ…';

  @override
  String get skillsImportDownloading => 'Đang tải xuống…';

  @override
  String get skillsImportExtracting => 'Đang giải nén…';

  @override
  String get skillsImportInstalling => 'Đang cài đặt…';

  @override
  String get skillsImportGitHubRepoLabel => 'URL kho lưu trữ';

  @override
  String get skillsImportGitHubUrlHint =>
      'https://github.com/owner/repo hoặc owner/repo[/path]';

  @override
  String get skillsImportGitHubHelp =>
      'Hỗ trợ SKILL.md ở thư mục gốc hoặc thư mục con của kho lưu trữ.';

  @override
  String get skillsEmptyHint =>
      'Kỹ năng là một tệp SKILL.md có frontmatter. Sau khi nhập, trợ lý có thể dùng khi cần.';

  @override
  String get skillsMoreActions => 'Thêm';

  @override
  String get skillsSearchClear => 'Xóa';

  @override
  String get skillsSessionEmpty =>
      'Chưa có kỹ năng nào được bật. Hãy bật kỹ năng trong thư viện trước.';

  @override
  String get workspaceToolRunning => 'Đang chạy';

  @override
  String workspaceToolExitCode(int code) {
    return 'mã thoát $code';
  }

  @override
  String get workspaceToolAwaitingApproval => 'Đang chờ phê duyệt';

  @override
  String get workspaceToolCompleted => 'Hoàn tất';

  @override
  String workspaceToolLines(int count) {
    return '$count dòng';
  }

  @override
  String workspaceToolItems(int count) {
    return '$count mục';
  }

  @override
  String workspaceToolFileMatches(int count) {
    return '$count tệp khớp';
  }

  @override
  String workspaceToolContentMatches(int count) {
    return '$count kết quả khớp';
  }

  @override
  String get workspaceToolExpand => 'Mở rộng';

  @override
  String get workspaceToolSectionCommand => 'Lệnh';

  @override
  String get workspaceToolSectionPath => 'Đường dẫn';

  @override
  String get workspaceToolSectionPattern => 'Mẫu';

  @override
  String get workspaceToolSectionOutput => 'Đầu ra';

  @override
  String get workspaceToolSectionDiff => 'Khác biệt';

  @override
  String get workspaceToolSectionError => 'Lỗi';

  @override
  String get workspaceToolSavedOutput => 'Đã lưu toàn bộ đầu ra';

  @override
  String get workspaceToolApprove => 'Cho phép';

  @override
  String get workspaceToolDeny => 'Từ chối';

  @override
  String get workspaceToolCopy => 'Sao chép';

  @override
  String get workspaceEnvEngineLocalShell => 'Shell cục bộ';

  @override
  String get workspaceEnvInstallEnvironment => 'Cài đặt môi trường';

  @override
  String get workspaceEnvInstallDescription =>
      'Cài đặt môi trường Linux để chạy công cụ trong hộp cát.';

  @override
  String get workspaceEnvStatusLabel => 'Trạng thái';

  @override
  String get workspaceEnvStatusInstalled => 'Đã cài đặt';

  @override
  String get workspaceEnvSizeLabel => 'Dung lượng';

  @override
  String get workspaceEnvPathLabel => 'Đường dẫn';

  @override
  String get workspaceEnvInstalledAtLabel => 'Cài đặt lúc';

  @override
  String get workspaceEnvArchLabel => 'Kiến trúc';

  @override
  String workspaceEnvArchVersion(String arch, String version) {
    return '$arch · $version';
  }

  @override
  String get workspaceEnvBrowseSection => 'Duyệt';

  @override
  String get workspaceEnvBrowseFiles => 'Duyệt hệ thống tệp';

  @override
  String get workspaceEnvBrowseFilesDetail =>
      'Xem toàn bộ cây thư mục trong hộp cát';

  @override
  String get workspaceEnvDetectFastMirrors => 'Tìm mirror nhanh';

  @override
  String get workspaceEnvActionsSection => 'Thao tác';

  @override
  String get workspaceEnvInfoSection => 'Thông tin';

  @override
  String get workspaceEnvInfoBody =>
      'Môi trường là hệ thống tệp gốc Linux được hộp cát sử dụng. Các không gian làm việc được lưu riêng và không bị xóa khi bạn đặt lại. Các tệp nằm trong rootfs đã giải nén trên thiết bị này.';

  @override
  String get workspaceEnvRepairDetail => 'Xác minh lại và vá tệp';

  @override
  String get workspaceEnvUpdateCurrent => 'Bạn đang dùng phiên bản mới nhất';

  @override
  String workspaceEnvUpdateAvailableShort(String version) {
    return 'Có bản cập nhật: $version';
  }

  @override
  String get workspaceEnvResetConfirmMessage =>
      'Thao tác này sẽ xóa toàn bộ môi trường Linux và mọi gói đã cài trong đó. Các tệp không gian làm việc không bị ảnh hưởng.';

  @override
  String get workspaceEnvRestartDoneBanner =>
      'Đã đặt lại xong. Khởi động lại ứng dụng để hoàn tất cài đặt.';

  @override
  String get workspaceEnvPathCopied => 'Đã sao chép đường dẫn';

  @override
  String get workspaceEnvUseMirrorSubtitle => 'Ghi mirror đã chọn vào hộp cát';

  @override
  String get workspaceEnvRegionGlobal => 'Toàn cầu';

  @override
  String get workspaceEnvRegionChina => 'Trung Quốc';

  @override
  String get workspaceEnvRegionEurope => 'Châu Âu';

  @override
  String get workspaceEnvRegionAsia => 'Châu Á';

  @override
  String get workspaceEnvMirrorTimeout => 'Hết thời gian chờ';

  @override
  String get workspaceEnvSpeedTest => 'Kiểm tra tốc độ';

  @override
  String get workspaceEnvApplySuccess => 'Đã áp dụng mirror';

  @override
  String get workspaceEnvApplyFailed => 'Không thể áp dụng mirror';

  @override
  String get workspaceEnvRestoreSuccess => 'Đã khôi phục nguồn chính thức';

  @override
  String get workspaceEnvMirrorsTested => 'Đã áp dụng các mirror nhanh nhất';

  @override
  String get workspaceEnvRelativeJustNow => 'Vừa xong';

  @override
  String workspaceEnvRelativeMinutesAgo(int count) {
    return '$count phút trước';
  }

  @override
  String workspaceEnvRelativeHoursAgo(int count) {
    return '$count giờ trước';
  }

  @override
  String workspaceEnvRelativeDaysAgo(int count) {
    return '$count ngày trước';
  }

  @override
  String workspaceEnvDownloadLine(
    String downloaded,
    String total,
    String phase,
  ) {
    return '$downloaded / $total · $phase';
  }

  @override
  String get workspaceEnvNativeUnsandboxed =>
      'Các lệnh chạy trên máy tính này mà không có hộp cát và cần được phê duyệt, trừ khi cuộc trò chuyện này có quyền truy cập đầy đủ.';

  @override
  String get workspaceEnvRootfsTitle => '/';

  @override
  String get workspaceEnvBrowserUnavailable =>
      'Hệ thống tệp của hộp cát không khả dụng.';

  @override
  String get workspaceEnvMirrorNameOfficial => 'Chính thức';

  @override
  String get workspaceEnvMirrorNameOfficialCdn => 'CDN chính thức';

  @override
  String get workspaceEnvMirrorNameOfficialPypi => 'PyPI chính thức';

  @override
  String get workspaceEnvMirrorNameOfficialNpm => 'npm chính thức';

  @override
  String get workspaceEnvMirrorNameTuna => 'Tsinghua TUNA';

  @override
  String get workspaceEnvMirrorNameAlibaba => 'Alibaba';

  @override
  String get workspaceEnvMirrorNameUstc => 'USTC';

  @override
  String get workspaceEnvMirrorNameHuawei => 'Huawei';

  @override
  String get workspaceEnvMirrorNameTencent => 'Tencent';

  @override
  String get workspaceEnvMirrorNameNetease => 'NetEase';

  @override
  String get workspaceEnvMirrorNameLeaseweb => 'LEASEWEB UK';

  @override
  String get workspaceEnvMirrorNameRwth => 'RWTH Germany';

  @override
  String get workspaceEnvMirrorNameJaist => 'JAIST Japan';

  @override
  String get workspaceEnvMirrorNameKakao => 'Kakao Korea';

  @override
  String get workspaceEnvMirrorNameNpmmirror => 'npmmirror';

  @override
  String workspaceEnvSelectionNamed(String name, String region) {
    return '$name · $region';
  }

  @override
  String get workspaceFilesEmptyPickerHint =>
      'Dùng Thư mục mới để thêm thư mục con';

  @override
  String get skillsDetailBodyEmpty => 'Chưa có nội dung kỹ năng';

  @override
  String skillsDetailBodyTooLarge(String size) {
    return 'Tệp này quá lớn để xem trước ($size).';
  }

  @override
  String get workspaceEnvSizeTimeout => 'Hết giờ';

  @override
  String get workspaceEnvInfoCopied => 'Đã sao chép thông tin môi trường';

  @override
  String get workspacePreviewEmptyFile => 'Tệp này trống';

  @override
  String get workspacePreviewEmptyHint => 'Không có nội dung để xem trước.';

  @override
  String get workspacePreviewRevealInExplorer => 'Hiển thị trong File Explorer';

  @override
  String get workspacePreviewRevealInFileManager => 'Hiển thị trong Files';

  @override
  String workspaceBindingSetAssistantDefault(String assistant) {
    return 'Đã đặt làm không gian làm việc mặc định cho “$assistant”';
  }

  @override
  String get storageSpaceCategoryWorkspaceFiles => 'Tệp không gian làm việc';

  @override
  String get storageSpaceCategoryWorkspaceFilesHint =>
      'Các tệp được lưu trong không gian làm việc được quản lý.';

  @override
  String get storageSpaceCategorySandboxEnvironment => 'Môi trường hộp cát';

  @override
  String get storageSpaceCategorySandboxEnvironmentHint =>
      'Phần cài đặt hộp cát và hệ thống tệp gốc.';

  @override
  String get storageSpaceCategorySkills => 'Kỹ năng';

  @override
  String get storageSpaceCategorySkillsHint => 'Các tệp kỹ năng đã cài đặt.';

  @override
  String get storageSpaceCategorySessionFiles => 'Tệp cuộc trò chuyện';

  @override
  String get storageSpaceCategorySessionFilesHint =>
      'Tệp đính kèm và đầu ra của cuộc trò chuyện trong không gian làm việc. Các tệp tải lên trong trò chuyện thông thường được liệt kê trong Hình ảnh và Tệp.';

  @override
  String get storageSpaceManageSkills => 'Quản lý kỹ năng';

  @override
  String get storageSessionFilesCleanOrphans =>
      'Dọn các thư mục trống và mồ côi';

  @override
  String storageSessionFilesCleanOrphansHint(String size) {
    return 'Xóa các thư mục cuộc trò chuyện trống và các thư mục không còn cuộc trò chuyện hoặc tham chiếu nào. Các tệp mồ côi chiếm $size.';
  }

  @override
  String get workspaceDesktopFolderPath => 'Đường dẫn thư mục';

  @override
  String get workspaceDesktopFolderMissing =>
      'Chọn một thư mục hiện có hoặc nhập đường dẫn tuyệt đối của thư mục đó.';

  @override
  String get workspaceDesktopManagedHint =>
      'Kelivo tạo và quản lý thư mục cho dự án này.';

  @override
  String get workspaceDesktopHostHint =>
      'Các tệp và lệnh sử dụng máy tính này.';

  @override
  String get workspaceDesktopSearch => 'Tìm kiếm không gian làm việc';

  @override
  String get workspaceDesktopNoResults =>
      'Không có không gian làm việc phù hợp';

  @override
  String get workspaceEnvDependencies => 'Cấu hình môi trường đặt sẵn';

  @override
  String get workspaceEnvDependenciesDetail =>
      'Cài đặt công cụ trong hộp cát dùng chung. Mọi không gian làm việc đều có thể sử dụng.';

  @override
  String get workspaceEnvDependencyPython => 'Python, pip và môi trường ảo';

  @override
  String get workspaceEnvDependencyNode => 'Node.js và npm';

  @override
  String get workspaceEnvDependencyGit =>
      'Sao chép kho lưu trữ và quản lý phiên bản';

  @override
  String get workspaceEnvDependencySsh => 'SSH, SCP, SFTP và tạo khóa';

  @override
  String get workspaceEnvDependencyNetwork => 'Công cụ mạng';

  @override
  String get workspaceEnvDependencyArchive => 'Công cụ lưu trữ';

  @override
  String get workspaceEnvDependencyInstalled => 'Đã cài đặt';

  @override
  String get workspaceEnvDependencyUnknown => 'Chưa kiểm tra';

  @override
  String get workspaceEnvDependencyChecking => 'Đang kiểm tra công cụ…';

  @override
  String get workspaceEnvDependencyInstalling => 'Đang cài đặt…';

  @override
  String get workspaceEnvDependencyCheckFailed =>
      'Không thể kiểm tra công cụ. Chạm vào làm mới để thử lại.';

  @override
  String get workspaceEnvDependencyInstallFailed =>
      'Cài đặt chưa hoàn tất. Hãy kiểm tra nhật ký hoặc đổi nguồn gói rồi thử lại.';

  @override
  String get workspaceEnvDependencyLog => 'Nhật ký cài đặt';

  @override
  String get workspaceEnvDependencyRefresh => 'Làm mới trạng thái công cụ';

  @override
  String get workspaceEnvDependencyReadyFirst =>
      'Hãy cài đặt sandbox trước để thêm các công cụ này.';

  @override
  String get workspaceEnvDependencySources => 'Nguồn gói';

  @override
  String get workspaceEnvDependencySourcesDetail =>
      'Quá trình cài đặt sử dụng nguồn apt/apk đã chọn. Nguồn pip và npm áp dụng cho các gói bạn cài đặt sau.';

  @override
  String get workspaceEnvDownloadSource => 'Nguồn tải xuống sandbox';

  @override
  String get workspaceEnvDownloadAutomatic => 'Tự động chọn nguồn nhanh nhất';

  @override
  String get workspaceEnvDownloadAutomaticDetail =>
      'Kiểm tra nguồn chính thức và các máy chủ nhân bản tích hợp trước khi tải xuống.';

  @override
  String get workspaceEnvDownloadCustom => 'URL tùy chỉnh';

  @override
  String get workspaceEnvDownloadCustomHint =>
      'https://example.com/ubuntu-base/releases/24.04/release/';

  @override
  String get workspaceEnvDownloadCustomDetail =>
      'Nhập thư mục bản phát hành hoặc URL tệp nén đầy đủ. Tệp nén phải khớp với hệ thống, phiên bản và kiến trúc thiết bị đã chọn.';

  @override
  String get workspaceEnvDownloadInvalidUrl =>
      'Nhập URL HTTP hoặc HTTPS hợp lệ.';

  @override
  String get workspaceEnvDownloadVerified =>
      'Nội dung tải xuống được xác minh bằng SHA-256 chính thức của ảnh đã chọn. Nguồn gói được cấu hình riêng.';

  @override
  String get workspaceEnvDownloadStart => 'Tải xuống và cài đặt';

  @override
  String get workspaceEnvDownloadSave => 'Lưu nguồn';

  @override
  String get workspaceToolsTitle => 'Công cụ';

  @override
  String get workspaceToolsDescription =>
      'Chọn công cụ mà các cuộc trò chuyện có thể dùng trong không gian làm việc này. Thay đổi được lưu tự động.';

  @override
  String get workspaceToolHelpShell =>
      'Chạy lệnh trong môi trường không gian làm việc.';

  @override
  String get workspaceToolHelpRead => 'Đọc tệp có số dòng và phân trang.';

  @override
  String get workspaceToolHelpViewImage =>
      'Cho phép mô hình xem hình ảnh trong không gian làm việc hoặc từ URL công khai.';

  @override
  String get workspaceToolHelpWrite => 'Tạo tệp hoặc ghi đè nội dung tệp.';

  @override
  String get workspaceToolHelpEdit =>
      'Thay thế văn bản cụ thể trong tệp hiện có.';

  @override
  String get workspaceToolHelpList => 'Duyệt thư mục và các mục bên trong.';

  @override
  String get workspaceToolHelpGlob => 'Tìm tệp theo tên hoặc mẫu đường dẫn.';

  @override
  String get workspaceToolHelpGrep => 'Tìm văn bản trong tệp.';

  @override
  String get workspaceEnvVariablesTitle => 'Biến môi trường';

  @override
  String get workspaceEnvVariablesEntryDetail =>
      'Biến cho lệnh, kèm tùy chọn kiểm soát quyền riêng tư của đầu ra';

  @override
  String get workspaceEnvVariablesEmpty =>
      'Chưa có biến nào. Thêm khóa API hoặc cấu hình khác cho công cụ của bạn.';

  @override
  String get workspaceEnvVariablesScope =>
      'Dùng chung cho mọi không gian làm việc. Thay đổi áp dụng cho lệnh Agent mới và phiên terminal mới trong ứng dụng; hãy mở lại phiên hiện có để áp dụng. Terminal hệ thống bên ngoài giữ môi trường riêng.';

  @override
  String get workspaceEnvPrivacyMode => 'Chế độ riêng tư';

  @override
  String get workspaceEnvPrivacyDetail =>
      'Lệnh vẫn có thể dùng giá trị thật. Trước khi đầu ra của công cụ không gian làm việc được gửi đến mô hình, các giá trị khớp có ít nhất 5 ký tự sẽ được thay bằng [REDACTED]. Nhật ký cục bộ giữ nguyên. Giá trị ngắn hơn không bị che để tránh thay nhầm cờ và số phổ biến.';

  @override
  String get workspaceEnvVariableAdd => 'Thêm biến';

  @override
  String get workspaceEnvVariableEdit => 'Chỉnh sửa biến';

  @override
  String get workspaceEnvVariableName => 'Tên';

  @override
  String get workspaceEnvVariableValue => 'Giá trị';

  @override
  String get workspaceEnvVariableNote => 'Ghi chú (tùy chọn)';

  @override
  String get workspaceEnvVariableNameHint =>
      'Dùng chữ cái, chữ số và dấu gạch dưới; không bắt đầu bằng chữ số. Tên có phân biệt chữ hoa chữ thường. Tham chiếu biến trong lệnh bằng \$NAME.';

  @override
  String get workspaceEnvVariableInvalidName => 'Nhập tên biến hợp lệ.';

  @override
  String get workspaceEnvVariableInvalidValue =>
      'Nhập giá trị không rỗng và không chứa ký tự NUL.';

  @override
  String get workspaceEnvVariableDuplicate => 'Đã có biến cùng tên.';

  @override
  String get workspaceEnvVariablesSaveFailed =>
      'Không thể lưu cài đặt môi trường. Vui lòng thử lại.';

  @override
  String get incomingShareTitle => 'Nội dung được chia sẻ';

  @override
  String get incomingShareReplaceDraft =>
      'Hộp nhập đang có nội dung chưa gửi. Thay bằng nội dung được chia sẻ trong một cuộc trò chuyện mới?';

  @override
  String get incomingShareFailed =>
      'Không thể nhập một số nội dung được chia sẻ. Hãy kiểm tra quyền truy cập tệp và dung lượng trống. Có thể chia sẻ tối đa 32 tệp mỗi lần.';

  @override
  String get incomingShareImporting => 'Đang nhập';

  @override
  String get incomingShareMoveTo => 'Chuyển đến…';

  @override
  String get incomingShareNewChat => 'Cuộc trò chuyện mới';

  @override
  String get incomingShareMoveHint =>
      'Chuyển bản nháp và tệp đính kèm sang cuộc trò chuyện khác. Không có nội dung nào được gửi tự động.';

  @override
  String get incomingShareNoConversations => 'Không có cuộc trò chuyện phù hợp';

  @override
  String get chatInputBarRemoveAttachment => 'Xóa tệp đính kèm';

  @override
  String get incomingShareMoveFailed =>
      'Không thể chuyển cuộc trò chuyện. Bản nháp của bạn đã được giữ lại.';

  @override
  String attachmentEncodingUnrecognized(String name) {
    return 'Không nhận dạng được mã hóa văn bản của “$name”. Hãy lưu tệp ở dạng UTF-8 rồi gửi lại.';
  }

  @override
  String get attachmentEncodingUnrecognizedShort =>
      'Không nhận dạng được mã hóa';

  @override
  String attachmentNotText(String name) {
    return '“$name” không phải tệp văn bản nên không thể dùng ở đây.';
  }

  @override
  String get attachmentNotTextShort => 'Không phải tệp văn bản';

  @override
  String attachmentTruncatedNotice(int count) {
    return 'Tệp quá lớn nên chỉ đọc được $count ký tự đầu tiên. Hãy chia nhỏ tệp và gửi lại nếu bạn cần phần còn lại.';
  }

  @override
  String get attachmentTruncatedCard => 'Chỉ phần đầu sẽ được gửi';

  @override
  String attachmentDocumentTooLarge(String name) {
    return '“$name” quá lớn để đọc trong cuộc trò chuyện thông thường.';
  }

  @override
  String get attachmentDocumentTooLargeShort => 'Tệp quá lớn';

  @override
  String attachmentRequiresWorkspace(String name) {
    return 'Để dùng “$name”, hãy liên kết không gian làm việc và bật công cụ tệp, hoặc chuyển bản nháp này sang cuộc trò chuyện có không gian làm việc. Không thể đọc trực tiếp tệp này trong cuộc trò chuyện thông thường.';
  }

  @override
  String get storageSessionFilesUnlinked => 'Cuộc trò chuyện không liên kết';

  @override
  String get workspaceExternalMount => 'Gắn kết thư mục ngoài';

  @override
  String get workspaceExternalMountSubtitle =>
      'Các thư mục đã chọn được gắn tại /mounts/<name> và dùng chung giữa các không gian làm việc. Công cụ AI, Shell và trình duyệt tệp có thể truy cập chúng. Tối đa 10 thư mục.';

  @override
  String get workspaceExternalStorageTitle => 'Cho phép truy cập tệp';

  @override
  String get workspaceExternalStorageMessage =>
      'Để đọc và ghi thư mục ngoài trong không gian làm việc và Shell, hãy cho phép Kelivo quản lý tệp trong cài đặt Android. Trên Android 11 trở lên, bật quyền Truy cập tất cả tệp. Sau đó chọn thư mục trên thiết bị để gắn kết.';

  @override
  String get workspaceExternalGrantAccess => 'Cấp quyền truy cập';

  @override
  String get workspaceExternalLocalOnly =>
      'Android chỉ có thể gắn kết thư mục trên thiết bị. Trình cung cấp tài liệu này không hiển thị thư mục cục bộ cho Shell.';

  @override
  String get workspaceExternalUnavailable =>
      'Thư mục ngoài không khả dụng. Hãy kiểm tra kết nối lưu trữ và quyền, rồi chọn lại thư mục để khôi phục quyền truy cập.';

  @override
  String get workspaceExternalReconnect => 'Chọn lại thư mục';

  @override
  String get workspaceMountAdd => 'Thêm thư mục';

  @override
  String get workspaceMountEdit => 'Chỉnh sửa gắn kết';

  @override
  String get workspaceMountEmpty => 'Chưa có thư mục được gắn kết';

  @override
  String get workspaceMountReadOnly => 'Chỉ đọc';

  @override
  String get workspaceMountReadWrite => 'Đọc-ghi';

  @override
  String get workspaceMountAllowWrite => 'Cho phép ghi';

  @override
  String get workspaceMountPermissionsHint =>
      'Công cụ tệp AI và trình duyệt tệp tuân theo cài đặt này. Shell chỉ chặn một số lệnh tệp phổ biến; tập lệnh tùy ý có thể vượt qua. Lưu thay đổi gắn kết sẽ dừng các lệnh và phiên terminal đang chạy.';

  @override
  String get workspaceMountBrowse => 'Duyệt tệp';

  @override
  String get workspaceMountUnmount => 'Gỡ gắn kết';

  @override
  String get workspaceMountUnmountMessage =>
      'Gỡ điểm gắn kết này? Thư mục gốc và các tệp trong đó sẽ được giữ lại.';

  @override
  String get workspaceMountInactive => 'Không khả dụng — hãy chọn lại thư mục';

  @override
  String get workspaceMountInvalidName =>
      'Dùng tên tối đa 64 ký tự, không chứa dấu gạch chéo, dấu hai chấm hoặc ký tự điều khiển. Không dùng . hoặc ..';

  @override
  String get workspaceMountDuplicate => 'Đã có gắn kết cùng tên.';

  @override
  String get workspaceMountLimit =>
      'Có thể gắn kết tối đa 10 thư mục. Hãy gỡ một gắn kết trước khi thêm gắn kết khác.';

  @override
  String get workspaceMountOverlap =>
      'Thư mục này chồng lấn với một gắn kết hiện có. Hãy chọn thư mục khác để quyền không bị nhầm lẫn.';

  @override
  String get workspaceMountTargetOccupied =>
      'Một đích gắn kết trong /mounts đã chứa tệp cục bộ. Hãy chọn tên gắn kết khác hoặc di chuyển các tệp đó trước. Không có tệp nào bị xóa.';

  @override
  String get workspaceEnvSystemImage => 'Ảnh hệ thống';

  @override
  String get workspaceEnvDistribution => 'Bản phân phối';

  @override
  String get workspaceEnvSystemVersion => 'Phiên bản';

  @override
  String get workspaceEnvLocalImage => 'Ảnh cục bộ';

  @override
  String get workspaceEnvChooseImage => 'Chọn tệp nén rootfs';

  @override
  String get workspaceEnvLocalImageHint =>
      'Nhập tệp nén hệ thống tệp gốc (.tar.gz, .tar.xz hoặc .tar), không phải ISO hay ảnh đĩa. Tệp phải khớp kiến trúc CPU của thiết bị và chứa /bin/sh. Hệ thống và phiên bản được nhận dạng sau khi giải nén.';

  @override
  String get workspaceEnvImportImage => 'Nhập ảnh';

  @override
  String get workspaceEnvInvalidImage =>
      'Chọn tệp nén rootfs hợp lệ cho thiết bị này. Tệp phải chứa /bin/sh có thể thực thi với kiến trúc CPU phù hợp.';

  @override
  String get workspaceEnvReplaceSystem => 'Thay hệ thống';

  @override
  String get workspaceEnvReplaceSystemHint =>
      'Thao tác này thay thế các gói và tệp đã cài trong môi trường hiện tại, đồng thời dừng lệnh và phiên terminal của môi trường. Không gian làm việc, tệp trò chuyện và thư mục ngoài được giữ lại. Nếu chuẩn bị ảnh mới thất bại, môi trường hiện tại vẫn được bảo toàn.';

  @override
  String get workspaceEnvProotOptions => 'Tùy chọn PRoot';

  @override
  String get workspaceEnvShellPath => 'Đường dẫn Shell';

  @override
  String get workspaceEnvShellAutomatic => 'Tự động';

  @override
  String get workspaceEnvShellHint =>
      'Để trống để dùng /bin/bash nếu có, nếu không dùng /bin/sh. Shell tùy chỉnh phải dùng đường dẫn tuyệt đối trong môi trường.';

  @override
  String get workspaceEnvProotArguments => 'Tham số PRoot bổ sung';

  @override
  String get workspaceEnvProotArgumentsHint =>
      'Mỗi dòng một tham số, không dùng dấu nháy của Shell. Ví dụ: đặt -k và 5.10.0 trên hai dòng riêng biệt, hoặc dùng --kernel-release=5.10.0. Thay đổi áp dụng cho lệnh và phiên terminal mới.';

  @override
  String get workspaceEnvProotInvalid =>
      'Nhập đường dẫn Shell tuyệt đối hợp lệ và mỗi tham số PRoot trên một dòng.';

  @override
  String get workspaceFileMissing => 'Tệp không còn tồn tại';

  @override
  String get workspaceFilePreviewUnavailable => 'Không thể xem trước';

  @override
  String get workspaceToolRelatedFiles => 'Tệp liên quan';

  @override
  String get workspaceToolFilesTruncated => 'Chỉ liệt kê một số tệp.';

  @override
  String get displaySettingsPageShowProducedFilesTitle =>
      'Hiển thị tệp bên dưới câu trả lời';

  @override
  String get displaySettingsPageShowProducedFilesSubtitle =>
      'Hiển thị tệp do công cụ tạo hoặc chỉnh sửa bên dưới câu trả lời.';

  @override
  String get defaultModelPagePerChatModelTitle =>
      'Mô hình theo cuộc trò chuyện';

  @override
  String get defaultModelPagePerChatModelSubtitle =>
      'Bật: mô hình được chọn trong một cuộc trò chuyện chỉ áp dụng cho cuộc trò chuyện đó. Tắt: mô hình đó trở thành mô hình của trợ lý hiện tại, nên mọi cuộc trò chuyện dùng trợ lý này sẽ theo lựa chọn đó.';

  @override
  String get googleFontsTitle => 'Google Fonts';

  @override
  String get googleFontsRefresh => 'Làm mới danh sách phông chữ';

  @override
  String get googleFontsSearchHint => 'Tìm phông chữ hoặc ngôn ngữ';

  @override
  String get googleFontsHint =>
      'Tải xuống phông chữ thường để xem trước và áp dụng. Phông chữ đã cài dùng được ngoại tuyến. Danh mục: Expo Google Fonts; nguồn tải xuống: Google Fonts.';

  @override
  String get googleFontsNoResults => 'Không có phông chữ phù hợp';

  @override
  String get googleFontsFailed =>
      'Không thể tải, tải xuống hoặc áp dụng phông chữ. Hãy kiểm tra kết nối và thử lại.';

  @override
  String get googleFontsDownloading => 'Đang tải phông chữ xuống…';

  @override
  String get googleFontsPreview =>
      'Con cáo nâu nhanh nhẹn 0123456789 · Xem trước phông chữ';

  @override
  String get googleFontsLicense => 'Giấy phép phông chữ';

  @override
  String get assistantEditLocationPermissionSettingsMessage =>
      'Quyền truy cập vị trí đang bị chặn. Hãy cho phép truy cập vị trí trong cài đặt hệ thống, rồi bật lại công cụ này.';

  @override
  String get healthDataSettingsCategoryReproductive => 'Sức khỏe sinh sản';

  @override
  String get healthDataSettingsTypeMenstrualFlowTitle => 'Lượng kinh nguyệt';

  @override
  String get healthDataSettingsTypeMenstrualFlowSubtitle =>
      'Lượng kinh nguyệt và ngày bắt đầu chu kỳ đã ghi trong 90 ngày qua';

  @override
  String get assistantEditGradientBackgroundTitle => 'Nền chuyển màu';

  @override
  String get assistantEditGradientStaticTitle => 'Chế độ tĩnh';

  @override
  String get assistantEditGradientStaticDescription =>
      'Tiết kiệm pin trong cuộc trò chuyện dài và khi tạo nội dung liên tục.';

  @override
  String get assistantEditGradientHorizontal => 'Vị trí ngang';

  @override
  String get assistantEditGradientVertical => 'Vị trí dọc';

  @override
  String get assistantEditGradientPreview => 'Xem trước';

  @override
  String get assistantEditGradientNextFrame => 'Khung hình khác';

  @override
  String get backgroundSettingsTitle => 'Tác vụ nền';

  @override
  String get backgroundTaskTitle => 'Tác vụ Kelivo';

  @override
  String get backgroundCompleted => 'Tạo nội dung hoàn tất';

  @override
  String get backgroundFailed =>
      'Tạo nội dung thất bại. Mở cuộc trò chuyện để xem chi tiết.';

  @override
  String get backgroundCancelled => 'Đã hủy tạo nội dung';

  @override
  String get backgroundInterrupted =>
      'Quá trình tạo nội dung trong nền bị gián đoạn. Mở cuộc trò chuyện để tiếp tục.';

  @override
  String get backgroundRequesting => 'Đang kết nối';

  @override
  String get backgroundGenerating => 'Đang tạo câu trả lời';

  @override
  String get backgroundThinking => 'Đang suy nghĩ';

  @override
  String get backgroundToolRunning => 'Đang chạy công cụ';

  @override
  String get backgroundRetrying => 'Đang chờ thử lại';

  @override
  String get backgroundWorking => 'Đang xử lý';

  @override
  String get backgroundTasks => 'Tác vụ';

  @override
  String get backgroundStopTasks => 'Dừng tác vụ';

  @override
  String get backgroundOpenChat => 'Mở cuộc trò chuyện';

  @override
  String get backgroundAndroidEnabled => 'Tạo nội dung trong nền';

  @override
  String get backgroundAndroidEnabledDetail =>
      'Tiếp tục chạy tác vụ hiện tại khi màn hình khóa, ứng dụng chạy nền hoặc bị xóa khỏi ứng dụng gần đây. Cần có thông báo hệ thống trong khi tác vụ chạy.';

  @override
  String get backgroundIosEnabled => 'Chạy nền nâng cao';

  @override
  String get backgroundIosEnabledDetail =>
      'Yêu cầu thêm thời gian để hoàn tất tác vụ hiện tại. Bật riêng vị trí hoặc âm thanh im lặng để hỗ trợ thêm khi chạy nền.';

  @override
  String get backgroundNotifications => 'Thông báo tác vụ';

  @override
  String get backgroundNotificationsDetail =>
      'Thông báo khi tác vụ hoàn tất hoặc thất bại ngoài cuộc trò chuyện bạn đang xem. Không kiểm soát thông báo liên tục bắt buộc của Android.';

  @override
  String get backgroundPrivacy => 'Quyền riêng tư của trạng thái tác vụ';

  @override
  String get backgroundPrivacyDetail =>
      'Ẩn tiêu đề cuộc trò chuyện và chi tiết công cụ trong thông báo và trạng thái trực tiếp. Chỉ hiển thị trạng thái chung, số tác vụ và thời gian đã trôi qua.';

  @override
  String get backgroundLiveActivities => 'Live Activities';

  @override
  String get backgroundLiveActivitiesDetail =>
      'Hiển thị tác vụ hiện tại trên Màn hình khóa và Dynamic Island. Khả năng khả dụng và cách hiển thị phụ thuộc vào hệ thống.';

  @override
  String get backgroundOverlay => 'Trạng thái tác vụ nổi';

  @override
  String get backgroundOverlayDetail =>
      'Hiển thị hộp tác vụ có thể kéo trên các ứng dụng khác. Chạm để mở cuộc trò chuyện; đóng chỉ ẩn hộp tác vụ.';

  @override
  String get backgroundLiveUpdates => 'Live Updates';

  @override
  String get backgroundLiveUpdatesDetail =>
      'Dùng Live Updates của Android 16 trên thiết bị được hỗ trợ. Thông báo nổi bật được ưu tiên hơn hộp tác vụ nổi.';

  @override
  String get backgroundLocation => 'Chạy có hỗ trợ vị trí';

  @override
  String get backgroundLocationDetail =>
      'Dùng cập nhật vị trí thô trong khi tác vụ chạy nền. Không lưu tọa độ hoặc gửi tọa độ đến dịch vụ AI. Cần bật chạy nền nâng cao và cấp quyền vị trí.';

  @override
  String get backgroundSilentAudio => 'Duy trì bằng âm thanh im lặng';

  @override
  String get backgroundSilentAudioDetail =>
      'Phát âm thanh im lặng khi tác vụ chạy nền. Nhường cho ghi âm và phát giọng nói. Cần bật chạy nền nâng cao; không cần quyền micro.';

  @override
  String get backgroundSpeech => 'Đọc to trong nền';

  @override
  String get backgroundSpeechDetail =>
      'Tiếp tục đọc to bằng hệ thống và mạng khi khóa màn hình hoặc chạy nền. Khi tắt, chuyển xuống nền sẽ tạm dừng đọc.';

  @override
  String get backgroundFinishVisibility =>
      'Thời gian hiển thị trạng thái hoàn tất';

  @override
  String get backgroundFinishImmediately => 'Ẩn ngay';

  @override
  String get backgroundFinishOneMinute => '1 phút';

  @override
  String get backgroundFinishFiveMinutes => '5 phút';

  @override
  String get backgroundFinishUntilForeground => 'Cho đến khi quay lại ứng dụng';

  @override
  String get backgroundFinishVisibilityDetail =>
      'Áp dụng cho hộp tác vụ trên Android và thẻ hoàn tất trên Màn hình khóa iOS. Quay lại ứng dụng sẽ xóa trạng thái hoàn tất; thời gian tối đa là 15 phút. Hủy tác vụ sẽ ẩn ngay.';

  @override
  String get backgroundOverlayIcon => 'Biểu tượng nổi';

  @override
  String get backgroundIconDefault => 'Biểu tượng Kelivo';

  @override
  String get backgroundIconImage => 'Chọn hình ảnh';

  @override
  String get backgroundIconEmoji => 'Chọn Emoji';

  @override
  String get backgroundPermissionsTitle => 'Quyền và cài đặt hệ thống';

  @override
  String get backgroundNotificationsPermission => 'Quyền thông báo';

  @override
  String get backgroundBatteryOptimization => 'Tối ưu pin';

  @override
  String get backgroundBatteryOptimizationDetail =>
      'Cho phép dùng pin không hạn chế để tác vụ nền chạy ổn định hơn.';

  @override
  String get backgroundAutostart => 'Tự khởi động và hoạt động nền';

  @override
  String get backgroundAutostartDetail =>
      'Hãy tự kiểm tra giới hạn tự khởi động và chạy nền của thiết bị. Android không cung cấp cách truy vấn quyền đáng tin cậy cho các cài đặt của nhà sản xuất này.';

  @override
  String get backgroundLocationPermission => 'Quyền vị trí';

  @override
  String get backgroundLocationAlways => 'Cho phép truy cập vị trí trong nền';

  @override
  String get backgroundLocationAlwaysDetail =>
      'Bạn có thể cấp quyền Luôn cho phép để truy cập vị trí trong nền. Quyền chỉ được yêu cầu khi bạn chọn thao tác này.';

  @override
  String get backgroundSystemSettings => 'Cài đặt hệ thống của ứng dụng';

  @override
  String get backgroundPermissionGranted => 'Đã cho phép';

  @override
  String get backgroundPermissionDenied => 'Chưa cho phép';

  @override
  String get backgroundPermissionLimited => 'Khi đang dùng ứng dụng';

  @override
  String get backgroundPermissionUnknown => 'Kiểm tra thủ công';

  @override
  String get backgroundPermissionNotDetermined => 'Chưa yêu cầu';

  @override
  String get backgroundRuntimeTitle => 'Trạng thái hiện tại';

  @override
  String get backgroundRuntimeActive => 'Đang chạy';

  @override
  String get backgroundRuntimeIdle => 'Không hoạt động';

  @override
  String get backgroundLocationActive => 'Vị trí trong nền';

  @override
  String get backgroundAudioActive => 'Âm thanh im lặng';

  @override
  String get backgroundActivityActive => 'Live Activity';

  @override
  String get backgroundOverlayActive => 'Cửa sổ nổi';

  @override
  String get backgroundLastError => 'Lần gián đoạn hoặc lỗi gần nhất';

  @override
  String get backgroundNoError => 'Chưa ghi nhận';

  @override
  String get backgroundUnsupported =>
      'Không khả dụng trên thiết bị này hoặc đã bị tắt trong cài đặt hệ thống';

  @override
  String get backgroundIosLimit =>
      'iOS kiểm soát việc chạy nền. Live Activities không tự duy trì hoạt động của ứng dụng. Thoát cưỡng bức có thể dừng tạo nội dung và trì hoãn xóa trạng thái trực tiếp cho đến khi mở lại ứng dụng.';

  @override
  String get backgroundAndroidLimit =>
      'Nếu tác vụ dừng, hãy kiểm tra cài đặt thông báo, pin và chạy nền của nhà sản xuất. Buộc dừng và hệ thống chấm dứt tiến trình vẫn có thể làm gián đoạn việc tạo nội dung.';

  @override
  String get backgroundStale =>
      'Trạng thái chưa cập nhật. Mở ứng dụng để kiểm tra.';

  @override
  String get backgroundIconError =>
      'Không thể nhập hình ảnh này. Vui lòng chọn hình ảnh khác.';

  @override
  String get backgroundNotificationChannels => 'Kênh thông báo';

  @override
  String get backgroundCompletionChannel => 'Kênh thông báo hoàn tất';

  @override
  String get backgroundOngoingChannel => 'Kênh thông báo tác vụ đang chạy';

  @override
  String get backgroundOverlayAppearance => 'Giao diện cửa sổ nổi';

  @override
  String get backgroundOverlayAppearanceDetail =>
      'Kích thước, hình ảnh, vòng tiến trình và nội dung hiển thị';

  @override
  String get backgroundOverlayPreviewHint =>
      'Kéo để di chuyển · Chạm để mở cuộc trò chuyện · Giữ để ẩn';

  @override
  String get backgroundOverlayCard => 'Thẻ';

  @override
  String get backgroundOverlayCircle => 'Biểu tượng tròn';

  @override
  String get backgroundOverlaySize => 'Kích thước và hình dạng';

  @override
  String get backgroundOverlayWidth => 'Chiều rộng';

  @override
  String get backgroundOverlayHeight => 'Chiều cao';

  @override
  String get backgroundOverlayCornerRadius => 'Bán kính góc';

  @override
  String get backgroundOverlayIconSize => 'Kích thước biểu tượng';

  @override
  String get backgroundOverlayProgressSize => 'Đường kính vòng tiến trình';

  @override
  String get backgroundOverlayProgressStroke => 'Độ dày vòng tiến trình';

  @override
  String get backgroundOverlayContent => 'Nội dung hiển thị';

  @override
  String get backgroundOverlayShowProgress => 'Hiển thị vòng tiến trình';

  @override
  String get backgroundOverlayShowTitle => 'Hiển thị tiêu đề';

  @override
  String get backgroundOverlayShowSubtitle => 'Hiển thị phụ đề';

  @override
  String get backgroundOverlayShowTime => 'Hiển thị thời gian đã trôi qua';

  @override
  String get backgroundOverlayShowClose => 'Hiển thị nút đóng';

  @override
  String get backgroundOverlayShowBackground => 'Hiển thị nền';

  @override
  String get backgroundOverlayShowBorder => 'Hiển thị đường viền';

  @override
  String get backgroundOverlayReset => 'Khôi phục giao diện mặc định';

  @override
  String get mcpStdioEnvironmentRequired =>
      'Cài đặt môi trường không gian làm việc để dùng STDIO trên thiết bị di động.';

  @override
  String get mcpArgumentsHint =>
      'Tách tham số bằng dấu cách; đặt giá trị chứa dấu cách trong dấu nháy. Dùng \'\' cho tham số rỗng.';

  @override
  String get mcpArgumentsInvalid =>
      'Kiểm tra dấu nháy chưa đóng hoặc ký tự thoát ở cuối tham số.';

  @override
  String get mcpImportEnvironment => 'Nhập từ Môi trường';

  @override
  String get mcpEnvironmentEmpty =>
      'Không có biến môi trường. Hãy thêm trong cài đặt Môi trường.';

  @override
  String get mcpEnvironmentHint =>
      'Kế thừa biến môi trường. Nhập một biến để tùy chỉnh giá trị cho máy chủ này.';

  @override
  String get mcpImportJson => 'Nhập JSON';

  @override
  String get mcpImportJsonHint =>
      'Dán cấu hình MCP của Claude Desktop hoặc Cursor. Xem trước và thêm máy chủ mà không thay thế máy chủ hiện có.';

  @override
  String get mcpImportPaste => 'Dán từ Bảng tạm';

  @override
  String get mcpImportPreview => 'Xem trước';

  @override
  String get mcpImportConfirm => 'Nhập';

  @override
  String get startupRecoverySnapshotTitle => 'Khôi phục từ bản sao cục bộ';

  @override
  String get startupRecoverySnapshotBody =>
      'Chọn một bản chụp trên thiết bị này để khôi phục cuộc trò chuyện và cài đặt, ngay cả khi không mở được cơ sở dữ liệu. Đừng gỡ cài đặt Kelivo: việc gỡ cũng xóa các bản chụp này.';

  @override
  String get startupRecoverySnapshotEmpty =>
      'Không tìm thấy bản chụp cơ sở dữ liệu nào trên thiết bị này. Hãy xuất dữ liệu trước khi thử cách khôi phục khác.';

  @override
  String get startupRecoverySnapshotButton => 'Chọn bản sao để khôi phục';

  @override
  String startupRecoverySnapshotConfirm(String when) {
    return 'Khôi phục cuộc trò chuyện và cài đặt từ bản chụp lúc $when? Những thay đổi sau bản chụp này sẽ không được bao gồm. Tệp đính kèm hiện có và bản chụp sẽ được giữ lại. Kelivo sẽ khởi động lại để hoàn tất khôi phục.';
  }

  @override
  String startupRecoverySnapshotFailed(String reason) {
    return 'Không thể chuẩn bị khôi phục bản chụp: $reason';
  }

  @override
  String get startupRecoverySnapshotReady =>
      'Bản chụp đã sẵn sàng. Khởi động lại Kelivo để hoàn tất khôi phục.';

  @override
  String get scheduledTasksTitle => 'Tác vụ theo lịch';

  @override
  String get scheduledTasksDescription =>
      'Tự động chạy tác vụ vào thời gian bạn chọn: bắt đầu cuộc trò chuyện mới, tiếp tục hỏi hoặc chạy lại một câu hỏi.';

  @override
  String get scheduledTasksEmpty => 'Ngày của bạn, theo lịch trình';

  @override
  String get scheduledTasksEmptyDetail =>
      'Thêm tác vụ cho bản tin buổi sáng, đánh giá hằng ngày hoặc bất cứ việc gì bạn muốn chạy định kỳ.';

  @override
  String get scheduledTasksAdd => 'Thêm tác vụ';

  @override
  String get scheduledTasksEdit => 'Chỉnh sửa tác vụ';

  @override
  String get scheduledTasksName => 'Tên';

  @override
  String get scheduledTasksNameHint => 'Bản tin buổi sáng';

  @override
  String get scheduledTasksPrompt => 'Lời nhắc';

  @override
  String get scheduledTasksPromptHint => 'Bạn muốn trợ lý làm gì?';

  @override
  String get scheduledTasksAssistant => 'Trợ lý';

  @override
  String get scheduledTasksChooseAssistant => 'Chọn trợ lý';

  @override
  String get scheduledTasksAssistantMissing => 'Trợ lý không khả dụng';

  @override
  String get scheduledTasksTime => 'Thời gian';

  @override
  String get scheduledTasksTimeHint => 'Định dạng 24 giờ, ví dụ 08:00';

  @override
  String get scheduledTasksRepeat => 'Lặp lại';

  @override
  String get scheduledTasksEveryDay => 'Hằng ngày';

  @override
  String get scheduledTasksWeekdays => 'Ngày trong tuần';

  @override
  String get scheduledTasksEnabled => 'Đã bật';

  @override
  String get scheduledTasksPermission => 'Báo thức và lời nhắc';

  @override
  String get scheduledTasksPermissionDetail =>
      'Cho phép báo thức chính xác để chạy tác vụ vào thời gian bạn chọn. Tác vụ đã bật sẽ chờ đến khi được cấp quyền.';

  @override
  String get scheduledTasksPermissionAction => 'Cho phép';

  @override
  String get scheduledTasksReliability =>
      'Cho phép Kelivo không bị giới hạn trong cài đặt pin để chạy ổn định hơn. Buộc dừng ứng dụng sẽ hủy báo thức cho đến khi bạn mở lại. Các lần chạy bị lỡ sẽ bị bỏ qua; tác vụ theo múi giờ của thiết bị.';

  @override
  String get scheduledTasksExecutionDetail =>
      'Kết quả được lưu trong cuộc trò chuyện. Thông báo hoàn tất hiển thị bản xem trước câu trả lời và mở cuộc trò chuyện khi được chạm. Lượt chạy dừng sau 10 phút hoặc khi cần người dùng nhập thông tin hay phê duyệt công cụ.';

  @override
  String get scheduledTasksRunNow => 'Chạy ngay';

  @override
  String get scheduledTasksHistory => 'Lịch sử chạy';

  @override
  String get scheduledTasksNoRuns => 'Chưa có lượt chạy';

  @override
  String get scheduledTasksRunning => 'Đang chạy';

  @override
  String get scheduledTasksCompleted => 'Đã hoàn tất';

  @override
  String get scheduledTasksFailed => 'Thất bại';

  @override
  String get scheduledTasksInterrupted => 'Đã gián đoạn';

  @override
  String get scheduledTasksPaused => 'Đã tạm dừng';

  @override
  String get scheduledTasksWaitingPermission => 'Đang chờ quyền';

  @override
  String scheduledTasksNextRun(String time) {
    return 'Tiếp theo: $time';
  }

  @override
  String get scheduledTasksDelete => 'Xóa tác vụ';

  @override
  String get scheduledTasksDeleteDetail =>
      'Xóa lịch này và lịch sử chạy? Các cuộc trò chuyện đã tạo sẽ được giữ lại.';

  @override
  String get scheduledTasksSave => 'Lưu';

  @override
  String get scheduledTasksCancel => 'Hủy';

  @override
  String get scheduledTasksInvalid =>
      'Nhập tên, lời nhắc và trợ lý, đồng thời chọn ít nhất một ngày cho lịch tùy chỉnh.';

  @override
  String get scheduledTasksLoading => 'Đang tải…';

  @override
  String get scheduledTasksOpenChat => 'Xem cuộc trò chuyện';

  @override
  String get scheduledTasksNeedsInput =>
      'Đã dừng vì cần người dùng nhập thông tin hoặc phê duyệt công cụ. Mở cuộc trò chuyện để tiếp tục.';

  @override
  String get scheduledTasksTimeout => 'Đã đạt giới hạn thời gian thực thi.';

  @override
  String get scheduledTasksProcessTerminated =>
      'Android đã dừng lượt chạy trước.';

  @override
  String get scheduledTasksOnce => 'Một lần';

  @override
  String get scheduledTasksCustom => 'Tùy chỉnh';

  @override
  String get scheduledTasksExecution => 'Tác vụ';

  @override
  String get scheduledTasksMode => 'Thao tác';

  @override
  String get scheduledTasksNewChat => 'Cuộc trò chuyện mới';

  @override
  String get scheduledTasksFollowUp => 'Tiếp tục hỏi';

  @override
  String get scheduledTasksRegenerate => 'Chạy lại';

  @override
  String get scheduledTasksChat => 'Cuộc trò chuyện';

  @override
  String get scheduledTasksChooseChat => 'Chọn một cuộc trò chuyện';

  @override
  String get scheduledTasksMessage => 'Câu hỏi cần chạy lại';

  @override
  String get scheduledTasksChooseMessage => 'Chọn một câu hỏi';

  @override
  String get scheduledTasksAttachmentMessage => 'Tin nhắn có tệp đính kèm';

  @override
  String get scheduledTasksModel => 'Mô hình';

  @override
  String get scheduledTasksChooseModel => 'Chọn một mô hình';

  @override
  String get scheduledTasksModelDefault =>
      'Dùng mô hình của cuộc trò chuyện hoặc trợ lý';

  @override
  String get scheduledTasksSchedule => 'Lịch chạy';

  @override
  String get scheduledTasksActiveWindow => 'Ngày hiệu lực';

  @override
  String get scheduledTasksStartDate => 'Ngày bắt đầu';

  @override
  String get scheduledTasksEndDate => 'Ngày kết thúc';

  @override
  String get scheduledTasksActiveWindowDetail =>
      'Chỉ chạy trong khoảng ngày này, kể cả ngày kết thúc. Bỏ trống một ngày nếu không muốn giới hạn.';

  @override
  String get scheduledTasksDate => 'Ngày';

  @override
  String get scheduledTasksDateUnrestricted => 'Không giới hạn';

  @override
  String get scheduledTasksClear => 'Xóa';

  @override
  String get scheduledTasksSearch => 'Tìm kiếm';

  @override
  String get scheduledTasksNoTargets =>
      'Không có mục nào phù hợp với trợ lý này';

  @override
  String get scheduledTasksFutureDate =>
      'Hãy chọn ngày và giờ chạy trong tương lai.';

  @override
  String get scheduledTasksDateRangeInvalid =>
      'Ngày kết thúc phải trùng hoặc sau ngày bắt đầu.';

  @override
  String get scheduledTasksRegenerateDetail =>
      'Tạo một câu trả lời khác cho câu hỏi đã chọn bằng ngữ cảnh ban đầu. Các câu trả lời hiện có và tin nhắn sau đó vẫn được giữ lại.';

  @override
  String get scheduledTasksSaving => 'Đang lưu…';

  @override
  String get scheduledTasksFinished => 'Lịch đã kết thúc';

  @override
  String get scheduledTasksModelMissing =>
      'Mô hình đã chọn không khả dụng. Hãy chỉnh sửa tác vụ này để chọn mô hình khác.';

  @override
  String get scheduledTasksChatMissing =>
      'Cuộc trò chuyện không khả dụng hoặc thuộc về trợ lý khác.';

  @override
  String get scheduledTasksMessageMissing =>
      'Câu hỏi đã chọn không còn khả dụng.';

  @override
  String get scheduledTasksChatBusy =>
      'Cuộc trò chuyện này đang tạo câu trả lời. Lượt chạy theo lịch đã bị bỏ qua.';

  @override
  String get scheduledTasksDesktopEmpty => 'Không có tác vụ theo lịch';

  @override
  String get scheduledTasksDesktopReliability =>
      'Tác vụ chỉ chạy khi Kelivo đang chạy, kể cả khi thu nhỏ hoặc nằm trong khay hệ thống. Các thời điểm bị lỡ sau khi thoát ứng dụng hoặc khi máy tính ngủ sẽ bị bỏ qua. Kelivo sẽ không tự khởi động.';

  @override
  String get scheduledTasksDesktopExecutionDetail =>
      'Kết quả được lưu trong các cuộc trò chuyện. Hãy mở chúng từ lịch sử chạy của tác vụ. Mỗi lượt chạy dừng sau 10 phút hoặc khi cần người dùng nhập thông tin hay phê duyệt công cụ.';

  @override
  String get worldBookStickyLabel => 'Duy trì (số tin nhắn)';

  @override
  String get worldBookStickyHint =>
      'Giữ mục này hoạt động trong N tin nhắn sau khi kích hoạt. Các lần trùng khớp tiếp theo không kéo dài thời gian này. Đặt 0 để tắt hiệu ứng.';

  @override
  String get worldBookCooldownLabel => 'Thời gian chờ (số tin nhắn)';

  @override
  String get worldBookCooldownHint =>
      'Không cho kích hoạt lại trong N tin nhắn sau khi kích hoạt hoặc sau khi thời gian duy trì kết thúc. Đặt 0 để tắt hiệu ứng.';

  @override
  String get worldBookDelayLabel => 'Độ trễ (số tin nhắn)';

  @override
  String get worldBookDelayHint =>
      'Chỉ cho phép kích hoạt khi cuộc trò chuyện có ít nhất N tin nhắn. Đếm từng tin nhắn riêng lẻ, không đếm lượt trao đổi. Đặt 0 để tắt hiệu ứng.';

  @override
  String get worldBookDragToReorder => 'Kéo để sắp xếp lại';

  @override
  String worldBookEnabledCount(int enabled, int total) {
    return 'Đã bật $enabled/$total';
  }

  @override
  String get assistantConversationSystemPromptTitle =>
      'Lời nhắc hệ thống riêng cho từng cuộc trò chuyện';

  @override
  String get assistantConversationSystemPromptHint =>
      'Cho phép mỗi cuộc trò chuyện dùng lời nhắc hệ thống riêng.';

  @override
  String get assistantConversationInjectionTitle =>
      'Chèn chỉ dẫn riêng cho từng cuộc trò chuyện';

  @override
  String get assistantConversationInjectionHint =>
      'Chọn chỉ dẫn chèn và sách thế giới cho từng cuộc trò chuyện. Mặc định không chọn mục nào.';

  @override
  String get conversationSystemPromptTitle =>
      'Lời nhắc hệ thống của cuộc trò chuyện';

  @override
  String get conversationSystemPromptHint =>
      'Chỉ áp dụng cho cuộc trò chuyện này. Để trống để dùng lời nhắc hệ thống của trợ lý.';

  @override
  String get conversationSystemPromptClear => 'Dùng lời nhắc của trợ lý';

  @override
  String get conversationSystemPromptPlaceholder =>
      'Viết lời nhắc hệ thống cho cuộc trò chuyện này…';

  @override
  String get conversationPromptScope => 'Cuộc trò chuyện này';

  @override
  String get oauthAccountsTab => 'Tài khoản';

  @override
  String get oauthLogin => 'Đăng nhập';

  @override
  String oauthLoginTo(String provider) {
    return 'Đăng nhập vào $provider';
  }

  @override
  String get oauthConnected => 'Đã kết nối';

  @override
  String get oauthNotConnected => 'Chưa kết nối';

  @override
  String oauthWaiting(String provider) {
    return 'Đang chờ $provider ủy quyền';
  }

  @override
  String get oauthCancel => 'Hủy ủy quyền';

  @override
  String get oauthOpenBrowser => 'Mở trang ủy quyền';

  @override
  String get oauthCopyCode => 'Sao chép mã';

  @override
  String get oauthCodeHint => 'Nhập mã này trên trang ủy quyền';

  @override
  String get oauthDeviceHint =>
      'Trước tiên, hãy bật đăng nhập bằng mã thiết bị trong cài đặt bảo mật ChatGPT hoặc quyền của không gian làm việc.';

  @override
  String get oauthDeviceLogin => 'Dùng mã thiết bị';

  @override
  String get oauthDetails => 'Xem chi tiết tài khoản';

  @override
  String get oauthConnectAnother => 'Kết nối tài khoản khác';

  @override
  String get oauthRelogin => 'Đăng nhập lại';

  @override
  String get oauthNeedsLogin => 'Cần đăng nhập lại';

  @override
  String oauthExpired(String provider) {
    return 'Phiên đăng nhập $provider đã hết hạn';
  }

  @override
  String get oauthLoginRestored =>
      'Đã đăng nhập. Hãy dùng nút thử lại của tin nhắn để gửi lại.';

  @override
  String get oauthLogout => 'Đăng xuất';

  @override
  String get oauthLogoutDescription =>
      'Xóa thông tin đăng nhập đã lưu của tài khoản này khỏi thiết bị';

  @override
  String get oauthRefreshing => 'Đang làm mới ủy quyền…';

  @override
  String get oauthRefreshUsage => 'Làm mới mức sử dụng';

  @override
  String get oauthUsageDetails => 'Chi tiết mức sử dụng';

  @override
  String get oauthUsageUnavailable => 'Hiện không thể lấy dữ liệu mức sử dụng';

  @override
  String oauthLastUpdated(String time) {
    return 'Cập nhật $time';
  }

  @override
  String get oauthSyncModels => 'Đồng bộ';

  @override
  String get oauthSyncing => 'Đang đồng bộ mô hình…';

  @override
  String get oauthModelsHint =>
      'Các mô hình khả dụng được đồng bộ từ tài khoản của bạn. Hãy chọn mô hình xuất hiện trong trình chọn mô hình. Lựa chọn của bạn vẫn được giữ khi đồng bộ hoặc đăng nhập lại.';

  @override
  String get oauthNoModels => 'Đồng bộ mô hình để bắt đầu trò chuyện';

  @override
  String get oauthConnection => 'Kết nối';

  @override
  String get oauthConnectionInfo => 'Chi tiết kết nối';

  @override
  String get oauthEndpoint => 'Điểm cuối';

  @override
  String get oauthScope => 'Phạm vi ủy quyền';

  @override
  String get oauthAccountId => 'ID tài khoản';

  @override
  String get oauthTokenExpiry => 'Token hết hạn';

  @override
  String get oauthName => 'Tên nhà cung cấp';

  @override
  String get oauthEnabledHint =>
      'Hiển thị các mô hình này trong trình chọn mô hình';

  @override
  String get oauthNetwork => 'Proxy mạng';

  @override
  String get oauthFollowGlobal => 'Theo cài đặt toàn cục';

  @override
  String get oauthCustomRequest => 'Yêu cầu tùy chỉnh';

  @override
  String get oauthWeekly => 'Chu kỳ hàng tuần';

  @override
  String get oauthMonthly => 'Chu kỳ hàng tháng';

  @override
  String get oauthTotal => 'Tổng hạn mức';

  @override
  String oauthHours(String count) {
    return 'Chu kỳ $count giờ';
  }

  @override
  String oauthMinutes(String count) {
    return 'Chu kỳ $count phút';
  }

  @override
  String oauthDays(String count) {
    return 'Chu kỳ $count ngày';
  }

  @override
  String get oauthWindow => 'Chu kỳ sử dụng';

  @override
  String oauthResetsAt(String time) {
    return 'Đặt lại $time';
  }

  @override
  String oauthUsedValue(String value) {
    return 'Đã dùng $value';
  }

  @override
  String get oauthNetworkError =>
      'Không thể kết nối. Hãy kiểm tra mạng và thử lại.';

  @override
  String get oauthDnsError =>
      'Tra cứu DNS thất bại. Hãy kiểm tra cài đặt DNS của mạng hoặc proxy.';

  @override
  String get oauthTlsError =>
      'Kết nối TLS thất bại. Hãy kiểm tra chứng chỉ được mạng hoặc proxy của bạn sử dụng.';

  @override
  String get oauthProxyError =>
      'Kết nối proxy thất bại. Hãy kiểm tra địa chỉ proxy và cài đặt xác thực.';

  @override
  String get oauthConnectionError =>
      'Kết nối thất bại hoặc bị gián đoạn. Hãy kiểm tra cài đặt mạng hoặc proxy.';

  @override
  String get oauthConnectionTimeout =>
      'Hết thời gian chờ kết nối đến máy chủ. Hãy kiểm tra cài đặt mạng hoặc proxy.';

  @override
  String get oauthSendTimeout =>
      'Hết thời gian chờ gửi yêu cầu. Hãy kiểm tra mạng và thử lại.';

  @override
  String get oauthReceiveTimeout =>
      'Hết thời gian chờ máy chủ phản hồi. Vui lòng thử lại.';

  @override
  String get oauthRequestTimeout =>
      'Yêu cầu đã hết thời gian chờ. Hãy kiểm tra cài đặt mạng hoặc proxy rồi thử lại.';

  @override
  String oauthFailureStage(String stage) {
    return 'Lỗi ở: $stage';
  }

  @override
  String get oauthStageRequestDeviceCode => 'Đang yêu cầu mã thiết bị';

  @override
  String get oauthStageWaitDeviceAuthorization => 'Đang chờ ủy quyền thiết bị';

  @override
  String get oauthStagePrepareBrowser =>
      'Đang chuẩn bị đăng nhập qua trình duyệt';

  @override
  String get oauthStageBrowserAuthorization =>
      'Ủy quyền và gọi lại qua trình duyệt';

  @override
  String get oauthStageExchangeToken => 'Đang trao đổi mã ủy quyền';

  @override
  String get oauthStageRefreshToken => 'Đang làm mới token đăng nhập';

  @override
  String get oauthInvalidResponse =>
      'Ủy quyền chưa hoàn tất. Vui lòng thử lại.';

  @override
  String get oauthTimeout => 'Ủy quyền đã hết thời gian chờ. Vui lòng thử lại.';

  @override
  String get oauthDenied => 'Ủy quyền không được cấp. Vui lòng thử lại.';

  @override
  String get oauthSaving => 'Đang kết nối tài khoản…';

  @override
  String get oauthQuotaExceeded => 'Tài khoản này không còn hạn mức khả dụng.';

  @override
  String get oauthRateLimited => 'Có quá nhiều yêu cầu. Vui lòng thử lại sau.';

  @override
  String get oauthPermissionDenied =>
      'Tài khoản này không thể truy cập tài nguyên này.';

  @override
  String get oauthRequestFailed => 'Nhà cung cấp không thể hoàn tất yêu cầu.';

  @override
  String get oauthQuotaAvailable => 'Còn hạn mức';

  @override
  String oauthSavedResets(String count) {
    return 'Số lần đặt lại hạn mức khả dụng: $count';
  }

  @override
  String get oauthPrimaryWindow => 'Chu kỳ chính';

  @override
  String get oauthSecondaryWindow => 'Chu kỳ phụ';

  @override
  String get oauthAuthorizationCode => 'Mã ủy quyền hoặc URL gọi lại';

  @override
  String get oauthAuthorizationCodeHint =>
      'Nếu trình duyệt không tự quay lại, hãy dán URL gọi lại cuối cùng hoặc mã ủy quyền vào đây.';

  @override
  String get oauthInvalidAuthorizationCode =>
      'Nhập mã hoặc URL gọi lại từ lần đăng nhập này.';

  @override
  String get oauthSubmitAuthorizationCode => 'Hoàn tất đăng nhập';

  @override
  String get oauthExtraUsage => 'Mức sử dụng bổ sung';

  @override
  String get oauthMonthlyTotal => 'Tổng hạn mức tháng';

  @override
  String get oauthMonthlyCode => 'Hạn mức Code hàng tháng';

  @override
  String get oauthSpendCap => 'Giới hạn chi tiêu tín dụng';

  @override
  String get oauthOnDemand => 'Hạn mức theo nhu cầu';

  @override
  String get oauthQuotaAdvisory =>
      'Chỉ để tham khảo: tín dụng tuần đang còn hiệu lực khiến giới hạn tháng này chưa chắc chắn.';

  @override
  String oauthCreditsValue(String value) {
    return '$value tín dụng';
  }

  @override
  String oauthRemainingValue(String value) {
    return 'Còn lại $value';
  }

  @override
  String get oauthPromptCachingHelp =>
      'Tái sử dụng ngữ cảnh giữa các tin nhắn và chọn thời gian lưu bộ nhớ đệm.';

  @override
  String get scheduledTasksPreparation => 'Thực thi và thông báo';

  @override
  String get scheduledTasksAllowPreparation => 'Cho phép chuẩn bị trước';

  @override
  String get scheduledTasksPreparationDetail =>
      'Chuẩn bị trước dành cho các tác vụ văn bản không cần thông tin hiện tại. Không thể dùng công cụ hoặc tệp đính kèm, cũng không thể thực hiện hành động bên ngoài.';

  @override
  String get scheduledTasksIOSDetail =>
      'Giới hạn chạy nền của iOS khiến Kelivo không thể tự đánh thức vào giờ đã đặt để chạy mô hình. Thay vào đó, nội dung được chuẩn bị khi ứng dụng có thể chạy và hệ thống sẽ hiển thị thông báo vào giờ đã lên lịch. Chỉ lần chạy tiếp theo được chuẩn bị. Quá trình chuẩn bị có thể không hoàn tất sau khi rồi ứng dụng; hãy mở lại Kelivo để chuẩn bị các lần chạy tiếp theo.';

  @override
  String get scheduledTasksContextPolicy => 'Ngữ cảnh cuộc trò chuyện';

  @override
  String get scheduledTasksContextLatest => 'Theo cuộc trò chuyện mới nhất';

  @override
  String get scheduledTasksContextSnapshot => 'Dùng ảnh chụp khi chuẩn bị';

  @override
  String get scheduledTasksUnavailable => 'Khi không thể thực thi';

  @override
  String get scheduledTasksRemind => 'Chỉ gửi lời nhắc';

  @override
  String get scheduledTasksSkip => 'Bỏ qua lần chạy này';

  @override
  String get scheduledTasksNotify => 'Thông báo kết quả';

  @override
  String get scheduledTasksShowPreview =>
      'Hiển thị nội dung kết quả trong thông báo';

  @override
  String get scheduledTasksPreparationWindow => 'Chuẩn bị trước tối đa';

  @override
  String get scheduledTasksPreparationAttempts => 'Giới hạn số lần thử tự động';

  @override
  String get scheduledTasksPreparationCooldown =>
      'Khoảng cách tối thiểu (phút)';

  @override
  String get scheduledTasksPreparationBudget =>
      'Trên tất cả các tác vụ, mỗi thời điểm chỉ chuẩn bị tối đa một kết quả. Tự động chuẩn bị sẽ tạm dừng sau tổng cộng sáu lần thử mỗi giờ, kể cả các yêu cầu đã hủy. “Chuẩn bị ngay” không bị giới hạn số lần thử.';

  @override
  String get scheduledTasksPreparing => 'Đang chuẩn bị kết quả';

  @override
  String get scheduledTasksPrepared => 'Kết quả đã chuẩn bị';

  @override
  String get scheduledTasksPendingPreparation => 'Kết quả chưa được chuẩn bị';

  @override
  String get scheduledTasksNotificationRegistered => 'Đã lên lịch thông báo';

  @override
  String get scheduledTasksNotificationUnavailable => 'Chưa lên lịch thông báo';

  @override
  String get scheduledTasksReminded => 'Đã đến hạn · Chỉ nhắc nhở';

  @override
  String get scheduledTasksSkipped => 'Đã bỏ qua';

  @override
  String get scheduledTasksCancelled => 'Đã hủy';

  @override
  String get scheduledTasksReminderBody =>
      'Tác vụ theo lịch của bạn đã đến hạn. Hãy mở Kelivo để tiếp tục.';

  @override
  String get scheduledTasksResultBody =>
      'Kết quả tác vụ theo lịch của bạn đã sẵn sàng.';

  @override
  String get scheduledTasksNotificationPermission =>
      'Cho phép thông báo tác vụ';

  @override
  String get scheduledTasksPreparationCost =>
      'Chuẩn bị trước sẽ gọi mô hình và có thể phát sinh thêm chi phí. Với “Theo cuộc trò chuyện mới nhất”, các tin nhắn mới trước giờ đến hạn có thể khiến kết quả đã chuẩn bị không còn hiệu lực. Kết quả không được dùng hoặc đã hủy vẫn có thể bị tính phí, và chuẩn bị lại sẽ tạo thêm một yêu cầu mô hình.';

  @override
  String get scheduledTasksAllowPreparationTip =>
      'Tạo kết quả tiếp theo trước giờ đã lên lịch, khi Kelivo có thể chạy. Kết quả chỉ xuất hiện trong cuộc trò chuyện khi đến hạn. Quá trình chuẩn bị chỉ dùng văn bản, không dùng công cụ, tệp đính kèm hoặc nội dung yêu cầu tùy chỉnh. Quá trình này có thể phát sinh phí mô hình.';

  @override
  String get scheduledTasksContextPolicyTip =>
      'Theo cuộc trò chuyện mới nhất: trước khi tác vụ đến hạn, tin nhắn mới, nội dung chỉnh sửa hoặc việc chuyển phiên bản tin nhắn sẽ khiến kết quả đã chuẩn bị mất hiệu lực; chuẩn bị lại sẽ dùng thêm một lượt thử và có thể phát sinh thêm chi phí. Khi đến hạn, kết quả thông báo đã lưu sẽ được thêm nguyên văn vào cuộc trò chuyện.\n\nDùng ảnh chụp khi chuẩn bị: giữ lại kết quả đã chuẩn bị ngay cả khi cuộc trò chuyện thay đổi. Kết quả sẽ không phản ánh các tin nhắn sau đó.';

  @override
  String get scheduledTasksPreparationWindowTip =>
      'Khoảng thời gian trước giờ đã lên lịch mà quá trình chuẩn bị có thể bắt đầu, tối đa 24 giờ. Ví dụ: mở Kelivo vào buổi trưa có thể chuẩn bị lời nhắc cho sáng hôm sau. Khoảng thời gian càng dài thì càng có nhiều cơ hội chuẩn bị, nhưng kết quả có thể kém cập nhật hơn. Khoảng thời gian này không thay đổi giờ đã lên lịch cũng không đảm bảo chạy trong nền. “Chuẩn bị ngay” bỏ qua thời gian chờ tự động này và mọi giới hạn số lần thử.';

  @override
  String get scheduledTasksPreparationAttemptsTip =>
      'Tự động chuẩn bị sẽ tạm dừng khi lần chạy này đạt tổng giới hạn số lần thử. Các lần thử đầu tiên, thất bại, hủy và chuẩn bị thủ công đều được tính vào bản ghi. “Chuẩn bị ngay” vẫn có thể chạy sau khi đạt giới hạn này. Càng thử nhiều thì càng có thể phát sinh thêm phí mô hình; đây không phải giới hạn chi tiêu.';

  @override
  String get scheduledTasksPreparationCooldownTip =>
      'Thởi gian tối thiểu giữa các thời điểm bắt đầu chuẩn bị cho cùng một lần chạy. Chờ lâu hơn giúp giảm yêu cầu lặp lại. Việc thử lại vẫn cần ứng dụng có thể chạy; đây không phải bộ hẹn giờ chạy nền. “Chuẩn bị ngay” bỏ qua thời gian chờ tự động này và mọi giới hạn số lần thử.';

  @override
  String get scheduledTasksUnavailableTip =>
      'Nếu không có kết quả đã chuẩn bị và tác vụ không thể chạy khi đến hạn, hãy gửi lời nhắc hoặc bỏ qua lần chạy. Lời nhắc không chứa câu trả lời được tạo và yêu cầu bật thông báo. Nếu Kelivo đang mở khi tác vụ đến hạn, ứng dụng có thể chạy tác vụ ngay lúc đó.';

  @override
  String get scheduledTasksNotifyTip =>
      'Cho phép thông báo kết quả và lời nhắc dự phòng. Tắt tùy chọn này không dừng tác vụ hoặc các lệnh gọi mô hình, cũng không ngăn phí chuẩn bị. Bạn cũng cần cấp quyền thông báo hệ thống.';

  @override
  String get scheduledTasksShowPreviewTip =>
      'Hiển thị nội dung kết quả đã chuẩn bị trong thông báo, kể cả trên màn hình khóa nếu cài đặt hệ thống cho phép. Tắt tùy chọn này để chỉ hiển thị thông báo chung; kết quả đầy đủ vẫn có trong cuộc trò chuyện. Cài đặt quyền riêng tư thông báo toàn cục cũng được áp dụng.';

  @override
  String scheduledTasksHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giờ',
      one: '1 giờ',
    );
    return '$_temp0';
  }

  @override
  String scheduledTasksMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count phút',
      one: '1 phút',
    );
    return '$_temp0';
  }

  @override
  String get scheduledTasksPreparationOff => 'Đã tắt chuẩn bị';

  @override
  String get scheduledTasksPreparationQueued => 'Đang xếp hàng';

  @override
  String get scheduledTasksPreparationQueuedDetail =>
      'Một tác vụ khác đang được chuẩn bị. Các tác vụ đủ điều kiện sẽ tiếp tục theo thứ tự giờ đến hạn.';

  @override
  String get scheduledTasksPreparationIdle => 'Đang chờ cuộc trò chuyện rảnh';

  @override
  String get scheduledTasksPreparationIdleDetail =>
      'Quá trình chuẩn bị tiếp tục sau khi các câu trả lời đang chạy hoàn tất và ngữ cảnh của tác vụ này ổn định.';

  @override
  String get scheduledTasksPreparationWindowWaiting =>
      'Ngoài khung giờ chuẩn bị';

  @override
  String get scheduledTasksPreparationCooldownWaiting => 'Đang chờ để thử lại';

  @override
  String scheduledTasksPreparationRetryAt(String time) {
    return 'Có thể thử lại sau $time';
  }

  @override
  String get scheduledTasksPreparationLimitReached =>
      'Đã đạt giới hạn số lần thử tự động';

  @override
  String scheduledTasksPreparationAttemptsUsed(int count, int limit) {
    return 'Lần chạy này đã dùng $count lượt thử; giới hạn tự động là $limit. Hãy dùng Chuẩn bị ngay để tiếp tục thủ công.';
  }

  @override
  String get scheduledTasksPreparationHourlyLimit =>
      'Đã đạt giới hạn tự động theo giờ';

  @override
  String get scheduledTasksPreparationHourlyLimitDetail =>
      'Tự động chuẩn bị sẽ tạm dừng cho đến khi có lại dung lượng theo giờ. Bạn vẫn có thể dùng Chuẩn bị ngay.';

  @override
  String get scheduledTasksPreparationUnavailable => 'Không thể chuẩn bị';

  @override
  String get scheduledTasksPreparationReadFailed =>
      'Không thể đọc ngữ cảnh tác vụ. Hệ thống sẽ kiểm tra lại trong giây lát; hãy xem lịch sử thực thi để biết chi tiết.';

  @override
  String get scheduledTasksPreparationResultRetained =>
      'Không thể kiểm tra ngữ cảnh. Kết quả đã chuẩn bị vẫn được giữ lại và sẽ được kiểm tra lại.';

  @override
  String get scheduledTasksPreparationContextChanged =>
      'Ngữ cảnh cuộc trò chuyện hoặc tác vụ đã thay đổi nên kết quả trước đó đã bị loại bỏ.';

  @override
  String get scheduledTasksPreparationPublishing =>
      'Đang chờ thêm vào cuộc trò chuyện';

  @override
  String get scheduledTasksPreparationPublishingDetail =>
      'Kết quả đã lưu sẽ được thêm vào cuộc trò chuyện khi câu trả lời hiện tại hoàn tất.';

  @override
  String get scheduledTasksPreparationPrompt => 'Lời nhắc chuẩn bị';

  @override
  String get scheduledTasksPreparationPromptTip =>
      'Chỉ dẫn hệ thống bổ sung chỉ dùng khi chuẩn bị tác vụ này trước, tách biệt với chỉ dẫn của tác vụ. Bạn có thể thay đổi phong cách hoặc xóa hoàn toàn các chỉ dẫn này. Công cụ và thông tin trực tiếp vẫn không khả dụng. Chỉnh sửa lời nhắc này sẽ khiến mọi kết quả đã chuẩn bị trước giờ đến hạn mất hiệu lực; chuẩn bị lại có thể phát sinh thêm phí mô hình.';

  @override
  String get scheduledTasksPreparationPromptEmpty =>
      'Để trống nếu không muốn thêm chỉ dẫn chuẩn bị';

  @override
  String scheduledTasksPreparationPromptVariables(
    String timeVariable,
    String offsetVariable,
  ) {
    return 'Phần giữ chỗ: $timeVariable là giờ gửi theo lịch tại địa phương; $offsetVariable là độ lệch UTC của giờ đó. Các phần này được thay thế khi chuẩn bị kết quả.';
  }

  @override
  String get scheduledTasksPrepareNow => 'Chuẩn bị ngay';

  @override
  String get scheduledTasksPrepareNowDetail =>
      'Chuẩn bị kết quả tiếp theo ngay bây giờ và gửi vào giờ đã lên lịch. Các khoảng chờ tự động và giới hạn số lần thử không áp dụng. Thao tác này có thể phát sinh phí mô hình. Kết quả đã chuẩn bị sẵn sẽ được tái sử dụng.';

  @override
  String get scheduledTasksPrepareNowReady =>
      'Kết quả tiếp theo đã được chuẩn bị sẵn. Không có yêu cầu mô hình bổ sung nào được thực hiện.';

  @override
  String get scheduledTasksPrepareNowStarted =>
      'Đang chuẩn bị kết quả tiếp theo cho giờ đã lên lịch.';

  @override
  String get scheduledTasksPrepareNowBusy =>
      'Một tác vụ khác đang được chuẩn bị. Vui lòng thử lại khi tác vụ đó hoàn tất.';

  @override
  String get scheduledTasksPrepareNowChatBusy =>
      'Vui lòng đợi câu trả lời hiện tại hoàn tất rồi thử lại.';

  @override
  String get scheduledTasksPrepareNowDisabled =>
      'Trước tiên, hãy bật tác vụ này và tính năng chuẩn bị trước. Không thể chuẩn bị trước cho tác vụ tạo lại.';

  @override
  String get scheduledTasksPrepareNowUnavailable =>
      'Chưa thể chuẩn bị. Vui lòng thử lại trong giây lát.';

  @override
  String get scheduledTasksPrepareNowNoUpcoming =>
      'Không có lần chạy sắp tới để chuẩn bị. Hãy kiểm tra giờ và trạng thái bật của tác vụ.';

  @override
  String get phoneControlTitle => 'Điều khiển điện thoại';

  @override
  String get phoneControlSubtitle =>
      'Đọc màn hình và thực hiện thao tác qua Trợ năng';

  @override
  String get phoneControlAccessibilityService => 'Dịch vụ trợ năng';

  @override
  String get phoneControlOpenSettings => 'Mở cài đặt trợ năng';

  @override
  String get phoneControlRefresh => 'Làm mới trạng thái';

  @override
  String get phoneControlChecking => 'Đang kiểm tra trạng thái dịch vụ…';

  @override
  String get phoneControlReady => 'Đã bật và kết nối';

  @override
  String get phoneControlDisabled => 'Chưa bật';

  @override
  String get phoneControlDisconnected =>
      'Đã bật nhưng chưa kết nối. Hãy thử tắt rồi bật lại dịch vụ trong cài đặt hệ thống, sau đó làm mới.';

  @override
  String get phoneControlStatusUnavailable =>
      'Không thể đọc trạng thái dịch vụ. Hãy làm mới để thử lại.';

  @override
  String get phoneControlSettingsUnavailable =>
      'Không thể mở cài đặt. Hãy mở thủ công Cài đặt Android → Trợ năng.';

  @override
  String get phoneControlUsageTitle => 'Cách hoạt động';

  @override
  String get phoneControlDisclosure =>
      'Khi bạn yêu cầu tác vụ điều khiển điện thoại trong cuộc trò chuyện, trợ lý có thể đọc màn hình hiện tại, chạm, nhập văn bản, cuộn, điều hướng và mở ứng dụng. Nội dung màn hình được gửi đến nhà cung cấp mô hình đã cấu hình cho cuộc trò chuyện đó và được lưu trong kết quả công cụ. Các trường mật khẩu được ẩn. Dịch vụ này không ghi lại nội dung màn hình liên tục. Bạn có thể tắt công cụ này cho trợ lý hoặc tắt dịch vụ trong cài đặt hệ thống bất cứ lúc nào.';

  @override
  String get phoneControlAssistantTitle => 'Bật công cụ cho trợ lý của bạn';

  @override
  String get phoneControlAssistantHint =>
      'Cần bật cả hai quyền: bật tính năng điều khiển điện thoại của Kelivo trong cài đặt Trợ năng của hệ thống, sau đó bật Điều khiển điện thoại trong Công cụ cục bộ của trợ lý (cũng có trong menu công cụ của cuộc trò chuyện). Mỗi trợ lý được cấu hình riêng. Giữ điện thoại ở trạng thái mở khóa khi chạy tác vụ.';

  @override
  String get phoneControlRestrictedTitle => 'Không thể bật Trợ năng?';

  @override
  String get phoneControlRestrictedHint =>
      'Với một số APK được tải xuống, trước tiên Android yêu cầu chọn “Cho phép cài đặt bị hạn chế” trong menu thông tin ứng dụng. Nhấn để mở thông tin ứng dụng Kelivo, sau đó quay lại cài đặt Trợ năng.';

  @override
  String get phoneControlEnableAssistant =>
      'Cho phép trợ lý này điều khiển điện thoại';

  @override
  String get composerDraftLabel => 'Bản nháp';

  @override
  String get composerDraftRecovered => 'Đã khôi phục một tin nhắn chưa gửi.';

  @override
  String get composerDraftRestore => 'Tiếp tục chỉnh sửa';

  @override
  String get composerDraftDiscard => 'Loại bỏ';

  @override
  String get composerDraftSaveFailed =>
      'Không thể lưu bản nháp mới nhất. Nội dung vẫn còn trong cửa sổ này.';

  @override
  String get composerDraftRetry => 'Thử lưu lại';

  @override
  String get composerDraftConflictTitle => 'Cuộc trò chuyện này đã có bản nháp';

  @override
  String get composerDraftConflictBody =>
      'Nối thêm sẽ giữ cả văn bản và tệp đính kèm của hai bản. Thay thế sẽ loại bỏ bản nháp hiện có. Không có nội dung nào được tự động gửi.';

  @override
  String get composerDraftAppend => 'Nối thêm';

  @override
  String get composerDraftReplace => 'Thay thế bản nháp';

  @override
  String get composerDraftMissingFile =>
      'Một tệp đính kèm không khả dụng. Hãy xóa tệp đó hoặc chọn lại.';

  @override
  String get composerDraftMessageMissing =>
      'Tin nhắn đang chỉnh sửa không còn tồn tại. Hãy sao chép văn bản sang tin nhắn mới hoặc hủy thao tác chỉnh sửa này.';

  @override
  String get composerDraftDeleteNotice =>
      'Các bản nháp chưa gửi trong những cuộc trò chuyện này cũng sẽ bị xóa.';

  @override
  String get mcpOAuthSettings => 'Cài đặt OAuth';

  @override
  String get mcpOAuthAutomatic => 'Tự động';

  @override
  String get mcpOAuthMetadataUrl => 'URL tài liệu siêu dữ liệu ứng dụng khách';

  @override
  String get mcpOAuthClientAuthentication => 'Xác thực ứng dụng khách';

  @override
  String get mcpOAuthPublicClient => 'Ứng dụng khách công khai';

  @override
  String get mcpOAuthRedirectUri => 'URL gọi lại cục bộ (tùy chọn)';

  @override
  String get mcpOAuthFillRedirectExample => 'Điền ví dụ';

  @override
  String get mcpOAuthRedirectHint =>
      'Để trống để dùng mặc định của nền tảng. Dùng URL loopback HTTP nếu dịch vụ chỉ cho phép gọi lại qua localhost. Cổng 0 sẽ tự chọn một cổng khả dụng; ứng dụng khách đã đăng ký trước có thể yêu cầu cổng cố định.';

  @override
  String get mcpOAuthClientIdRequired =>
      'Nhập ID ứng dụng khách hoặc chọn đăng ký tự động.';

  @override
  String get mcpOAuthMetadataUrlInvalid =>
      'Nhập URL tài liệu siêu dữ liệu HTTPS có đường dẫn.';

  @override
  String get mcpOAuthSecretRequired =>
      'Phương thức xác thực ứng dụng khách này yêu cầu client secret.';

  @override
  String get mcpOAuthRedirectInvalid =>
      'Dùng URL gọi lại HTTP trên localhost, 127.0.0.1 hoặc [::1], không chứa thông tin đăng nhập, tham số truy vấn hoặc fragment.';

  @override
  String get mcpOAuthDiscovering => 'Đang khám phá máy chủ ủy quyền…';

  @override
  String get mcpOAuthRegistering => 'Đang chuẩn bị ủy quyền…';

  @override
  String get mcpOAuthWaitingBrowser => 'Đang chờ ủy quyền qua trình duyệt…';

  @override
  String get mcpOAuthExchangingToken => 'Đang hoàn tất đăng nhập…';

  @override
  String get markdownPlaygroundTitle => 'Markdown Playground';

  @override
  String get markdownPlaygroundSource => 'Nguồn Markdown';

  @override
  String get markdownPlaygroundPreview => 'Xem trước';

  @override
  String get markdownPlaygroundAst => 'AST';

  @override
  String get markdownPlaygroundPlay => 'Truyền từng ký tự';

  @override
  String get markdownPlaygroundPause => 'Tạm dừng';

  @override
  String get markdownPlaygroundResume => 'Tiếp tục';

  @override
  String get markdownPlaygroundShowAll => 'Hiện toàn bộ';

  @override
  String get markdownPlaygroundWidth => 'Chiều rộng bản xem trước';

  @override
  String get markdownPlaygroundTheme => 'Giao diện bản xem trước';

  @override
  String get markdownPlaygroundPlain => 'Văn bản thuần đã chọn';

  @override
  String get markdownPlaygroundMarkdown => 'Markdown đã chọn';

  @override
  String get markdownPlaygroundSelectionHint =>
      'Chọn văn bản trong bản xem trước để kiểm tra nội dung được sao chép.';

  @override
  String get markdownPlaygroundEmpty => 'Nhập Markdown để xem trước.';

  @override
  String markdownPlaygroundProgress(int shown, int total) {
    return 'Đã nhập $shown / $total';
  }

  @override
  String get markdownCopyMarkdownAction => 'Sao chép Markdown';

  @override
  String get markdownCopyCsvAction => 'Sao chép CSV';

  @override
  String get markdownCopyImageAction => 'Sao chép hình ảnh';

  @override
  String get markdownCodeLabel => 'Mã';

  @override
  String get markdownFullScreen => 'Toàn màn hình';

  @override
  String get markdownReaderRotate => 'Xoay chế độ xem';

  @override
  String get markdownReaderFitWidth => 'Vừa chiều rộng';

  @override
  String get markdownReaderZoomIn => 'Phóng to';

  @override
  String get markdownReaderZoomOut => 'Thu nhỏ';

  @override
  String get markdownReaderActualSize => 'Kích thước thực tế';

  @override
  String get markdownDetailsLabel => 'Chi tiết';

  @override
  String markdownMoreRows(int count) {
    return 'Hiện thêm $count hàng';
  }

  @override
  String get markdownNoteLabel => 'Ghi chú';

  @override
  String get markdownTipLabel => 'Mẹo';

  @override
  String get markdownImportantLabel => 'Quan trọng';

  @override
  String get markdownWarningLabel => 'Cảnh báo';

  @override
  String get markdownCautionLabel => 'Thận trọng';

  @override
  String get markdownDangerLabel => 'Nguy hiểm';

  @override
  String get markdownCopyRichTextAction => 'Sao chép văn bản định dạng';

  @override
  String get markdownCopySelectionFailed =>
      'Không thể sao chép văn bản đã chọn.';

  @override
  String get recoveryMissingDataTitle => 'Phát hiện dữ liệu trước đó';

  @override
  String get recoveryMissingDataBody =>
      'Kelivo không thể tìm thấy cơ sở dữ liệu trò chuyện hiện tại. Ứng dụng đã tạm dừng tải và chưa tạo cơ sở dữ liệu trống. Chúng tôi sẽ tìm các bản sao trước đó bên dưới; các tệp hiện có sẽ được giữ lại.';

  @override
  String get recoveryEmptyDataTitle => 'Lịch sử trò chuyện hiện tại đang trống';

  @override
  String get recoveryEmptyDataBody =>
      'Danh sách trò chuyện hiện tại đang trống và đã tìm thấy các bản sao trước đó. Hãy chọn một bản sao bên dưới để khôi phục cuộc trò chuyện. Các tệp hiện có sẽ được giữ lại.';

  @override
  String get recoveryKeepCurrent => 'Tiếp tục với danh sách trò chuyện trống';

  @override
  String get recoveryKeepCurrentConfirm =>
      'Thao tác này sẽ tiếp tục mà không khôi phục các cuộc trò chuyện trước đó. Danh sách trò chuyện hiện tại vẫn trống; các bản sao cũ sẽ được giữ lại. Nếu muốn lấy lại cuộc trò chuyện, hãy hủy và chọn một bản sao cục bộ.';

  @override
  String get recoverySearchingCopies =>
      'Đang tìm và xác thực các bản sao dữ liệu cục bộ…';

  @override
  String recoveryFoundCopies(int count) {
    return 'Đã tìm thấy $count bản sao đã xác thực. Chọn một bản để khôi phục cuộc trò chuyện và cài đặt của bạn. Các tệp gốc sẽ được giữ lại.';
  }

  @override
  String recoveryInvalidCopy(String name) {
    return '$name: xác thực thất bại. Tệp gốc đã được giữ lại.';
  }

  @override
  String get recoverySearchFailed =>
      'Không thể đọc một số vị trí dữ liệu. Các tệp của bạn đã được giữ lại; hãy xuất một bản sao dữ liệu trước khi thử các thao tác khôi phục khác.';

  @override
  String get recoveryDiscoveredCopyBody =>
      'Được tìm thấy bên ngoài thư mục bản sao được quản lý. Bản gốc này được giữ nguyên và sẽ được xác thực đầy đủ trước khi khôi phục.';

  @override
  String get recoveryStorageFailureTitle => 'Cần kiểm tra bộ lưu trữ dữ liệu';

  @override
  String get recoveryStorageFailureBody =>
      'Không thể hoàn tất cập nhật dữ liệu. Dữ liệu gốc đã được giữ lại. Hãy thử mở lại Kelivo hoặc chọn một bản sao cục bộ bên dưới để khôi phục.';

  @override
  String get recoveryProtectingTitle => 'Đang bảo vệ cơ sở dữ liệu trò chuyện';

  @override
  String get recoveryProtectingData =>
      'Đang sao chép và xác minh cơ sở dữ liệu. Hình ảnh, tệp đính kèm và bản chụp vẫn nằm trong Documents và không được sao chép lại. Cơ sở dữ liệu gốc sẽ được giữ lại.';

  @override
  String get recoveryStorageReadyTitle =>
      'Đã chuyển cơ sở dữ liệu trò chuyện vào bộ nhớ trong';

  @override
  String get recoveryStorageReadyBody =>
      'Cơ sở dữ liệu chứa các cuộc trò chuyện, trợ lý và cài đặt hiện sử dụng bộ nhớ trong của ứng dụng. Bản chụp, hình ảnh và tệp đính kèm vẫn có thể truy cập trong ứng dụng Tệp tại Documents. Cơ sở dữ liệu gốc được giữ lại. Nếu thiếu các cuộc trò chuyện cũ, hãy mở Cài đặt → Sao lưu → Bản sao cục bộ.';

  @override
  String get recoveryRetainedData => 'Dữ liệu gốc được giữ lại';

  @override
  String get recoveryNoValidCopies =>
      'Đã tìm thấy các bản sao nhưng không bản nào hợp lệ. Các bản gốc đã được giữ lại. Bạn có thể xuất dữ liệu để chẩn đoán thêm.';

  @override
  String get recoveryStorageInsufficientSpaceBody =>
      'Không đủ dung lượng lưu trữ để chuẩn bị dữ liệu một cách an toàn. Hãy giải phóng dung lượng trong cài đặt hệ thống, sau đó mở lại Kelivo hoặc kiểm tra lại các bản sao bên dưới. Giữ Kelivo được cài đặt và không xóa dữ liệu cùng các bản sao cục bộ của ứng dụng.';

  @override
  String get migrationFreshStartTitle => 'Đã sẵn sàng để bắt đầu lại';

  @override
  String get migrationFreshStartSubtitle =>
      'Một cơ sở dữ liệu trống mới đã sẵn sàng và dữ liệu trước đó của bạn đã được giữ lại. Khởi động lại ứng dụng để tiếp tục.';

  @override
  String get migrationFreshStartFailedTitle =>
      'Không thể hoàn tất việc bắt đầu lại';

  @override
  String get migrationFreshStartFailedSubtitle =>
      'Dữ liệu trước đó của bạn đã được giữ lại. Hãy thử bắt đầu lại hoặc đóng rồi mở lại ứng dụng.';

  @override
  String get imageExportPreparing => 'Đang chuẩn bị hình ảnh…';

  @override
  String imageExportDiagrams(int completed, int total) {
    return 'Đang chuẩn bị sơ đồ $completed/$total…';
  }

  @override
  String imageExportCapturing(int completed, int total) {
    return 'Đang chụp ảnh $completed/$total…';
  }

  @override
  String get imageExportProcessing =>
      'Đang ghép ảnh và chuẩn bị bản xem trước…';

  @override
  String get imageExportSaving => 'Đang lưu ảnh…';

  @override
  String get backupEncryptionTitle => 'Mã hóa bản sao lưu';

  @override
  String get backupEncryptionOffHint =>
      'Bất kỳ ai có tệp đều có thể đọc bản sao lưu không được mã hóa.';

  @override
  String get backupEncryptionOnHint =>
      'Các bản sao lưu được mã hóa. Nhập lại mật khẩu sau khi khởi động lại ứng dụng.';

  @override
  String get backupEncryptionPasswordHint =>
      'Hãy giữ mật khẩu này an toàn. Bạn sẽ cần mật khẩu để khôi phục bản sao lưu trên thiết bị khác.';

  @override
  String get backupEncryptionPassword => 'Mật khẩu';

  @override
  String get backupEncryptionConfirmPassword => 'Xác nhận mật khẩu';

  @override
  String get backupEncryptionMismatch => 'Mật khẩu không khớp.';

  @override
  String get backupEncryptionShowPassword => 'Hiện mật khẩu';

  @override
  String get backupEncryptionHidePassword => 'Ẩn mật khẩu';

  @override
  String get backupEncryptionUnlockTitle => 'Bản sao lưu được mã hóa';

  @override
  String get backupEncryptionUnlockHint =>
      'Nhập mật khẩu đã dùng để tạo bản sao lưu này.';

  @override
  String get backupEncryptionUnlock => 'Mở khóa';

  @override
  String get backupEncryptionFailed =>
      'Mật khẩu không đúng hoặc bản sao lưu bị hỏng. Hãy thử lại hoặc hủy.';

  @override
  String get backupEncryptionInvalid =>
      'Bản sao lưu được mã hóa không đầy đủ hoặc không hợp lệ.';

  @override
  String get backupEncryptionUnsupported =>
      'Bản sao lưu được mã hóa này yêu cầu phiên bản Kelivo mới hơn.';

  @override
  String get backupProgressEncrypting => 'Đang mã hóa bản sao lưu';

  @override
  String get backupProgressDecrypting => 'Đang giải mã bản sao lưu';

  @override
  String get mcpPageStatusFailed => 'Kết nối không thành công';

  @override
  String mcpPageCardToolsShort(int enabled, int total) {
    return 'Công cụ $enabled/$total';
  }

  @override
  String mcpPageSelectServer(String name) {
    return 'Chọn $name';
  }

  @override
  String get mcpIconTitle => 'Biểu tượng máy chủ';

  @override
  String get mcpIconInvalid =>
      'Không thể sử dụng hình ảnh này. Chọn hình ảnh hợp lệ có dung lượng tối đa 10 MB.';

  @override
  String get mcpSelectServers => 'Chọn máy chủ';

  @override
  String get mcpMoveToGroup => 'Chuyển vào nhóm';

  @override
  String get mcpRenameGroup => 'Đổi tên nhóm';

  @override
  String get mcpDeleteGroupConfirm =>
      'Các máy chủ trong nhóm này sẽ được chuyển sang Khác. Các máy chủ sẽ không bị xóa.';

  @override
  String get mcpGroupNameInvalid =>
      'Dùng tên nhóm không trống và không trùng lặp.';

  @override
  String get mcpEnableSelected => 'Bật';

  @override
  String get mcpDisableSelected => 'Tắt';

  @override
  String mcpDeleteSelectedConfirm(int count) {
    return 'Xóa $count máy chủ đã chọn?';
  }

  @override
  String get browserTitle => 'Trình duyệt';

  @override
  String get browserSearchHint => 'Tìm kiếm hoặc nhập địa chỉ trang web';

  @override
  String get browserStartTitle => 'Bạn muốn đến đâu tiếp theo?';

  @override
  String get browserStartSubtitle =>
      'Duyệt web tự do. Hãy để tác nhân hỗ trợ khi bạn cần.';

  @override
  String get browserNewTab => 'Thẻ mới';

  @override
  String get browserTabs => 'Thẻ';

  @override
  String get browserCloseTab => 'Đóng thẻ';

  @override
  String get browserClose => 'Đóng trình duyệt';

  @override
  String get browserBack => 'Quay lại';

  @override
  String get browserForward => 'Đi tới';

  @override
  String get browserReload => 'Tải lại';

  @override
  String get browserStop => 'Dừng tải';

  @override
  String get browserMore => 'Thêm';

  @override
  String get browserBookmarks => 'Dấu trang';

  @override
  String get browserHistory => 'Lịch sử';

  @override
  String get browserSettings => 'Cài đặt trình duyệt';

  @override
  String get browserAddBookmark => 'Thêm dấu trang';

  @override
  String get browserRemoveBookmark => 'Xóa dấu trang';

  @override
  String get browserNoBookmarks => 'Các trang yêu thích của bạn đều ở đây.';

  @override
  String get browserNoHistory =>
      'Lịch sử duyệt web của bạn sẽ hiển thị tại đây.';

  @override
  String get browserSearchLibrary => 'Tìm trong các trang đã lưu';

  @override
  String get browserClearHistory => 'Xóa lịch sử';

  @override
  String get browserClearHistoryConfirm =>
      'Xóa toàn bộ lịch sử duyệt web? Dấu trang sẽ được giữ lại.';

  @override
  String get browserToday => 'Hôm nay';

  @override
  String get browserYesterday => 'Hôm qua';

  @override
  String get browserDelete => 'Xóa';

  @override
  String get browserCancel => 'Hủy';

  @override
  String get browserDone => 'Xong';

  @override
  String get browserFind => 'Tìm trong trang';

  @override
  String get browserFindPreviousMatch => 'Kết quả trước';

  @override
  String get browserFindNextMatch => 'Kết quả tiếp theo';

  @override
  String get browserFindHint => 'Tìm văn bản';

  @override
  String get browserSearchEngine => 'Công cụ tìm kiếm';

  @override
  String get browserDesktopMode => 'Trang web dành cho máy tính';

  @override
  String get browserDesktopModeDescription =>
      'Tải lại các trang đang mở bằng tác nhân người dùng dành cho máy tính.';

  @override
  String get browserRestoreTabs => 'Khôi phục thẻ';

  @override
  String get browserRestoreTabsDescription =>
      'Mở lại các thẻ của bạn khi Kelivo khởi động.';

  @override
  String get browserSaveHistory => 'Lưu lịch sử';

  @override
  String get browserSaveHistoryDescription =>
      'Lưu bản ghi cục bộ về các trang bạn truy cập.';

  @override
  String get browserClearData => 'Xóa dữ liệu trang web';

  @override
  String get browserClearDataConfirm =>
      'Xóa cookie, bộ nhớ và bộ nhớ đệm, đồng thời đóng tất cả thẻ? Bạn sẽ bị đăng xuất khỏi các trang web.';

  @override
  String get browserDataCleared => 'Đã xóa dữ liệu trang web';

  @override
  String get browserAgentControl => 'Điều khiển tác nhân';

  @override
  String get browserAgentWorking => 'AI đang làm việc';

  @override
  String get browserTakeOver => 'Tiếp quản';

  @override
  String get browserAgentPaused => 'Đã tạm dừng thao tác của AI';

  @override
  String get browserAllowAgent => 'Cho phép tiếp tục';

  @override
  String get browserAgentDescription =>
      'Gửi một tác vụ trong cuộc trò chuyện để AI sử dụng trình duyệt. Cho phép tiếp tục chỉ bỏ tạm dừng; thao tác này không gửi tin nhắn hoặc bắt đầu tác vụ.';

  @override
  String get browserOpenExternal => 'Mở trong trình duyệt mặc định';

  @override
  String get browserCopyLink => 'Sao chép liên kết';

  @override
  String get browserCopyImageAddress => 'Sao chép địa chỉ hình ảnh';

  @override
  String get browserLinkCopied => 'Đã sao chép liên kết';

  @override
  String get browserUnsupported =>
      'Trình duyệt nhúng không khả dụng trên nền tảng này.';

  @override
  String get browserStorageUnsupported =>
      'Ứng dụng không gian làm việc này yêu cầu Android System WebView hoặc Microsoft Edge WebView2 Runtime phiên bản 152 trở lên. Cập nhật nhân trình duyệt rồi thử lại.';

  @override
  String get browserLoadFailed => 'Không thể tải trang này';

  @override
  String get browserRetry => 'Thử lại';

  @override
  String get browserFavorites => 'Yêu thích';

  @override
  String get browserEditBookmark => 'Chỉnh sửa dấu trang';

  @override
  String get browserBookmarkTitle => 'Tiêu đề';

  @override
  String get browserBookmarkUrl => 'Trang web';

  @override
  String get browserSave => 'Lưu';

  @override
  String get browserDownloads => 'Tải xuống';

  @override
  String get browserNoDownloads => 'Các tệp đã tải xuống sẽ hiển thị tại đây.';

  @override
  String get browserDownloadCancel => 'Hủy tải xuống';

  @override
  String get browserOpenDownload => 'Mở tệp';

  @override
  String get browserDownloadFailed => 'Tải xuống không thành công';

  @override
  String get browserAgentEnableHint =>
      'Bật công cụ Trình duyệt trong công cụ trò chuyện, rồi cho phép điều khiển tại đây.';

  @override
  String get browserSessionRequired =>
      'Mở trình duyệt từ một cuộc trò chuyện để cho phép tác nhân điều khiển.';

  @override
  String get browserDownloadCancelled => 'Đã hủy';

  @override
  String get browserAgentEnabled => 'Cho phép trợ lý truy cập trình duyệt';

  @override
  String get browserAgentEnabledDescription =>
      'Các trợ lý được bật có thể duyệt và tương tác với các trang trong trình duyệt này.';

  @override
  String get browserToolTitle => 'Điều khiển trình duyệt';

  @override
  String get browserToolSubtitle =>
      'Duyệt và tương tác với các trang đã đăng nhập. Trước tiên, hãy bật Điều khiển tác nhân trong cài đặt trình duyệt.';

  @override
  String get browserOpen => 'Mở trình duyệt';

  @override
  String get browserInvalidUrl =>
      'Nhập địa chỉ trang web HTTP hoặc HTTPS hợp lệ.';

  @override
  String get browserClearDataUnavailable =>
      'Nhân trình duyệt Windows không hỗ trợ xóa toàn bộ dữ liệu trang web.';

  @override
  String get browserSurfaceStyle => 'Kiểu bề mặt';

  @override
  String get browserSurfaceLiquid => 'Kính lỏng';

  @override
  String get browserSurfaceFrosted => 'Mờ nhám';

  @override
  String get browserSurfaceSolid => 'Đặc màu';

  @override
  String get browserPageOptions => 'Tùy chọn trang';

  @override
  String get browserAskAi => 'Để AI xử lý trang này';

  @override
  String get browserAskAiHint =>
      'Quay lại cuộc trò chuyện, thêm yêu cầu rồi gửi.';

  @override
  String get browserAskAiCurrentPage => 'trang hiện tại trong trình duyệt';

  @override
  String get browserAskAiUnavailable =>
      'Cuộc trò chuyện này không khả dụng. Trước tiên, hãy mở trình duyệt từ một cuộc trò chuyện.';

  @override
  String get browserAskAiEditing =>
      'Hoàn tất hoặc hủy chỉnh sửa tin nhắn hiện tại trước khi thêm tác vụ trang.';

  @override
  String get browserAskAiAssistantDisabled =>
      'Trước tiên, hãy bật Điều khiển trình duyệt trong công cụ của trợ lý này.';

  @override
  String get browserAskAiBrowserDisabled =>
      'Trước tiên, hãy cho phép trợ lý sử dụng trình duyệt trong cài đặt trình duyệt.';

  @override
  String browserAskAiDraft(String page) {
    return 'Vui lòng sử dụng trình duyệt để xử lý trang này:\n$page\n\nYêu cầu của tôi: ';
  }

  @override
  String get browserOpenFullPage => 'Mở ở chế độ toàn trang';

  @override
  String get browserClosePanel => 'Đóng bảng trình duyệt';

  @override
  String get browserSearchTabs => 'Tìm thẻ';

  @override
  String browserTabsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count thẻ',
      one: '1 thẻ',
    );
    return '$_temp0';
  }

  @override
  String get browserOpenInSidebar => 'Mở trong thanh bên';

  @override
  String get browserUserAgent => 'Tác nhân người dùng';

  @override
  String get browserUserAgentMobile => 'Di động';

  @override
  String get browserUserAgentDesktop => 'Máy tính';

  @override
  String get browserUserAgentCustom => 'Tùy chỉnh';

  @override
  String get browserUserAgentHint => 'Nhập User-Agent tùy chỉnh';

  @override
  String get browserUserAgentInvalid =>
      'Chỉ dùng một dòng, tối đa 2048 ký tự ASCII có thể in.';

  @override
  String get browserUserAgentDescription =>
      'Các thay đổi sẽ tải lại trang web hiện tại.';

  @override
  String browserStepsShowEarlier(int count) {
    return '$count bước trước đó';
  }

  @override
  String get browserOpenThisPage => 'Mở trong trình duyệt';

  @override
  String get browserGroupToggleSemantics => 'Hiện hoặc ẩn các bước duyệt web';

  @override
  String get browserStepGroupTitle => 'Đang duyệt web';

  @override
  String browserStepCount(int count) {
    return '$count bước';
  }

  @override
  String browserStepCurrent(int count) {
    return 'bước $count';
  }

  @override
  String browserActionFailedCount(int count) {
    return '· $count thất bại';
  }

  @override
  String browserActionFailed(String action) {
    return '$action không thành công';
  }

  @override
  String get browserCardOpen => 'Mở';

  @override
  String get browserCardEnable => 'Bật';

  @override
  String browserCardRunning(String action) {
    return '$action…';
  }

  @override
  String get browserCardLive => 'Trực tiếp';

  @override
  String get browserCardOpenFailed => 'Không thể mở trang';

  @override
  String get browserCardBlankPage => 'Trang trống';

  @override
  String browserCardTabCount(int count) {
    return '$count thẻ';
  }

  @override
  String get browserActionOpen => 'Mở trang';

  @override
  String get browserActionNewTab => 'Thẻ mới';

  @override
  String get browserActionRender => 'Kết xuất trang';

  @override
  String get browserActionExtract => 'Trích xuất văn bản';

  @override
  String get browserActionSnapshot => 'Đọc cấu trúc trang';

  @override
  String get browserActionClick => 'Nhấp';

  @override
  String get browserActionType => 'Nhập văn bản';

  @override
  String get browserActionPress => 'Nhấn phím';

  @override
  String get browserActionScroll => 'Cuộn';

  @override
  String get browserActionWait => 'Chờ';

  @override
  String get browserActionBack => 'Quay lại';

  @override
  String get browserActionForward => 'Đi tới';

  @override
  String get browserActionReload => 'Tải lại';

  @override
  String get browserActionEvaluate => 'Chạy tập lệnh';

  @override
  String get browserActionSwitchTab => 'Chuyển thẻ';

  @override
  String get browserActionCloseTab => 'Đóng thẻ';

  @override
  String get browserActionListTabs => 'Liệt kê thẻ';

  @override
  String get browserActionUnknown => 'Thao tác trình duyệt';

  @override
  String browserMetaChars(String count) {
    return '$count ký tự';
  }

  @override
  String browserMetaElements(int count) {
    return '$count phần tử';
  }

  @override
  String get browserErrAgentDisabled => 'Điều khiển trình duyệt đang tắt';

  @override
  String get browserErrStaleRef =>
      'Phần tử không còn hiệu lực; cần đọc lại trang';

  @override
  String get browserErrNotVisible => 'Phần tử bị ẩn hoặc bị che';

  @override
  String get browserErrNotFound => 'Không tìm thấy phần tử';

  @override
  String get browserErrTimeout => 'Hết thời gian tải trang';

  @override
  String get browserErrHumanControl => 'Bạn đang điều khiển trình duyệt';

  @override
  String get browserErrTabClosed => 'Thẻ đã bị đóng';

  @override
  String get browserErrGeneric => 'Thao tác không thành công';

  @override
  String get browserDirectionUp => 'Lên';

  @override
  String get browserDirectionDown => 'Xuống';

  @override
  String get browserDirectionLeft => 'Trái';

  @override
  String get browserDirectionRight => 'Phải';

  @override
  String browserMetaTabs(int count) {
    return '$count thẻ';
  }

  @override
  String get browserTabsCurrentConversation => 'Cuộc trò chuyện này';

  @override
  String get browserTabsAll => 'Tất cả thẻ';

  @override
  String get browserTabsUnassigned => 'Thẻ cá nhân';

  @override
  String get browserTabsUnknownConversation => 'Cuộc trò chuyện khác';

  @override
  String get browserTabsEmptyConversation =>
      'Chưa có thẻ nào ở đây. Mở một trang hoặc chọn thẻ trong Tất cả thẻ.';

  @override
  String get browserTabsNoResults => 'Không có thẻ phù hợp';

  @override
  String get browserMoveToConversation => 'Chuyển vào cuộc trò chuyện này';

  @override
  String get browserReopenInConversation => 'Mở lại trong cuộc trò chuyện này';

  @override
  String get browserTabBusy =>
      'Một trợ lý vẫn đang sử dụng trang này. Hãy đợi trợ lý hoàn tất hoặc dừng tác vụ trước khi chuyển trang.';

  @override
  String get browserLiveViewLimit =>
      'Tất cả tài nguyên trình duyệt đang được sử dụng. Hãy thử lại khi một tác vụ hoàn tất hoặc đóng một trang không dùng.';

  @override
  String get browserAskAiInOwnerConversation =>
      'Hỏi AI trong cuộc trò chuyện quản lý thẻ này';

  @override
  String get displaySettingsPageShowBrowserPageCardsTitle =>
      'Hiển thị thẻ trang web';

  @override
  String get browserObserverHint =>
      'AI đang sử dụng trang này. Chọn Tiếp quản để tương tác.';

  @override
  String get genuiSurfaceTitle => 'Giao diện tương tác';

  @override
  String get genuiStatusStreaming => 'Đang tạo';

  @override
  String get genuiStatusInterrupted => 'Đã bị gián đoạn';

  @override
  String get genuiStatusUnsaved => 'Chưa lưu';

  @override
  String get genuiStatusUnsavedRetry => 'Nhấn để thử lưu lại';

  @override
  String get genuiReadOnlyUntilComplete =>
      'Khả dụng khi quá trình tạo hoàn tất';

  @override
  String get genuiReadOnlySnapshot => 'Bản chụp chỉ đọc';

  @override
  String genuiPendingNode(String id) {
    return 'Đang chờ $id';
  }

  @override
  String get genuiViewSource => 'Xem mã nguồn';

  @override
  String get genuiCopySource => 'Sao chép mã nguồn';

  @override
  String get genuiExpand => 'Mở rộng';

  @override
  String get genuiExpandedStub => 'Đang chỉnh sửa trong chế độ xem mở rộng';

  @override
  String get genuiMore => 'Thêm';

  @override
  String get genuiReset => 'Đặt lại về mặc định';

  @override
  String get genuiRepair => 'Sửa giao diện';

  @override
  String get genuiInvalidTitle => 'Không thể hiển thị giao diện này';

  @override
  String genuiNodesFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nút không thể hiển thị',
      one: '1 nút không thể hiển thị',
    );
    return '$_temp0';
  }

  @override
  String genuiErrorLine(int line) {
    return 'Dòng $line';
  }

  @override
  String get genuiValueUnavailable => 'Không có giá trị';

  @override
  String get genuiFormulaInvalid => 'Không thể hiển thị công thức này';

  @override
  String get genuiNodeUnavailable => 'Thành phần này không khả dụng';

  @override
  String get genuiErrorHeader => 'Dòng tiêu đề giao diện không hợp lệ';

  @override
  String get genuiErrorVersion =>
      'Phiên bản ngôn ngữ giao diện không được hỗ trợ';

  @override
  String get genuiErrorCatalog => 'Danh mục thành phần không được hỗ trợ';

  @override
  String get genuiErrorRoot =>
      'Thiếu thành phần gốc hoặc thành phần gốc không hợp lệ';

  @override
  String get genuiErrorSyntax => 'Cú pháp khai báo không hợp lệ';

  @override
  String get genuiErrorDuplicateSymbol => 'Một tên được định nghĩa nhiều lần';

  @override
  String get genuiErrorDuplicateProperty =>
      'Một thuộc tính được định nghĩa nhiều lần';

  @override
  String get genuiErrorReservedName => 'Tên này là tên dành riêng';

  @override
  String genuiErrorUnknownComponent(String detail) {
    return 'Thành phần không xác định $detail';
  }

  @override
  String genuiErrorUnknownProperty(String detail) {
    return 'Thuộc tính không xác định $detail';
  }

  @override
  String genuiErrorMissingProperty(String detail) {
    return 'Thiếu thuộc tính bắt buộc $detail';
  }

  @override
  String get genuiErrorBinding => 'Liên kết đầu vào có thể ghi không hợp lệ';

  @override
  String get genuiErrorReference => 'Tham chiếu thành phần không hợp lệ';

  @override
  String get genuiErrorMissingReference =>
      'Nội dung được tham chiếu chưa được định nghĩa';

  @override
  String get genuiErrorDependency => 'Không thể hiển thị nội dung bắt buộc';

  @override
  String get genuiErrorCycle => 'Không hỗ trợ tham chiếu vòng';

  @override
  String get genuiErrorDuplicateParent =>
      'Một thành phần không thể có hai thành phần cha';

  @override
  String get genuiErrorUnreachableNode => 'Thành phần này nằm ngoài cây gốc';

  @override
  String get genuiErrorType => 'Giá trị có kiểu không tương thích';

  @override
  String get genuiErrorValue =>
      'Giá trị nằm ngoài các tùy chọn hoặc phạm vi được hỗ trợ';

  @override
  String get genuiErrorSourceBudget =>
      'Mã nguồn giao diện vượt quá giới hạn kích thước';

  @override
  String get genuiErrorDeclarationBudget =>
      'Một khai báo vượt quá giới hạn kích thước';

  @override
  String get genuiErrorDeclarationCount => 'Quá nhiều khai báo';

  @override
  String get genuiErrorComponentCount => 'Quá nhiều thành phần';

  @override
  String get genuiErrorInputCount => 'Quá nhiều đầu vào';

  @override
  String get genuiErrorComponentDepth => 'Các thành phần lồng nhau quá sâu';

  @override
  String get genuiErrorExpressionDepth => 'Phép tính lồng nhau quá sâu';

  @override
  String get genuiErrorFunction => 'Hàm tính toán không xác định';

  @override
  String get genuiErrorAction => 'Hành động không được hỗ trợ';

  @override
  String get genuiErrorNestedSample => 'Không hỗ trợ lấy mẫu lồng nhau';

  @override
  String get genuiErrorSample => 'Phạm vi hoặc số lượng lấy mẫu không hợp lệ';

  @override
  String get genuiErrorDataBudget => 'Dữ liệu vượt quá kích thước được hỗ trợ';

  @override
  String get genuiErrorRowKey => 'Các hàng cần khóa duy nhất và không trống';

  @override
  String get genuiErrorDomain => 'Giá trị nằm ngoài miền xác định của hàm';

  @override
  String get genuiErrorDivisionByZero => 'Phép chia cho số 0 không xác định';

  @override
  String get genuiErrorNonFinite => 'Phép tính tạo ra số không hữu hạn';

  @override
  String get genuiErrorOperationsBudget =>
      'Phép tính đã vượt quá giới hạn số phép toán';

  @override
  String genuiMetricTrend(String value) {
    return 'Thay đổi $value';
  }

  @override
  String genuiFormErrorsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trường cần xem lại',
      one: '1 trường cần xem lại',
    );
    return '$_temp0';
  }

  @override
  String get genuiFieldRequired => 'Bắt buộc';

  @override
  String genuiNumberRange(String min, String max) {
    return 'Phạm vi $min–$max';
  }

  @override
  String genuiNumberMinimum(String min) {
    return 'Tối thiểu $min';
  }

  @override
  String genuiNumberMaximum(String max) {
    return 'Tối đa $max';
  }

  @override
  String genuiFieldTooShort(int min) {
    return 'Ít nhất $min ký tự';
  }

  @override
  String genuiFieldTooLong(int max) {
    return 'Tối đa $max ký tự';
  }

  @override
  String get genuiInvalidNumber => 'Nhập một số hữu hạn đầy đủ';

  @override
  String get genuiChooseOption => 'Chọn một tùy chọn';

  @override
  String get genuiFinishComposing => 'Hoàn tất nhập trước khi tiếp tục';

  @override
  String genuiActionDisabledDep(String id) {
    return 'Đã tắt: phụ thuộc vào $id, vốn không thể hiển thị';
  }

  @override
  String get genuiActionUnavailable =>
      'Thao tác này không khả dụng trong chế độ xem này';

  @override
  String get genuiActionDisabled => 'Giao diện này đã tắt thao tác';

  @override
  String get genuiFormUnavailable =>
      'Biểu mẫu này chứa nội dung không thể hiển thị';

  @override
  String genuiDecrease(String label) {
    return 'Giảm $label';
  }

  @override
  String genuiIncrease(String label) {
    return 'Tăng $label';
  }

  @override
  String genuiCharacterCount(int used, int max) {
    return '$used / $max ký tự';
  }

  @override
  String get genuiBlockLimit =>
      'Tối đa 3 khối giao diện mỗi tin nhắn; các khối còn lại hiển thị dưới dạng mã nguồn';

  @override
  String get genuiChartLine => 'Biểu đồ đường';

  @override
  String get genuiChartArea => 'Biểu đồ miền';

  @override
  String get genuiChartBar => 'Biểu đồ cột';

  @override
  String get genuiChartScatter => 'Biểu đồ phân tán';

  @override
  String get genuiChartPie => 'Biểu đồ tròn';

  @override
  String get genuiChartDonut => 'Biểu đồ vành khuyên';

  @override
  String get genuiChartEmpty => 'Không có dữ liệu trong phạm vi này';

  @override
  String get genuiChartAllHidden =>
      'Tất cả chuỗi dữ liệu đều bị ẩn. Dùng chú giải để hiển thị một chuỗi.';

  @override
  String genuiChartSummary(String kind, int series, int points, int missing) {
    String _temp0 = intl.Intl.pluralLogic(
      series,
      locale: localeName,
      other: '$series chuỗi dữ liệu',
      one: '1 chuỗi dữ liệu',
    );
    String _temp1 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points hàng dữ liệu',
      one: '1 hàng dữ liệu',
    );
    String _temp2 = intl.Intl.pluralLogic(
      missing,
      locale: localeName,
      other: '$missing giá trị bị thiếu',
      one: '1 giá trị bị thiếu',
    );
    return '$kind, $_temp0, $_temp1, $_temp2 (không nối, không thay bằng số 0).';
  }

  @override
  String genuiChartPieSummary(String kind, int count, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mục',
      one: '1 mục',
    );
    return '$kind, $_temp0, tổng $total.';
  }

  @override
  String get genuiChartDomainGap => 'Không xác định';

  @override
  String genuiChartDomainSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count điểm lấy mẫu không xác định',
      one: '1 điểm lấy mẫu không xác định',
    );
    return '$_temp0; các khoảng trống tô bóng không được nối.';
  }

  @override
  String genuiChartShowSeries(String name) {
    return 'Hiện $name';
  }

  @override
  String genuiChartHideSeries(String name) {
    return 'Ẩn $name';
  }

  @override
  String get genuiChartKeyboardHint =>
      'Phím trái và phải chọn hàng dữ liệu. Phím lên và xuống chọn chuỗi dữ liệu. Escape xóa lựa chọn.';

  @override
  String get genuiChartTotal => 'Tổng';

  @override
  String get genuiChartFieldsError =>
      'Chọn một trường X và một đến bốn trường Y khác nhau.';

  @override
  String get genuiChartRecordsError =>
      'Dữ liệu biểu đồ phải là một danh sách bản ghi.';

  @override
  String get genuiChartXError =>
      'Giá trị X phải toàn là số hoặc toàn là văn bản. Biểu đồ phân tán yêu cầu giá trị số.';

  @override
  String get genuiChartYError =>
      'Các trường Y phải tồn tại và chỉ chứa số hoặc giá trị bị thiếu.';

  @override
  String get genuiChartPieError =>
      'Giá trị biểu đồ tròn phải không âm và có tổng hữu hạn lớn hơn 0.';

  @override
  String genuiChartMissingValues(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Thiếu $count giá trị; các giá trị này không được thay bằng số 0.',
      one: 'Thiếu 1 giá trị; giá trị này không được thay bằng số 0.',
    );
    return '$_temp0';
  }

  @override
  String get genuiChartNoVisibleValues =>
      'Các chuỗi dữ liệu đã chọn không có giá trị nào để vẽ.';

  @override
  String genuiChartUnit(String unit) {
    return 'Đơn vị: $unit';
  }

  @override
  String get genuiSomeValuesUnavailable => 'Một số giá trị không khả dụng';

  @override
  String get genuiViewChart => 'Biểu đồ';

  @override
  String get genuiViewData => 'Dữ liệu';

  @override
  String get genuiTableFilterHint => 'Lọc văn bản hiển thị';

  @override
  String genuiTableRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hàng',
      one: '1 hàng',
    );
    return '$_temp0';
  }

  @override
  String genuiTablePageInfo(int from, int to, int total) {
    return 'Hàng $from–$to trong tổng số $total';
  }

  @override
  String genuiTablePerPage(int n) {
    return '$n/trang';
  }

  @override
  String get genuiTableEmpty => 'Không có hàng phù hợp';

  @override
  String get genuiSortAsc => 'Đã sắp xếp tăng dần';

  @override
  String get genuiSortDesc => 'Đã sắp xếp giảm dần';

  @override
  String get genuiSortNone => 'Chưa sắp xếp';

  @override
  String get genuiValueTrue => 'Đúng';

  @override
  String get genuiValueFalse => 'Sai';

  @override
  String get genuiTablePreviousPage => 'Trang trước';

  @override
  String get genuiTableNextPage => 'Trang sau';

  @override
  String get genuiTableCellsError =>
      'Dữ liệu bảng phải chứa các bản ghi có giá trị vô hướng hữu hạn hoặc giá trị bị thiếu.';

  @override
  String get genuiTableColumnsError =>
      'Chọn một đến tám trường khác nhau, có nhãn và số chữ số thập phân tùy chọn từ 0 đến 10.';

  @override
  String get genuiTableRowKeyError =>
      'Mỗi hàng cần một khóa vô hướng không rỗng.';

  @override
  String get genuiViewStateFailed =>
      'Thay đổi chế độ xem này vượt quá giới hạn trạng thái đã lưu. Hãy rút ngắn một trường hoặc đặt lại giao diện rồi thử lại.';

  @override
  String get genuiAttachState => 'Đính kèm trạng thái hiện tại';

  @override
  String get genuiChipExactText => 'Văn bản chính xác sẽ được gửi (đã cố định)';

  @override
  String get genuiChipStale =>
      'Nguồn không khả dụng — hãy gỡ bỏ hoặc đính kèm lại';

  @override
  String get genuiChipRemove => 'Gỡ giao diện đã đính kèm';

  @override
  String get genuiReplaceTitle => 'Thay thế giao diện đã đính kèm?';

  @override
  String get genuiReplaceBody =>
      'Một bản nháp chỉ có thể chứa một trạng thái giao diện.';

  @override
  String get genuiReplaceCurrent => 'Hiện tại';

  @override
  String get genuiReplaceNew => 'Thay bằng';

  @override
  String get genuiReplaceConfirm => 'Thay thế';

  @override
  String get genuiMergeTitle => 'Thêm vào bản nháp?';

  @override
  String get genuiMergeConfirm => 'Thêm';

  @override
  String get genuiContextEmpty =>
      'Không có trường tham số hoặc kết quả nào được đính kèm.';

  @override
  String get genuiContextOmitted =>
      '[Một số trường hoặc hàng dữ liệu đã bị lược bỏ.]';

  @override
  String get genuiChipOmitted =>
      'Trạng thái giao diện đã đính kèm trước đó không khả dụng và đã không được đưa vào.';

  @override
  String get genuiDraftChanged => 'Bản nháp đã thay đổi. Hãy thử đính kèm lại.';

  @override
  String get genuiRepairDraft =>
      'Vui lòng sửa giao diện này bằng các thông tin chẩn đoán và đoạn mã nguồn bên dưới.';

  @override
  String get genuiCopySourceMarkdown => 'Sao chép nguồn / Markdown';

  @override
  String get genuiTextFailed =>
      'Không thể đọc trạng thái giao diện. Hãy thử lại.';

  @override
  String get genuiCopyLimit =>
      'Văn bản vượt quá giới hạn sao chép 64 KiB. Hãy chọn một phần nhỏ hơn.';

  @override
  String get genuiExportSnapshot => 'Xuất bản chụp chỉ đọc';

  @override
  String get genuiExpandedSharedState => 'Dùng chung trạng thái với tin nhắn';

  @override
  String get genuiExportTooLarge =>
      'Hình ảnh này vượt quá 16 megapixel. Hãy chọn ít tin nhắn hơn hoặc xuất giao diện nhỏ hơn.';

  @override
  String get genuiWebTitle => 'Xem trước web';

  @override
  String get genuiWebOpen => 'Mở';

  @override
  String get genuiWebNotReady => 'Có thể mở sau khi tạo xong';

  @override
  String get genuiWebInvalidMeta => 'Tiêu đề không hợp lệ; chưa tải';

  @override
  String get genuiWebSandboxNote => 'Xem trước trong hộp cát · xóa khi đóng';

  @override
  String get genuiWebUnsupported =>
      'Nền tảng này không hỗ trợ xem trước web. Hãy xuất để mở trong trình duyệt.';

  @override
  String get genuiWebExportHtml => 'Xuất HTML';

  @override
  String get genuiWebInfo => 'Thông tin bản xem trước';

  @override
  String get genuiWebCspNote =>
      'CSP: default-src \'none\' · Hạn chế truy cập mạng · Trạng thái trang biệt lập';

  @override
  String get genuiWebFailed =>
      'Không thể khởi tạo hoặc tải bản xem trước. Hãy xem hoặc sao chép mã nguồn.';

  @override
  String get genuiWebEmpty => 'Không có tài liệu HTML sau phần đầu';

  @override
  String get genuiWebBlockLimit =>
      'Tối đa 3 bản xem trước web mỗi tin nhắn; phần còn lại hiển thị dưới dạng mã nguồn';

  @override
  String get genuiWebCloseFailed =>
      'Không thể xác nhận bản xem trước cũ đã đóng. Hãy khởi động lại ứng dụng trước khi mở bản khác.';

  @override
  String get displaySettingsShowGenUiHeader =>
      'Hiện thanh tiêu đề giao diện tương tác';

  @override
  String get displaySettingsShowGenUiHeaderSubtitle =>
      'Ẩn để tin nhắn gọn hơn. Nguồn và thao tác vẫn nằm trong menu bên dưới giao diện.';

  @override
  String get genuiClearFilter => 'Xóa bộ lọc';

  @override
  String get genuiClearSelection => 'Xóa lựa chọn';

  @override
  String get chatInputBarQueuedPausedReason =>
      'Nén vẫn đang chạy nên tin nhắn này sẽ không tự động gửi.';

  @override
  String get contextChanged =>
      'Cuộc trò chuyện đã thay đổi. Hãy mở lại mục này và xác nhận phạm vi trước khi tiếp tục.';

  @override
  String get contextOperationSuperseded =>
      'Đã được thay bằng bản tóm tắt sau đó';

  @override
  String get compressIncludeAttachments =>
      'Văn bản đính kèm và kết quả công cụ';

  @override
  String contextEditCharacters(int count) {
    return '$count ký tự';
  }

  @override
  String get compressOverSnack =>
      'Kết quả có thể vượt quá cửa sổ ngữ cảnh của mô hình trò chuyện. Bạn có thể xem lại và áp dụng bản tóm tắt.';

  @override
  String get contextSummaryHint =>
      'Đây là bản tóm tắt mà mô hình sẽ thấy tiếp theo. Lưu chỉ thay đổi bản tóm tắt, không thay đổi các câu trả lời hiện có. Nội dung đính kèm chỉ dùng văn bản đã trích xuất; hình ảnh không được đọc lại.';

  @override
  String get compressAdvanced => 'Nâng cao';

  @override
  String get compressTaskWaiting => 'Đang chờ câu trả lời hiện tại';

  @override
  String get contextBudgetExceeded =>
      'Với bản tóm tắt này, tin nhắn tiếp theo sẽ vượt quá giới hạn của mô hình. Hãy rút ngắn bản tóm tắt, nén lại hoặc chuyển sang mô hình có ngữ cảnh lớn hơn.';

  @override
  String get contextManualSupplement =>
      'Đưa các bản tóm tắt đã chỉnh sửa thủ công vào phần bổ sung';

  @override
  String get contextDetailEdited => 'Đã chỉnh sửa thủ công';

  @override
  String get contextSourceLabel => 'Nội dung đầu vào của bản tóm tắt';

  @override
  String get contextImpactSourceTitle =>
      'Thay đổi văn bản gốc đã có trong bản tóm tắt?';

  @override
  String get chatInputBarQueuedCompressionFailed =>
      'Nén thất bại nên tin nhắn này sẽ không tự động gửi.';

  @override
  String contextTokenInfo(int before, int after) {
    return 'Đầu vào tóm tắt ≈ $before token → bản tóm tắt ≈ $after token';
  }

  @override
  String get worldBookTransferFailed =>
      'Không thể lưu các mục. Vui lòng thử lại.';

  @override
  String contextDetailKeptCount(int count) {
    return '$count tin nhắn người dùng gần nhất, các câu trả lời và công cụ';
  }

  @override
  String get toolPermissionRequestApproval => 'Yêu cầu phê duyệt';

  @override
  String get compressNothingNew =>
      'Không có nội dung mới để nén kể từ lần trước.';

  @override
  String get browserActionScreenshot => 'Chụp ảnh màn hình';

  @override
  String get displaySettingsPageIosNativeSelectionMenuSubtitle =>
      'Áp dụng cho phần nhập và tin nhắn. Tắt nếu menu bị chậm.';

  @override
  String contextUndoneSnack(String from, String to) {
    return 'Đã hoàn tác · $from → $to';
  }

  @override
  String get toolApprovalByFullAccess => 'Đã chạy tự động';

  @override
  String get displaySettingsPageAutoScrollSubtitle =>
      'Khi truyền trực tuyến, tự động theo nội dung mới nếu đang ở cuối. Cuộn lên sẽ tạm dừng theo dõi cho đến khi bạn quay lại cuối. Khi tắt, nội dung mới không tự động cuộn.';

  @override
  String get toolApprovalRealTarget => 'Đích thực tế';

  @override
  String get compressTaskRetry => 'Thử lại';

  @override
  String get wsDeniedPathOutside =>
      'Đích nằm ngoài khu vực được ủy quyền. Đã từ chối.';

  @override
  String contextImpactSaveConfirm(int count) {
    return 'Lưu và hoàn tác $count thao tác liên quan tiếp theo';
  }

  @override
  String get contextRestore => 'Khôi phục';

  @override
  String compressUsageOriginal(String value) {
    return 'trước đó là $value';
  }

  @override
  String toolApprovalPendingKind(String kind) {
    return 'Đang chờ phê duyệt · $kind';
  }

  @override
  String get contextTaskApplying => 'Đang dùng bản tóm tắt này';

  @override
  String get storageSpaceImagesHint =>
      'Xóa hình ảnh sẽ ảnh hưởng đến lịch sử trò chuyện và kết quả công cụ. Ảnh đại diện và hình nền đang dùng được bảo vệ.';

  @override
  String get displaySettingsPageIosNativeSelectionMenuTitle =>
      'Menu chọn gốc trên iOS 26+';

  @override
  String get worldBookMoveEntries => 'Di chuyển đến…';

  @override
  String get compressReread => 'Xem lại bản gốc đã nén';

  @override
  String get chatInputBarQueuedPausedHold =>
      'Đã tạm dừng gửi. Hủy hàng đợi để chỉnh sửa hoặc gửi ngay.';

  @override
  String get contextSummaryTitle => 'Tóm tắt ngữ cảnh';

  @override
  String get contextKeepInvalid =>
      'Nhập số tin nhắn người dùng là một số nguyên dương.';

  @override
  String get compressTaskAbandon => 'Hủy bỏ';

  @override
  String get compressCancelledSnack => 'Đã hủy. Ngữ cảnh không thay đổi.';

  @override
  String get contextImpactClearTitle => 'Hoàn tác thao tác xóa trước đó?';

  @override
  String get compressTaskWaitingApproval =>
      'Đang chờ bạn phê duyệt một công cụ';

  @override
  String get contextTaskFailed => 'Quá trình nén chưa hoàn tất';

  @override
  String get wsDeniedSkillsReadonly => 'Thư mục kỹ năng ở chế độ chỉ đọc.';

  @override
  String get compressTaskMerging => 'Đang hợp nhất các bản tóm tắt';

  @override
  String get toolPermissionFullAccessDesc =>
      'Cho phép cuộc trò chuyện này truy cập tệp trên thiết bị, chạy lệnh, dùng công cụ trực tuyến đã bật và thay đổi cài đặt thông qua tính năng điều khiển ứng dụng đã bật mà không phải hỏi mỗi lần.';

  @override
  String get compressStaleSnack =>
      'Cuộc trò chuyện đã thay đổi trước khi nén xong nên kết quả này không được dùng. Hãy nén lại nếu bạn vẫn muốn.';

  @override
  String get worldBookCopyEntries => 'Sao chép đến…';

  @override
  String get contextEditEmpty =>
      'Bản tóm tắt không được để trống. Để bỏ phần trò chuyện trước đó, hãy dùng Xóa ngữ cảnh.';

  @override
  String get toolApprovalDenyWithReason => 'Từ chối kèm lý do…';

  @override
  String get toolApprovalRequestedPath => 'Đường dẫn được yêu cầu';

  @override
  String get toolApprovalScopeOnce => 'Chỉ áp dụng cho lần gọi này';

  @override
  String get storageSpaceImageTypeLabel => 'Loại';

  @override
  String get contextImpactUndoTitle => 'Hoàn tác lần nén trước đó?';

  @override
  String get contextOriginalMessages => 'Xem tin nhắn gốc';

  @override
  String storageSpaceDeleteImagesConfirmMessage(int count) {
    return 'Xóa $count hình ảnh? Hình ảnh trò chuyện liên quan, ảnh chụp màn hình của công cụ và các bản sao cuộc trò chuyện sẽ không còn khả dụng. Ảnh đại diện và hình nền đang dùng sẽ được giữ lại.';
  }

  @override
  String get chatInputBarQueuedAfterCompress => 'Gửi sau khi nén';

  @override
  String get toolPermissionFullAccessDescMobile =>
      'Cho phép cuộc trò chuyện này dùng các công cụ trong hộp cát và thư mục được ủy quyền, đồng thời thay đổi cài đặt qua tính năng điều khiển ứng dụng đã bật mà không phải hỏi mỗi lần.';

  @override
  String get compressTaskAdjustRetry => 'Điều chỉnh tùy chọn và thử lại';

  @override
  String get contextDetailLegacy => 'Được chuyển từ thao tác xóa cũ';

  @override
  String get contextDetailCurrent => 'Ngữ cảnh hiện tại';

  @override
  String get toolPermissionUndo => 'Hoàn tác';

  @override
  String get contextDetailViewOriginals => 'Xem bản gốc';

  @override
  String get contextTaskCompleted => 'Nén hoàn tất';

  @override
  String get chatInputBarQueuedPaused => 'Đã tạm dừng';

  @override
  String get contextCompressMarker => 'Đã nén ngữ cảnh';

  @override
  String contextDetailParts(int count) {
    return 'Tự động chia thành $count phần';
  }

  @override
  String get contextEditPending =>
      'Đã lưu. Bản này sẽ được dùng sau khi câu trả lời hiện tại hoàn tất.';

  @override
  String get contextTaskRetry => 'Thử nén lại';

  @override
  String get contextUndoCompressTooltip => 'Hoàn tác lần nén này';

  @override
  String get contextDividerCompressed => 'Đã nén ngữ cảnh';

  @override
  String compressSuccessSnack(String from, String to) {
    return 'Đã nén ngữ cảnh · $from → $to';
  }

  @override
  String get contextEffectiveHistory =>
      'Bản tóm tắt hiện tại và các tin nhắn sau đó';

  @override
  String get compressRereadAll => 'Toàn bộ bản gốc trong phân đoạn';

  @override
  String get contextDone => 'Xong';

  @override
  String get contextMore => 'Thêm';

  @override
  String compressFailedSnack(String reason) {
    return 'Nén thất bại: $reason';
  }

  @override
  String get branchInheritNote =>
      'Nhánh mới chỉ mang theo các bản tóm tắt và bản gốc vẫn còn hiệu lực trước thời điểm này.';

  @override
  String get contextTaskInterrupted =>
      'Quá trình nén đã bị gián đoạn. Nội dung bạn đã nhập vẫn còn.';

  @override
  String get storageSpaceImageTypeAll => 'Tất cả';

  @override
  String contextRangeInfo(int count, int keep) {
    return 'Thay thế $count tin nhắn; giữ lại $keep tin nhắn người dùng gần nhất và các câu trả lời của chúng.';
  }

  @override
  String contextInputModeInfo(String mode, String source) {
    return 'Đầu vào: $mode · $source';
  }

  @override
  String get contextDetailKept => 'Đã giữ lại';

  @override
  String worldBookEntriesCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Đã sao chép $count mục',
      one: 'Đã sao chép 1 mục',
    );
    return '$_temp0';
  }

  @override
  String get toolPermissionSaveFailed => 'Không thể lưu. Quyền không thay đổi.';

  @override
  String get compressDiscardedSnack =>
      'Đã xóa ngữ cảnh. Quá trình nén đang chạy đã bị hủy và không được dùng.';

  @override
  String get browserActionSelect => 'Chọn tùy chọn';

  @override
  String get toolPermissionTitle => 'Quyền';

  @override
  String get contextDetailNext => 'Lần gửi tiếp theo';

  @override
  String get contextTaskCancel => 'Hủy nén';

  @override
  String get toolPermissionFullAccess => 'Toàn quyền truy cập';

  @override
  String get chatInputBarQueuedCompressionCancelled =>
      'Quá trình nén đã bị hủy nên tin nhắn này sẽ không tự động gửi.';

  @override
  String get toolPermissionResetSnack =>
      'Đã thay đổi không gian làm việc · quyền được đặt lại thành Yêu cầu phê duyệt';

  @override
  String get contextImpactUndoOne => 'Hoàn tác';

  @override
  String get contextDetailContinueNewChat =>
      'Tiếp tục trong cuộc trò chuyện mới';

  @override
  String get contextTaskPaused =>
      'Đã tạm dừng gửi. Hủy hàng đợi để tiếp tục chỉnh sửa.';

  @override
  String get contextTaskReview =>
      'Vui lòng xem lại bản tóm tắt trước khi sử dụng.';

  @override
  String compressApproxTokens(String value) {
    return 'Khoảng $value token';
  }

  @override
  String get storageSpaceImageInUseHint =>
      'Hãy thay đổi hoặc gỡ ảnh đại diện, hình nền hoặc biểu tượng này trong phần cài đặt tương ứng trước khi xóa.';

  @override
  String get compressRereadLastLayer => 'Xem bản gốc từ trước lần nén gần nhất';

  @override
  String get contextRestoreOperation => 'Khôi phục thao tác';

  @override
  String get contextOriginalHistory =>
      'Đọc lại toàn bộ tin nhắn gốc trong phân đoạn này';

  @override
  String get contextImpactEditTitle => 'Lưu bản tóm tắt trước đó này?';

  @override
  String get contextOpenNewChat => 'Mở cuộc trò chuyện mới';

  @override
  String get wsPathChanged => 'Đích đã thay đổi trong khi chờ phê duyệt.';

  @override
  String get contextEditUnknownPreview =>
      'Hiện không thể ước tính mức sử dụng. Mức sử dụng sẽ được kiểm tra lại trước khi lưu.';

  @override
  String get contextTaskWait =>
      'Đang chờ câu trả lời và các công cụ hiện tại hoàn tất';

  @override
  String compressTaskElapsed(int i, int n, int seconds) {
    return 'Phần $i/$n · đã qua $seconds giây';
  }

  @override
  String get wsContextChanged =>
      'Cuộc trò chuyện đã thay đổi nên yêu cầu này đã bị hủy.';

  @override
  String contextChangeImpact(int count) {
    return 'Thao tác này cũng sẽ hoàn tác $count lần nén hoặc xóa liên quan tiếp theo. Nội dung trò chuyện gốc được giữ lại. Tiếp tục?';
  }

  @override
  String get contextImpactSave => 'Lưu';

  @override
  String contextTaskProgress(int done, int total) {
    return 'Đang nén $done/$total phân đoạn';
  }

  @override
  String get contextSummaryNotSmaller =>
      'Bản tóm tắt không ngắn hơn bản gốc. Hãy xem lại trước khi quyết định sử dụng.';

  @override
  String get storageSpaceImageTypeTool => 'Hình ảnh công cụ';

  @override
  String get contextPreviousHistory =>
      'Đọc lại bản gốc từ trước lần nén gần nhất';

  @override
  String get contextDetailRead => 'Nội dung thực sự sẽ được đọc';

  @override
  String get contextViewGenerated => 'Xem bản tóm tắt đã tạo';

  @override
  String get contextImpactDeleteDescription =>
      'Xóa các bản gốc này cũng sẽ hoàn tác các bản tóm tắt liên quan và những lần nén sau đó phụ thuộc vào chúng, nhờ đó nội dung đã xóa không bị gửi lại. Các tin nhắn khác không bị ảnh hưởng.';

  @override
  String get storageSpaceImageTypeAvatar => 'Ảnh đại diện và hình nền';

  @override
  String get contextDetailAfterUndo => 'Sau khi hoàn tác';

  @override
  String get contextOperationUndo => 'Hoàn tác thao tác này';

  @override
  String contextHistoryWindowNote(int count) {
    return 'Lịch sử gần đây vẫn bị giới hạn bởi cửa sổ gửi tối đa $count tin nhắn của cuộc trò chuyện.';
  }

  @override
  String get contextOverLimitWarning =>
      'Sau khi hoàn tác, nội dung có thể vượt quá giới hạn của mô hình. Bạn vẫn có thể hoàn tác — chúng tôi sẽ kiểm tra lại trước khi gửi. Hãy nén lại nếu cần.';

  @override
  String get storageSpaceImageTypeChat => 'Hình ảnh trò chuyện';

  @override
  String get worldBookSelectEntries => 'Chọn mục';

  @override
  String get compressUsageSummary => 'Tóm tắt ước tính';

  @override
  String contextDetailRange(String from, String to, int count) {
    return 'Tin nhắn $from–$to · $count tin nhắn người dùng';
  }

  @override
  String get contextOperationHidden =>
      'Một thao tác xóa sau đó đã có hiệu lực nên mục này không còn áp dụng.';

  @override
  String get contextUndoClearTooltip => 'Hoàn tác thao tác xóa này';

  @override
  String compressKeepDescription(int count) {
    return 'Giữ lại $count tin nhắn người dùng gần nhất cùng câu trả lời và hoạt động công cụ của chúng. Lịch sử trước đó được thay bằng bản tóm tắt. Mỗi tin nhắn chỉ có tệp đính kèm cũng được tính là một tin nhắn.';
  }

  @override
  String get contextOperationUndone => 'Đã hoàn tác';

  @override
  String contextEditPreview(String value) {
    return 'Khoảng $value token sau khi lưu. Việc chỉnh sửa không thay đổi ngay nội dung đang được sử dụng.';
  }

  @override
  String get contextDetailExcluded => 'Lịch sử bị loại trừ';

  @override
  String get worldBookNoMoveTargets =>
      'Hãy tạo một sách thế giới khác để di chuyển các mục vào đó.';

  @override
  String worldBookSelectedEntries(int count) {
    return 'Đã chọn $count mục';
  }

  @override
  String get contextDetailReplaced => 'Được thay bằng bản tóm tắt';

  @override
  String get displaySettingsPageAutoScrollEnabledLabel => 'Bật';

  @override
  String get contextChangeTitle =>
      'Xác nhận phạm vi ảnh hưởng của thay đổi này';

  @override
  String get contextDetailTitle => 'Bản tóm tắt';

  @override
  String get compressModelGlobal =>
      'Sử dụng mô hình trong Cài đặt và không thay đổi giữa phiên.';

  @override
  String get wsDeniedMountReadonly => 'Điểm gắn chỉ đọc. Không thể ghi.';

  @override
  String get compressRereadDesc =>
      'Nếu cuộc trò chuyện đã được nén nhiều lần, tùy chọn này sẽ xem lại bản gốc để giảm mất chi tiết. Lần này sẽ dùng nhiều token hơn.';

  @override
  String get toolApprovalSwitchToFullAccess =>
      'Chuyển sang toàn quyền truy cập';

  @override
  String get compressUsageInput => 'Nội dung đầu vào của bản tóm tắt';

  @override
  String get contextDetailSummaryLabel =>
      'Bản tóm tắt mà mô hình sẽ thấy tiếp theo';

  @override
  String get contextImpactDeleteTitle => 'Xóa các bản gốc đã được nén?';

  @override
  String get compressAdvancedOff => 'Xem lại bản gốc: tắt';

  @override
  String get contextOperationActive => 'Đang được sử dụng';

  @override
  String get compressAdvancedOn => 'Xem lại bản gốc: bật';

  @override
  String get contextTaskMerging => 'Đang hợp nhất các bản tóm tắt';

  @override
  String contextSampledInfo(int count) {
    return 'Chỉ đọc $count ký tự đã chọn; bản tóm tắt thay thế toàn bộ phạm vi lịch sử đã chọn.';
  }

  @override
  String get contextDividerRunning => 'Đang nén ngữ cảnh';

  @override
  String get contextClearDetails =>
      'Từ đây, phần trò chuyện trước đó sẽ không được gửi tới mô hình. Hướng dẫn hệ thống, bộ nhớ và công cụ của trợ lý vẫn có hiệu lực.';

  @override
  String get compressCopyResult => 'Sao chép kết quả';

  @override
  String get contextDetailInUse => 'Đang được sử dụng';

  @override
  String get contextImpactDescription =>
      'Các bản tóm tắt liên quan sẽ cùng bị hoàn tác. Nội dung trò chuyện gốc được giữ lại và mô hình sẽ không được gọi. Các bản tóm tắt không liên quan khác vẫn giữ nguyên.';

  @override
  String get compressIncludeAttachmentsDesc =>
      'Bao gồm văn bản đính kèm đã trích xuất và bản ghi công cụ đầy đủ theo thứ tự ban đầu. Hình ảnh không được đọc lại.';

  @override
  String worldBookEntriesMoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Đã di chuyển $count mục',
      one: 'Đã di chuyển 1 mục',
    );
    return '$_temp0';
  }

  @override
  String get contextImpactSourceDescription =>
      'Thao tác này sẽ thay đổi văn bản gốc, đồng thời hoàn tác các bản tóm tắt đã dùng nó cùng những lần nén sau đó phụ thuộc vào các bản tóm tắt đó. Các tin nhắn khác không bị ảnh hưởng và mô hình sẽ không được gọi.';

  @override
  String get contextEditTitle => 'Chỉnh sửa bản tóm tắt';

  @override
  String get compressUsageNext => 'Sau khi áp dụng, lần gửi tiếp theo';

  @override
  String get contextSummaryEmpty =>
      'Bản tóm tắt không được để trống. Để bỏ phần trò chuyện trước đó, hãy dùng Xóa ngữ cảnh.';

  @override
  String get toolApprovalDenied => 'Đã từ chối';

  @override
  String get contextDetailModel => 'Mô hình · thời gian';

  @override
  String compressIncludeManual(int count) {
    return 'Bao gồm $count nội dung bổ sung thủ công của bạn';
  }

  @override
  String contextBudgetInfo(int used, String limit) {
    return 'Lần gửi tiếp theo khoảng $used / $limit token, bao gồm phần dành cho câu trả lời.';
  }

  @override
  String get contextTaskDismiss => 'Đóng';

  @override
  String contextUndoBudgetInfo(int used) {
    return 'Sau khi hoàn tác: khoảng $used token, bao gồm phần dành cho câu trả lời';
  }

  @override
  String get storageSpaceImageInUse => 'Đang dùng';

  @override
  String get worldBookSelectionDone => 'Xong';

  @override
  String get contextDividerFailed => 'Quá trình nén chưa hoàn tất';

  @override
  String get toolPermissionUnboundHint =>
      'Chưa liên kết không gian làm việc: điều này không bật công cụ tệp hoặc shell.';

  @override
  String get contextChangeWaiting =>
      'Thay đổi này sẽ có hiệu lực sau khi câu trả lời và các công cụ hiện tại hoàn tất.';

  @override
  String storageSpaceDeletedUploadsPartial(int deleted, int kept) {
    return 'Đã xóa $deleted mục; giữ lại $kept mục đang được dùng hoặc không thể xóa.';
  }

  @override
  String get contextSourceScopeHint =>
      'Chỉ bao gồm lịch sử sau lần xóa gần nhất. Nội dung này có thể gồm các tin nhắn cũ hơn ngoài cửa sổ gửi thông thường.';

  @override
  String get contextTaskPreparing => 'Đang chuẩn bị nén';

  @override
  String contextImpactUsage(String from, String to) {
    return 'Khoảng $from → $to token';
  }

  @override
  String contextImpactConfirm(int count) {
    return 'Đồng thời hoàn tác $count thao tác liên quan tiếp theo';
  }

  @override
  String get contextDividerEdited => 'đã chỉnh sửa';

  @override
  String get compressAdjust => 'Điều chỉnh';

  @override
  String get compressRegenerate => 'Nén lại';

  @override
  String get toolPermissionEnabledSnack =>
      'Đã bật toàn quyền truy cập cho cuộc trò chuyện này';

  @override
  String get contextDetailSuperseded => 'Đã được thay bằng bản tóm tắt sau đó';

  @override
  String get contextTaskQueued => 'Đã xếp hàng — đang chờ nén';

  @override
  String get contextNewConversation =>
      'Tạo cuộc trò chuyện mới với bản tóm tắt';

  @override
  String get contextUnknownLimit => 'giới hạn không xác định';

  @override
  String get browserErrActionTimeout =>
      'Thao tác đã hết thời gian chờ; kết quả chưa rõ. AI có thể kiểm tra trang trước khi tiếp tục.';

  @override
  String get toolPermissionRequestApprovalDesc =>
      'Kelivo sẽ hỏi trước khi truy cập tệp ngoài không gian làm việc, chạy lệnh trên máy tính hoặc dùng các công cụ khác cần phê duyệt.';

  @override
  String get contextLimitedInputHint =>
      'Chỉ đọc cửa sổ ký tự đã chọn. Phần còn lại của lịch sử bị thay thế không được đưa vào bản tóm tắt; các tin nhắn gốc vẫn có thể xem lại.';

  @override
  String get contextTaskCancelled => 'Đã hủy nén';

  @override
  String get contextDetailClearTitle => 'Đã xóa ngữ cảnh';

  @override
  String get contextImpactKeep => 'Không thay đổi';

  @override
  String get contextImpactUndoAlso => 'Cũng bị hoàn tác';

  @override
  String get contextClearMarker => 'Đã xóa ngữ cảnh';

  @override
  String get toolPermissionScopeThisChat => 'Chỉ cuộc trò chuyện này';

  @override
  String get dataDirectoryTitle => 'Thư mục dữ liệu';

  @override
  String get dataDirectoryChange => 'Thay đổi thư mục';

  @override
  String get dataDirectoryChoose => 'Chọn một thư mục cục bộ trống';

  @override
  String get dataDirectoryHint =>
      'Chọn một thư mục trống trên ổ đĩa cục bộ. Lịch sử trò chuyện, tệp đính kèm và các tệp do ứng dụng quản lý sẽ được chuyển sau khi khởi động lại. Một số ít cài đặt thiết bị và bộ nhớ đệm hệ thống vẫn giữ nguyên tại vị trí hệ thống.';

  @override
  String get dataDirectoryPendingHint =>
      'Việc di chuyển được lên lịch cho lần khởi động lại tiếp theo. Dữ liệu hiện tại vẫn giữ nguyên cho đến khi sao chép và xác minh xong. Đích:';

  @override
  String get dataDirectoryRestart => 'Khởi động lại và di chuyển dữ liệu';

  @override
  String get dataDirectoryCancelMove => 'Hủy di chuyển và giữ thư mục ban đầu';

  @override
  String get dataDirectoryPreviousHint =>
      'Bản sao ban đầu đã được giữ lại. Sau khi thư mục mới khởi động thành công, bạn có thể xóa bản sao cũ để giải phóng dung lượng đĩa. Hãy dọn dẹp bản sao này trước khi đổi thư mục lần nữa.';

  @override
  String get dataDirectoryCleanPrevious => 'Dọn dẹp bản sao ban đầu';

  @override
  String get dataDirectoryCleanConfirm =>
      'Xóa bản sao được giữ lại khỏi thư mục bên dưới? Dữ liệu trong thư mục hiện tại sẽ được giữ lại. Các tệp đã thay đổi sau khi di chuyển sẽ không bị xóa.';

  @override
  String get dataDirectoryMoving =>
      'Đang di chuyển và xác minh dữ liệu… Vui lòng giữ Kelivo mở.';

  @override
  String get dataDirectoryStartupFailed => 'Không thể mở thư mục dữ liệu';

  @override
  String get dataDirectoryRetry => 'Thử lại';

  @override
  String get dataDirectoryUnavailable =>
      'Thư mục dữ liệu không khả dụng. Hãy kết nối lại ổ đĩa hoặc khôi phục thư mục về vị trí ban đầu rồi thử lại. Ứng dụng sẽ không tạo cơ sở dữ liệu trống.';

  @override
  String get dataDirectoryIdentityMismatch =>
      'Thư mục này không khớp với thư mục dữ liệu đã cấu hình. Hãy khôi phục thư mục ban đầu rồi thử lại.';

  @override
  String get dataDirectoryNotEmpty =>
      'Hãy chọn thư mục trống. Các tệp hiện có sẽ không bị ghi đè.';

  @override
  String get dataDirectoryOverlap =>
      'Chọn một thư mục riêng nằm ngoài thư mục dữ liệu hiện tại. Không thể dùng các thư mục cha của thư mục đó hoặc thư mục gốc của ổ đĩa.';

  @override
  String get dataDirectoryLocalOnly =>
      'Chọn ổ đĩa cục bộ thay vì thư mục chia sẻ mạng.';

  @override
  String get dataDirectoryFinishPrevious =>
      'Hoàn tất hoặc hủy việc di chuyển đang chờ, rồi dọn dẹp bản sao được giữ lại trước khi chọn thư mục khác.';

  @override
  String get dataDirectoryPendingRestore =>
      'Đang có một lần khôi phục bản sao lưu chờ xử lý. Hãy hủy việc di chuyển thư mục và khởi động lại để hoàn tất khôi phục, sau đó thử di chuyển lại.';

  @override
  String get dataDirectorySourceChanged =>
      'Dữ liệu gốc đã thay đổi kể từ khi tạo bản sao. Dữ liệu này đã được giữ lại. Hãy hủy việc di chuyển đang chờ trước khi bắt đầu lần di chuyển mới; bạn có thể kiểm tra các bản sao được giữ lại theo cách thủ công.';

  @override
  String get dataDirectoryCopyChanged =>
      'Đích chứa các tệp không mong đợi hoặc đã thay đổi. Dữ liệu gốc đã được giữ lại. Hãy kiểm tra đích trước khi thử lại.';

  @override
  String get dataDirectoryGenericError =>
      'Thao tác không thể hoàn tất. Hãy kiểm tra dung lượng đĩa trống, quyền thư mục và xem có tiến trình Kelivo khác đang chạy không, rồi thử lại. Dữ liệu hiện có đã được giữ lại.';

  @override
  String get dataDirectoryCancelHint =>
      'Việc hủy sẽ giữ lại mọi tệp đã sao chép vào đích. Bạn có thể tự kiểm tra và xóa bản sao dở dang này.';

  @override
  String providerDetailPageBaseUrlExample(String url) {
    return 'vd. $url';
  }

  @override
  String get providerDetailPageApiKeyExample => 'vd. sk-…';

  @override
  String get providerDetailPageRequestUrlLabel => 'URL yêu cầu';

  @override
  String providerDetailPageUrlWillAppendVersion(String v) {
    return 'URL chưa có phiên bản; $v sẽ được thêm khi bạn rời khỏi trường này';
  }

  @override
  String providerDetailPageUrlAppendedVersion(String v) {
    return 'Đã tự động thêm $v';
  }

  @override
  String get providerDetailPageUrlTrimmedSlash => 'Đã xóa dấu / ở cuối';

  @override
  String providerDetailPageUrlMovedPath(String path) {
    return 'Đã phát hiện điểm cuối đầy đủ; $path đã được chuyển sang Đường dẫn API';
  }

  @override
  String get providerDetailPageUrlEmptyError => 'Bắt buộc để gửi yêu cầu';

  @override
  String get providerDetailPageUrlInvalidError =>
      'URL không hợp lệ; phải bắt đầu bằng http:// hoặc https://';

  @override
  String get providerDetailPageRestoreDefaultTooltip => 'Khôi phục mặc định';

  @override
  String get providerDetailPageClearTooltip => 'Xóa';

  @override
  String providerDetailPageTestSuccessWithLatency(String ms) {
    return 'Thành công · $ms ms';
  }

  @override
  String providerDetailPageTestFailedWithCode(String code) {
    return 'Thất bại · $code';
  }

  @override
  String providerDetailPageTestHintMissingVersion(String url) {
    return 'URL có thể thiếu phiên bản; hãy thử $url';
  }

  @override
  String providerAutoVersionAdded(String v) {
    return 'Đã tự động thêm $v';
  }

  @override
  String get providerUndo => 'Hoàn tác';

  @override
  String get sidePanelToggle => 'Bật/tắt bảng bên';

  @override
  String get sidePanelFiles => 'Tệp';

  @override
  String get sidePanelTopics => 'Chủ đề';

  @override
  String get sidePanelExpand => 'Mở rộng bảng';

  @override
  String get sidePanelCollapse => 'Thoát chế độ mở rộng';

  @override
  String get sidePanelAllTabs => 'Tất cả thẻ';

  @override
  String sidePanelMoreTabs(int count) {
    return '$count thẻ nữa';
  }

  @override
  String get sidePanelSearchTabs => 'Tìm kiếm thẻ';

  @override
  String get sidePanelOpenFile => 'Mở tệp…';

  @override
  String get sidePanelCloseOthers => 'Đóng các thẻ khác';

  @override
  String get sidePanelCloseRight => 'Đóng các thẻ bên phải';

  @override
  String get sidePanelReopenTab => 'Mở lại thẻ đã đóng';

  @override
  String get sidePanelPinned => 'Đã ghim · không thể đóng';

  @override
  String get sidePanelMoveTopicsLeft => 'Chuyển chủ đề về bên trái…';

  @override
  String get sidePanelPinnedHint =>
      'Chủ đề luôn được ghim khi nằm bên phải. Hãy thay đổi trong Cài đặt › Hiển thị › Vị trí chủ đề.';

  @override
  String get sidePanelEvictedTitle => 'Trang đã được giải phóng';

  @override
  String sidePanelEvictedBody(int count) {
    return 'Trang đã được giải phóng trong nền để tiết kiệm bộ nhớ (tối đa $count trang nền được giữ lại). Hãy tải lại để tiếp tục duyệt.';
  }

  @override
  String get sidePanelEvictedTooltip => 'Đã giải phóng · tải lại để tiếp tục';

  @override
  String get sidePanelFileMissing => 'Tệp không khả dụng';

  @override
  String sidePanelFileMissingBody(String path) {
    return '$path đã bị xóa hoặc di chuyển.';
  }

  @override
  String get sidePanelRelocate => 'Tìm lại';

  @override
  String sidePanelBackgroundIn(String topic) {
    return 'Đang chạy trong “$topic”';
  }

  @override
  String sidePanelWidth(int px) {
    return '${px}px';
  }

  @override
  String get sidePanelWidthMax => 'tối đa';

  @override
  String get sidePanelWidthMin => 'tối thiểu';

  @override
  String get sidePanelRecentFiles => 'Đầu ra và tệp đính kèm gần đây';

  @override
  String get sidePanelOpenExternalUrl => 'Mở URL trong trình duyệt hệ thống…';

  @override
  String get sidePanelWebPages => 'Trang web';

  @override
  String get hotkeyToggleSidePanel => 'Bật/tắt bảng bên';

  @override
  String get hotkeySidePanelNewWeb => 'Thẻ web mới';

  @override
  String get hotkeySidePanelFiles => 'Hiển thị tệp';

  @override
  String get hotkeySidePanelExpand => 'Mở rộng bảng bên';

  @override
  String get hotkeySidePanelReopenTab => 'Mở lại thẻ đã đóng';

  @override
  String get hotkeySidePanelNextTab => 'Thẻ bảng tiếp theo';

  @override
  String get hotkeySidePanelPreviousTab => 'Thẻ bảng trước đó';

  @override
  String get hotkeySidePanelAddress => 'Đặt tiêu điểm vào địa chỉ web';

  @override
  String get hotkeySidePanelFocus => 'Chuyển tiêu điểm giữa trò chuyện và bảng';

  @override
  String get selectionQuote => 'Trích dẫn';

  @override
  String selectionQuoteMarker(int index) {
    return '[Trích dẫn $index]';
  }

  @override
  String get selectionTranslate => 'Dịch';

  @override
  String get selectionAiTranslateIos => 'Dịch bằng AI';

  @override
  String get selectionCopyMarkdown => 'Sao chép dưới dạng Markdown';

  @override
  String get selectionCopyRich => 'Sao chép văn bản định dạng';

  @override
  String get quoteJumpToSource => 'Chuyển đến nguồn';

  @override
  String get quoteRemove => 'Xóa trích dẫn';

  @override
  String get quoteDuplicate => 'Nội dung này đã được trích dẫn';

  @override
  String get quoteLimit => 'Tối đa 10 trích dẫn cho mỗi tin nhắn';

  @override
  String get quoteLocated => 'Đã chuyển đến văn bản được trích dẫn';

  @override
  String get quoteSourceMissing => 'Nguồn không còn tồn tại';

  @override
  String get selectionRegenerate => 'Tạo lại';

  @override
  String get translating => 'Đang dịch…';

  @override
  String get retry => 'Thử lại';

  @override
  String get recoveryGuideTitle => 'Hãy khôi phục các cuộc trò chuyện của bạn';

  @override
  String get recoveryGuideBody =>
      'Kelivo đã tạm dừng tải dữ liệu của bạn. Chúng tôi sẽ tìm các bản sao cục bộ để bạn chọn nội dung cần khôi phục. Các tệp hiện có sẽ được giữ lại.';

  @override
  String get recoverySpaceTitle => 'Cần thêm dung lượng trống';

  @override
  String get recoveryChecksNeedSpace =>
      'Đã tìm thấy các bản sao cục bộ nhưng không đủ dung lượng để kiểm tra. Điều này không có nghĩa là chúng bị hỏng. Hãy giải phóng bớt dung lượng rồi kiểm tra lại.';

  @override
  String get recoveryChecksUnavailable =>
      'Chưa thể kiểm tra một số bản sao cục bộ. Các tệp vẫn còn nguyên. Hãy kiểm tra lại hoặc xuất dữ liệu để được hỗ trợ.';

  @override
  String get recoveryRecheckCopies => 'Kiểm tra lại các bản sao cục bộ';

  @override
  String get recoveryCopyPreview => 'Xem trước bản sao';

  @override
  String get recoveryRestoreRetryBody =>
      'Không thể hoàn tất khôi phục. Bản sao đã chọn vẫn được giữ lại. Hãy kiểm tra lại các bản sao cục bộ hoặc mở lại Kelivo để tiếp tục.';

  @override
  String recoverySpaceAmount(String required, String available) {
    return 'Lần kiểm tra gần nhất: còn $available; cần ít nhất $required dung lượng trống để chuẩn bị dữ liệu an toàn.';
  }

  @override
  String get recoveryCopiesNeedUpdate =>
      'Một số bản sao được tạo bằng phiên bản Kelivo mới hơn. Hãy cập nhật Kelivo trước khi khôi phục. Các bản sao này vẫn được giữ lại.';

  @override
  String get imageContextAllowRecall => 'Cho phép mô hình xem lại hình ảnh';

  @override
  String get imageContextAllowRecallDescription =>
      'Cho phép view_image truy xuất hình ảnh trong lịch sử của cuộc trò chuyện này khi cần. Tắt tùy chọn này không ảnh hưởng đến hình ảnh gửi trực tiếp kèm tin nhắn, tính năng tự động quản lý hình ảnh hoặc quyền truy cập tệp trong không gian làm việc.';

  @override
  String get imageContextTitle => 'Ngữ cảnh hình ảnh';

  @override
  String get imageContextAutomatic => 'Tự động quản lý hình ảnh trong lịch sử';

  @override
  String get imageContextDescription =>
      'Quản lý hình ảnh được đưa vào lượt này. Bản gốc vẫn được giữ trong cuộc trò chuyện.';

  @override
  String get imageContextIncluded => 'Đã bao gồm';

  @override
  String get imageContextOmitted => 'Không bao gồm';

  @override
  String get imageContextExclude => 'Loại khỏi ngữ cảnh';

  @override
  String get imageContextRestore => 'Bỏ loại trừ';

  @override
  String get imageContextExcluded => 'Bạn đã loại trừ';

  @override
  String get imageContextExcludedWithOriginal => 'Hình ảnh gốc đã bị loại trừ';

  @override
  String get imageContextPin => 'Ghim hình ảnh';

  @override
  String get imageContextUnpin => 'Bỏ ghim hình ảnh';

  @override
  String get imageContextAttachAgain => 'Thêm lại vào khung soạn';

  @override
  String get imageContextEmpty => 'Chưa có hình ảnh';

  @override
  String get imageContextUnavailable =>
      'Hình ảnh này không khả dụng trong ngữ cảnh hiện tại.';

  @override
  String get imageContextEntryDescription =>
      'Xem lại và quản lý hình ảnh cho lượt này';

  @override
  String get imageContextAutomaticDescription =>
      'Gạt bỏ hình ảnh cũ khi vượt quá số lượng hoặc hạn mức hình ảnh. Hình ảnh bạn tải lên được ưu tiên.';

  @override
  String get imageContextHistoryLimit => 'Giới hạn hình ảnh trong lịch sử';

  @override
  String get imageContextBudgetOnly => 'Chỉ dùng hạn mức hình ảnh';

  @override
  String get imageContextActionsHint =>
      'Loại trừ từng hình ảnh, ghim để ưu tiên hoặc thêm lại vào khung soạn.';

  @override
  String get imageContextEmptyDescription =>
      'Hình ảnh bạn gửi hoặc công cụ đọc sẽ xuất hiện tại đây.';

  @override
  String get imageContextUserImages => 'Hình ảnh của bạn';

  @override
  String get imageContextToolImages => 'Hình ảnh từ công cụ';

  @override
  String get imageContextAssistantImages => 'Hình ảnh được tạo';

  @override
  String imageContextImageNumber(int index) {
    return 'Hình ảnh $index';
  }

  @override
  String imageContextIncludedCount(int included, int total) {
    return 'Đã bao gồm $included/$total hình ảnh';
  }

  @override
  String get imageContextMissing => 'Không khả dụng';

  @override
  String get imageContextLoadFailed => 'Không thể tải hình ảnh. Hãy thử lại.';

  @override
  String get imageContextUpdateFailed =>
      'Không thể lưu thay đổi của bạn. Hãy thử lại.';

  @override
  String get contextOperationsTitle => 'Lịch sử nén và xóa';

  @override
  String get contextOperationsLoadMore => 'Hiển thị thêm';

  @override
  String get contextOperationsDescription =>
      'Xem lại các thao tác nén và xóa, đồng thời hoàn tác khi cần.';

  @override
  String get contextOperationsEmpty => 'Chưa có bản ghi';

  @override
  String contextOperationsStored(int count) {
    return 'Đã lưu $count tin nhắn';
  }

  @override
  String contextOperationsEffective(int summaries, int messages) {
    String _temp0 = intl.Intl.pluralLogic(
      summaries,
      locale: localeName,
      other: '$summaries bản tóm tắt + ',
      zero: '',
    );
    String _temp1 = intl.Intl.pluralLogic(
      messages,
      locale: localeName,
      other: '$messages tin nhắn gốc',
    );
    return 'Lần gửi tiếp theo · $_temp0$_temp1';
  }

  @override
  String get contextOperationsScope =>
      'Thao tác này sử dụng giới hạn độ dài lịch sử hiện tại. Hướng dẫn hệ thống, bộ nhớ, công cụ và nội dung nhập chưa gửi cũng được thêm vào ngữ cảnh. Mở một bản ghi để xem bản tóm tắt, phạm vi nội dung gốc hoặc hoàn tác.';

  @override
  String get contextOperationsLoadFailed =>
      'Không thể tải các bản ghi này. Vui lòng thử lại.';

  @override
  String get compressNewConversation => 'Nén thành cuộc trò chuyện mới';

  @override
  String get compressNewConversationDescription =>
      'Khi bật, ứng dụng tạo cuộc trò chuyện mới chứa bản tóm tắt và các tin nhắn được giữ lại, đồng thời giữ nguyên cuộc trò chuyện gốc. Khi tắt, nội dung được nén ngay trong cuộc trò chuyện này.';

  @override
  String get contextViewBoundary => 'Chuyển đến vị trí ngữ cảnh đã bị xóa';

  @override
  String get contextFixedStart => 'Điểm bắt đầu ngữ cảnh cố định';

  @override
  String get contextSetFixedStart => 'Bắt đầu ngữ cảnh từ đây';

  @override
  String get contextCancelFixedStart => 'Hủy điểm bắt đầu ngữ cảnh cố định';

  @override
  String get contextFixedStartDescription =>
      'Gửi lịch sử từ tin nhắn này trở đi, không áp dụng giới hạn số tin nhắn luân chuyển.';

  @override
  String get contextBeforeFixedStart =>
      'Tin nhắn này nằm trước điểm bắt đầu ngữ cảnh cố định. Hãy di chuyển hoặc hủy điểm bắt đầu trước khi tạo lại.';

  @override
  String get contextRegenerateFixedStart =>
      'Phản hồi này là điểm bắt đầu ngữ cảnh cố định nên câu hỏi của nó bị loại trừ. Hãy chuyển điểm bắt đầu đến tin nhắn sớm hơn hoặc hủy điểm đó trước khi tạo lại.';

  @override
  String get responseSpeedLabel => 'Tốc độ phản hồi';

  @override
  String get responseSpeedStandard => 'Tiêu chuẩn';

  @override
  String get responseSpeedUsageHint =>
      'Các chế độ nhanh hơn sử dụng nhiều hạn mức hoặc tín dụng hơn.';

  @override
  String get responseSpeedLoading => 'Đang kiểm tra tính khả dụng…';

  @override
  String get responseSpeedUnavailable =>
      'Không có chế độ tăng tốc nào khả dụng cho mô hình này.';

  @override
  String get responseSpeedSaveFailed =>
      'Không thể lưu tốc độ phản hồi. Hãy thử lại.';

  @override
  String responseSpeedRequestFailed(String mode) {
    return 'Yêu cầu $mode thất bại. Hãy kiểm tra mô hình và tài khoản có hỗ trợ không, hoặc chuyển sang Tiêu chuẩn rồi thử lại.';
  }

  @override
  String get responseSpeedSelectionUnavailable =>
      'Tốc độ đã lưu không còn khả dụng. Cuộc trò chuyện này sẽ dùng chế độ Tiêu chuẩn.';

  @override
  String get responseSpeedProviderDependent =>
      'Tính khả dụng phụ thuộc vào nhà cung cấp của bạn.';

  @override
  String responseSpeedTapTo(String mode) {
    return 'Nhấn để chuyển sang $mode';
  }

  @override
  String get responseSpeedUltrafastNeedsResponses =>
      'UltraFast yêu cầu Responses API.';

  @override
  String get compressionTemplate => 'Mẫu tóm tắt';

  @override
  String get compressionGeneral => 'Chung';

  @override
  String get compressionCode => 'Mã';

  @override
  String get compressionWriting => 'Viết';

  @override
  String get compressionResearch => 'Nghiên cứu';

  @override
  String get compressionRoleplay => 'Nhập vai';

  @override
  String get compressionOriginalPrompt => 'Lời nhắc gốc của tôi';

  @override
  String get compressionMore => 'Cài đặt khác';

  @override
  String get compressionFocus => 'Trọng tâm tóm tắt (tùy chọn)';

  @override
  String get compressionFocusHint =>
      'Ví dụ: các quyết định và việc cần làm còn dở';

  @override
  String get compressionForConversation => 'Cho cuộc trò chuyện này';

  @override
  String get compressionFollowGlobal => 'Dùng mặc định chung';

  @override
  String get compressionSetGlobal => 'Đặt làm mặc định chung';

  @override
  String get compressionGlobalDescription =>
      'Chỉ ảnh hưởng đến các cuộc trò chuyện dùng mặc định chung. Các cuộc trò chuyện có cài đặt riêng sẽ không thay đổi.';

  @override
  String get compressionAutoTitle => 'Tự động nén';

  @override
  String get compressionAutoOff => 'Tắt';

  @override
  String get compressionAutoNotify => 'Hỏi';

  @override
  String get compressionAutoOn => 'Tự động';

  @override
  String get compressionNearLimit =>
      'Cuộc trò chuyện này sắp đạt giới hạn mà mô hình có thể lưu giữ. Bạn có thể tiếp tục gửi hoặc nén trước.';

  @override
  String get compressionKeepTurns => 'Giữ lượt gần đây';

  @override
  String get compressionKeepHint =>
      'Một lượt gồm một tin nhắn của người dùng cùng các phản hồi và hoạt động công cụ tiếp theo.';

  @override
  String get compressionLength => 'Độ dài bản tóm tắt (token)';

  @override
  String get compressionTrigger => 'Bắt đầu ở';

  @override
  String get compressionTarget => 'Mục tiêu';

  @override
  String get compressionWindow => 'Cửa sổ lập kế hoạch nén tự động';

  @override
  String get compressionReference =>
      'Dùng lời nhắc hệ thống, sách thế giới và bộ nhớ';

  @override
  String get compressionReferenceHint =>
      'Bản tóm tắt có thể dựa vào lời nhắc hệ thống của trợ lý, các mục sách thế giới khớp với phần trò chuyện này và những ký ức đã lưu tại thời điểm đó. Lịch sử trò chuyện xác định điều đã xảy ra và điều mỗi nhân vật biết.';

  @override
  String get compressionInstructionInjections =>
      'Bao gồm các chỉ dẫn được chèn';

  @override
  String get compressionInstructionInjectionsHint =>
      'Gửi các thẻ chỉ dẫn đã bật cho cuộc trò chuyện này đến mô hình tóm tắt làm tài liệu tham khảo nền.';

  @override
  String get compressionToolReferences =>
      'Dùng tham chiếu cho kết quả công cụ đã đọc';

  @override
  String get compressionToolReferencesHint =>
      'Chỉ áp dụng khi có công cụ khả dụng. Các kết quả mới nhất chưa đọc được giữ nguyên toàn bộ. Kết quả đã đọc chỉ được giữ dưới dạng tham chiếu — bạn có thể tra cứu nhưng không thể chỉnh sửa.';

  @override
  String get compressionSummaryScan =>
      'Khớp từ khóa sách thế giới trong bản tóm tắt';

  @override
  String get compressionChatModel => 'Theo mô hình trò chuyện hiện tại';

  @override
  String get compressionManageTemplates => 'Quản lý mẫu';

  @override
  String get compressionLocalPreview => 'Xem trước yêu cầu · không gọi mô hình';

  @override
  String get compressionTry =>
      'Thử tạo bản tóm tắt · sử dụng token của mô hình';

  @override
  String get compressionPreviewOnly =>
      'Thao tác này chỉ tạo bản xem trước. Hãy sử dụng sau khi bạn đã xem lại.';

  @override
  String get compressionTemplateChanged =>
      'Mẫu mới chỉ áp dụng cho các bản tóm tắt sau này. Các bản tóm tắt hiện có vẫn giữ nguyên. Để bổ sung chi tiết, hãy tạo lại từ nội dung gốc.';

  @override
  String compressionRange(int count, int turns) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: ' · giữ lại $turns lượt cuối',
      zero: '',
    );
    return 'Tóm tắt $count tin nhắn$_temp0';
  }

  @override
  String compressionCalls(int count) {
    return '$count yêu cầu mô hình';
  }

  @override
  String get compressionActualUsage => 'Mức sử dụng của mô hình tóm tắt';

  @override
  String compressionUsageValues(String input, String output) {
    return 'Đầu vào $input · đầu ra $output token';
  }

  @override
  String compressionUsageUnknown(int count) {
    return '$count yêu cầu không trả về dữ liệu sử dụng. Điều đó không có nghĩa là chúng miễn phí.';
  }

  @override
  String get compressionIncomplete =>
      'Bản tóm tắt bị cắt ngắn hoặc bị từ chối, ngữ cảnh vẫn không thay đổi. Hãy tăng giới hạn đầu ra hoặc thử mô hình khác.';

  @override
  String get compressionProviderContextRejected =>
      'Nhà cung cấp báo yêu cầu quá lớn. Hãy thử mô hình có dung lượng ngữ cảnh lớn hơn.';

  @override
  String get compressionReferenceChanged =>
      'Thông tin nền được tham chiếu đã thay đổi. Hãy xem lại bản tóm tắt này hoặc tạo bản mới.';

  @override
  String get compressionTargetNotReached =>
      'Kết quả ước tính sử dụng lượng ngữ cảnh ít nhất bằng bản gốc. Bạn có thể xem lại và rút ngắn bản tóm tắt.';

  @override
  String get compressionTemplateMissing =>
      'Mẫu đã chọn không khả dụng. Vui lòng chọn mẫu khác.';

  @override
  String get compressionTemplates => 'Mẫu';

  @override
  String get compressionRecipes => 'Phương án';

  @override
  String get compressionNewTemplate => 'Mẫu mới';

  @override
  String get compressionEditTemplate => 'Chỉnh sửa mẫu';

  @override
  String get compressionRestoreDefault => 'Khôi phục mặc định';

  @override
  String get compressionCopyEdit => 'Sao chép và chỉnh sửa';

  @override
  String get compressionTemplateName => 'Tên';

  @override
  String get compressionPrompt => 'Hướng dẫn tóm tắt';

  @override
  String get compressionLanguage => 'Ngôn ngữ đầu ra';

  @override
  String get compressionLanguageConversation => 'Theo cuộc trò chuyện';

  @override
  String get compressionLanguageLegacy => 'Giữ cài đặt ngôn ngữ của mẫu gốc';

  @override
  String get compressionLanguageHint =>
      'Nhập tên hoặc mã ngôn ngữ. Bạn cũng có thể dùng conversation (theo cuộc trò chuyện) hoặc legacy (giữ mẫu gốc).';

  @override
  String get compressionVariables =>
      'Bạn có thể sử dụng các biến này. Nếu lời nhắc không chứa lịch sử, lịch sử sẽ được tự động thêm vào:';

  @override
  String get compressionDeleteTemplate =>
      'Chọn mẫu thay thế và xóa mẫu này? Các bản tóm tắt đang được sử dụng và các bản sao đã lưu trong phương án sẽ được giữ lại.';

  @override
  String compressionTemplateReferences(int count) {
    return 'Được dùng làm tùy chỉnh riêng cho $count cuộc trò chuyện.';
  }

  @override
  String get compressionSaveRecipe => 'Lưu các cài đặt này thành phương án';

  @override
  String get compressionBindModel =>
      'Đồng thời lưu mô hình tóm tắt đang được chọn';

  @override
  String get compressionRecipeHint =>
      'Lưu hoặc nhập phương án không bật tính năng tự động nén và cũng không áp dụng cho cuộc trò chuyện hiện tại. Thao tác này chỉ thêm phương án vào thư viện của bạn.';

  @override
  String get compressionImport => 'Nhập JSON';

  @override
  String get compressionExport => 'Xuất JSON';

  @override
  String get compressionCopyJson => 'Sao chép JSON';

  @override
  String get compressionApplyRecipe => 'Áp dụng phương án';

  @override
  String get compressionInvalidSettings =>
      'Hãy kiểm tra các giá trị: Mục tiêu phải thấp hơn Bắt đầu ở, đồng thời giới hạn yêu cầu và token phải lớn hơn 0.';

  @override
  String get compressionOverflowAction =>
      'Nén một lần rồi thử lại phản hồi thất bại';

  @override
  String compressionPlannedCalls(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Khoảng $count yêu cầu',
      one: 'Khoảng 1 yêu cầu',
    );
    return '$_temp0';
  }

  @override
  String get compressionGlobalTemplateReference =>
      'Cũng được dùng làm mặc định chung.';

  @override
  String compressionRecipeReferences(int count) {
    return '$count phương án giữ bản sao riêng của mẫu tại thời điểm đó.';
  }

  @override
  String get compressionReplacementTemplate => 'Mẫu thay thế';

  @override
  String get compressionGeneralDescription =>
      'Chủ đề hiện tại, các quyết định và câu hỏi chưa giải quyết.';

  @override
  String get compressionCodeDescription =>
      'Thay đổi mã, các kiểm tra thực tế và bước kỹ thuật tiếp theo.';

  @override
  String get compressionWritingDescription =>
      'Văn bản đã chấp nhận, cấu trúc, văn phong và ràng buộc biên tập.';

  @override
  String get compressionResearchDescription =>
      'Bằng chứng, nguồn, số đo và độ không chắc chắn.';

  @override
  String get compressionRoleplayDescription =>
      'Tính liên tục của bối cảnh, trạng thái nhân vật và điều mỗi người biết.';

  @override
  String compressionLastUsed(String date) {
    return 'Lần dùng gần nhất: $date';
  }

  @override
  String get compressionManage => 'Quản lý';

  @override
  String get compressionOutputSettings => 'Cài đặt tóm tắt';

  @override
  String get compressionSourceSettings => 'Tham chiếu và nội dung gốc';

  @override
  String get compressionSavedSettings => 'Xem trước và cài đặt đã lưu';

  @override
  String get compressionNoRecipes => 'Chưa có phương án đã lưu';

  @override
  String get compressionNoTemplatesFound => 'Không có mẫu phù hợp';

  @override
  String get compressionBuiltIn => 'Tích hợp sẵn';

  @override
  String get compressionGlobalDefault => 'Mặc định chung';

  @override
  String get compressionCustomLanguage => 'Ngôn ngữ khác';

  @override
  String get compressionCustomLanguageHint =>
      'Tên hoặc mã ngôn ngữ, ví dụ: Japanese / ja';

  @override
  String get compressionLibraryTitle => 'Mẫu và phương án';

  @override
  String get compressionBuiltInTemplates => 'Mẫu tích hợp sẵn';

  @override
  String get compressionMyTemplates => 'Mẫu của tôi';

  @override
  String get compressionSearchTemplates => 'Tìm kiếm mẫu';

  @override
  String get compressionSearchRecipes => 'Tìm kiếm phương án';

  @override
  String get compressionRecipeCreateHint =>
      'Lưu phương án từ Cài đặt khác để tái sử dụng cấu hình.';

  @override
  String get compressionTurnUnit => 'lượt';

  @override
  String get compressionRequestTimeout => 'Thời gian chờ yêu cầu nén';

  @override
  String get compressionMinuteUnit => 'phút';

  @override
  String get compressionRequestTimeoutDefault => 'Mặc định';

  @override
  String get compressionRequestTimeoutHint =>
      'Nhập số phút lớn hơn 0. Để trống để giữ mặc định hiện tại (5 phút cho nén phía máy chủ). Khi tóm tắt theo từng phần, mỗi phần và bước hợp nhất được tính thời gian riêng.';

  @override
  String compressionRequestTimedOut(num minutes) {
    return 'Quá trình nén đã dừng sau $minutes phút và ngữ cảnh vẫn không thay đổi. Hãy thử lại hoặc tăng thời gian chờ.';
  }

  @override
  String get compressionAdvancedOptions => 'Chi tiết nén';

  @override
  String get compressionAdvancedHint =>
      'Tham chiếu nền, lịch sử gốc và ước tính lập kế hoạch';

  @override
  String get compressionAutomaticWindow => 'Tự động';

  @override
  String compressionSummaryWindowEstimate(String tokens, String source) {
    return 'Cửa sổ mô hình tóm tắt · $tokens token · $source';
  }

  @override
  String get compressionAutoOffHint => 'Nén thủ công bất cứ khi nào bạn cần.';

  @override
  String get compressionAutoNotifyHint =>
      'Bạn sẽ được thông báo khi mức sử dụng gần đạt giới hạn và tự quyết định thời điểm nén.';

  @override
  String get compressionAutoOnHint =>
      'Khi mức sử dụng đạt tỷ lệ đã đặt, lịch sử trước đó sẽ được tự động tóm tắt. Thao tác này sử dụng thêm token của mô hình.';

  @override
  String get compressionBudgetHint =>
      'Các tỷ lệ phần trăm này dựa trên dung lượng đầu vào còn khả dụng.';

  @override
  String get compressionPreviewAction => 'Xem trước cục bộ';

  @override
  String get compressionSaveRecipeAction => 'Lưu phương án';

  @override
  String get compressionManualRange => 'Phạm vi lịch sử';

  @override
  String get compressionScopeKeepHint =>
      'Giữ nguyên các lượt gần đây nhất và tóm tắt lịch sử trước đó. Tính năng tự động nén cũng dùng số lượt này.';

  @override
  String get compressionScopeAllHint =>
      'Tóm tắt toàn bộ lịch sử hiện có trong ngữ cảnh, không giữ riêng nội dung gốc gần đây. Các tin nhắn gốc vẫn có thể xem.';

  @override
  String get compressionScopeStartHint =>
      'Trong giới hạn ký tự, nén các tin nhắn hoàn chỉnh trước đó. Những tin nhắn không được chọn vẫn giữ nguyên dạng văn bản gốc.';

  @override
  String get compressionScopeRecentHint =>
      'Trong giới hạn ký tự, nén các tin nhắn hoàn chỉnh gần đây hơn. Những tin nhắn không được chọn vẫn giữ nguyên dạng văn bản gốc.';

  @override
  String get compressionAutoKeepHint =>
      'Tính năng tự động nén giữ các lượt gần đây khi còn đủ chỗ. Nó có thể tóm tắt thêm các lượt cũ hơn và luôn bảo vệ yêu cầu hiện tại.';

  @override
  String get requestBudgetTitle => 'Hạn mức hình ảnh và yêu cầu';

  @override
  String get requestBudgetInherited => 'Kế thừa';

  @override
  String get requestBudgetCustom => 'Tùy chỉnh';

  @override
  String get requestBudgetReset => 'Đặt lại';

  @override
  String get requestBudgetSingleImage => 'Mỗi hình ảnh (MiB)';

  @override
  String get requestBudgetTotalImages => 'Tổng dung lượng hình ảnh (MiB)';

  @override
  String get requestBudgetUnlimited => 'Không giới hạn';

  @override
  String get requestBudgetImageCount => 'Số lượng hình ảnh';

  @override
  String get requestBudgetBody => 'Phần thân yêu cầu (MiB)';

  @override
  String get requestBudgetProviderHelp =>
      'Đây là các kiểm tra cục bộ trước khi gửi, không phải giới hạn của nhà cung cấp. Để trống trường để dùng giá trị mặc định hiển thị. Kích thước hình ảnh bao gồm mã hóa Base64; kích thước yêu cầu bao gồm toàn bộ phần thân JSON.';

  @override
  String get requestBudgetModelHelp =>
      'Ghi đè giới hạn gửi cục bộ cho mô hình này. Các trường để trống sẽ kế thừa cài đặt nhà cung cấp hiển thị. Kích thước hình ảnh bao gồm mã hóa Base64; kích thước yêu cầu bao gồm toàn bộ phần thân JSON.';

  @override
  String get requestBudgetRetentionHelp =>
      'Tính năng tự động quản lý hình ảnh sử dụng các giới hạn này và mọi số lượng hình ảnh bạn đặt trong Ngữ cảnh hình ảnh. Hạn mức lớn hơn có thể làm tăng mức sử dụng bộ nhớ thiết bị.';

  @override
  String get requestBudgetInvalid =>
      'Nhập kích thước dương và số lượng hình ảnh là số nguyên dương, hoặc để trống các trường để kế thừa.';

  @override
  String requestBudgetBytes(String mib, int bytes) {
    return '$mib MiB ($bytes byte)';
  }

  @override
  String requestBudgetSingleError(int index, String actual, String limit) {
    return 'Kiểm tra trước cục bộ của Kelivo: hình ảnh $index có kích thước sau mã hóa là $actual, vượt hạn mức $limit cho mỗi hình ảnh.';
  }

  @override
  String requestBudgetTotalError(String actual, String limit) {
    return 'Kiểm tra trước cục bộ của Kelivo: tổng kích thước hình ảnh sau mã hóa là $actual, vượt hạn mức hình ảnh $limit.';
  }

  @override
  String requestBudgetCountError(String actual, int limit) {
    return 'Kiểm tra trước cục bộ của Kelivo: yêu cầu chứa $actual hình ảnh, vượt giới hạn $limit.';
  }

  @override
  String requestBudgetBodyError(String actual, String limit) {
    return 'Kiểm tra trước cục bộ của Kelivo: toàn bộ phần thân yêu cầu là $actual, vượt hạn mức yêu cầu $limit.';
  }

  @override
  String get requestBudgetPinnedError => 'Hình ảnh này đã được ghim.';

  @override
  String get requestBudgetImageHint =>
      'Mở Ngữ cảnh hình ảnh để xem lại các hình ảnh được bao gồm và đã ghim. Giảm kích thước hoặc số lượng hình ảnh, bỏ ghim hình ảnh cũ, hoặc điều chỉnh hạn mức trong cài đặt nhà cung cấp/mô hình.';

  @override
  String get requestBudgetBodyHint =>
      'Rút ngắn hoặc nén cuộc trò chuyện, bao gồm kết quả công cụ, hoặc điều chỉnh hạn mức phần thân yêu cầu trong cài đặt nhà cung cấp/mô hình.';

  @override
  String imageContextEncodedSize(String size) {
    return '$size MiB sau mã hóa';
  }

  @override
  String get imageContextPinned => 'Đã ghim';

  @override
  String get imageContextSizeUnknown => 'Kích thước sẽ được kiểm tra khi gửi';

  @override
  String requestBudgetAtLeast(String value) {
    return 'ít nhất $value';
  }

  @override
  String get compressionNativeTitle => 'Sử dụng nén phía máy chủ OpenAI';

  @override
  String get compressionNativeHint =>
      'Sử dụng mô hình trò chuyện hiện tại và quá trình nén diễn ra trên máy chủ. Nếu tính năng tự động nén đang bật trong cuộc trò chuyện này, phương thức này cũng sẽ được sử dụng. Nhà cung cấp của bạn cần hỗ trợ Responses API của OpenAI.';

  @override
  String get compressionNativeScopeHint =>
      'Giữ nguyên các lượt gần đây nhất và gửi lịch sử trước đó để nén phía máy chủ. Tính năng tự động nén phía máy chủ cũng dùng số lượt này; số lượt của bản tóm tắt văn bản không thay đổi.';

  @override
  String get compressionNativeLabel => 'Nén phía máy chủ';

  @override
  String get compressionNativeDescription =>
      'Kết quả nén của máy chủ được lưu cục bộ và sẽ được sử dụng ở lần gửi tiếp theo. Kết quả này không thể xem hoặc chỉnh sửa dưới dạng văn bản. Các tin nhắn gốc được giữ lại và bạn có thể hoàn tác thao tác nén này.';

  @override
  String get compressionNativeIncomplete =>
      'Máy chủ không trả về kết quả nén hoàn chỉnh. Ngữ cảnh gốc vẫn không thay đổi.';

  @override
  String get compressionNativeScopeChanged =>
      'Kết quả phía máy chủ này thuộc về một kết nối hoặc tài khoản khác. Hãy chuyển lại kết nối ban đầu để tiếp tục, hoặc hoàn tác thao tác nén này trong cuộc trò chuyện vẫn còn bản gốc rồi tạo bản tóm tắt dạng văn bản.';

  @override
  String get compressionNativeTokenHint =>
      'Mức sử dụng token cho nén phía máy chủ do máy chủ báo cáo.';

  @override
  String get compressionNativeCopyHint =>
      'Cuộc trò chuyện mới chỉ giữ kết quả phía máy chủ hoàn chỉnh và các lượt gần đây bạn đã giữ lại. Bản gốc vẫn ở cuộc trò chuyện ban đầu và không thể khôi phục bằng cách hoàn tác tại đây.';

  @override
  String get compressionNativeInputOverride =>
      'Một tham số input tùy chỉnh trong cài đặt mô hình hoặc trợ lý sẽ ghi đè kết quả phía máy chủ. Hãy xóa tham số đó trước khi tiếp tục.';

  @override
  String get compressionNativeAllHint =>
      'Gửi toàn bộ lịch sử hiện tại để nén phía máy chủ, không giữ riêng nội dung gốc gần đây. Các tin nhắn gốc vẫn có thể xem.';

  @override
  String get compressionNativeAutoHint =>
      'Khi mức sử dụng đạt tỷ lệ đã đặt, mô hình của cuộc trò chuyện hiện tại sẽ nén phía máy chủ rồi tiếp tục gửi. Nếu thất bại, ngữ cảnh gốc được giữ nguyên và sẽ không chuyển sang dùng bản tóm tắt dạng văn bản.';

  @override
  String get languageDisplayRussian => 'Tiếng Nga';

  @override
  String get languageDisplayTurkish => 'Tiếng Thổ Nhĩ Kỳ';

  @override
  String get languageDisplayBangla => 'Tiếng Bangla';

  @override
  String get languageDisplayArabic => 'Tiếng Ả Rập';

  @override
  String get translationLanguageManagerTitle => 'Ngôn ngữ dịch';

  @override
  String get translationLanguageManagerHint =>
      'Bật các ngôn ngữ cần hiển thị. Kéo để sắp xếp lại.';

  @override
  String get translationLanguageManagerAdd => 'Thêm ngôn ngữ';

  @override
  String get translationLanguageManagerEdit => 'Chỉnh sửa ngôn ngữ';

  @override
  String get translationLanguageManagerDelete => 'Xóa ngôn ngữ';

  @override
  String get translationLanguageManagerName => 'Tên ngôn ngữ';

  @override
  String get translationLanguageManagerFlag => 'Biểu tượng cờ (tùy chọn)';

  @override
  String get translationLanguageManagerInvalidFlag =>
      'Nhập một biểu tượng cảm xúc hình cờ duy nhất.';

  @override
  String get translationLanguageManagerAddAction => 'Thêm';

  @override
  String get translationLanguageManagerDuplicate =>
      'Ngôn ngữ này đã có trong danh sách.';

  @override
  String get translationLanguageManagerShown => 'Hiển thị trong menu';

  @override
  String get translationLanguageManagerHidden => 'Đã ẩn';

  @override
  String get translationLanguageManagerKeepOne =>
      'Giữ ít nhất một ngôn ngữ dịch hiển thị.';

  @override
  String get translationLanguageManagerSaveFailed =>
      'Không thể lưu ngôn ngữ dịch. Hãy thử lại.';

  @override
  String sideDrawerDeleteConfirmContent(String title) {
    return 'Xóa \"$title\"?';
  }

  @override
  String get backupPageCherryImportWarning =>
      'Tính năng này đang thử nghiệm. Tính năng sẽ nhập trợ lý, cuộc trò chuyện, nhà cung cấp và tệp. Một số nhà cung cấp yêu cầu thêm /v1 hoặc /v1beta vào cuối URL cơ sở. Hãy sao lưu dữ liệu trước khi nhập. Tiếp tục chọn tệp?';

  @override
  String get themePaletteDefault => 'Mặc định';

  @override
  String get themePaletteBlue => 'Xanh huyền ảo';

  @override
  String get themePaletteGreen => 'Xanh tre';

  @override
  String get themePalettePurple => 'Tím chạng vạng';

  @override
  String get themePaletteYellow => 'Vàng hổ phách';

  @override
  String get themePaletteSmokyRose => 'Hồng khói';

  @override
  String get themePaletteTerracotta => 'Đỏ đất nung';

  @override
  String get themePaletteMonochrome => 'Xám băng';

  @override
  String get themePaletteDocument => 'Xanh bạc hà tươi';

  @override
  String get themePaletteCustom => 'Tùy chỉnh';

  @override
  String get statsPageClose => 'Đóng';

  @override
  String get statsPageRangeToday => 'Hôm nay';

  @override
  String get statsPageRangeLast7Days => '7 ngày';

  @override
  String get statsPageRangeThisMonth => 'Tháng này';

  @override
  String get statsPageTabOverview => 'Tổng quan';

  @override
  String get statsPageTabRequests => 'Yêu cầu';

  @override
  String get statsPageHeatMessages => 'Tin nhắn';

  @override
  String statsPageHeatmapDayDetails(
    String date,
    String messages,
    String tokens,
    String cost,
  ) {
    return '$date\nTin nhắn: $messages\nToken: $tokens\nChi phí: $cost';
  }

  @override
  String get statsPageMetricTokens => 'Token';

  @override
  String get statsPageMetricCost => 'Chi phí';

  @override
  String get statsPageMetricRequests => 'Yêu cầu';

  @override
  String statsPageHeatmapSummary(int active, int streak) {
    return 'Năm qua · $active ngày hoạt động · chuỗi dài nhất $streak ngày';
  }

  @override
  String get statsPageCostTitle => 'Đã chi';

  @override
  String statsPageCostChange(String change) {
    return '$change so với kỳ trước';
  }

  @override
  String statsPageRequestCount(String count) {
    return '$count yêu cầu';
  }

  @override
  String statsPageRequestTimes(String count) {
    return '$count×';
  }

  @override
  String statsPageTokenCount(String count) {
    return '$count token';
  }

  @override
  String statsPageCacheHit(String rate) {
    return 'Trúng bộ nhớ đệm $rate';
  }

  @override
  String get statsPageByProvider => 'Theo nhà cung cấp';

  @override
  String get statsPageByModel => 'Theo mô hình';

  @override
  String get statsPageByPurpose => 'Theo mục đích';

  @override
  String get statsPageByAssistant => 'Theo trợ lý';

  @override
  String get statsPageDimensionProvider => 'Nhà cung cấp';

  @override
  String get statsPageOther => 'Khác';

  @override
  String get statsPageTrendTitle => 'Xu hướng';

  @override
  String get statsPageCompositionTitle => 'Phân bổ token';

  @override
  String get statsPageUncachedInput => 'Đầu vào không trúng bộ nhớ đệm';

  @override
  String get statsPageCacheRead => 'Đọc bộ nhớ đệm';

  @override
  String get statsPageCacheWrite => 'Ghi bộ nhớ đệm';

  @override
  String get statsPageOutput => 'Đầu ra';

  @override
  String get statsPageReasoning => 'Trong đó có suy luận';

  @override
  String get statsPageCacheHint =>
      'Lượt đọc bộ nhớ đệm được tính theo giá bộ nhớ đệm, nên tỷ lệ trúng càng cao thì cùng một đầu vào càng rẻ.';

  @override
  String get statsPagePurposeTitle => 'Mục đích';

  @override
  String get statsPagePurposeHint =>
      'Các yêu cầu ngoài trò chuyện cũng được tính ở đây';

  @override
  String get statsPagePurposeChat => 'Trò chuyện';

  @override
  String get statsPagePurposeToolRound => 'Các lượt công cụ';

  @override
  String get statsPagePurposeTitleGeneration => 'Tiêu đề';

  @override
  String get statsPagePurposeSummary => 'Tóm tắt';

  @override
  String get statsPagePurposeTranslate => 'Dịch thuật';

  @override
  String get statsPagePurposeOcr => 'OCR';

  @override
  String get statsPagePurposeSuggestion => 'Gợi ý';

  @override
  String get statsPagePurposeMemory => 'Bộ nhớ';

  @override
  String get statsPagePurposeCompression => 'Nén ngữ cảnh';

  @override
  String get statsPagePurposeScheduled => 'Tác vụ theo lịch';

  @override
  String get statsPagePurposeMedia => 'Sáng tạo';

  @override
  String get statsPageModelTitle => 'Mô hình';

  @override
  String get statsPageRequestsColumn => 'Yêu cầu';

  @override
  String get statsPageInputColumn => 'Đầu vào';

  @override
  String get statsPageOutputColumn => 'Đầu ra';

  @override
  String get statsPageCacheHitColumn => 'Trúng bộ nhớ đệm';

  @override
  String get statsPageSpeedColumn => 'Tốc độ';

  @override
  String get statsPageCostColumn => 'Chi phí';

  @override
  String get statsPageTimeColumn => 'Thời gian';

  @override
  String get statsPageDurationColumn => 'Thời lượng';

  @override
  String statsPageSpeedValue(String speed) {
    return '$speed tok/s';
  }

  @override
  String get statsPageEstimatedHint =>
      '≈ đánh dấu mức sử dụng mà nhà cung cấp không báo cáo; mức này được ước tính tại máy.';

  @override
  String get statsPageUnpriced => 'Chưa có giá';

  @override
  String get statsPageSetPrice => 'Đặt giá';

  @override
  String get statsPageShowMore => 'Hiện thêm';

  @override
  String get statsPageShowLess => 'Thu gọn';

  @override
  String get statsPageConversationTitle => 'Cuộc trò chuyện hàng đầu';

  @override
  String get statsPageModelUsageTitle => 'Mức sử dụng mô hình';

  @override
  String get statsPageAssistantUsageTitle => 'Mức sử dụng trợ lý';

  @override
  String get statsPageTopicVolumeTitle => 'Khối lượng chủ đề';

  @override
  String get statsPageTopicColumn => 'Chủ đề';

  @override
  String get statsPageMessagesColumn => 'Tin nhắn';

  @override
  String get statsPageTopicsColumn => 'Chủ đề';

  @override
  String get statsPageShowAll => 'Hiện tất cả';

  @override
  String get statsPageRankEmpty => 'Chưa có gì';

  @override
  String get statsPageDeletedConversation => 'Cuộc trò chuyện đã xóa';

  @override
  String get statsPageDeletedAssistant => 'Trợ lý đã xóa';

  @override
  String get statsPageQuotaTitle => 'Hạn mức đăng ký';

  @override
  String get statsPageEmptyBody =>
      'Mức sử dụng sẽ được ghi lại từ tin nhắn tiếp theo của bạn. Xóa cuộc trò chuyện không xóa mức sử dụng đã phát sinh.';

  @override
  String statsPageUnpricedNotice(int count, String tokens) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mô hình chưa có giá',
      one: '1 mô hình chưa có giá',
    );
    return '$_temp0; $tokens token chưa được tính vào chi phí.';
  }

  @override
  String statsPageOtherCurrencyNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Có $count yêu cầu',
      one: 'Có 1 yêu cầu',
    );
    return '$_temp0 được tính giá bằng loại tiền khác và chưa được đưa vào. Hãy đặt tỷ giá để đưa các yêu cầu này vào.';
  }

  @override
  String get statsPageFootnote =>
      'Chi phí được ước tính tại máy từ giá, hệ số giá và tỷ giá của bạn. Hóa đơn của nhà cung cấp mới là căn cứ chính xác.';

  @override
  String get statsPageReprice => 'Tính lại theo giá hiện tại';

  @override
  String get statsPageRepriceBody =>
      'Chi phí trong khoảng ngày đã chọn sẽ được tính lại theo giá mô hình, hệ số giá của nhà cung cấp và tỷ giá hôm nay. Các yêu cầu có mô hình không còn giá sẽ giữ nguyên chi phí.';

  @override
  String get statsPageCurrencyTitle => 'Tiền tệ hiển thị';

  @override
  String get statsPageCurrencyRateLabel => 'Tỷ giá';

  @override
  String get statsPageCurrencyRateHint =>
      'Dùng để quy đổi giá được niêm yết bằng loại tiền còn lại. Để trống nếu không muốn quy đổi.';

  @override
  String get statsPageRequestStopped => 'Đã dừng';

  @override
  String get statsPageRequestFailed => 'Thất bại';

  @override
  String get statsPageRequestBackfilled => 'Lịch sử';

  @override
  String providerPricingTitle(String name) {
    return 'Giá · $name';
  }

  @override
  String get providerPricingEntry => 'Giá';

  @override
  String get providerPricingRateLabel => 'Hệ số giá';

  @override
  String get providerPricingRateSuffix => '× giá niêm yết';

  @override
  String get providerPricingRateHint =>
      'Mức nhà cung cấp này tính so với giá niêm yết của mô hình. 1 nghĩa là theo giá niêm yết.';

  @override
  String get providerPricingTopUpLabel => 'Tỷ giá nạp tiền';

  @override
  String get providerPricingTopUpSuffix => '= 1 đơn vị tín dụng';

  @override
  String get providerPricingTopUpHint =>
      'Số tiền bạn phải trả cho một đơn vị tín dụng của nhà cung cấp này. Để trống để dùng loại tiền niêm yết.';

  @override
  String get providerPricingExampleTitle =>
      'Mô hình niêm yết \$1.00 cho mỗi triệu token có chi phí';

  @override
  String get providerPricingExampleList => 'Giá niêm yết';

  @override
  String providerPricingExampleRate(String rate) {
    return '× hệ số giá $rate';
  }

  @override
  String providerPricingExampleTopUp(String rate) {
    return '× tỷ giá nạp tiền $rate';
  }

  @override
  String get compressionNativeImported => 'Đã tải kết quả nén phía máy chủ';

  @override
  String get compressionNativeImportedDescription =>
      'Cuộc trò chuyện này bắt đầu bằng kết quả nén phía máy chủ và các lượt gần nhất. Không thể xem hoặc chỉnh sửa kết quả dưới dạng văn bản. Bản gốc trước đó vẫn nằm trong cuộc trò chuyện ban đầu và không thể khôi phục bằng cách hoàn tác tại đây.';

  @override
  String get compressionNativeOpenSource => 'Mở cuộc trò chuyện gốc';

  @override
  String get compressionNativeOriginalsUnavailable =>
      'Cuộc trò chuyện này không có bản gốc cho kết quả phía máy chủ đã tải. Bạn có thể tiếp tục dùng tính năng nén phía máy chủ hoặc quay lại cuộc trò chuyện gốc để xem bản gốc hoặc tạo bản tóm tắt văn bản.';

  @override
  String get compressionNativeTemporaryCopyHint =>
      'Cuộc trò chuyện tạm thời mới chỉ giữ kết quả phía máy chủ hoàn chỉnh và các lượt gần đây. Khi bạn rời cuộc trò chuyện tạm thời ban đầu, cuộc trò chuyện đó cùng mọi bản gốc không được chuyển sang sẽ bị xóa và không thể khôi phục tại đây.';

  @override
  String get compressionNativeSourceUnavailable =>
      'Cuộc trò chuyện này có kết quả phía máy chủ hoàn chỉnh và các lượt gần đây bạn đã giữ lại. Cuộc trò chuyện gốc không còn khả dụng. Các bản gốc không được sao chép vào đây không thể khôi phục, và kết quả không thể xem hoặc chỉnh sửa dưới dạng văn bản.';

  @override
  String get modelDetailSheetImageGenerationModel => 'Mô hình tạo ảnh';

  @override
  String get modelDetailSheetImageGenerationAuto => 'Tự động';

  @override
  String get modelDetailSheetImageGenerationComplexity => 'Độ phức tạp ảnh';

  @override
  String get modelDetailSheetImageGenerationComplexityDefault => 'Mặc định';

  @override
  String get modelDetailSheetImageGenerationComplexityLow => 'Thấp';

  @override
  String get modelDetailSheetImageGenerationComplexityMedium => 'Trung bình';

  @override
  String get modelDetailSheetImageGenerationComplexityHigh => 'Cao';

  @override
  String get modelDetailSheetImageGenerationComplexityDescription =>
      'Kiểm soát việc lập kế hoạch tạo ảnh riêng với suy luận trò chuyện. Mặc định dùng hành vi của máy chủ và có thể kế thừa mức suy luận trò chuyện.';

  @override
  String get modelDetailSheetImageGenerationOAuthHint =>
      'Đăng nhập bằng ChatGPT có thể sử dụng mô hình tạo ảnh khác. Hiệu lực của cài đặt mô hình và độ phức tạp phụ thuộc vào khả năng hỗ trợ của máy chủ.';

  @override
  String get imageGenerationComplexityErrorHint =>
      'Đặt suy luận trò chuyện thành Tự động và độ phức tạp ảnh thành Mặc định, rồi thử tạo ảnh lại. Đăng nhập bằng ChatGPT có thể dùng mô hình tạo ảnh khác hoặc từ chối độ phức tạp được chỉ định rõ.';

  @override
  String get workspaceEnvNativeShellTitle => 'Shell mặc định';

  @override
  String get workspaceEnvNativeShellHint =>
      'Để trống để tự động phát hiện. Nếu không, hãy nhập đường dẫn tuyệt đối đến PowerShell, cmd hoặc shell hỗ trợ -lc (chẳng hạn bash, zsh hoặc fish). Cài đặt này chỉ áp dụng cho thiết bị này.';

  @override
  String get workspaceEnvNativeShellInvalid =>
      'Không thể khởi động shell này. Hãy kiểm tra đường dẫn tuyệt đối và cú pháp lệnh được hỗ trợ.';

  @override
  String get workspaceEnvNativeShellUnavailable => 'Shell không khả dụng';

  @override
  String get workspaceEnvNativeShellDetect => 'Phát hiện lại';

  @override
  String get workspaceEnvNativeShellSave => 'Lưu';

  @override
  String get compressionOutputBudget => 'Tổng giới hạn đầu ra (token)';

  @override
  String get compressionOutputBudgetHint =>
      'Bao gồm suy luận và nội dung tóm tắt. Để trống để dùng độ dài tóm tắt. Nếu bật suy luận, bạn có thể tăng giới hạn này mà không làm bản tóm tắt dài hơn. Giới hạn đầu ra của riêng mô hình vẫn áp dụng.';

  @override
  String get responseOutputLimitReached =>
      'Phản hồi bị cắt ngắn: giới hạn đầu ra bao gồm cả suy luận. Hãy tăng giới hạn đầu ra hoặc giảm mức suy luận trước khi thử lại.';

  @override
  String responseContextLimitReached(int inputTokens, int contextWindow) {
    return 'Phản hồi bị cắt ngắn: yêu cầu này đã dùng $inputTokens token đầu vào, gần giới hạn ngữ cảnh $contextWindow token. Hãy rút ngắn ngữ cảnh trước khi thử lại.';
  }

  @override
  String get responseRetryWithoutImages =>
      'Thử lại không có hình ảnh (giữ bản gốc)';

  @override
  String get browserOperationTimeout => 'Thời gian chờ thao tác';

  @override
  String get browserOperationTimeoutDescription =>
      'Thời gian chờ tối đa cho một lệnh trình duyệt. Trợ lý có thể kiểm tra trang sau khi hết thời gian chờ.';

  @override
  String browserOperationTimeoutSeconds(int seconds) {
    return '$seconds giây';
  }

  @override
  String get browserErrObservationRequired =>
      'Hãy kiểm tra trang trước khi tiếp tục; kết quả của thao tác trước chưa được xác nhận.';

  @override
  String get storageAttachmentRetention => 'Tự động dọn tệp đính kèm';

  @override
  String get storageAttachmentRetentionDays => 'Số ngày trước khi dọn';

  @override
  String get storageAttachmentRetentionImmediately => 'Dọn ngay';

  @override
  String get storageAttachmentRetentionHint =>
      'Sau khi bạn xóa tin nhắn hoặc cuộc trò chuyện, tự động xóa hình ảnh và tệp không còn được sử dụng.';

  @override
  String get storageAttachmentUnused => 'Không dùng';

  @override
  String storageAttachmentPending(String date) {
    return 'Chờ dọn · $date';
  }

  @override
  String storageAttachmentConversations(String names) {
    return 'Cuộc trò chuyện: $names';
  }

  @override
  String get storageAttachmentCleanUnused => 'Dọn mục không dùng';

  @override
  String get storageAttachmentProtectedHint =>
      'Các tệp vẫn đang được sử dụng sẽ được giữ lại.';

  @override
  String storageAttachmentDeleteConfirm(int count) {
    return 'Xóa ngay $count tệp không dùng? Các tệp vẫn đang được sử dụng sẽ được giữ lại.';
  }

  @override
  String get storageAttachmentRetentionDelayed => 'Dọn sau';

  @override
  String get storageAttachmentRetentionInvalidDays => 'Nhập 1–3650 ngày.';

  @override
  String get storageAttachmentDeleteLocalImage => 'Xóa ảnh trên thiết bị';

  @override
  String get storageAttachmentDeleteLocalImageConfirm =>
      'Xóa ảnh này khỏi thiết bị? Các cuộc trò chuyện bên dưới vẫn giữ tin nhắn, nhưng ảnh sẽ không còn để xem hoặc gửi.';

  @override
  String get storageAttachmentImageRetained =>
      'Ảnh đã được giữ lại. Mức sử dụng của ảnh đã thay đổi hoặc một tính năng khác vẫn cần ảnh này.';

  @override
  String get storageAttachmentImageDeleted => 'Đã xóa ảnh';

  @override
  String get storageAttachmentImagesCleanupHint =>
      'Chọn ảnh để xóa. Nhấn tên cuộc trò chuyện bên dưới ảnh để xem tin nhắn gốc.';

  @override
  String get storageImagesShowUsage => 'Chi tiết sử dụng';

  @override
  String storageImagesConfirmRemoval(int count, int chats) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ảnh cục bộ',
    );
    String _temp1 = intl.Intl.pluralLogic(
      chats,
      locale: localeName,
      other: '$chats cuộc trò chuyện sẽ hiển thị “Đã xóa ảnh” tại vị trí ảnh.',
      zero: 'Không có cuộc trò chuyện nào dùng các ảnh này.',
    );
    return 'Xóa $_temp0? $_temp1';
  }

  @override
  String storageImagesKeptCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ảnh đã chọn sẽ được giữ lại.',
    );
    return '$_temp0';
  }

  @override
  String get storageAttachmentImageCopiesPending =>
      'Đã xóa ảnh. Kelivo sẽ thử dọn lại các bản sao trong cuộc trò chuyện.';

  @override
  String get storageAttachmentImageFrozen =>
      'Ảnh này được bảo vệ vì ngữ cảnh cuộc trò chuyện đã nén vẫn có thể gửi một bản sao đã lưu.';

  @override
  String get storageImageShowSource => 'Xem tin nhắn gốc';

  @override
  String get storageImageSourceNotFound =>
      'Không tìm thấy tin nhắn nào dùng ảnh này trong phiên bản hiện tại của cuộc trò chuyện.';

  @override
  String get storageImageSourceBusy =>
      'Đang tạo phản hồi. Hãy thử lại khi hoàn tất.';

  @override
  String get storageImageSourceFailed =>
      'Không thể tra cứu tin nhắn gốc. Hãy thử lại.';

  @override
  String get storageAttachmentDetailsTitle => 'Thông tin tệp';

  @override
  String get compressionCarryTitle => 'Giữ nguyên văn tin nhắn của tôi';

  @override
  String get compressionCarryHint =>
      'Trong phần sẽ được tóm tắt, tin nhắn của bạn được gửi đến mô hình đúng như bạn đã viết, thay vì chỉ qua lời kể lại trong bản tóm tắt.';

  @override
  String get compressionCarryCountLabel => 'Gửi các tin nhắn mới nhất';

  @override
  String get compressionCarryUnit => 'tin nhắn';

  @override
  String get compressionCarryAll => 'Tối đa có thể';

  @override
  String get compressionCarryAllHint =>
      'Không giới hạn số lượng. Bắt đầu từ tin nhắn mới nhất và lùi dần cho đến khi gần đầy; nếu tin nhắn cũ nhất quá dài, chỉ gửi phần đầu và phần cuối.';

  @override
  String get compressionCarryEarlier =>
      'Cũng đưa lại tin nhắn từ các bản tóm tắt trước';

  @override
  String get compressionCarryEarlierHint =>
      'Tin nhắn của bạn trong các phần đã nén trước đó cũng có thể được đưa vào.';

  @override
  String compressionCarryPreview(int count, int replyCount, String tokens) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tin nhắn người dùng',
      one: '1 tin nhắn người dùng',
    );
    String _temp1 = intl.Intl.pluralLogic(
      replyCount,
      locale: localeName,
      other: '$replyCount phản hồi',
      one: '1 phản hồi',
    );
    return '$_temp0 · $_temp1 · khoảng $tokens token';
  }

  @override
  String get compressionCarryNone =>
      'Phần đang được tóm tắt không có tin nhắn nào của bạn.';

  @override
  String compressionCarryNotFit(int count) {
    return '$count tin nhắn cũ hơn không vừa và sẽ không được gửi lần này.';
  }

  @override
  String compressionCarryMoreRows(int count) {
    return '$count tin nhắn nữa';
  }

  @override
  String get compressionCarryOverBudget =>
      'Những tin nhắn này có thể vượt quá dung lượng mô hình hiện tại. Hãy gửi ít hơn hoặc chuyển sang mô hình có ngữ cảnh lớn hơn.';

  @override
  String compressionCarryFitAction(int count) {
    return 'Đổi thành $count';
  }

  @override
  String get compressionCarryTruncated =>
      'Quá dài; chỉ gửi phần đầu và phần cuối';

  @override
  String get compressionCarryAutoToo => 'Nén tự động cũng sẽ làm như vậy.';

  @override
  String get compressionCarryNewChatText =>
      'Hình ảnh và tệp không được chuyển sang cuộc trò chuyện mới; chỉ có văn bản được chuyển.';

  @override
  String get compressionCarryServerKeeps =>
      'Dịch vụ này tự giữ lại các tin nhắn trước của bạn khi nén.';

  @override
  String get contextDetailCarried => 'Đã gửi nguyên văn';

  @override
  String contextDetailCarriedCount(int count) {
    return '$count tin nhắn trước của bạn';
  }

  @override
  String get contextDetailServerKept => 'Dịch vụ đã giữ lại';

  @override
  String get contextCarriedEditHint =>
      'Thao tác này chỉ thay đổi văn bản gửi đến mô hình. Tin nhắn gốc trong cuộc trò chuyện vẫn giữ nguyên.';

  @override
  String get contextCarriedEmpty =>
      'Không được để trống. Để ngừng gửi, hãy chọn “Ngừng gửi”.';

  @override
  String get contextCarriedRemove => 'Ngừng gửi';

  @override
  String get contextCarriedRemoveConfirm =>
      'Tin nhắn này sẽ không còn được gửi đến mô hình. Tin nhắn gốc trong cuộc trò chuyện không bị ảnh hưởng.';

  @override
  String get contextCarriedSourceDeleted =>
      'Bản gốc đã bị xóa; chỉ còn văn bản này';

  @override
  String get compressionCarryReply => 'Bao gồm cả phản hồi';

  @override
  String compressionCarryReplyTokens(String tokens) {
    return '+khoảng $tokens';
  }

  @override
  String get compressionCarryReplyInKept =>
      'Phản hồi đã nằm trong các lượt được giữ lại';

  @override
  String get contextCarriedReplyLabel => 'Phản hồi';

  @override
  String get contextCarriedRemoveReply => 'Không gửi phản hồi';

  @override
  String get imageEditorCancel => 'Hủy';

  @override
  String get imageEditorDone => 'Xong';

  @override
  String get imageEditorUndo => 'Hoàn tác';

  @override
  String get imageEditorRedo => 'Làm lại';

  @override
  String get imageEditorToolCrop => 'Cắt';

  @override
  String get imageEditorToolDraw => 'Vẽ';

  @override
  String get imageEditorToolText => 'Văn bản';

  @override
  String get imageEditorToolMosaic => 'Mosaic';

  @override
  String get imageEditorPen => 'Bút';

  @override
  String get imageEditorArrow => 'Mũi tên';

  @override
  String get imageEditorEraser => 'Tẩy';

  @override
  String get imageEditorAspectFree => 'Tự do';

  @override
  String get imageEditorAspectOriginal => 'Tỷ lệ gốc';

  @override
  String get imageEditorRotate => 'Xoay trái';

  @override
  String get imageEditorFlip => 'Lật';

  @override
  String get imageEditorTextPlain => 'Thường';

  @override
  String get imageEditorTextOutline => 'Viền';

  @override
  String get imageEditorTextFill => 'Nền';

  @override
  String get imageEditorAlign => 'Căn chỉnh';

  @override
  String get imageEditorMosaicBrush => 'Cọ';

  @override
  String get imageEditorMosaicRect => 'Khung';

  @override
  String get imageEditorDiscardTitle => 'Hủy các thay đổi?';

  @override
  String get imageEditorKeepEditing => 'Tiếp tục chỉnh sửa';

  @override
  String get imageEditorDiscard => 'Hủy thay đổi';

  @override
  String get imageEditorProcessFailed => 'Không thể xử lý ảnh';

  @override
  String get imageEditorRetry => 'Thử lại';

  @override
  String get imageEditorRemove => 'Xóa';

  @override
  String get imageEditorRestore => 'Khôi phục';

  @override
  String imageEditorColor(String color) {
    return 'Màu $color';
  }

  @override
  String get imageViewerPageEditButton => 'Chỉnh sửa';

  @override
  String get imageViewerPageFileSize => 'Dung lượng ảnh';

  @override
  String get compressionCarryModeCount => 'Tin nhắn mới nhất';

  @override
  String get compressionCarryListTitle => 'Xem trước tin nhắn';

  @override
  String get compressionCarrySelectAllReplies => 'Chọn tất cả phản hồi';

  @override
  String get compressionCarryDeselectAllReplies => 'Bỏ chọn tất cả phản hồi';

  @override
  String get compressionCarryPairNotFit =>
      'Tin nhắn này và phản hồi vượt quá hạn mức còn lại. Cả hai sẽ bị bỏ qua.';

  @override
  String compressionCarryImageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ảnh',
      one: '1 ảnh',
    );
    return '$_temp0';
  }

  @override
  String compressionCarryAttachmentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tệp đính kèm',
      one: '1 tệp đính kèm',
    );
    return '$_temp0';
  }

  @override
  String get compressionCarryNoText => 'Không có nội dung tin nhắn';

  @override
  String get compressionCarryInvalidCount => 'Nhập một số từ 1 đến 10,000.';

  @override
  String get backupRunningInBackground =>
      'Quá trình sao lưu sẽ tiếp tục ở chế độ nền';

  @override
  String backupBackgroundFailed(String error) {
    return 'Sao lưu nền thất bại: $error';
  }

  @override
  String get backupAutoEnableTitle => 'Tự động sao lưu khi đến hạn';

  @override
  String get backupAutoEnableHint =>
      'Khi đến thời gian đã lên lịch, Kelivo sao lưu trong khi ứng dụng đang chạy ở tiền cảnh. Nếu ứng dụng bị đóng hoặc buộc dừng, bản sao lưu sẽ không chạy tiếp hay được nối lại; lần mở ứng dụng sau, chỉ một bản sao lưu đầy đủ sẽ chạy nếu vẫn đến hạn.';

  @override
  String get backupAutoDestinationTitle => 'Đích sao lưu tự động';

  @override
  String get backupAutoDestinationWebDav => 'WebDAV';

  @override
  String get backupAutoDestinationS3 => 'S3';

  @override
  String get backupAutoNeedRemoteHint => 'Hãy thiết lập WebDAV hoặc S3 trước.';

  @override
  String get backupAutoNeedDestinationHint =>
      'Hãy thiết lập WebDAV hoặc S3, hoặc chọn thư mục cục bộ trước.';

  @override
  String get backupAutoNeedFolderHint => 'Hãy chọn thư mục sao lưu trước.';

  @override
  String get backupAutoLocalFolderChoose => 'Chọn thư mục…';

  @override
  String get backupAutoLocalFolderChange => 'Đổi thư mục';

  @override
  String get backupAutoLocalFolderInvalid =>
      'Chọn thư mục bên ngoài thư mục dữ liệu của riêng ứng dụng.';

  @override
  String get backupAutoLocalRetentionTitle => 'Giữ tối đa';

  @override
  String backupAutoLocalRetentionCount(int count) {
    return '$count bản sao lưu';
  }

  @override
  String get backupAutoLocalRetentionUnlimited => 'Không giới hạn';

  @override
  String get backupAutoLocalDirUnavailable =>
      'Không thể ghi vào thư mục đã chọn. Hãy kiểm tra thư mục còn khả dụng không hoặc chọn thư mục khác. Kelivo sẽ không tự thay đổi vị trí đã lưu.';

  @override
  String get backupAutoLocalDirPermission =>
      'Bạn không có quyền ghi vào thư mục đã chọn. Vui lòng chọn lại thư mục. Kelivo sẽ không tự thay đổi vị trí đã lưu.';

  @override
  String get backupAutoLocalDirFull =>
      'Không đủ dung lượng đĩa nên quá trình sao lưu chưa hoàn tất. Các bản sao lưu trước vẫn còn nguyên.';

  @override
  String get backupAutoLocalBookmarkLost =>
      'Kelivo không thể truy cập thư mục đã chọn. Vui lòng chọn lại. Vị trí đã lưu sẽ không tự động thay đổi.';

  @override
  String get backupAutoNextTitle => 'Bản sao lưu tự động tiếp theo';

  @override
  String get backupAutoRememberPasswordTitle =>
      'Ghi nhớ mật khẩu trên thiết bị này?';

  @override
  String get backupAutoRememberPasswordMessage =>
      'Ghi nhớ mật khẩu trên thiết bị này để có thể sao lưu tự động. Mật khẩu chỉ lưu trên thiết bị này và không bao giờ được tải lên.';

  @override
  String get backupAutoRememberPasswordConfirm => 'Ghi nhớ';

  @override
  String get backupAutoRememberPasswordDecline => 'Để sau';

  @override
  String get backupAutoRememberDeclined =>
      'Chưa bật sao lưu tự động. Bạn vẫn sẽ nhận được lời nhắc khi đến hạn.';

  @override
  String get backupAutoKeychainUnavailable =>
      'Kelivo không thể truy cập chuỗi khóa hệ thống để lấy mật khẩu sao lưu. Bạn vẫn có thể sao lưu thủ công.';

  @override
  String get backupAutoSucceeded => 'Đã hoàn tất sao lưu tự động';

  @override
  String backupAutoFailed(String error) {
    return 'Sao lưu tự động thất bại: $error';
  }

  @override
  String get backupAutoFailedPassword =>
      'Sao lưu tự động thất bại: mật khẩu không đúng.';

  @override
  String get backupReminderSidebarSubtitleAutoFailed =>
      'Bản sao lưu tự động chưa hoàn tất. Hãy kiểm tra mạng hoặc sao lưu thủ công.';

  @override
  String get backupEncryptionOnHintRemembered =>
      'Các bản sao lưu được mã hóa. Mật khẩu đã được lưu trên thiết bị này.';

  @override
  String get backupRememberPasswordOnDevice =>
      'Ghi nhớ mật khẩu trên thiết bị này';

  @override
  String get backupForgetDisablesAutomaticHint =>
      'Tắt tùy chọn này cũng sẽ tắt sao lưu tự động.';

  @override
  String get backupManualPasswordHint =>
      'Nhập mật khẩu bạn đã đặt cho các bản sao lưu được mã hóa.';

  @override
  String get backupManualPasswordNotSaved =>
      'Không thể lưu mật khẩu trên thiết bị này. Bản sao lưu này sẽ tiếp tục.';

  @override
  String get backupEncryptionAlgorithm => 'Thuật toán mã hóa';

  @override
  String get backupEncryptionAlgorithmHint =>
      'AES-256-GCM là mặc định. ChaCha20-Poly1305 có thể tăng tốc các bản sao lưu lớn. Để khôi phục chúng, hãy dùng phiên bản Kelivo hỗ trợ ChaCha20-Poly1305.';

  @override
  String get backupEncryptionChangePassword => 'Đổi mật khẩu sao lưu';

  @override
  String get backupMacKeychainNeedsUnlock =>
      'macOS không thể mở khóa chuỗi khóa đăng nhập. Mở Keychain Access, mở khóa “login”, rồi thử lại trong Kelivo.';

  @override
  String get backupMacOpenKeychainAccess => 'Mở Keychain Access';

  @override
  String get backupMacKeychainAccessDenied =>
      'macOS đã từ chối quyền truy cập mật khẩu sao lưu. Nếu có lời nhắc hệ thống, hãy cho phép Kelivo truy cập. Bạn cũng có thể kiểm tra chuỗi khóa mặc định và quyền của mục mật khẩu trong Keychain Access.';

  @override
  String get worldBookGroupActions => 'Thao tác nhóm';

  @override
  String get worldBookGroupLabel => 'Nhóm';

  @override
  String get worldBookOrder => 'Sắp xếp thứ tự chèn';

  @override
  String get worldBookGroupOrder => 'Sắp xếp lại nhóm';

  @override
  String worldBookGroupSelectedBooks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Đã chọn $count sách thế giới',
      one: 'Đã chọn 1 sách thế giới',
    );
    return '$_temp0';
  }

  @override
  String get worldBookGroupUngrouped => 'Chưa phân nhóm';

  @override
  String get worldBookGroupNew => 'Nhóm mới';

  @override
  String get worldBookGroupName => 'Tên nhóm';

  @override
  String get worldBookGroupNameInvalid => 'Nhập tên nhóm không trùng lặp.';

  @override
  String get worldBookGroupRename => 'Đổi tên nhóm';

  @override
  String get worldBookGroupDelete => 'Xóa nhóm';

  @override
  String worldBookGroupDeleteMessage(String group) {
    return 'Các sách thế giới trong “$group” sẽ được chuyển vào Chưa phân nhóm.';
  }

  @override
  String get worldBookGroupMove => 'Chuyển vào nhóm';

  @override
  String get worldBookGroupSelectBooks => 'Chọn sách thế giới';

  @override
  String get worldBookGroupSaveFailed =>
      'Không thể lưu các thay đổi. Hãy thử lại.';

  @override
  String get worldBookGroupSelectAll => 'Chọn tất cả trong nhóm';

  @override
  String get worldBookGroupClearSelection => 'Bỏ chọn trong nhóm';

  @override
  String get sidebarSettingsTitle => 'Thanh bên';

  @override
  String get sidebarCustomize => 'Tùy chỉnh thanh bên';

  @override
  String get sidebarLayoutTitle => 'Bố cục';

  @override
  String get sidebarPresetCurrent => 'Cổ điển';

  @override
  String get sidebarPresetNavigation => 'Danh sách điều hướng';

  @override
  String get sidebarPresetAssistantBottom => 'Trợ lý ở dưới cùng';

  @override
  String get sidebarPresetAllTop => 'Điều hướng trên cùng';

  @override
  String get sidebarPresetCustom => 'Bố cục tùy chỉnh';

  @override
  String get sidebarReorderTitle => 'Thứ tự thanh bên';

  @override
  String get sidebarReorderHint =>
      'Kéo tay cầm để di chuyển mục lên trên hoặc xuống dưới danh sách cuộc trò chuyện.';

  @override
  String get sidebarReorderHandle => 'Sắp xếp lại';

  @override
  String get sidebarBlockUser => 'Thanh người dùng';

  @override
  String get sidebarBlockSearch => 'Thanh tìm kiếm';

  @override
  String get sidebarBlockEntries => 'Mục truy cập';

  @override
  String get sidebarBlockAssistant => 'Trợ lý';

  @override
  String get sidebarBlockConversations => 'Danh sách cuộc trò chuyện';

  @override
  String get sidebarBlockTop => 'Trên cùng';

  @override
  String get sidebarBlockBottom => 'Dưới cùng';

  @override
  String get sidebarDisplayAs => 'Kiểu lối tắt';

  @override
  String get sidebarStyleList => 'Danh sách';

  @override
  String get sidebarStyleIcons => 'Biểu tượng';

  @override
  String get sidebarVisibilityShow => 'Hiển thị';

  @override
  String get sidebarMore => 'Thêm';

  @override
  String get sidebarVisibilityHidden => 'Ẩn';

  @override
  String get sidebarLocationEntries => 'Danh sách mục truy cập';

  @override
  String get sidebarLocationSearch => 'Bên cạnh tìm kiếm';

  @override
  String get sidebarLocationUserBar => 'Biểu tượng trên thanh người dùng';

  @override
  String get sidebarLocationMore => 'Trong mục Thêm';

  @override
  String get sidebarLocationHidden => 'Đã ẩn khỏi thanh bên';

  @override
  String get sidebarLocationRail => 'Thanh biểu tượng bên trái';

  @override
  String get sidebarMenuShow => 'Hiển thị trên thanh bên';

  @override
  String get sidebarMenuMore => 'Chuyển vào mục Thêm';

  @override
  String get sidebarMenuHide => 'Ẩn khỏi thanh bên';

  @override
  String get sidebarHideCustomize => 'Ẩn khỏi mục Thêm';

  @override
  String get sidebarShowCustomizeInMore =>
      'Hiển thị cài đặt thanh bên trong mục Thêm';

  @override
  String get sidebarShowCustomizeInMoreHint =>
      'Bạn cũng có thể truy cập qua Cài đặt › Tùy chọn › Thanh bên.';

  @override
  String get sidebarCenterSearchContent =>
      'Căn giữa biểu tượng và văn bản gợi ý';

  @override
  String get sidebarHideSingleAssistant =>
      'Ẩn bộ chuyển đổi khi chỉ có một trợ lý';

  @override
  String get sidebarRestoreDefaults => 'Khôi phục mặc định';

  @override
  String get sidebarOpenSettings => 'Mở cài đặt thanh bên…';

  @override
  String get creationTitle => 'Sáng tạo';

  @override
  String get creationTopics => 'Chủ đề';

  @override
  String get creationNewTopic => 'Chủ đề mới';

  @override
  String get creationNameAfterSending => 'Được đặt tên theo lời nhắc đầu tiên';

  @override
  String get creationPromptTitle => 'Dùng phần đầu lời nhắc làm tiêu đề';

  @override
  String get creationSearchTopics => 'Tìm chủ đề và lời nhắc';

  @override
  String get creationTopicsEmpty =>
      'Các chủ đề sẽ xuất hiện tại đây sau lời nhắc đầu tiên của bạn';

  @override
  String get creationNaming => 'Đang đặt tên chủ đề…';

  @override
  String get creationRenameTopic => 'Đổi tên chủ đề';

  @override
  String get creationDeleteTopic => 'Xóa chủ đề';

  @override
  String get creationDeleteTopicBody =>
      'Xóa chủ đề này và tất cả tác phẩm trong đó? Hình ảnh được liên kết trong cuộc trò chuyện và danh sách tham chiếu cũng sẽ không khả dụng.';

  @override
  String get creationImage => 'Hình ảnh';

  @override
  String get creationVideo => 'Video';

  @override
  String get creationImagePrompt => 'Mô tả hình ảnh cần tạo';

  @override
  String get creationVideoPrompt => 'Mô tả video cần tạo';

  @override
  String get creationNewImagePrompt => 'Mô tả hình ảnh để bắt đầu chủ đề mới';

  @override
  String get creationNewVideoPrompt => 'Mô tả video để bắt đầu chủ đề mới';

  @override
  String get creationSelectModel => 'Chọn mô hình';

  @override
  String get creationSearchModels => 'Tìm mô hình hoặc nhà cung cấp';

  @override
  String get creationNoModelTitle => 'Chưa có mô hình tạo ảnh hoặc video';

  @override
  String get creationNoModelBody =>
      'Sáng tạo sử dụng các mô hình ảnh và video được cấu hình trong Nhà cung cấp. Đăng nhập bằng gói đăng ký hoặc nhập khóa API cho fal hay nhà cung cấp khác.';

  @override
  String get creationEmptyTitle => 'Bắt đầu với một ý tưởng';

  @override
  String get creationEmptyBody =>
      'Mô tả nội dung cần tạo. Gửi lời nhắc đầu tiên sẽ bắt đầu một chủ đề cho kết quả và các lần chỉnh sửa sau.';

  @override
  String get creationAddReference => 'Thêm ảnh tham chiếu';

  @override
  String creationReferenceTooLarge(int limit) {
    return 'Mỗi ảnh tham chiếu phải có dung lượng tối đa $limit MiB.';
  }

  @override
  String get creationImageUse => 'Mục đích sử dụng ảnh';

  @override
  String creationAutoProtocol(String protocol) {
    return 'Tự động · $protocol';
  }

  @override
  String creationProtocolFirstFrameOnly(String protocol) {
    return '$protocol (chỉ khung hình đầu tiên)';
  }

  @override
  String get creationSeedanceProtocolHint =>
      'Tên gợi ý đây là mô hình Seedance';

  @override
  String get creationSwitchToArk => 'Dùng Ark / Seedance';

  @override
  String get creationArkRelayHint =>
      'Đang dùng Ark / Seedance. Cổng trung chuyển của bạn phải hỗ trợ API Ark.';

  @override
  String get creationArkEndpointNameHint =>
      'Nhập tên mô hình, chẳng hạn Seedance 2.5, để xác định điểm cuối này.';

  @override
  String creationArkEndpointRecognized(String model) {
    return 'Được nhận diện từ tên là $model';
  }

  @override
  String get creationVideoReferenceLimitHelp =>
      'Đặt thành 0 để ẩn chế độ ảnh tham chiếu cho mô hình video này.';

  @override
  String creationKeptImageCount(int count) {
    return 'Đã giữ lại $count ảnh';
  }

  @override
  String get creationApiProtocol => 'Giao thức API Sáng tạo';

  @override
  String get creationApiProtocolHelp =>
      'Tự động sử dụng API của nhà cung cấp. Với cổng trung chuyển tùy chỉnh, hãy chọn giao thức được nêu trong tài liệu của cổng đó.';

  @override
  String get creationAspectRatio => 'Tỷ lệ khung hình';

  @override
  String get creationCountLabel => 'Số lượng ảnh';

  @override
  String get creationDuration => 'Thời lượng';

  @override
  String creationDurationSeconds(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds giây',
    );
    return '$_temp0';
  }

  @override
  String get creationResolution => 'Độ phân giải';

  @override
  String get creationFirstLastFrame => 'Khung hình đầu và cuối';

  @override
  String get creationFirstFrame => 'Khung hình đầu tiên';

  @override
  String get creationLastFrame => 'Khung hình cuối cùng';

  @override
  String get creationBothFramesRequired =>
      'Hãy chọn cả khung hình đầu tiên và cuối cùng.';

  @override
  String get creationFirstFrameRequired =>
      'Hãy chọn khung hình đầu tiên. Khung hình cuối cùng là tùy chọn.';

  @override
  String get creationFirstFrameOnly =>
      'Mô hình này hỗ trợ khung hình đầu tiên.';

  @override
  String get creationImageModels => 'Mô hình tạo ảnh';

  @override
  String get creationVideoModels => 'Mô hình tạo video';

  @override
  String get creationPlayVideo => 'Phát video';

  @override
  String get creationPauseVideo => 'Tạm dừng video';

  @override
  String get creationMuteVideo => 'Tắt tiếng';

  @override
  String get creationUnmuteVideo => 'Bật tiếng';

  @override
  String get creationOpenVideo => 'Mở bằng trình phát hệ thống';

  @override
  String get creationFullScreen => 'Toàn màn hình';

  @override
  String get creationExitFullScreen => 'Thoát toàn màn hình';

  @override
  String get creationSaveVideo => 'Lưu video';

  @override
  String get creationParameters => 'Tùy chọn tạo';

  @override
  String get creationAuto => 'Tự động';

  @override
  String get creationGenerate => 'Tạo';

  @override
  String get creationWaitingImage => 'Đang tạo ảnh';

  @override
  String get creationWaitingVideo => 'Đang chuẩn bị video';

  @override
  String get creationDownloading => 'Đang tải xuống';

  @override
  String get creationFailed => 'Tạo thất bại';

  @override
  String get creationInterrupted =>
      'Quá trình tạo bị gián đoạn khi ứng dụng đóng';

  @override
  String get creationCancelled => 'Đã hủy';

  @override
  String get creationPartial => 'Không thể lưu một số kết quả';

  @override
  String get creationRetry => 'Thử lại';

  @override
  String get creationCopyPrompt => 'Sao chép lời nhắc';

  @override
  String get creationReuseSettings => 'Dùng lại đầu vào';

  @override
  String get creationReuseDraftReplaced =>
      'Đã thay thế dữ liệu đầu vào của bản nháp';

  @override
  String get creationReuseUndo => 'Hoàn tác';

  @override
  String get creationReuseUndoUnavailable =>
      'Bản nháp đã thay đổi. Không thể hoàn tác nữa.';

  @override
  String creationReuseSkippedReferences(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Không thể thêm $count ảnh tham chiếu vào bản nháp.',
    );
    return '$_temp0';
  }

  @override
  String get creationSaveImage => 'Lưu ảnh';

  @override
  String get creationCopyImage => 'Sao chép ảnh';

  @override
  String get creationShare => 'Chia sẻ';

  @override
  String get creationReferenceImagesLabel => 'Ảnh tham chiếu';

  @override
  String get creationReferenceDeleted => 'Ảnh tham chiếu này đã bị xóa';

  @override
  String get creationOriginalDeleted => 'Hình ảnh đã bị xóa khỏi Sáng tạo';

  @override
  String get creationMaskLabel => 'Mặt nạ';

  @override
  String get creationDeleteItem => 'Xóa tác phẩm';

  @override
  String get creationDeleteItemBody =>
      'Xóa tác phẩm này? Hình ảnh được liên kết trong cuộc trò chuyện và danh sách tham chiếu cũng sẽ không khả dụng.';

  @override
  String get creationActionFailed => 'Không thể hoàn thành thao tác';

  @override
  String get creationOptionSaved => 'Đã lưu';

  @override
  String get creationOptionCopied => 'Đã sao chép';

  @override
  String get backupScopeCreations => 'Tác phẩm';

  @override
  String creationQueuePosition(int count) {
    return 'Trong hàng đợi · $count tác vụ phía trước';
  }

  @override
  String creationImagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ảnh',
    );
    return '$_temp0';
  }

  @override
  String creationGenerationCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lần tạo',
    );
    return '$_temp0';
  }

  @override
  String creationWorksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tác phẩm',
    );
    return '$_temp0';
  }

  @override
  String creationTopicCount(int count) {
    return '$count chủ đề';
  }

  @override
  String get creationMoreOptions => 'Tùy chọn khác';

  @override
  String get creationImageSize => 'Kích thước ảnh';

  @override
  String get creationCustomImageSize => 'Kích thước tùy chỉnh';

  @override
  String get creationCustomImageSizeHint =>
      'Chiều rộng × chiều cao, ví dụ: 1536×864';

  @override
  String get creationInvalidImageSize =>
      'Sử dụng bội số của 16, tối đa 3840 px mỗi cạnh và tổng cộng 8,294,400 pixel. Tỷ lệ phải nằm trong khoảng 1:3 đến 3:1. Ảnh tĩnh cần ít nhất 655,360 pixel.';

  @override
  String get creationInvalidImageDimensions =>
      'Nhập hai số nguyên dương cho chiều rộng và chiều cao, ví dụ: 1536×864.';

  @override
  String get creationExtraHighQuality => 'Rất cao';

  @override
  String get creationMaxQuality => 'Tối đa';

  @override
  String get creationOutputCompression => 'Nén đầu ra';

  @override
  String get creationGifFrameCount => 'Số khung hình GIF';

  @override
  String get creationGifFrameDuration => 'Thời lượng khung hình (ms)';

  @override
  String get creationImageModeration => 'Mức độ kiểm duyệt';

  @override
  String get creationGoogleSearch => 'Google Search';

  @override
  String get creationImageResponse => 'Nội dung phản hồi';

  @override
  String get creationImagesOnly => 'Chỉ ảnh';

  @override
  String get creationImagesAndText => 'Ảnh và văn bản';

  @override
  String get creationQuality => 'Chất lượng';

  @override
  String get creationStandardQuality => 'Tiêu chuẩn';

  @override
  String get creationHdQuality => 'HD';

  @override
  String get creationLowQuality => 'Thấp';

  @override
  String get creationMediumQuality => 'Trung bình';

  @override
  String get creationHighQuality => 'Cao';

  @override
  String get creationNegativePrompt => 'Lời nhắc phủ định';

  @override
  String get creationSeed => 'Seed';

  @override
  String get creationTransparentBackground => 'Nền trong suốt';

  @override
  String get creationOutputFormat => 'Định dạng đầu ra';

  @override
  String get creationExtraJson => 'Tham số bổ sung (JSON)';

  @override
  String get creationExtraJsonHint =>
      'Các giá trị này được gửi cùng mỗi yêu cầu. Bạn có thể ghi đè chúng trong Tùy chọn khác.';

  @override
  String get creationModelKnown =>
      'Giá trị mặc định lấy từ dữ liệu mô hình tích hợp của Kelivo. Các thay đổi chỉ áp dụng cho mô hình này.';

  @override
  String get creationModelUnknown =>
      'Kelivo đã điền các tham số phổ biến. Bạn có thể điều chỉnh theo tài liệu của nhà cung cấp.';

  @override
  String get creationMaxPerRequest => 'Tối đa mỗi yêu cầu';

  @override
  String get creationMaxPerRequestHelp =>
      'Các lô lớn hơn sẽ được chia thành nhiều yêu cầu và giữ trong cùng một nhóm.';

  @override
  String get creationSplitLayers => 'Tách thành các lớp';

  @override
  String get creationLayerCount => 'Số lớp mục tiêu';

  @override
  String get creationLayerHelp =>
      'Thêm một ảnh tham chiếu. Mô hình sẽ trả về nền và các lớp PNG trong suốt trong một yêu cầu. Số lớp thực tế có thể khác và mỗi lớp có thể được tính phí riêng.';

  @override
  String get creationLayerPrompt => 'Tùy chọn: mô tả các thành phần cần tách';

  @override
  String get creationGeminiCountHelp =>
      'Gemini có thể trả về nhiều ảnh cùng lúc. Kelivo giữ lại tất cả và ngừng gửi yêu cầu khi đạt tổng số đã chọn.';

  @override
  String get creationReferenceLimit => 'Ảnh tham chiếu';

  @override
  String get creationReferenceLimitHelp =>
      'Đặt thành 0 để ẩn ảnh tham chiếu và tính năng chỉnh sửa cho mô hình này.';

  @override
  String get creationRatioHelp =>
      'Chọn các tỷ lệ khả dụng trong Sáng tạo. Tùy chọn Tự động cho phép mô hình quyết định.';

  @override
  String get creationMediaOther => 'Tùy chọn khác';

  @override
  String get creationEnableOptionHelp =>
      'Hiển thị điều khiển này trong Tùy chọn khác.';

  @override
  String get creationImageTypeHelp =>
      'Mô hình tạo ảnh xuất hiện trong Sáng tạo và công cụ Tạo ảnh.';

  @override
  String get creationVideoTypeHelp =>
      'Mô hình tạo video xuất hiện trong Sáng tạo.';

  @override
  String get creationFalKeyHint => 'Tạo khóa tại fal.ai › Dashboard › API Keys';

  @override
  String get creationFalCatalogHint =>
      'Dùng Lấy để duyệt danh mục trực tuyến của fal, hoặc dùng + để thêm mô hình bằng ID điểm cuối.';

  @override
  String falUnsupportedInput(String field) {
    return 'Mô hình này yêu cầu $field, nhưng Sáng tạo không thể cung cấp trường này.';
  }

  @override
  String get falUnsupportedOutput =>
      'Mô hình này không trả về hình ảnh hoặc video mà Sáng tạo có thể lưu.';

  @override
  String get falAdditionalSettings => 'Cài đặt bổ sung';

  @override
  String get falRefreshAdditionalSettings => 'Làm mới cài đặt mô hình';

  @override
  String get falNoPublishedSettings =>
      'fal chưa công bố cài đặt cho điểm cuối này.';

  @override
  String get falNoAdditionalSettings => 'Mô hình này không có cài đặt bổ sung.';

  @override
  String get falCopyDraftId => 'Sao chép ID bản nháp';

  @override
  String get falOptionalPrompt => 'Lời nhắc (tùy chọn)';

  @override
  String get falWatermark => 'Hình mờ';

  @override
  String get falSyncMode => 'Chế độ đồng bộ';

  @override
  String get falSafetyChecker => 'Bật trình kiểm tra an toàn';

  @override
  String get falCheckingModel => 'Đang kiểm tra mô hình…';

  @override
  String get falInvalidEndpointId =>
      'Nhập ID điểm cuối fal, chẳng hạn fal-ai/flux/dev.';

  @override
  String get creationOptionalTitle => 'Đặt tên cho tác phẩm (tùy chọn)';

  @override
  String get falCatalogMore => 'Tải thêm mô hình';

  @override
  String get falCatalogNoMatch => 'Không có mô hình tạo ảnh hoặc video phù hợp';

  @override
  String falCatalogLoadFailed(String error) {
    return 'Không thể tải dữ liệu mô hình fal ($error)';
  }

  @override
  String get creationFalModelId => 'ID mô hình';

  @override
  String get creationSelectPlatformImage => 'Chọn ảnh';

  @override
  String get creationPlatformOptions => 'Tùy chọn dành riêng cho mô hình';

  @override
  String get creationParameterRequired => 'Bắt buộc';

  @override
  String get creationBackground => 'Nền';

  @override
  String get creationOpaqueBackground => 'Không trong suốt';

  @override
  String get creationTransparentOption => 'Trong suốt';

  @override
  String get creationChatModelBadge => 'Mô hình trò chuyện';

  @override
  String get creationCommonOptions => 'Tùy chọn chung';

  @override
  String get creationNoCommonOptions => 'Mô hình này không có tùy chọn chung.';

  @override
  String get creationGallery => 'Tất cả tác phẩm';

  @override
  String get creationFilterAll => 'Tất cả';

  @override
  String get creationFilterImages => 'Hình ảnh';

  @override
  String get creationFilterVideos => 'Video';

  @override
  String get creationFilterFavorites => 'Yêu thích';

  @override
  String get creationSearchGallery => 'Tìm lời nhắc hoặc chủ đề';

  @override
  String get creationGalleryEmpty => 'Chưa có tác phẩm nào';

  @override
  String get creationFavoritesEmpty => 'Chưa có mục yêu thích nào';

  @override
  String get creationGalleryNoResults => 'Không có tác phẩm phù hợp';

  @override
  String get creationShowInTopic => 'Hiển thị trong chủ đề';

  @override
  String get creationFavorite => 'Yêu thích';

  @override
  String get creationUnfavorite => 'Bỏ yêu thích';

  @override
  String get creationFavorited => 'Đã thêm vào yêu thích';

  @override
  String get creationUnfavorited => 'Đã xóa khỏi yêu thích';

  @override
  String get creationTopicDisplay => 'Cách hiển thị chủ đề';

  @override
  String get creationCoversAndTitles => 'Ảnh bìa và tiêu đề';

  @override
  String get creationCoversOnly => 'Chỉ ảnh bìa';

  @override
  String get creationTopicList => 'Danh sách';

  @override
  String get creationAutoTitle => 'Tự động đặt tên chủ đề';

  @override
  String get creationAutoTitleHelp =>
      'Dùng mô hình tóm tắt tiêu đề để đặt tên chủ đề từ lời nhắc đầu tiên.';

  @override
  String get creationAutoTitleOffHelp =>
      'Dùng phần đầu của lời nhắc đầu tiên làm tiêu đề.';

  @override
  String get creationCustomCount => 'Tùy chỉnh';

  @override
  String get creationCustomCountMaximum => 'Tối đa 16';

  @override
  String creationRequestSplit(String model, int limit, int requests) {
    return '$model tạo tối đa $limit ảnh mỗi yêu cầu. $requests yêu cầu sẽ được nhóm lại với nhau.';
  }

  @override
  String get creationNoModelPlaceholder =>
      'Trước tiên, hãy thêm mô hình tạo ảnh hoặc video';

  @override
  String get creationConnectChatGPT => 'Đăng nhập ChatGPT';

  @override
  String get creationConnectGrok => 'Đăng nhập Grok';

  @override
  String get creationConfigureFal => 'Thiết lập fal';

  @override
  String get creationOtherProviders => 'Nhà cung cấp khác';

  @override
  String get creationChooseReferenceFile => 'Chọn tệp…';

  @override
  String get creationChooseFromLibrary => 'Chọn từ Ảnh';

  @override
  String get creationTakeReferencePhoto => 'Chụp ảnh';

  @override
  String get creationPasteReference => 'Dán ảnh';

  @override
  String get creationRecentImages => 'Ảnh gần đây';

  @override
  String get creationReferenceDrop => 'Thả để thêm ảnh tham chiếu';

  @override
  String get creationLastFrameDrop => 'Thả để đặt khung hình cuối cùng';

  @override
  String get creationFirstFrameDrop => 'Thả để đặt khung hình đầu tiên';

  @override
  String get creationReferenceDropHint =>
      'Bạn cũng có thể thả ảnh vào Sáng tạo.';

  @override
  String get creationNoClipboardImage => 'Không có ảnh trong khay nhớ tạm';

  @override
  String get creationReferenceAdded => 'Đã thêm vào danh sách tham chiếu';

  @override
  String get creationReferenceAlreadyAdded =>
      'Đã có trong ảnh tham chiếu của bạn';

  @override
  String creationReferenceLimitReached(int count) {
    return 'Mô hình này chấp nhận tối đa $count ảnh tham chiếu.';
  }

  @override
  String creationReferenceUnsupported(String model) {
    return '$model không hỗ trợ ảnh tham chiếu';
  }

  @override
  String get creationReferenceIgnored =>
      'Ảnh tham chiếu vẫn nằm trong bản nháp. Bạn có thể dùng chúng với mô hình hỗ trợ ảnh tham chiếu.';

  @override
  String get creationRecentChat => 'Cuộc trò chuyện';

  @override
  String get creationRecentCreation => 'Sáng tạo';

  @override
  String creationReferenceSlotsAvailable(int count) {
    return 'Chọn thêm tối đa $count ảnh';
  }

  @override
  String get creationTapToSelect => 'Chạm vào ảnh để chọn';

  @override
  String creationSelectedImages(int count) {
    return 'Đã chọn $count ảnh';
  }

  @override
  String creationAddSelected(int count) {
    return 'Thêm ($count)';
  }

  @override
  String get creationRecentEmpty => 'Không có ảnh gần đây';

  @override
  String get creationEditImage => 'Chỉnh sửa ảnh';

  @override
  String get creationUseReference => 'Dùng làm ảnh tham chiếu';

  @override
  String get creationEditReference => 'Đang chỉnh sửa bằng ảnh này';

  @override
  String get creationEditPrompt => 'Bạn muốn thay đổi điều gì?';

  @override
  String get creationEditPromptExample =>
      'Ví dụ: dùng phông nền bãi biển và giữ nguyên người cùng ánh sáng';

  @override
  String get creationEditOriginalRatio => 'Tỷ lệ gốc';

  @override
  String get creationEditNewGroup => 'Tạo nhóm mới';

  @override
  String get creationEditHelp =>
      'Nội dung chỉnh sửa sẽ xuất hiện dưới dạng một nhóm mới trong chủ đề này.';

  @override
  String get creationEditStarted =>
      'Đã bắt đầu chỉnh sửa. Kết quả sẽ xuất hiện ở cuối chủ đề này.';

  @override
  String get creationEditedResult => 'Kết quả đã chỉnh sửa';

  @override
  String get creationEditedFrom => 'Được chỉnh sửa từ';

  @override
  String get creationRepeat => 'Tạo lần nữa';

  @override
  String get creationDeleteBatch => 'Xóa nhóm';

  @override
  String creationDeleteBatchBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Xóa nhóm này và $count tệp của nhóm khỏi thiết bị?',
      zero: 'Xóa bản ghi tạo này khỏi thiết bị?',
    );
    return '$_temp0 Hình ảnh được liên kết trong cuộc trò chuyện và danh sách tham chiếu cũng sẽ không khả dụng.';
  }

  @override
  String get creationRequestDetails => 'Chi tiết yêu cầu';

  @override
  String get creationNoRequestDetails => 'Không có chi tiết yêu cầu.';

  @override
  String creationReferenceSummary(int count, int limit) {
    return 'Ảnh tham chiếu $count / $limit';
  }

  @override
  String get creationPrevious => 'Tác phẩm trước';

  @override
  String get creationNext => 'Tác phẩm tiếp theo';

  @override
  String get creationWaitingSketch => 'Đang phác thảo bố cục';

  @override
  String get creationWaitingDetails => 'Đang tinh chỉnh chi tiết';

  @override
  String get creationWaitingFinish => 'Đang hoàn thiện hình ảnh';

  @override
  String get creationWaitingVideoMotion => 'Đang lên kế hoạch chuyển động';

  @override
  String get creationWaitingVideoFrames => 'Đang tạo khung hình';

  @override
  String get creationWaitingVideoFinish => 'Đang hoàn thiện video';

  @override
  String get creationWaitingLong => 'Cần thêm một chút thời gian';

  @override
  String get creationSuggestionPoster => 'Thiết kế áp phích hòa nhạc tối giản';

  @override
  String get creationSuggestionLandscape =>
      'Vẽ một ngôi làng trên núi lúc bình minh';

  @override
  String get creationSuggestionProduct =>
      'Chụp một chiếc cốc gốm dưới ánh sáng ban ngày dịu nhẹ';

  @override
  String get creationSuggestionIllustration =>
      'Minh họa một con cáo dưới bầu trời đầy sao';

  @override
  String get creationSuggestionRoom =>
      'Phác thảo một góc đọc sách với gỗ ấm màu';

  @override
  String get creationSuggestionSticker =>
      'Tạo một bộ nhãn dán cây xanh ngộ nghĩnh';

  @override
  String get creationSuggestionMotion =>
      'Từ từ tiến sâu vào khu vườn trong mưa';

  @override
  String get creationSuggestionOcean => 'Sóng vỗ vào bãi biển lúc hoàng hôn';

  @override
  String get creationWaitingDraft => 'Đang tạo bản nháp đầu tiên';

  @override
  String get creationWaitingScene => 'Đang dựng bối cảnh';

  @override
  String get creationWaitingVideoRendering => 'Đang kết xuất chuyển động';

  @override
  String get creationWaitingVideoComposite => 'Đang tổng hợp video';

  @override
  String get creationWaitingNearlyDone => 'Sắp hoàn tất';

  @override
  String creationUseGroupReferences(int count) {
    return 'Dùng cả $count ảnh làm tham chiếu';
  }

  @override
  String get creationDownloadFailed => 'Tải xuống thất bại';

  @override
  String get creationAutomaticRetry => 'Tự động thử lại';

  @override
  String get creationNoAutomaticRetry => 'Thử lại thủ công';

  @override
  String get creationRetryHistory => 'Lịch sử thử lại';

  @override
  String get creationLoggedRequest => 'Siêu dữ liệu yêu cầu';

  @override
  String get creationLoggedResponse => 'Siêu dữ liệu phản hồi';

  @override
  String get creationDefaultImage => 'Mô hình tạo hình ảnh';

  @override
  String get creationDefaultImageHelp =>
      'Dùng cho hình ảnh trong Sáng tạo và công cụ tạo hình ảnh trong trò chuyện.';

  @override
  String get creationDefaultVideo => 'Mô hình tạo video';

  @override
  String get creationDefaultVideoHelp => 'Dùng ở chế độ video trong Sáng tạo.';

  @override
  String get creationDefaultEnhance => 'Mô hình cải thiện lời nhắc';

  @override
  String get creationDefaultEnhanceHelp =>
      'Cải thiện lời nhắc trong Sáng tạo. Hình ảnh tham chiếu sẽ được đính kèm nếu mô hình này hỗ trợ đầu vào hình ảnh.';

  @override
  String creationEnhanceTemplateVariable(String variable) {
    return 'Dùng $variable cho lời nhắc sáng tạo hiện tại.';
  }

  @override
  String get creationLocalToolTitle => 'Tạo hình ảnh';

  @override
  String get creationToolDefaultsHelp =>
      'Các giá trị mặc định này áp dụng cho trợ lý và mô hình tạo hình ảnh này. Hãy yêu cầu thiết lập khác trong trò chuyện để ghi đè cho một yêu cầu.';

  @override
  String get creationLocalToolHelp =>
      'Cho phép trợ lý này vẽ hoặc chỉnh sửa hình ảnh trong trò chuyện bằng mô hình tạo hình ảnh mặc định.';

  @override
  String creationStorageFileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tệp',
    );
    return '$_temp0';
  }

  @override
  String get creationSelectDefaultImage => 'Chọn mô hình tạo hình ảnh mặc định';

  @override
  String get creationConfigureImageProvider =>
      'Trước tiên, hãy thêm hoặc bật một mô hình tạo hình ảnh trong Nhà cung cấp.';

  @override
  String get displayChatImagesAtToolCall =>
      'Hiển thị hình ảnh đã tạo tại vị trí gọi công cụ';

  @override
  String get displayChatImageInfo => 'Hiển thị chi tiết hình ảnh đã tạo';

  @override
  String get displayChatImageLink => 'Hiển thị liên kết đến Sáng tạo';

  @override
  String get creationLocalToolNeedsModel =>
      'Trước tiên, hãy chọn mô hình tạo hình ảnh trong Mô hình mặc định.';

  @override
  String creationChatSource(String title) {
    return 'Trò chuyện · $title';
  }

  @override
  String get creationSendToChat => 'Gửi vào trò chuyện';

  @override
  String get creationShowInConversation => 'Hiển thị trong cuộc trò chuyện';

  @override
  String get creationShowInCreation => 'Hiển thị trong Sáng tạo';

  @override
  String get creationChatCancelled => 'Đã hủy tạo hình ảnh';

  @override
  String get creationChatRegenerate => 'Tạo lại';

  @override
  String get creationChatImageUnavailable => 'Hình ảnh không khả dụng';

  @override
  String creationChatResultCaption(int count, String model, String ratio) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Đã tạo $count hình ảnh',
    );
    return '$_temp0 · $model · $ratio';
  }

  @override
  String get creationEnhance => 'Cải thiện lời nhắc';

  @override
  String get creationEnhanceLoading => 'Đang viết lại lời nhắc…';

  @override
  String get creationEnhanceResult => 'Lời nhắc đã viết lại';

  @override
  String get creationEnhanceOriginal => 'Bản gốc';

  @override
  String get creationEnhanceAgain => 'Thử phương án khác';

  @override
  String get creationEnhanceApply => 'Thay thế';

  @override
  String get creationEnhanceNeedsModel =>
      'Chọn mô hình cải thiện lời nhắc trong Mô hình mặc định.';

  @override
  String get creationStorageHint =>
      'Hình ảnh, video, hình thu nhỏ và hình ảnh tham chiếu do Sáng tạo lưu trữ.';

  @override
  String get creationStorageDate => 'Dọn nội dung đã tạo đến hết ngày này';

  @override
  String creationStorageConfirm(String date) {
    return 'Xóa các lượt tạo đã hoàn tất đến hết $date, bao gồm hình ảnh, video và bản sao tham chiếu của chúng? Hình ảnh từ các lượt tạo này cũng sẽ không khả dụng trong trò chuyện.';
  }

  @override
  String creationStorageRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Đã dọn $count lượt tạo',
      zero: 'Không có lượt tạo nào cần dọn',
    );
    return '$_temp0';
  }

  @override
  String get creationStorageClean => 'Dọn theo ngày';

  @override
  String get creationDisplayAndGames => 'Hiển thị và trò chơi chờ';

  @override
  String get creationWaitGame => 'Trò chơi chờ';

  @override
  String get creationGameRandom => 'Ngẫu nhiên';

  @override
  String get creationGameOff => 'Tắt';

  @override
  String get creationGameSnake => 'Rắn săn mồi';

  @override
  String get creationGameBrick => 'Đập gạch';

  @override
  String get creationGameSnakeControls =>
      'Rắn săn mồi. Dùng các phím mũi tên, W A S D hoặc vuốt để điều hướng. Nhấn Space để tạm dừng hoặc tiếp tục và Escape để thoát.';

  @override
  String get creationGameBrickControls =>
      'Đập gạch. Kéo thanh đỡ hoặc giữ Left, Right, A hoặc D để di chuyển. Nhấn Space để tạm dừng hoặc tiếp tục và Escape để thoát.';

  @override
  String creationGameDuringImage(String game) {
    return 'Chơi $game trong khi tạo hình ảnh';
  }

  @override
  String creationGameDuringVideo(String game) {
    return 'Chơi $game trong khi tạo video';
  }

  @override
  String creationGameScore(int score) {
    return 'Điểm $score';
  }

  @override
  String creationGamePaused(int score) {
    return 'Đã tạm dừng · $score';
  }

  @override
  String creationGameEnded(int score) {
    return 'Kết thúc trò chơi · $score';
  }

  @override
  String creationGameCompleted(int score) {
    return 'Nội dung đã tạo xong · $score';
  }

  @override
  String get creationNoSelectableModels => 'Không có mô hình khả dụng';

  @override
  String get creationNoMatchingTopics => 'Không có chủ đề phù hợp';

  @override
  String creationAllTopicCount(int count) {
    return 'Tất cả chủ đề $count';
  }

  @override
  String get creationNoImageModels => 'Chưa có mô hình tạo hình ảnh';

  @override
  String get creationNoVideoModels => 'Chưa có mô hình tạo video';

  @override
  String get creationFrameSources =>
      'Thêm từ hình ảnh gần đây, tệp hoặc bộ nhớ tạm';

  @override
  String creationFrameModelFirstOnly(String model) {
    return '$model chỉ hỗ trợ khung hình đầu tiên';
  }

  @override
  String get creationSubscriptionLogin => 'Thuê bao';

  @override
  String creationModelReferenceLimit(int count) {
    return 'Tối đa $count ảnh tham chiếu';
  }

  @override
  String get creationTextOnlyImage => 'Văn bản thành hình ảnh';

  @override
  String get creationTextOnlyVideo => 'Văn bản thành video';

  @override
  String get creationCustomCountLabel => 'Số lượng tùy chỉnh';

  @override
  String get creationPaymentHint =>
      'Kiểm tra số dư của nhà cung cấp và giới hạn chi tiêu cho khóa API này.';

  @override
  String creationFailureCategory(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'network': 'Kết nối mạng',
      'rateLimited': 'Giới hạn yêu cầu',
      'server': 'Lỗi nhà cung cấp',
      'rejected': 'Yêu cầu bị từ chối',
      'login': 'Cần đăng nhập',
      'unavailable': 'Mô hình hoặc điểm cuối không khả dụng',
      'parameters': 'Tham số không hợp lệ',
      'referenceTooLarge': 'Ảnh tham chiếu quá lớn',
      'download': 'Tải xuống thất bại',
      'paymentRequired': 'Cần thanh toán',
      'invalidResponse': 'Phản hồi không hợp lệ',
      'other': 'Lỗi tạo nội dung',
    });
    return '$_temp0';
  }

  @override
  String get creationInterruptedHelp =>
      'Ứng dụng đã đóng trước khi yêu cầu này hoàn tất. Lời nhắc và thiết lập của bạn đã được lưu.';

  @override
  String get creationCancelledHelp =>
      'Lời nhắc và thiết lập của bạn đã được lưu. Bạn có thể tạo lại bất cứ lúc nào.';

  @override
  String get creationChatImageReady => 'Đã tạo hình ảnh';

  @override
  String get conversationSearchHint => 'Tìm kiếm chủ đề và tin nhắn';

  @override
  String get conversationSearchCancel => 'Hủy';

  @override
  String get conversationSearchScopeAll => 'Tất cả trợ lý';

  @override
  String get conversationSearchRecentQueries => 'Tìm kiếm gần đây';

  @override
  String get conversationSearchClearRecent => 'Xóa';

  @override
  String get conversationSearchRecentTopics => 'Chủ đề gần đây';

  @override
  String get conversationSearchTopicsSection => 'Chủ đề';

  @override
  String get conversationSearchMessagesSection => 'Tin nhắn';

  @override
  String conversationSearchShowAllTopics(int count) {
    return 'Hiển thị tất cả $count chủ đề';
  }

  @override
  String conversationSearchMoreMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Còn $count kết quả khớp nữa',
      one: 'Còn 1 kết quả khớp nữa',
    );
    return '$_temp0';
  }

  @override
  String get conversationSearchCollapse => 'Thu gọn';

  @override
  String conversationSearchHiddenMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Còn $count kết quả khớp không được hiển thị',
      one: 'Còn 1 kết quả khớp không được hiển thị',
    );
    return '$_temp0';
  }

  @override
  String get conversationSearchRoleUser => 'Bạn: ';

  @override
  String get conversationSearchRoleAssistant => 'Trợ lý: ';

  @override
  String get conversationSearchIndexingTitle =>
      'Đang lập chỉ mục lịch sử tin nhắn';

  @override
  String get conversationSearchIndexingBody =>
      'Việc này chỉ diễn ra một lần. Bạn có thể tiếp tục nhập hoặc rồi khỏi trang; những tin nhắn đã lập chỉ mục sẽ xuất hiện bên dưới.';

  @override
  String conversationSearchNoResultsTitle(String query) {
    return 'Không có kết quả cho “$query”';
  }

  @override
  String conversationSearchNoResultsInAssistant(String assistant) {
    return 'Không có tiêu đề chủ đề hay tin nhắn nào của $assistant chứa truy vấn này.';
  }

  @override
  String get conversationSearchNoResultsAnywhere =>
      'Không có tiêu đề chủ đề hay tin nhắn nào chứa truy vấn này.';

  @override
  String get conversationSearchSearchAll => 'Tìm kiếm trong tất cả trợ lý';

  @override
  String conversationSearchTruncated(int count) {
    return 'Đang hiển thị $count tin nhắn khớp gần đây nhất. Thêm từ khóa để thu hẹp tìm kiếm.';
  }

  @override
  String conversationSearchSummary(int topics, String messages) {
    String _temp0 = intl.Intl.pluralLogic(
      topics,
      locale: localeName,
      other: '$topics chủ đề',
      one: '1 chủ đề',
    );
    return '$_temp0 · $messages tin nhắn';
  }

  @override
  String get conversationSearchKeySelect => 'Chọn';

  @override
  String get conversationSearchKeyOpen => 'Mở';

  @override
  String get conversationSearchKeyScope => 'Chuyển phạm vi';

  @override
  String get conversationSearchKeyClose => 'Đóng';

  @override
  String get appUpdateSection => 'Cập nhật phần mềm';

  @override
  String appUpdateAboutVersion(String version, String build, String system) {
    return 'Phiên bản $version ($build) · $system';
  }

  @override
  String get appUpdateOther => 'Khác';

  @override
  String get appUpdateCheck => 'Kiểm tra cập nhật';

  @override
  String get appUpdateChecking => 'Đang kiểm tra…';

  @override
  String appUpdateLastCheck(String time) {
    return 'Kiểm tra lần cuối $time';
  }

  @override
  String get appUpdateLatest => 'Đã là bản mới nhất';

  @override
  String get appUpdateCheckFailed => 'Không thể kết nối với máy chủ cập nhật';

  @override
  String appUpdateAvailable(String version) {
    return 'Đã có $version';
  }

  @override
  String get appUpdateAuto => 'Tự động kiểm tra cập nhật';

  @override
  String get appUpdateAutoHint =>
      'Kiểm tra một lần khi khởi động và hiển thị phiên bản mới trên thanh bên';

  @override
  String appUpdateNew(String version) {
    return 'Phiên bản mới $version';
  }

  @override
  String appUpdateCurrent(String version) {
    return 'Hiện tại $version';
  }

  @override
  String get appUpdateView => 'Xem';

  @override
  String get appUpdateUpdate => 'Cập nhật';

  @override
  String get appUpdateStoreHint => 'Cập nhật trong App Store';

  @override
  String get appUpdateReleaseHint => 'Cập nhật từ trang web Kelivo';

  @override
  String appUpdateDownloading(String version) {
    return 'Đang tải xuống $version';
  }

  @override
  String get appUpdateProgress => 'Đang tải xuống';

  @override
  String appUpdateRemaining(int seconds) {
    return 'Còn khoảng $seconds giây';
  }

  @override
  String get appUpdateReady => 'Bản cập nhật đã sẵn sàng';

  @override
  String appUpdateRestartHint(String version) {
    return 'Khởi động lại để cập nhật lên $version';
  }

  @override
  String appUpdateInstallHint(String version) {
    return 'Cài đặt để cập nhật lên $version';
  }

  @override
  String get appUpdateRestart => 'Khởi động lại';

  @override
  String get appUpdateInstall => 'Cài đặt';

  @override
  String appUpdateManualTitle(String version) {
    return 'Đã tải xuống $version';
  }

  @override
  String get appUpdateManualHint => 'Cần cài đặt thủ công';

  @override
  String get appUpdateInterrupted => 'Tải xuống bị gián đoạn';

  @override
  String appUpdatePartial(String size) {
    return 'Đã tải xuống $size · Có thể tiếp tục';
  }

  @override
  String get appUpdateResume => 'Tiếp tục';

  @override
  String get appUpdateCancelDownload => 'Hủy tải xuống';

  @override
  String get appUpdateSkip => 'Bỏ qua phiên bản này';

  @override
  String get appUpdateLater => 'Để sau';

  @override
  String get appUpdateDownload => 'Tải xuống bản cập nhật';

  @override
  String get appUpdateDownloadInstall => 'Tải xuống và cài đặt';

  @override
  String get appUpdateStore => 'Cập nhật trong App Store';

  @override
  String get appUpdateBackground => 'Tiếp tục trong nền';

  @override
  String get appUpdateDownloaded => 'Đã tải xuống';

  @override
  String get appUpdateRestartInstall => 'Khởi động lại và cập nhật';

  @override
  String appUpdateInterruptedHint(String size) {
    return 'Đã dừng tải xuống. $size đã tải xuống sẽ được giữ lại để bạn tiếp tục.';
  }

  @override
  String get appUpdateResumeDownload => 'Tiếp tục tải xuống';

  @override
  String get appUpdateReleaseLink => 'Tải xuống từ trang web Kelivo';

  @override
  String get appUpdateManual => 'Không thể cài đặt tự động';

  @override
  String get appUpdateManualMac =>
      'Mở ảnh đĩa đã tải xuống và kéo Kelivo vào thư mục Applications.';

  @override
  String get appUpdateManualDesktop =>
      'Mở gói đã tải xuống để hoàn tất cài đặt bản cập nhật này.';

  @override
  String get appUpdateOpenPackage => 'Mở gói cài đặt';

  @override
  String appUpdateInstalling(String version) {
    return 'Đang cài đặt $version';
  }

  @override
  String get appUpdateReopen => 'Kelivo sẽ tự động mở lại';

  @override
  String get appUpdateAndroidHint =>
      'Nếu được hỏi, hãy chọn Trình cài đặt gói. Kelivo sẽ đóng trong khi cài đặt. Sau khi cài đặt xong, nhấn Mở để quay lại cuộc trò chuyện.';

  @override
  String get appUpdatePermission => 'Cho phép Kelivo cài đặt bản cập nhật';

  @override
  String get appUpdatePermissionHint =>
      'Android yêu cầu quyền “Cài đặt ứng dụng không xác định” để Kelivo có thể tự cài đặt bản cập nhật.';

  @override
  String get appUpdatePermissionOpen => 'Mở cài đặt';

  @override
  String get appUpdatePermissionLater => 'Không phải bây giờ';

  @override
  String appUpdateBusy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count câu trả lời đang được tạo',
      one: 'Một câu trả lời đang được tạo',
    );
    return '$_temp0';
  }

  @override
  String get appUpdateBusyHint =>
      'Khởi động lại ngay sẽ làm gián đoạn các câu trả lời. Kelivo có thể đợi chúng hoàn tất, rồi khởi động lại và cập nhật.';

  @override
  String get appUpdateRestartNow => 'Vẫn khởi động lại';

  @override
  String get appUpdateWait => 'Khởi động lại sau khi các câu trả lời hoàn tất';

  @override
  String get appUpdateWaiting => 'Đang đợi các câu trả lời hoàn tất';

  @override
  String appUpdateInstalled(String version) {
    return 'Đã cập nhật lên $version';
  }

  @override
  String get appUpdateWhatsNew => 'Xem những thay đổi';

  @override
  String get appUpdateNotesAction => 'Có gì mới';

  @override
  String appUpdateNotes(String version) {
    return 'Có gì mới trong Kelivo $version';
  }

  @override
  String get appUpdateAllNotes => 'Xem bản phát hành đầy đủ trên GitHub';

  @override
  String get appUpdateDone => 'Đã hiểu';

  @override
  String appUpdateDate(String date) {
    return 'Phát hành vào $date';
  }

  @override
  String get appUpdateOpenFailed =>
      'Không thể mở trình cài đặt hoặc liên kết. Vui lòng thử lại.';

  @override
  String get appUpdateInvalidPackage => 'Gói cập nhật không hợp lệ';

  @override
  String get appUpdateInvalidHint =>
      'Gói này không thể dùng cho bản cập nhật. Hãy tải xuống bản sao mới để thử lại.';

  @override
  String get appUpdateDownloadAgain => 'Tải xuống lại';

  @override
  String get appUpdateManualLinux =>
      'Mở thư mục, chuyển AppImage mới đến vị trí có quyền ghi nơi bạn giữ Kelivo, rồi khởi chạy từ đó.';

  @override
  String get appUpdateOpenFolder => 'Mở thư mục';

  @override
  String get appUpdateCannotRead => 'Không thể mở ảnh đĩa';

  @override
  String get appUpdateCannotReadHint =>
      'Bản tải xuống vẫn còn. Hãy thử cài đặt lại hoặc tải xuống bản sao mới.';

  @override
  String get tokenUsageDisplayTitle => 'Hiển thị mức sử dụng token';

  @override
  String get tokenUsageDetails => 'Chi tiết mức sử dụng token';

  @override
  String get tokenUsageTotal => 'Tổng cộng';

  @override
  String get tokenUsageTotalItem => 'Tổng số token';

  @override
  String get tokenUsageInputOutput => 'Đầu vào và đầu ra';

  @override
  String get tokenUsageCacheRate => 'Tỷ lệ trúng bộ nhớ đệm';

  @override
  String tokenUsageCachePercent(String percent) {
    return 'Bộ nhớ đệm $percent';
  }

  @override
  String get tokenUsageSpeed => 'Tốc độ';

  @override
  String get tokenUsageRequests => 'Số yêu cầu';

  @override
  String get tokenUsageUncached => 'Không qua bộ nhớ đệm';

  @override
  String get tokenUsageThinking => 'Suy luận';

  @override
  String get tokenUsageAnswer => 'Câu trả lời';

  @override
  String get tokenUsageFirstResponse => 'Phản hồi đầu tiên';

  @override
  String get tokenUsageFirstOutput => 'Đầu ra đầu tiên';

  @override
  String get tokenUsageLastRequest => 'Yêu cầu cuối';

  @override
  String get tokenUsageWholeTurn => 'Toàn bộ lượt';

  @override
  String tokenUsageContext(String percent, String window) {
    return '$percent của cửa sổ ngữ cảnh · $window';
  }

  @override
  String get tokenUsageConversationTotals => 'Tổng số của cuộc trò chuyện';

  @override
  String get tokenUsageConversationCost => 'Tổng chi phí cuộc trò chuyện';

  @override
  String get tokenUsagePricedConversationCost =>
      'Tổng chi phí cuộc trò chuyện (chỉ phần đã định giá)';

  @override
  String get tokenUsagePricedCost => 'Chi phí (chỉ phần đã định giá)';

  @override
  String get tokenUsageShowConversationTokens =>
      'Hiển thị token của cuộc trò chuyện trong chi tiết mức sử dụng';

  @override
  String get tokenUsageShowConversationCost =>
      'Hiển thị chi phí cuộc trò chuyện trong chi tiết mức sử dụng';

  @override
  String tokenUsageCacheSavings(String amount) {
    return 'Tiết kiệm nhờ bộ nhớ đệm $amount';
  }

  @override
  String get tokenUsagePosition => 'Vị trí';

  @override
  String get tokenUsageCorner => 'Dưới cùng bên phải';

  @override
  String get tokenUsageBelow => 'Bên dưới các thao tác';

  @override
  String get tokenUsageCornerHint =>
      'Dùng chung dòng với các thao tác. Nếu thiếu chỗ, nhãn sẽ xuống dòng và vẫn căn phải.';

  @override
  String get tokenUsageBelowHint =>
      'Luôn nằm trên dòng riêng, thẳng hàng với đầu tin nhắn.';

  @override
  String get tokenUsageInlineMobile =>
      'Hiển thị bên dưới tin nhắn. Nhấn vào nhãn để xem chi tiết khác.';

  @override
  String get tokenUsageInlineDesktop => 'Hiển thị bên dưới tin nhắn';

  @override
  String get tokenUsageHoverHint => 'Di chuột qua nhãn để xem chi tiết khác.';

  @override
  String get tokenUsageRequestsHint =>
      'Số yêu cầu chỉ xuất hiện với câu trả lời có nhiều yêu cầu.';

  @override
  String get tokenUsageEnglishFooter =>
      'Dùng tiếng Anh cho dòng mức sử dụng token';

  @override
  String get tokenUsageEnglishFooterHint =>
      'Chỉ dòng mức sử dụng bên dưới mỗi câu trả lời thay đổi. Chi tiết vẫn dùng ngôn ngữ ứng dụng.';

  @override
  String get tokenUsageMultiRequest => 'Câu trả lời có nhiều yêu cầu';

  @override
  String get tokenUsageShowWholeTurn => 'Hiển thị tổng số của toàn bộ lượt';

  @override
  String get tokenUsagePreviewMobile =>
      'Sau đó, máy chủ có thể phát hiện các mục trùng lặp.';

  @override
  String get tokenUsagePreviewDesktop =>
      'Chuyển nó ra ngoài vòng lặp để cả ba lần thử lại dùng chung một khóa và máy chủ có thể phát hiện các mục trùng lặp.';

  @override
  String get mediaPricingTitle => 'Giá tạo nội dung';

  @override
  String get mediaPricingCatalog => 'Giá tham khảo trong danh mục';

  @override
  String get mediaPricingUnit => 'Đơn vị tính phí';

  @override
  String get mediaPricingRate => 'Đơn giá';

  @override
  String get mediaPricingRequest => 'Mỗi yêu cầu';

  @override
  String get mediaPricingImage => 'Mỗi hình ảnh';

  @override
  String get mediaPricingVideo => 'Mỗi video';

  @override
  String get mediaPricingSecond => 'Mỗi giây video';

  @override
  String get mediaPricingMegapixel => 'Mỗi megapixel';

  @override
  String get mediaPricingTokens => 'Mỗi 1M token';

  @override
  String get mediaPricingRefresh => 'Làm mới giá tham khảo';

  @override
  String statsMediaVideoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count video',
    );
    return '$_temp0';
  }

  @override
  String statsMediaSeconds(String seconds) {
    return '$seconds giây video';
  }

  @override
  String statsMediaUnpriced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mô hình có yêu cầu chưa định giá',
    );
    return '$_temp0';
  }

  @override
  String get messageFavoriteAdd => 'Yêu thích';

  @override
  String get messageFavoriteRemove => 'Bỏ yêu thích';

  @override
  String get messageFavoriteAdded => 'Đã thêm vào mục yêu thích';

  @override
  String get messageFavoriteRemoved => 'Đã xóa khỏi mục yêu thích';

  @override
  String get messageFavoriteView => 'Xem';

  @override
  String get messageFavoriteUndo => 'Hoàn tác';

  @override
  String get messageFavoritesTitle => 'Yêu thích';

  @override
  String messageFavoritesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count câu trả lời',
      one: '1 câu trả lời',
    );
    return '$_temp0';
  }

  @override
  String get messageFavoritesEmptyTitle => 'Chưa có mục yêu thích';

  @override
  String get messageFavoritesEmptyBody =>
      'Mở menu Thêm bên dưới câu trả lời và chọn Yêu thích. Câu trả lời sẽ được lưu tại đây, chỉ cần một lần nhấn để quay lại cuộc trò chuyện.';

  @override
  String messageFavoritesVersion(int index, int count) {
    return 'Phiên bản $index/$count';
  }

  @override
  String messageFavoritesDeleteNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Bao gồm $count câu trả lời yêu thích, các câu trả lời này cũng sẽ bị xóa khỏi mục yêu thích.',
      one:
          'Bao gồm 1 câu trả lời yêu thích, câu trả lời này cũng sẽ bị xóa khỏi mục yêu thích.',
    );
    return '$_temp0';
  }

  @override
  String get messageFavoritesKeyOpen => 'Mở trong cuộc trò chuyện';

  @override
  String get messageFavoritesCopy => 'Sao chép';

  @override
  String get compressionSettingsTitle => 'Nén ngữ cảnh';

  @override
  String get compressionQuickAction => 'Nén ngay';

  @override
  String get compressionCustomAction => 'Nén tùy chỉnh';

  @override
  String get compressionEnableGlobal => 'Bật nén tự động toàn cục';

  @override
  String get compressionDisableChat =>
      'Không hỏi lại trong cuộc trò chuyện này';

  @override
  String get compressionCompressAndSend => 'Nén và gửi';

  @override
  String get compressionConfirmMultiple =>
      'Hỏi trước khi dùng nhiều yêu cầu tóm tắt';

  @override
  String compressionMultipleNotice(int count, String tokens) {
    return 'Việc nén có thể cần khoảng $count yêu cầu và đọc $tokens token.';
  }

  @override
  String get compressionAlwaysAllow => 'Luôn cho phép nhiều yêu cầu';

  @override
  String get compressionOverflowNotice =>
      'Yêu cầu này đã vượt quá giới hạn ngữ cảnh của mô hình.';

  @override
  String get compressionLearnedWindow => 'Do dịch vụ báo cáo';

  @override
  String get compressionProviderWindow =>
      'Cửa sổ ngữ cảnh mặc định cho mô hình chưa xác định';

  @override
  String get compressionProviderWindowHint => 'Số token, tùy chọn';

  @override
  String compressionTriggerPoint(String tokens) {
    return 'Nén bắt đầu ở khoảng $tokens token đầu vào.';
  }

  @override
  String compressionProgressAvailable(int count) {
    return 'Đã lưu $count phần. Tiếp tục để nén tiếp.';
  }

  @override
  String get compressionTruncated =>
      'Mô hình đã dừng trước khi hoàn tất bản tóm tắt.';

  @override
  String get compressionModelRefused => 'Mô hình từ chối tóm tắt nội dung này.';

  @override
  String get compressionThisChatAuto => 'Tự động nén cuộc trò chuyện này';

  @override
  String get compressionCustomize => 'Tùy chỉnh';

  @override
  String get compressionSources => 'Tin nhắn và tệp đính kèm nguồn';

  @override
  String get compressionContinueInNewChat =>
      'Tiếp tục trong cuộc trò chuyện mới';

  @override
  String get compressionViaServer => 'Nén trên máy chủ OpenAI';

  @override
  String get compressionFollowChat => 'Dùng mô hình trò chuyện';

  @override
  String get compressionAutoRules => 'Quy tắc nén tự động';

  @override
  String get compressionSummaryContent => 'Nội dung tóm tắt';

  @override
  String compressionHttpSource(int status) {
    return 'Dịch vụ mô hình (HTTP $status)';
  }

  @override
  String get compressionProviderSource => 'Dịch vụ mô hình';

  @override
  String get compressionLocalSource => 'Trên thiết bị này';

  @override
  String get compressionNetworkSource => 'Kết nối';

  @override
  String get compressionUnknownSource => 'Không rõ nguyên nhân';

  @override
  String get compressionHttpAuthFailed =>
      'Xác thực thất bại. Kiểm tra thông tin xác thực của mô hình.';

  @override
  String get compressionHttpDenied => 'Truy cập bị từ chối.';

  @override
  String get compressionHttpUnavailable => 'Dịch vụ tạm thởi không khả dụng.';

  @override
  String compressionPartsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count phần đã hoàn tất',
    );
    return '$_temp0';
  }

  @override
  String get compressionMethod => 'Phương thức nén';

  @override
  String get compressionTextSummary => 'Tóm tắt văn bản';

  @override
  String get compressionBackgroundAndTools => 'Bối cảnh và công cụ';

  @override
  String get displaySettingsPageModelSelectorTitle => 'Bộ chọn mô hình';

  @override
  String get displaySettingsPageModelSelectorTwoLineTitle =>
      'Hiển thị mô hình trên hai dòng';

  @override
  String get displaySettingsPageModelSelectorTwoLineSubtitle =>
      'Hiển thị tên mô hình ở trên và huy hiệu khả năng ở dưới. Hữu ích với ID mô hình trung chuyển dài và mô hình đa phương thức.';

  @override
  String get displaySettingsPageModelSelectorRightRailTitle =>
      'Chỉ mục nhà cung cấp bên phải';

  @override
  String get displaySettingsPageModelSelectorRightRailSubtitle =>
      'Trượt lên hoặc xuống để chuyển đến một nhóm. Giữ yên biểu tượng nhà cung cấp để mở danh sách mô hình.';

  @override
  String get displaySettingsPageModelSelectorAutoExpandTitle =>
      'Mở rộng nhóm khi nhấn';

  @override
  String get displaySettingsPageModelSelectorAutoExpandSubtitle =>
      'Nhấn vào chỉ mục bên phải để mở rộng nhóm. Trượt sẽ giữ các nhóm thu gọn.';

  @override
  String modelSelectSheetRailModelCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mô hình',
    );
    return '$_temp0';
  }

  @override
  String get modelSelectSheetRailExpandedBadge => 'Đã mở rộng';

  @override
  String get modelSelectSheetRailSemanticsLabel => 'Chỉ mục nhanh nhà cung cấp';

  @override
  String get appControlTitle => 'Điều khiển ứng dụng';

  @override
  String get appControlSubtitle =>
      'Cho phép trợ lý này quản lý thiết lập Kelivo và tra cứu khả năng của ứng dụng.';

  @override
  String get appControlEnableAction => 'Bật';

  @override
  String get appControlEnableTitle => 'Bật điều khiển ứng dụng';

  @override
  String appControlEnableIntro(String name) {
    return '$name sẽ có thể xem và thay đổi thiết lập Kelivo.';
  }

  @override
  String get appControlDirectTitle => 'Chạy trực tiếp';

  @override
  String get appControlDirectBody =>
      'Đọc nhật ký và thiết lập, thêm nhà cung cấp, chỉnh sửa lời nhắc hoặc sách thế giới. Các thay đổi có thể hoàn tác sẽ có nút Hoàn tác.';

  @override
  String get appControlAskTitle => 'Hỏi trước';

  @override
  String get appControlAskBody =>
      'Các thao tác xóa, thay thế thông tin xác thực, thay đổi điểm cuối, cấu hình lệnh MCP cục bộ, đặt tác vụ theo lịch, tăng giới hạn tác vụ con và chỉnh sửa hàng loạt sẽ yêu cầu phê duyệt.';

  @override
  String get appControlLimitsTitle => 'Ngoài phạm vi quyền';

  @override
  String get appControlLimitsBody =>
      'Không thể đọc thông tin xác thực đã lưu, cấp quyền truy cập công cụ, sao lưu hoặc khôi phục ứng dụng.';

  @override
  String get appControlWebNotice =>
      'Trợ lý này cũng có thể đọc nội dung web. Một trang có thể ảnh hưởng đến các thay đổi mà nó yêu cầu.';

  @override
  String get appControlReadGroup => 'Tra cứu';

  @override
  String get appControlFillKey => 'Nhập khóa API';

  @override
  String get appControlUndoChanged =>
      'Đối tượng hoặc các tham chiếu của nó đã thay đổi kể từ bước này.';

  @override
  String get appControlUndoUnavailable =>
      'Không còn hoàn tác được bước này tại đây.';

  @override
  String get appControlImpact => 'Ảnh hưởng';

  @override
  String appControlEffect(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'credential': 'Thông tin xác thực trước đó sẽ bị mất.',
      'endpoint':
          'Thông tin xác thực đã lưu có thể được gửi đến điểm cuối mới.',
      'localCommand':
          'Kết nối sẽ khởi động tiến trình này trên thiết bị của bạn.',
      'schedule':
          'Tác vụ này có thể chạy và sử dụng hạn mức mô hình khi bạn vắng mặt.',
      'bulk': 'Nhiều mục hiện có sẽ được cập nhật.',
      'delete': 'Không thể hoàn tác việc xóa.',
      'overwrite': 'Nội dung tệp hiện có sẽ bị thay thế.',
      'currentConversation': 'Cuộc trò chuyện này đang sử dụng nhà cung cấp.',
      'selected': 'Lựa chọn hiện tại sẽ thay đổi.',
      'other': '$kind',
    });
    return '$_temp0';
  }

  @override
  String appControlConversationReferences(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count cuộc trò chuyện sẽ quay lại dùng mô hình của trợ lý tương ứng.',
      one: 'Một cuộc trò chuyện sẽ quay lại dùng mô hình của trợ lý.',
    );
    return '$_temp0';
  }

  @override
  String appControlModelReference(String slot) {
    return 'Lựa chọn mô hình cho $slot sẽ bị xóa.';
  }

  @override
  String appControlAction(String action, String object, String target) {
    String _temp0 = intl.Intl.selectLogic(action, {
      'list': 'Liệt kê',
      'show': 'Xem',
      'help': 'Tra cứu',
      'add': 'Thêm',
      'set': 'Cập nhật',
      'remove': 'Xóa',
      'enable': 'Bật',
      'disable': 'Tắt',
      'fetch': 'Tải xuống',
      'clear': 'Xóa',
      'open': 'Mở',
      'assign': 'Gán',
      'choose': 'Chọn',
      'import': 'Nhập',
      'export': 'Xuất',
      'other': 'Xem',
    });
    return '$_temp0 $object $target';
  }

  @override
  String get appControlFailed => 'Chưa thực thi';

  @override
  String appControlKeyState(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'set': 'Đã thiết lập',
      'other': 'Chưa thiết lập',
    });
    return '$_temp0';
  }

  @override
  String get appControlEditConflict =>
      'Các cài đặt này đã thay đổi khi trình chỉnh sửa đang mở. Hãy mở lại để xem các giá trị hiện tại.';

  @override
  String get appControlUndoHistoryFailed =>
      'Thay đổi đã được hoàn tác, nhưng không thể lưu bước đã cập nhật vào cuộc trò chuyện.';

  @override
  String get toolApprovalFullAccessScope =>
      'Phê duyệt các yêu cầu đang chờ trong cuộc trò chuyện chính và tất cả tác vụ phụ của nó.';

  @override
  String get appControlSubagentLimit =>
      'Việc tăng giới hạn này ảnh hưởng đến tất cả trợ lý và có thể làm tăng chi phí sử dụng.';

  @override
  String get subagentDelegation => 'Ủy quyền';

  @override
  String get subagentEnable => 'Giao tác vụ phụ';

  @override
  String get subagentEnableHelp =>
      'Giao các tác vụ độc lập cho tác nhân phụ và nhận lại kết luận.';

  @override
  String get subagentEligible => 'Có thể dùng làm tác nhân phụ';

  @override
  String get subagentRole => 'Khi là tác nhân phụ';

  @override
  String get subagentEligibleHelp =>
      'Cho phép trợ lý khác giao việc hoặc nhắc đến bằng @.';

  @override
  String get subagentDescriptionHelp =>
      'Giúp các trợ lý khác quyết định khi nào nên giao việc.';

  @override
  String get subagentRoster => 'Tác nhân phụ khả dụng';

  @override
  String get subagentRosterEmpty =>
      'Chọn ít nhất một tác nhân phụ để giao tác vụ.';

  @override
  String get subagentGeneral => 'Tác nhân phụ đa năng';

  @override
  String get subagentGeneralHelp => 'Sử dụng mô hình và công cụ hiện tại';

  @override
  String get subagentDescription => 'Mô tả';

  @override
  String get subagentDescriptionHint =>
      'Trợ lý này phù hợp với những tác vụ nào?';

  @override
  String get subagentRunSettings => 'Cài đặt chạy cho tất cả trợ lý';

  @override
  String subagentGroupWorking(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tác vụ phụ',
      one: '1 tác vụ phụ',
    );
    return '$_temp0';
  }

  @override
  String get subagentGenerate => 'Tạo từ hướng dẫn';

  @override
  String get subagentConcurrency => 'Tác vụ phụ đồng thời';

  @override
  String get subagentRounds => 'Số yêu cầu mô hình mỗi lần chạy';

  @override
  String get subagentRoundsHelp =>
      'Đối với tác vụ nhiều lượt, yêu cầu cuối cùng được dành để báo cáo. Khi đạt giới hạn, trợ lý chính có thể tiếp tục tác vụ một lần với hạn mức yêu cầu mới.';

  @override
  String get subagentModelChoices => 'Tùy chọn ghi đè mô hình';

  @override
  String get subagentModelChoicesHelp =>
      'Trợ lý chính chỉ có thể chỉ định các mô hình bạn chọn ở đây. Nếu để trống, tác nhân phụ đa năng sẽ dùng mô hình của cuộc trò chuyện hiện tại và các trợ lý khác dùng mô hình mặc định của riêng chúng.';

  @override
  String subagentModelChoicesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Đã chọn $count',
      zero: 'Chưa chọn',
    );
    return '$_temp0';
  }

  @override
  String get modelSelectSheetClearSelection => 'Bỏ chọn';

  @override
  String get modelSelectSheetSelected => 'Đã chọn';

  @override
  String get subagentPlanning => 'Đang chia nhỏ tác vụ';

  @override
  String subagentGroup(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Đã giao $count tác vụ phụ',
      one: 'Đã giao 1 tác vụ phụ',
    );
    return '$_temp0';
  }

  @override
  String get subagentQueued => 'Đang xếp hàng';

  @override
  String get subagentRunning => 'Đang xử lý';

  @override
  String get subagentApproval => 'Đang chờ phê duyệt';

  @override
  String get subagentCompleted => 'Đã hoàn thành';

  @override
  String get subagentFailed => 'Không thành công';

  @override
  String subagentFailedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tác vụ thất bại',
      one: '1 tác vụ thất bại',
    );
    return '$_temp0';
  }

  @override
  String get subagentStopped => 'Đã dừng';

  @override
  String get subagentInterrupted => 'Đã bị gián đoạn';

  @override
  String get subagentLimit => 'Đã đạt giới hạn yêu cầu';

  @override
  String get subagentStop => 'Dừng tác vụ phụ';

  @override
  String get subagentContinue => 'Tiếp tục và báo cáo lại cho trợ lý chính';

  @override
  String get subagentFollowUp => 'Đặt câu hỏi tiếp theo';

  @override
  String get subagentSteer => 'Thêm hướng dẫn';

  @override
  String get subagentPromote => 'Giữ lại dưới dạng cuộc trò chuyện riêng';

  @override
  String subagentBackground(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tác vụ phụ chạy nền',
      one: '1 tác vụ phụ chạy nền',
    );
    return '$_temp0';
  }

  @override
  String get subagentReport => 'Báo cáo của tác nhân phụ';

  @override
  String get subagentReportReady =>
      'Kết quả từ tác nhân phụ của bạn đã sẵn sàng.';

  @override
  String get subagentNotificationHelp =>
      'Thông báo khi tác vụ phụ chạy nền hoàn thành trong lúc bạn rời khỏi cuộc trò chuyện của chúng.';

  @override
  String get subagentBrief => 'Mô tả tác vụ';

  @override
  String get subagentMention => 'Giao cho';

  @override
  String get subagentGone => 'Tác vụ phụ này không còn khả dụng.';

  @override
  String get subagentContinuePrompt =>
      'Tiếp tục tác vụ được giao từ phần việc hiện có và gửi lại kết luận của bạn.';

  @override
  String get subagentUsagePurpose => 'Tác vụ phụ';

  @override
  String subagentQueueAhead(int count) {
    return 'Đang xếp hàng · Còn $count tác vụ phía trước';
  }

  @override
  String get subagentSend => 'Gửi hướng dẫn';
}
