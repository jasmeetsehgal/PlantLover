/// Task categories persisted as country-neutral string identifiers.
enum CareTaskType {
  watering('watering', 'Watering'),
  feeding('feeding', 'Feeding'),
  lightCheck('light_check', 'Light check'),
  pruning('pruning', 'Pruning'),
  repotting('repotting', 'Repotting'),
  custom('custom', 'Custom');

  const CareTaskType(this.storageKey, this.label);

  final String storageKey;
  final String label;

  static CareTaskType fromStorageKey(String raw) {
    for (final value in CareTaskType.values) {
      if (value.storageKey == raw) return value;
    }
    throw ArgumentError.value(raw, 'taskType', 'Unknown care task type');
  }
}
