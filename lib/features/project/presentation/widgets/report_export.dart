import 'dart:convert';
import '../../cubit/notes_cubit.dart';
import '../../cubit/report.dart';
import '../../data/model/inspection.dart';

String sectionTitle(
  Grouping level,
  List<Observation> notes,
  String Function(String) label,
) {
  final n = notes.first;
  final title = switch (level) {
    Grouping.building => n.room.building,
    Grouping.floor => n.room.floor,
    Grouping.room => n.room.name,
    Grouping.specialty => label(n.specialty.name),
  };
  return '${label(level.name)} · $title (${notes.length})';
}

String _escape(String text) => const HtmlEscape().convert(text);
String _color(Observation n) => switch (n.severity) {
  Severity.high => '#be3434',
  Severity.mid => '#c78418',
  Severity.low => '#168171',
};

String _plan(List<Room> rooms, List<Observation> notes) {
  final svg = StringBuffer(
    '<svg viewBox="0 0 900 600" xmlns="http://www.w3.org/2000/svg">',
  );
  for (final room in rooms) {
    final r = room.bounds;
    svg.write(
      '<rect x="${r.left * 900}" y="${r.top * 600}" width="${r.width * 900}" height="${r.height * 600}" fill="#f5f8fb" stroke="#152949" stroke-width="2"/>'
      '<text text-anchor="middle" x="${r.center.dx * 900}" y="${r.top * 600 + 21}">${_escape(room.name)}</text>',
    );
  }
  for (final n in notes) {
    final x = n.planPoint.dx * 900, y = n.planPoint.dy * 600;
    svg.write(
      '<circle cx="$x" cy="$y" r="18" fill="${_color(n)}"/><text text-anchor="middle" x="$x" y="${y + 5}" fill="white">${_escape(n.code.split('-').last)}</text>',
    );
  }
  return '$svg</svg>';
}

String reportHtml(
  Report report,
  String title,
  String date,
  String language,
  String Function(String) tr,
) {
  final p = report.project;
  final html = StringBuffer(
    '''<!doctype html><html lang="${_escape(language)}" dir="${language == 'ar' ? 'rtl' : 'ltr'}">
 <meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
 <title>${_escape(title)} · ${_escape(p.id)}</title>
 <style>
 body{font:15px/1.65 Tahoma,Arial,sans-serif;color:#152949;margin:auto;max-width:850px;padding:4%}
 header,h3,button{background:#152949;color:white;padding:12px 18px;border-radius:10px;border:none}
 .totals{display:flex;gap:8px;flex-wrap:wrap;margin-block:16px}.total{padding:9px 14px;border-radius:10px;color:white}.total b{display:block;font-size:21px}
 h2{border-bottom:3px solid #0da193}h4{background:#e3edf6;padding:6px}
 section,article{border:1px solid #ccd6e4;margin-block:14px;border-radius:10px;padding:16px;break-inside:avoid}
 h3,h4{break-after:avoid}td,th{padding:6px;border-bottom:1px solid #ccd6e4;text-align:start}table,svg{width:100%}
 @media print{button{display:none}body{padding:0}header,h3{background:white;color:#152949}@page{size:A4;margin:14mm}}
 </style><body><button onclick="window.print()">${_escape(tr('print_report'))}</button>
 <header>EBA · ${_escape(p.id)}<h1>${_escape(title)}</h1>${_escape(p.name)} · ${_escape(p.location)}<br>${_escape(p.propertyType)} · ${_escape(p.package)} · ${_escape(date)}</header>
 <h2>${_escape(tr('summary'))} · ${report.notes.length}</h2>''',
  );
  html.write(
    '<div class="totals"><div class="total" style="background:#152949"><b>${report.notes.length}</b>${_escape(tr('notes'))}</div>',
  );
  for (final (severity, color) in [
    (Severity.high, '#be3434'),
    (Severity.mid, '#946322'),
    (Severity.low, '#168171'),
  ]) {
    html.write(
      '<div class="total" style="background:$color"><b>${report.totals[severity.name]}</b>${_escape(tr(severity.name))}</div>',
    );
  }
  html.write('</div><table>');
  for (final e in report.specialties.entries) {
    html.write(
      '<tr><th>${_escape(tr(e.key))}</th><td>${e.value.length}</td></tr>',
    );
  }
  html.write('</table>');
  for (final e in report.floors.entries) {
    final room = e.value.first.room;
    html.write(
      '<section><h2>${_escape(room.building)} · ${_escape(room.floor)}</h2>${_plan(report.floorRooms(e.key), e.value)}</section>',
    );
  }
  for (final part in report.sections) {
    final n = part.notes.first;
    if (part.level case final level?) {
      final tag = part.depth == 0 ? 'h3' : 'h4';
      html.write(
        '<$tag>${_escape(sectionTitle(level, part.notes, tr))}</$tag>',
      );
      continue;
    }
    html.write(
      '<article style="border-inline-start:5px solid ${_color(n)}"><b>${_escape(n.code)} · ${_escape(n.title)}</b><br>${_escape(n.room.path)}<br>${_escape(tr(n.specialty.name))} · ${_escape(tr(n.severity.name))}',
    );
    if (report.showOutcome) html.write(' · ${_escape(tr(n.outcome.name))}');
    if (!report.display.contains(Display.compact)) {
      if (report.display.contains(Display.photo)) {
        final pos = n.position;
        html.write(
          '<div style="width:150px"><svg viewBox="0 0 160 84"><rect x="2" y="2" width="156" height="80" fill="#eef2f7" stroke="#31538e"/><circle cx="${4 + pos.dx * 152}" cy="${4 + pos.dy * 76}" r="5" fill="${_color(n)}"/></svg></div>',
        );
      }
      if (report.display.contains(Display.description)) {
        html.write('<p>${_escape(n.description)}</p>');
      }
      if (report.display.contains(Display.recommendation)) {
        html.write(
          '<p>${_escape(tr('recommendation'))} · ${_escape(n.recommendation)}</p>',
        );
      }
    }
    html.write('</article>');
  }
  return '$html</body></html>';
}
