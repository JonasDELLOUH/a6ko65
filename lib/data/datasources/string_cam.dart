

String toTitleCaseWord(String text) {
  if (text.isEmpty) {
    return text;
  }

  return text.split(' ').map((word) {
    return word[0].toUpperCase() + word.substring(1).toLowerCase();
  }).join(' ');
}

String toTitleCase(String text) {
  if (text.isEmpty) {
    return text;
  }

  // Capitalize the first letter and make the rest lowercase
  return text[0].toUpperCase() + text.substring(1).toLowerCase();
}
