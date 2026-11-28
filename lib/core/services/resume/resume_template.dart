/// The common ATS-friendly resume layout, as plain text a learner can copy,
/// fill in and paste into any document. One column, plain headings, no tables,
/// no icons: the format every applicant tracking system reads correctly.
abstract final class ResumeTemplate {
  static const String text = '''FULL NAME
City, Country | +00 00000 00000 | name@example.com | linkedin.com/in/yourname

PROFESSIONAL SUMMARY
Two or three lines: your role, years of experience, your strongest skills, and the role you want next.

SKILLS
Tools: tool one, tool two, tool three
Domain: skill one, skill two, skill three
Languages: language one, language two

WORK EXPERIENCE
Job Title, Company, City
Month Year to Month Year
- Action verb + what you did + the result with a number (Cut loan processing time by 30% by automating document checks)
- Action verb + what you did + the result with a number
- Action verb + what you did + the result with a number

Job Title, Company, City
Month Year to Month Year
- Action verb + what you did + the result with a number
- Action verb + what you did + the result with a number
- Action verb + what you did + the result with a number

EDUCATION
Degree, Institution, Year

CERTIFICATIONS AND PROJECTS (optional)
Name, issuer or project, Year
''';

  /// The rules behind the layout, shown next to it.
  static const List<String> rules = [
    'One column, in this order: contact, summary, skills, experience, education.',
    'Use plain headings (Work Experience, Education, Skills). Creative names confuse parsers.',
    'No tables, text boxes, columns, icons, photos or graphs. Many systems read them out of order or skip them.',
    'Each role: title, company, dates, then 3 to 6 bullets. Newest first.',
    'Each bullet: an action verb, what you did, and a result with a number.',
    'Use the words from the job description where they are true for you.',
    'One to two pages. Save as a text-based PDF or DOCX, not a scanned image.',
    'Do not use "I" or "my", and avoid "responsible for" and "worked on".',
  ];
}
