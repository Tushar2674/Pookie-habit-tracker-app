import 'state.dart';

// Built-in quotes (English + Hindi). Stage 3 replaces this with the full daily
// quote and 5 words, refreshed from a free online file with this list as backup.
const List<List<String>> quotes = [
  ['Small steps every day build a big life.', 'छोटे-छोटे कदम रोज़ मिलकर बड़ी ज़िंदगी बनाते हैं।'],
  ['Discipline is a gift you give your future self.', 'अनुशासन वह तोहफ़ा है जो तुम अपने भविष्य को देते हो।'],
  ['Start now. Perfect can wait.', 'अभी शुरू करो, परफ़ेक्ट बाद में देख लेना।'],
  ['Be consistent, not perfect.', 'परफ़ेक्ट नहीं, निरंतर बनो।'],
  ['Your habits are quietly writing your story.', 'तुम्हारी आदतें चुपचाप तुम्हारी कहानी लिख रही हैं।'],
  ['Rest well, then rise stronger.', 'अच्छे से आराम करो, फिर और मज़बूत होकर उठो।'],
  ['Today is a fresh page. Make it count.', 'आज एक नया पन्ना है, इसे यादगार बनाओ।'],
];

List<String> todaysQuote() => quotes[today().weekday - 1];
