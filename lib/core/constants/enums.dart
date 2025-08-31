enum AccountType {
  private,
  shared,
}

enum AccountStatus {
  active,
  inactive,
  suspended,
  archived,
}

enum PaymentStatus {
  paid,
  due,
  partial,
}

enum ExpiryPriority {
  expired,
  expiringSoon,
  active,
}

enum RenewalStatus {
  pending,
  renewed,
  notRenewed,
}

enum IconType {
  emoji,
  image,
  text,
  url,
}

enum RecordType {
  income,
  expense,
}

enum FilterType {
  all,
  private,
  shared,
}

enum SortType {
  date,
  expiry,
  alphabetical,
}

