#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let value(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let filled(x) = x not in (none, "", [], [ ])
  let named = not meta.is_blind
  let candidate = if named and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  let guide = if named { value("supervisor") } else { "" }
  let joint = if named { value("joint_supervisor") } else { "" }
  let hi = str(meta.at("lang", default: "en")).starts-with("hi")
  let tr(en, hindi) = if hi { hindi } else { en }
  let university = tr([BANARAS HINDU UNIVERSITY], [काशी हिन्दू विश्वविद्यालय])
  let city = tr([VARANASI – 221005, INDIA], [वाराणसी – 221005, भारत])
  let degree = tr([DOCTOR OF PHILOSOPHY], [विद्यावारिधि (पीएच.डी.)])
  let title = meta.title
  set document(title: if filled(title) { title } else { tr([Thesis], [शोध प्रबन्ध]) }, author: if filled(candidate) { (candidate,) } else { () })
  set text(font: latin-serif, size: 12pt, lang: if hi { "hi" } else { "en" }, top-edge: 1em, bottom-edge: 0pt)
  set page(paper: "a4", margin: (left: 1.5in, right: 1in, top: 1.25in, bottom: 1in), header: none, footer: none, numbering: none, header-ascent: 20pt, footer-descent: 20pt)
  set par(leading: 10pt, spacing: 10pt, first-line-indent: 0.5in, justify: true)
  let centered(body, size: 12pt, weight: "bold") = align(center, text(size: size, weight: weight, body))
  let mark() = {
    if value("emblem") != "no" and filled(slot("emblem")) {
      show figure: it => it.body
      align(center, block(width: 30mm, slot("emblem")))
    }
  }
  let cover(inner: false) = {
    set par(first-line-indent: 0pt, justify: false, leading: 5pt, spacing: 6pt)
    centered(title, size: 18pt)
    v(0.5fr)
    mark()
    v(0.5fr)
    centered(tr([THESIS SUBMITTED FOR THE DEGREE OF], [उपाधि के लिए प्रस्तुत शोध प्रबन्ध]))
    centered(degree, size: 16pt)
    if filled(value("subject")) {
      centered(tr([IN], [विषय]))
      centered(value("subject"), size: 16pt)
    }
    v(10mm)
    if filled(candidate) {
      centered(tr([By], [प्रस्तुतकर्ता]))
      centered(candidate, size: 14pt)
    }
    v(1fr)
    if filled(guide) or filled(joint) or (named and filled(value("head"))) {
      if inner {
        grid(columns:(1fr,1fr), column-gutter: 10mm, align: left + top,
          [#strong(tr([SUPERVISOR], [शोध निर्देशक])) #linebreak() #guide #if filled(joint) { linebreak(); strong(tr([CO-SUPERVISOR], [सह-निर्देशक])); linebreak(); joint }],
          [#strong(tr([HEAD OF DEPARTMENT], [विभागाध्यक्ष])) #linebreak() #if named { value("head") }])
      } else {
        centered(tr([Supervisor], [शोध निर्देशक]))
        centered(guide, size: 14pt)
        if filled(joint) { centered(joint, size: 14pt) }
      }
    }
    v(1fr)
    if filled(value("department")) { centered(value("department"), size: 16pt) }
    if filled(value("faculty")) { centered(value("faculty"), size: 16pt) }
    centered(university, size: 16pt)
    centered(city, size: 14pt)
    v(10mm)
    grid(columns:(1fr,auto), column-gutter: 8mm, align:left+top,
      if named and filled(value("enrollment")) { [#tr([Enrolment No.:], [नामांकन संख्या:]) #value("enrollment")] },
      value("month_year"))
  }
  cover()
  pagebreak(weak: true)
  cover(inner: true)
  set heading(numbering: none)
  show heading: set text(size: 14pt, weight: "bold", top-edge: 12pt)
  show heading: set par(first-line-indent: 0pt, leading: 10pt, spacing: 10pt, justify: false)
  show heading: set block(above: 10pt, below: 10pt, sticky: true)
  show heading.where(level:1): set align(center)
  let front(heading-text, body, outlined: false) = {
    pagebreak(weak: true)
    heading(numbering:none, outlined:outlined, heading-text)
    body
  }
  let sign(person, role) = {
    set par(first-line-indent: 0pt, justify:false, leading: 4pt, spacing:4pt)
    align(center, line(length: 46mm, stroke: .5pt))
    centered(person, weight:"regular")
    centered(role, weight:"regular")
  }
  let date-place() = {
    if filled(value("date")) { [#tr([Date:], [दिनांक:]) #value("date")] }
    parbreak()
    [#tr([Place: Varanasi], [स्थान: वाराणसी])]
  }
  if named and filled(candidate) {
    front(tr([UNDERTAKING BY THE CANDIDATE], [शोधार्थी का वचनपत्र]), {
      if filled(slot("undertaking")) { slot("undertaking") } else {
        tr([I, #candidate, submit #if filled(title) { [the thesis entitled #strong(title)] } else { [this thesis] } for the award of the Ph.D. degree. #if filled(guide) { [The research was undertaken under the supervision of #guide#if filled(value("research_period")) { [ during #value("research_period")] }.] }],
        [मैं, #candidate, पीएच.डी. उपाधि के लिए #if filled(title) { [#strong(title) शीर्षक] } शोध प्रबन्ध प्रस्तुत करता/करती हूँ। #if filled(guide) { [यह शोध #guide के निर्देशन में #value("research_period") किया गया है।] }])
      }
      v(25mm)
      grid(columns:(1fr,1fr),align:top,date-place(),sign(candidate,tr([Signature of the candidate],[शोधार्थी के हस्ताक्षर])))
    })
    front(tr([CANDIDATE’S DECLARATION — ANNEXURE D], [शोधार्थी की घोषणा — परिशिष्ट D]), {
      if filled(slot("declaration")) { slot("declaration") } else {
        tr([I, #candidate, certify that the work embodied in this Ph.D. thesis is my own original work, undertaken at Banaras Hindu University#if filled(guide) { [ under the supervision of #guide] }#if filled(joint) { [ and co-supervision of #joint] }#if filled(value("research_period")) { [ during #value("research_period")] }. It has not been submitted for another degree or diploma. I have duly acknowledged the work and sources used.],
        [मैं, #candidate, प्रमाणित करता/करती हूँ कि इस शोध प्रबन्ध में प्रस्तुत कार्य काशी हिन्दू विश्वविद्यालय में #if filled(guide) { [#guide के निर्देशन में] } किया गया मेरा मौलिक कार्य है। यह कार्य किसी अन्य उपाधि के लिए प्रस्तुत नहीं किया गया है। प्रयुक्त स्रोतों और अन्य विद्वानों के कार्य का समुचित उल्लेख किया गया है।])
      }
      v(9mm)
      grid(columns:(1fr,1fr), align:top, date-place(), sign(candidate,tr([Signature of the candidate],[शोधार्थी के हस्ताक्षर])))
      v(10mm)
      line(length:100%, stroke:.5pt)
      centered(tr([Certificate from the Supervisor/Co-supervisor],[शोध निर्देशक का प्रमाणपत्र]))
      if filled(slot("certificate")) { slot("certificate") } else {
        tr([The foregoing statement of the candidate is correct to the best of my/our knowledge.],[मेरी/हमारी जानकारी के अनुसार शोधार्थी का उपर्युक्त कथन सही है।])
      }
      v(10mm)
      grid(columns:(1fr,1fr), column-gutter:10mm, align:top, sign(guide,tr([Supervisor],[शोध निर्देशक])), sign(joint,tr([Co-supervisor],[सह-निर्देशक])))
      v(10mm)
      sign(value("head"),tr([Head of Department / Coordinator (with seal)],[विभागाध्यक्ष / समन्वयक (मुहर सहित)]))
    })
    front(tr([COURSE/COMPREHENSIVE EXAMINATION/PRE-SUBMISSION SEMINAR COMPLETION CERTIFICATE — ANNEXURE E],[पाठ्यकार्य / समग्र परीक्षा / पूर्व-प्रस्तुति संगोष्ठी प्रमाणपत्र — परिशिष्ट E]), {
      if filled(slot("seminar_certificate")) { slot("seminar_certificate") } else {
        tr([This is to certify that #candidate is a research scholar of this department/school/centre.],[प्रमाणित किया जाता है कि #candidate इस विभाग/संस्थान के शोधार्थी हैं।])
        if value("coursework") != "no" {
          parbreak()
          tr([Course work and comprehensive examination:],[पाठ्यकार्य और समग्र परीक्षा:])
          v(7mm)
        }
        parbreak()
        tr([Open pre-submission seminar#if filled(title) { [ on the topic #strong(title)] }#if filled(value("seminar_date")) { [ held on #value("seminar_date")] }.],[#if filled(title) { [#strong(title) विषय पर] } पूर्व-प्रस्तुति संगोष्ठी#if filled(value("seminar_date")) { [ #value("seminar_date") को आयोजित हुई] }।])
        parbreak()
        tr([Assessment by the DRC/SRC/CRC and suggestions:],[समिति का मूल्यांकन एवं सुझाव:])
        v(25mm)
        if filled(slot("coursework_certificate")) { slot("coursework_certificate") }
      }
      v(10mm)
      grid(columns:(1fr,1fr),align:top,date-place(),sign(value("head"),tr([Head of Department / Coordinator],[विभागाध्यक्ष / समन्वयक])))
      v(15mm)
      sign("",tr([Signatures of DRC/SRC/CRC members],[समिति सदस्यों के हस्ताक्षर]))
    })
    front(tr([COPYRIGHT TRANSFER CERTIFICATE — ANNEXURE H],[प्रतिलिप्यधिकार हस्तांतरण प्रमाणपत्र — परिशिष्ट H]), {
      if filled(slot("copyright")) { slot("copyright") } else {
        [#tr([Title of thesis:],[शोध प्रबन्ध का शीर्षक:]) #title]
        parbreak()
        [#tr([Candidate’s name:],[शोधार्थी का नाम:]) #candidate]
        parbreak()
        centered(tr([Copyright Transfer],[प्रतिलिप्यधिकार हस्तांतरण]))
        tr([The undersigned assigns to Banaras Hindu University all copyright rights in the thesis submitted for the Ph.D. degree. The author may reproduce material for personal use when the source and the University's copyright notice are indicated.],[अधोहस्ताक्षरी पीएच.डी. के लिए प्रस्तुत इस शोध प्रबन्ध के प्रतिलिप्यधिकार काशी हिन्दू विश्वविद्यालय को हस्तांतरित करता/करती है। स्रोत और विश्वविद्यालय के अधिकार का उल्लेख करके लेखक निजी उपयोग के लिए सामग्री पुनरुत्पादित कर सकता/सकती है।])
      }
      v(30mm)
      align(right, block(width:65mm, sign(candidate,tr([Signature of the candidate],[शोधार्थी के हस्ताक्षर]))))
    })
  }
  if named and filled(slot("dedication")) { pagebreak(weak:true); align(center+horizon,slot("dedication")) }
  if named and filled(slot("acknowledgements")) { front(tr([ACKNOWLEDGEMENTS],[आभार]), slot("acknowledgements")) }
  context {
    if query(heading.where(outlined:true)).len() > 0 {
      front(tr([CONTENTS],[अनुक्रमणिका]), {
        set par(first-line-indent:0pt, justify:false, leading:6pt, spacing:6pt)
        outline(title:none, target:heading.where(outlined:true), depth:4, indent:1.5em)
      })
    }
  }
  pagebreak(weak: true)
  counter(page).update(1)
  set page(numbering:"i", footer:context align(center,move(dx:-.25in,counter(page).display("i"))))
  if filled(slot("abstract")) { front(tr([ABSTRACT],[सारांशिका]), { slot("abstract"); if filled(meta.keywords) { parbreak(); [#strong(tr([Keywords:],[मुख्य शब्द:])) #meta.keywords] } }, outlined:true) }
  if filled(slot("symbols")) or filled(slot("abbreviations")) { front(tr([LIST OF SYMBOLS AND ABBREVIATIONS],[संकेत एवं संक्षेपाक्षर]), { if filled(slot("symbols")) { slot("symbols") }; if filled(slot("abbreviations")) { parbreak(); slot("abbreviations") } },outlined:true) }
  context {
    if query(figure.where(kind:image)).len()>0 { front(tr([LIST OF FIGURES],[चित्रों की सूची]), { set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt); outline(title:none,target:figure.where(kind:image)) },outlined:true) }
    if query(figure.where(kind:table)).len()>0 { front(tr([LIST OF TABLES],[सारणियों की सूची]), { set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt); outline(title:none,target:figure.where(kind:table)) },outlined:true) }
  }
  if filled(slot("preface")) { front(tr([PREFACE],[भूमिका]),slot("preface"),outlined:true) }
  if filled(slot("body")) or filled(slot("bibliography")) or filled(slot("appendix")) {
    pagebreak(weak:true)
    counter(page).update(1)
  }
  set page(numbering:"1", footer:context align(center,move(dx:-.25in,counter(page).display("1"))))
  set figure(numbering:n=>[#counter(heading).get().first().#n],gap:10pt)
  show figure:set block(above:10pt, below:10pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
  set table(align:left+top,inset:(x:5pt,y:4pt))
  show table:set text(size:11pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)])
  let chapter(it) = {
    pagebreak(weak:true)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    it
  }
  if filled(slot("body")) {
    counter(heading).update(0)
    set heading(numbering:"1.1.1.1")
    show heading.where(level:1):it=>chapter(it)
    slot("body")
  }
  if filled(slot("bibliography")) {
    front(tr([REFERENCES],[संदर्भ ग्रन्थ सूची]),{
      set par(first-line-indent:0pt,leading:9pt,spacing:9pt)
      render-bib(slot("bibliography"),hanging-indent:.5in)
    },outlined:true)
  }
  if filled(slot("appendix")) {
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:"A.1.1",supplement:tr([Appendix],[परिशिष्ट]))
    set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
    set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
    show heading.where(level:1):it=>chapter(it)
    slot("appendix")
  }
  if named {
    for (key, label) in (
      ("publications",tr([LIST OF PUBLICATIONS],[प्रकाशनों की सूची])),
      ("acceptances",tr([LETTERS OF ACCEPTANCE],[स्वीकृति पत्र])),
      ("reprints",tr([REPRINTS OF PUBLICATIONS],[प्रकाशनों की प्रतियाँ])),
    ) {
      if filled(slot(key)) { front(label,slot(key),outlined:true) }
    }
    if filled(slot("profile")) or filled(slot("biography")) {
      front(tr([PERSONAL PROFILE],[व्यक्तिगत परिचय]), {
        if filled(slot("profile")) { slot("profile") }
        if filled(slot("biography")) { parbreak(); slot("biography") }
      }, outlined:true)
    }
  }
}
