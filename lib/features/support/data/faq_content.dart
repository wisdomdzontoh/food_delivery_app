/*
 * faq_content.dart - help-centre answers shipped with the app (a CMS
 * can serve them later so support can edit without a release).
 **/
import 'package:food_delivery_app/features/support/domain/faq.dart';

const List<Faq> faqContent = [
  Faq(
    topic: FaqTopic.orders,
    question: 'How do I place an order?',
    answer: 'Pick a restaurant or dish, choose a size and quantity, tap '
        'ADD TO CART, then open the cart and tap PLACE ORDER.',
  ),
  Faq(
    topic: FaqTopic.orders,
    question: 'Can I cancel my order?',
    answer: 'Yes, while it is still ongoing. Open My Orders, find the '
        'order and tap CANCEL. Once the courier has picked it up it can '
        'no longer be canceled.',
  ),
  Faq(
    topic: FaqTopic.orders,
    question: 'How do I reorder a previous meal?',
    answer: 'Open My Orders, switch to History and tap RE-ORDER on the '
        'order you want.',
  ),
  Faq(
    topic: FaqTopic.delivery,
    question: 'How can I track my delivery?',
    answer: 'After paying, tap TRACK ORDER, or open My Orders and tap '
        'TRACK ORDER. The map shows your courier and the delivery steps.',
  ),
  Faq(
    topic: FaqTopic.delivery,
    question: 'How do I contact my courier?',
    answer: 'On the tracking screen use the call or message buttons next '
        'to the courier\u2019s name.',
  ),
  Faq(
    topic: FaqTopic.delivery,
    question: 'Can I change my delivery address?',
    answer: 'Tap the address under DELIVER TO on Home, or EDIT in the '
        'cart, and choose or add another address before ordering.',
  ),
  Faq(
    topic: FaqTopic.payments,
    question: 'Which payment methods are accepted?',
    answer: 'Cash on delivery, Visa, Mastercard and PayPal.',
  ),
  Faq(
    topic: FaqTopic.payments,
    question: 'Is my card information safe?',
    answer: 'Card numbers go straight to our payment provider. We only '
        'keep the last four digits to show which card you used.',
  ),
  Faq(
    topic: FaqTopic.payments,
    question: 'How do I use a coupon?',
    answer: 'Copy the code from an offer and enter it at checkout. The '
        'discount shows in the price breakdown.',
  ),
  Faq(
    topic: FaqTopic.account,
    question: 'How do I change my details?',
    answer: 'Open Profile > Personal Info and tap EDIT.',
  ),
  Faq(
    topic: FaqTopic.account,
    question: 'I forgot my password',
    answer: 'On the login screen tap Forgot Password. We will send a '
        '6-digit code to your email so you can choose a new password.',
  ),
  Faq(
    topic: FaqTopic.account,
    question: 'How do I delete my account?',
    answer: 'Open Profile > Settings and tap Delete account. Your data is '
        'removed within 30 days.',
  ),
];
