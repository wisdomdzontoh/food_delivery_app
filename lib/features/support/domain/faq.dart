/*
 * faq.dart - a help-centre question and answer.
 **/

/*
 * FaqTopic - the filter chips on the FAQs screen.
 **/
enum FaqTopic {
  orders('Orders'),
  delivery('Delivery'),
  payments('Payments'),
  account('Account');

  const FaqTopic(this.label);

  final String label;
}

/*
 * Faq - immutable; [matches] powers the search box.
 **/
class Faq {
  const Faq({
    required this.topic,
    required this.question,
    required this.answer,
  });

  final FaqTopic topic;
  final String question;
  final String answer;

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    return q.isEmpty ||
        question.toLowerCase().contains(q) ||
        answer.toLowerCase().contains(q);
  }
}
