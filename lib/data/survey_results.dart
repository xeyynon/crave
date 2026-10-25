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
  ];
}