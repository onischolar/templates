#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {
    let review-slots = slots
    for (original, anonymous) in (("consent", "anonymous-consent"), ("data-availability", "anonymous-data-availability"), ("ethics", "anonymous-ethics")) {
      let _ = review-slots.remove(original, default: none)
      if anonymous in slots { review-slots.insert(original, slots.at(anonymous)) }
    }
    review-slots
  } else { slots }
  show: oni-academic-defaults
  let authors = if meta.is_blind { () } else { meta.authors }
  let author-name(a)={let en=a.at("name_en",default:"");if en in ("",none){a.name}else{en}}
  let unit-name(i) = {let en=i.at("name_en",default:""); if en=="" or en==none {i.name}else{en}}
  let units = authors.map(a => a.affiliation_list.map(unit-name)).flatten().filter(s => s != "").dedup()
  set document(title: meta.title, author: authors.map(author-name))
  set page(paper:"us-letter",margin:(left:36pt,right:36pt,top:72pt,bottom:72pt),numbering:none,
    header-ascent:25.3pt, header: align(right,text(font:latin-sans,size:11pt,[F1000Research – Research Article])),
    footer-descent:11pt,footer: context align(right,text(font:latin-sans,size:11pt,counter(page).display("1"))))
  set text(font: latin-sans, size:10pt, top-edge:0.8em,bottom-edge:0pt,lang:"en")
  set par(first-line-indent:0pt,justify:false,leading:9.56pt,spacing:15.56pt)
  set heading(numbering:none)
  show heading: set text(size:10pt,weight:"bold")
  show heading.where(level:2): set text(style:"italic")
  show heading.where(level:3): set text(weight:"regular",style:"italic")
  show heading.where(level:4): set text(weight:"regular",style:"italic")
  show heading: set block(above:15.56pt,below:15.56pt,sticky:true)
  show ref: it => if it.element != none and it.element.func() == heading and it.element.numbering == none {
    link(it.target,it.element.body)
  } else { it }
  set figure(numbering:"1",gap:7pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image): set figure.caption(position:bottom)
  show figure: set block(above:17.56pt,below:17.56pt)
  show figure.where(kind:image): f => {
    show grid: g=>block(breakable:false,above:0pt,below:0pt,{set block(above:3pt,below:3pt);g})
    f
  }
  show figure.caption: it => block(width:100%,sticky:it.position==top,align(left,it))
  set table(align:left + top,inset:(x:4pt,y:4.78pt),stroke:(_,y)=>(
    top:if y==0 {0.5pt}else{none},bottom:if y==0{0.4pt}else{none}))
  show table.cell: set par(first-line-indent:0pt,justify:false,leading:9.56pt,spacing:9.56pt)
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true): set block(above:17.56pt,below:17.56pt)
  show footnote.entry: it=>block(breakable:true,inset:(bottom:6pt),it)
  show footnote.entry: set text(size:9pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set footnote.entry(clearance:17.56pt,gap:5pt)
  block(width:100%,below:15.56pt,text(size:12pt,weight:"bold",meta.title))
  if authors.len()>0 {
    block(width:100%,below:15.56pt,{
      for (i,a) in authors.enumerate() {
        if i>0 [, ]
        author-name(a)
        let ns=a.affiliation_list.map(x=>units.position(u=>u==unit-name(x))).filter(x=>x!=none).map(n=>str(n+1)).dedup()
        if ns.len()>0 {super(ns.join(","))}
      }
    })
    for (i,u) in units.enumerate() {
      block(width:100%,above:0pt,below:9.56pt,[#super(str(i+1)) #u])
    }
    let choices=(meta.at("corresponding_index",default:none),meta.at("co_corresponding_index",default:none)).filter(n=>n!=none and n>=1 and n<=authors.len()).map(n=>int(n)-1).dedup()
    let emails=authors.enumerate().filter(((i,a))=>a.at("email",default:none) not in (none,"")).map(((i,a))=>i)
    if choices.len()==0 and emails.len()==1 {choices=emails}
    for i in choices {
      let a=authors.at(i)
      let mail=a.at("email",default:none)
      [*Corresponding author:* #author-name(a)#if mail not in (none,"") { [ (#mail)] }]
      parbreak()
    }
  }
  if "abstract" in slots {heading[Abstract];slots.abstract}
  if meta.at("keywords",default:"")!="" {parbreak();[*Keywords:* #meta.keywords];parbreak()}
  slots.at("body",default:[])
  if "ethics" in slots {heading[Ethical considerations];slots.ethics}
  if "consent" in slots {heading[Consent];slots.consent}
  if "preregistration" in slots {heading[Preregistration];slots.preregistration}
  if ("data-availability" in slots or "underlying-data" in slots or "extended-data" in slots or "software-availability" in slots) {
    heading[Data availability]
    if "data-availability" in slots {slots.at("data-availability")}
    if "underlying-data" in slots {heading(level:2)[Underlying data];slots.at("underlying-data")}
    if "extended-data" in slots {heading(level:2)[Extended data];slots.at("extended-data")}
    if "software-availability" in slots {heading(level:2)[Software availability];slots.at("software-availability")}
  }
  if "reporting-guidelines" in slots {heading[Reporting guidelines];slots.at("reporting-guidelines")}
  if "competing-interests" in slots and not meta.is_blind {heading[Competing interests];slots.at("competing-interests")}
  if "funding" in slots and not meta.is_blind {heading[Grant information];slots.funding}
  if "acknowledgements" in slots and not meta.is_blind {heading[Acknowledgements];slots.acknowledgements}
  if slots.at("bibliography",default:[]) not in ([],none,"") or slots.at("bib_entries",default:()).len()>0 {
    heading[References]
    render-bib(slots.at("bibliography",default:[]),size:10pt,hanging-indent:1.5em,leading:9.56pt,entry-spacing:15.56pt)
  }
  if "figure-legends" in slots {heading[Figure legends];slots.at("figure-legends")}
  if "tables" in slots {slots.tables}
  if "appendix" in slots {heading[Appendix];slots.appendix}
}
