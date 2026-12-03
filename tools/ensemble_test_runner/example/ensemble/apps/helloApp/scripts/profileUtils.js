function formatDisplayName(firstName, lastName) {
  var first = firstName == null ? '' : firstName.trim();
  var last = lastName == null ? '' : lastName.trim();

  if (first && last) {
    return first + ' ' + last;
  }

  return first || last || '';
}

function normalizeLocale(locale) {
  return locale == null ? '' : locale.trim().toLowerCase();
}

function storeDisplayName(name) {
  var value = name == null ? '' : name.trim();
  ensemble.storage.set('displayName', value);
  console.log('Stored display name');
  return ensemble.storage.get('displayName') || '';
}
