#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let title = meta.at("title", default: "")
  let present(k) = has(s(k))
  let put(k) = if present(k) { s(k); parbreak() }
  let authors = if meta.at("is_blind", default: false) { () } else { meta.at("authors", default: ()) }
  let author = if authors.len() > 0 { authors.first().at("name", default: "") } else { "" }
  let bib = present("bibliography") or slots.at("bib_manual", default: none) != none or slots.at("bib_entries", default: ()).len() > 0
  set document(title: if has(title) { title } else { "Research proposal" })
  let long = meta.at("scheme", default:"long") == "long"
  let lang = meta.at("manuscript_language", default:"en")
  let fontsize = 12pt
  let fontset = if lang == "ja" { zh-serif } else { latin-serif }
  let header = text(size:10.5pt, font:latin-serif, if long { [L-2 #oni-passage("ja", [招へい（長期）])] } else { [S-2 #oni-passage("ja", [招へい（短期）])] })
  set page(paper:"a4",margin:(x:25mm,y:20mm),header:header,header-ascent:30%,footer:context if counter(page).get().first() != counter(page).final().first() { align(center,text(size:12pt,counter(page).display("1"))) })
  counter(page).update(2)
  set text(font: fontset, size: fontsize, lang: "en", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 2pt, spacing: 6pt, first-line-indent: 0pt, justify: false)
  set heading(numbering: none, outlined: false)
  show heading: set text(size: fontsize, weight: "bold")
  show heading: set block(above: 10pt, below: 5pt, sticky: true)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(weight: "regular", style: "italic")
  show heading.where(level: 5): set text(weight: "regular", style: "italic")
  show heading.where(level: 6): set text(weight: "regular", style: "italic")
  set table(align: left + top, inset: (x: 4pt, y: 4pt))
  show table.cell: set par(leading: 2pt, spacing: 3pt, first-line-indent: 0pt)
  set figure(gap: 6pt)
  show figure: set block(above: 6pt, below: 6pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: fontsize)
  show footnote.entry: set text(size: fontsize)
  set math.equation(numbering: "(1)")
  let h1(label) = heading(level: 1, label)
  let h2(label) = heading(level: 2, label)
  let sec(k, label) = if present(k) { h2(label); put(k) }
  let refs() = if bib { h2("References"); render-bib(slots.bibliography, size: fontsize, leading: 2pt, entry-spacing: 3pt) }

  set text(lang: lang)
  set par(leading:3pt,spacing:6pt)
  let l2 = (
    ("1. Purpose and Significance of the Invitation", "Describe concretely within one page (1) the purpose of inviting the candidate (invited overseas researcher) and (2) the significance of conducting joint research with the candidate (invited overseas researcher)."),
    ("2. Invitation Plan", "Describe concretely within three pages (1) the scientific background of the research project, (2) the scientific originality and creativity of the research project, and (3) what can be achieved and to what degree via project implementation during the fellowship period."),
    ("3. State of Preparation and Capacity to Conduct the Research", "Describe concretely within one page (1) the relationship between the applicant (host researcher) and the candidate (invited overseas researcher) and the state of your preliminary communications, (2) the capacity of the applicant (host researcher) and the candidate (invited overseas researcher) to carry out the research (including the state of research achievements, funding acquisition and relevant international research and exchange activities (not limited to JSPS programs)), and (3) the research environment including research materials and facilities."),
    ("4. Framework for Hosting the Invitee and Conducting the Research", "Describe concretely within one page (1) the outlook for accommodating the candidate (invited overseas researcher) during the fellowship tenure, including lodging and other living support and a position (status) for them within the host institution (host researcher’s institution), and (2) the division of roles and research implementation framework including with researchers at other research institutions, if any."),
    ("5. Contribution to Advancing Science in Japan and Other Countries", "Describe concretely in half a page what contribution your collaborative relationship with the candidate (invited overseas researcher) will make to advancing research in Japan and other countries."),
    ("6. Measures to protect human rights and to ensure compliance with laws and regulations", "Describe in half a page the measures and actions that you will take if the invitation plan involves compliance with the related laws and regulations (e.g. research requiring the consent and cooperation of the other party when implementing the research plan, research requiring consideration for the handling of personal information, and research requiring efforts regarding bioethics and safety measures).\nThis applies to surveys, research, experiments which require an approval procedure in an ethics committee outside the research institution, such as for example questionnaire surveys in which personal information is involved, interview surveys, the use of provided samples, analysis study of the human genome, recombinant DNA experiments, experiments on animals, etc.\nPlease indicate where this is not applicable."),
  )
  let s2 = (
    ("1. Purpose and Significance of the Invitation", "Describe concretely within one page (1) the purpose of inviting the candidate (invited overseas researcher) and (2) the significance of holding discussions/opinion exchanges, receiving lectures, and/or conducting other activities with the candidate (invited overseas researcher)."),
    ("2. Invitation Plan", "Describe concretely within one page (1) the scientific background of the research project, (2) the scientific originality and creativity of the research project, and (3) what can be achieved and to what degree via project implementation during the fellowship period."),
    ("3. State of Preparation and Capacity to Conduct the Research", "Describe concretely within one page (1) the relationship between the applicant (host researcher) and the candidate (invited overseas researcher) and the state of your preliminary communications, (2) the capacity of the applicant (host researcher) and the candidate (invited overseas researcher) to carry out the research (including the state of research achievements, funding acquisition and relevant international research and exchange activities (not limited to JSPS programs)), and (3) the research environment including research materials and facilities."),
    ("4. Framework for Hosting the Invitee and Conducting the Research", "Describe concretely within one page (1) the outlook for accommodating the candidate (invited overseas researcher) during the fellowship tenure, including lodging and other living support and a position (status) for them within the host research institution, and (2) the division of roles and research implementation framework including with researchers at other research institutions that the candidate (invited overseas researcher) will visit, and (3) educational activities including the candidate’s (invited overseas researcher’s) interaction with young researchers."),
    ("5. Contribution to Advancing Science in Japan and Other Countries", "Describe concretely in half a page what contribution your collaborative relationship with the candidate (invited overseas researcher) will make to advancing research in Japan and other countries."),
    ("6. Measures to protect human rights and to ensure compliance with laws and regulations", "Describe in half a page the measures and actions that you will take if the invitation plan involves compliance with the related laws and regulations (e.g. research requiring the consent and cooperation of the other party when implementing the research plan, research requiring consideration for the handling of personal information, and research requiring efforts regarding bioethics and safety measures).\nThis applies to surveys, research, experiments which require an approval procedure in an ethics committee outside the research institution, such as for example questionnaire surveys in which personal information is involved, interview surveys, the use of provided samples, analysis study of the human genome, recombinant DNA experiments, experiments on animals, etc.\nPlease indicate where this is not applicable."),
  )
  let prompts = if long {l2}else{s2}
  let prompt(i) = block(width:100%,stroke:.8pt,inset:(x:4pt,y:3pt),sticky:true,{
    set text(font:("Arial",)+latin-sans,lang:"en",size:9pt,top-edge:1em,bottom-edge:0pt)
    set par(leading:3pt,spacing:1pt,first-line-indent:0pt)
    show heading: set text(font:("Arial",)+latin-sans,weight:"bold",size:11pt)
    show heading: set block(above:0pt,below:0pt,sticky:true)
    heading(level:1,outlined:false,numbering:none,prompts.at(i).first())
    parbreak()
    prompts.at(i).last()
  })
  let section(i,k) = { prompt(i); v(5pt); put(k) }
  prompt(0)
  v(5pt)
  if title!="" { text(weight:"bold",title); parbreak() }
  put("abstract")
  put("purpose")
  pagebreak()
  prompt(1)
  v(5pt)
  put("invitation-plan")
  put("body")
  if long {
    pagebreak()
    put("plan-page-two")
    pagebreak()
    put("plan-page-three")
  }
  put("appendix")
  refs()
  pagebreak()
  section(2,"preparation")
  pagebreak()
  section(3,"hosting")
  pagebreak()
  // Match the half-page split in the form; long content flows rather than clipping.
  let first = { section(4,"contribution") }
  context {
    let used = measure(first,width:160mm).height
    first
    v(calc.max(0pt,333pt-used))
  }
  section(5,"ethics")
}
