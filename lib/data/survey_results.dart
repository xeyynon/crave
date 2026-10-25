import '../models/survey.dart';

/// Results of the Crave campus survey (Google Forms, "Crave: A Campus Food
/// Delivery Platform"), counted on 2026-12-08 from the response sheets,
/// which were printed on 8 November 2024.
///
/// Counts only. Names, email addresses and the text people typed under
/// "Other" are left out. Question and answer wording is the form's own.
abstract final class SurveyResults {
  static const responses = 16;

  static const questions = [
    SurveyQuestion(
      'How often do you visit the food street or canteen on campus?',
      [
        SurveyAnswer('Daily', 5),
        SurveyAnswer('2-3 times a week', 8),
        SurveyAnswer('Once a week', 2),
        SurveyAnswer('Rarely', 1),
        SurveyAnswer('Never', 0),
      ],
    ),
    SurveyQuestion(
      'What prevents you from going to the food street regularly?',
      [
        SurveyAnswer('Long lines', 4),
        SurveyAnswer('Distance from my hostel', 8),
        SurveyAnswer('Lack of time', 3),
        SurveyAnswer('Poor food quality/variety', 3),
        SurveyAnswer('Preference for cooking/eating in my hostel', 7),
        SurveyAnswer('Other', 4),
      ],
      pickAllThatApply: true,
    ),
    SurveyQuestion(
      'Would you be interested in using a peer-to-peer delivery system like '
      'Crave to get food from the food street?',
      [
        SurveyAnswer('Yes, definitely', 11),
        SurveyAnswer('Maybe', 3),
        SurveyAnswer('No, I prefer going myself', 1),
        SurveyAnswer("No, I don't eat food from the food street", 1),
      ],
    ),
    SurveyQuestion(
      'How much would you be willing to pay for food delivery from the food '
      'street to your hostel?',
      [
        SurveyAnswer('Less than ₹10', 5),
        SurveyAnswer('₹10 - ₹20', 7),
        SurveyAnswer('₹20 - ₹30', 0),
        SurveyAnswer('More than ₹30', 3),
        SurveyAnswer('I wouldn’t pay for delivery', 1),
      ],
    ),
    SurveyQuestion(
      'Would you be willing to deliver food to others in your hostel for a '
      'small fee?',
      [
        SurveyAnswer('Yes, I would', 8),
        SurveyAnswer('Maybe, if the payment is attractive', 5),
        SurveyAnswer('No, I wouldn’t be interested', 3),
      ],
    ),
    SurveyQuestion(
      'How important is it for you to know the person delivering your food?',
      [
        SurveyAnswer('Very important', 2),
        SurveyAnswer('Somewhat important', 10),
        SurveyAnswer('Not important at all', 1),
        SurveyAnswer('Doesn’t matter as long as I get my food', 3),
      ],
    ),
    SurveyQuestion(
      'Would you feel comfortable trusting a fellow student to deliver your '
      'food?',
      [
        SurveyAnswer('Yes, I trust my fellow students', 11),
        SurveyAnswer('Maybe, depending on who it is', 5),
        SurveyAnswer('No, I would prefer professional delivery services', 0),
      ],
    ),
    SurveyQuestion(
      'If Crave was launched, how often do you think you would use the '
      'service?',
      [
        SurveyAnswer('Daily', 2),
        SurveyAnswer('2-3 times a week', 9),
        SurveyAnswer('Once a week', 2),
        SurveyAnswer('Occasionally (once or twice a month)', 2),
        SurveyAnswer('Never', 1),
      ],
    ),
    SurveyQuestion(
      'What is the most important factor for you when using a food delivery '
      'service?',
      [
        SurveyAnswer('Speed of delivery', 9),
        SurveyAnswer('Low delivery fee', 4),
        SurveyAnswer('Reliability of the delivery person', 0),
        SurveyAnswer('Quality of food', 0),
        SurveyAnswer('Convenience', 3),
        SurveyAnswer('Other', 0),
      ],
    ),
    SurveyQuestion(
      'Would you be comfortable with Crave providing real-time tracking of '
      'your order?',
      [
        SurveyAnswer("Yes, it's a must have feature", 8),
        SurveyAnswer("Yes, but it's not necessary", 8),
        SurveyAnswer("No, I don't need this feature", 0),
      ],
    ),
  ];
}
