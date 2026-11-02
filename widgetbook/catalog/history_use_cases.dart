import 'package:widgetbook/widgetbook.dart';

import '../support/history_preview.dart';
import '../support/sample_periods.dart';

/// Every data state History can show, each built from records relative to
/// today.
WidgetbookComponent historyUseCases() => WidgetbookComponent(
  name: 'History',
  useCases: [
    WidgetbookUseCase(
      name: 'Empty: no periods logged',
      builder: (context) => const HistoryPreview(records: []),
    ),
    WidgetbookUseCase(
      name: 'One finished period',
      builder: (context) => HistoryPreview(records: [finishedPeriod(-10)]),
    ),
    WidgetbookUseCase(
      name: 'Several finished periods, newest first',
      builder: (context) => HistoryPreview(
        records: [
          finishedPeriod(-66),
          finishedPeriod(-38),
          finishedPeriod(-10),
        ],
      ),
    ),
    WidgetbookUseCase(
      name: 'Open period: ongoing',
      builder: (context) =>
          HistoryPreview(records: [finishedPeriod(-40), openPeriod(-3)]),
    ),
    WidgetbookUseCase(
      name: 'Open period: past its estimated finish',
      builder: (context) =>
          HistoryPreview(records: [finishedPeriod(-40), openPeriod(-9)]),
    ),
    WidgetbookUseCase(
      name: 'Long list: eight periods',
      builder: (context) => HistoryPreview(
        records: [
          for (var index = 0; index < 8; index++)
            finishedPeriod(-10 - index * 28, length: 3 + index % 4),
        ],
      ),
    ),
  ],
);
