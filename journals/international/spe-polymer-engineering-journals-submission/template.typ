#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],(),[ ])
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let affiliations=authors.map(units).flatten().dedup()
  let corresponding=authors.find(a=>a.at("corresponding",default:false))
  if corresponding==none{corresponding=authors.find(a=>has(a.at("email",default:"")))}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:6pt,spacing:10pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:14pt,below:8pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",size:11pt)
  show heading.where(level:5):set text(weight:"regular",style:"italic",size:11pt)
  set math.equation(numbering:"(I)",supplement:[Eq.])
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(stroke:(x:none,y:.5pt),inset:(x:4pt,y:4pt),align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let section(k,title,level:1)=if has(s(k)){
    let c=s(k)
    let nd=c.at("children",default:(c,))
    if not nd.any(x=>x.func()==heading and x.at("depth",default:1)==1){heading(numbering:none,level:level,title)}
    c
  }
  let ai-key=if named{"ai-declaration"}else{"ai-declaration-blind"}
  let manuscript-body()={
    if not has(s(ai-key)){s("body");return}
    let nodes=if has(s("body")){s("body").at("children",default:(s("body"),))}else{()}
    let pos=nodes.position(h=>h.func()==heading and h.depth==1 and lower(number-text(h.body)) in ("experimental","experimental section","materials and methods","methods","method"))
    let next=if pos==none{none}else{nodes.enumerate().find(((i,h))=>i>pos and h.func()==heading and h.depth==1)}
    let cut=if next==none{nodes.len()}else{next.first()}
    nodes.slice(0,cut).join()
    section(ai-key,[Declaration of AI use],level:if pos==none{1}else{2})
    nodes.slice(cut).join()
  }
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:18pt,weight:"bold",meta.title))}
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(size:10pt,style:"italic",t))
  let title-details()={
    if authors.len()>0{
      block(width:100%,below:8pt,authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(affiliations.position(x=>x==u)+1)).join(","))}#if corresponding!=none and a.name==corresponding.name{super("*")}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}]).join(", "))
      for (i,u) in affiliations.enumerate(){block(width:100%,below:4pt,[#super(str(i+1)) #u])}
      for a in authors{
        if has(a.at("email",default:"")) or has(a.at("orcid",default:"")){
          block(width:100%,below:3pt,[#a.name#if has(a.at("email",default:"")){[, #link("mailto:"+a.email,a.email)]}#if has(a.at("orcid",default:"")){[, ORCID: #link(if a.orcid.starts-with("http"){a.orcid}else{"https://orcid.org/"+a.orcid},a.orcid)]}])
        }
      }
      if corresponding!=none{[*Corresponding author:* #corresponding.name];parbreak()}
    }
    if has(g("short_title")){[*Running title:* #g("short_title")];parbreak()}
    section("correspondence",[Correspondence])
    section("present-addresses",[Present addresses])
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:5pt,entry-spacing:6pt,hanging-indent:1.5em)}
    else{s("bib_manual")}
  }
  let has-si=has(s("supporting-information")) or has(s("supplementary"))
  let supplement()={
    heading(numbering:none)[Supporting information]
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    {
      show figure.where(kind:image):set figure(numbering:"S1")
      show figure.where(kind:table):set figure(numbering:"S1")
      set math.equation(numbering:"(S1)")
      s("supporting-information")
      s("supplementary")
    }
  }
  let appendix() = if has(s("appendix")) { context {
    let saved = (counter(heading), counter(figure.where(kind: table)), counter(figure.where(kind: image)), counter(math.equation)).map(c => (c,c.get()))
    let ap = s("appendix")
    let parts = ap.fields().at("children", default: (ap,))
    let starts = range(parts.len()).filter(i => parts.at(i).func() == heading and parts.at(i).at("depth", default: 1) == 1)
    for i in range(calc.max(1, starts.len())) {
      let letter = numbering("A", i + 1)
      let start = if i == 0 {0} else {starts.at(i)}
      let stop = starts.at(i + 1, default: parts.len())
      counter(heading).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(figure.where(kind: image)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement: [Appendix], numbering: (..n) => if n.pos().len() == 1 {letter} else {letter + "." + n.pos().slice(1).map(str).join(".")})
        show heading.where(level: 1): h => block(width: 100%, above: 16pt, below: 8pt, sticky: true, strong([Appendix #letter.#if h.body != [Appendix] { [ #h.body] }]))
        show figure.where(kind: table): set figure(numbering: n => numbering("A.1", i + 1, n))
        show figure.where(kind: image): set figure(numbering: n => numbering("A.1", i + 1, n))
        set math.equation(numbering: n => [(#numbering("A.1", i + 1, n))])
        if starts.len() == 0 {heading(level: 1)[Appendix]}
        parts.slice(start, stop).join()
      }
    }
    for (c,n) in saved { c.update(n) }
  } }
  let shownum(f) = numbering(f.numbering, counter(figure.where(kind: f.kind)).at(f.location()).first())
  let dest(k, n) = label("submission-art-" + (if k == table {"table"} else {"image"}) + "-" + str(n))
  let record(f) = context {
    let p = oni-parts(f)
    if p == none or f.numbering == none { return f }
    pdf.artifact([#metadata((origin: f.location(), kind: f.kind, raw: false, n: shownum(f), supplement: f.supplement, body: p.body, title: p.title, translated: p.translated, note: p.note, footnotes: p.footnotes))<submission-deferred-art>])
    if f.kind==image and mode=="revision"{
      notice([Figure #shownum(f): submit the source artwork as a separate image file. Its caption follows the references.])
    }else if f.kind==table and mode=="revision"{
      notice([Table #shownum(f): the editable table is submitted separately.])
    }
  }
  let record-table(t) = context {
    pdf.artifact([#metadata((origin: t.location(), kind: table, raw: true, body: t))<submission-deferred-art>])
    if mode=="revision"{pdf.artifact(notice([Unnumbered table: submit the editable original separately.]))}
  }
  show ref: r => context {
    let f = r.element
    if f != none and f.func() == figure and f.kind in (image, table) and query(<submission-deferred-art>).any(m => m.value.origin == f.location()) {
      let name = if r.supplement == auto { f.supplement } else { r.supplement }
      link(dest(f.kind, shownum(f)), [#if name != none { [#name ] }#shownum(f)])
    } else { r }
  }
  let deferred(k) = context {
    let items = query(<submission-deferred-art>).map(m => m.value).filter(x => x.kind == k)
    if ((k==image and mode=="revision") or (k==table and mode=="revision")) and items.len()>0 {
      heading(numbering:none,if k==image{[Figure legends]}else{[Table legends]})
      for x in items{
        if x.raw{notice([Unnumbered table: submit the editable original separately.]);continue}
        pdf.artifact([#metadata(none)#dest(k,x.n)])
        block(width:100%,above:6pt,[#strong[#x.supplement #x.n.] #if x.title!=none{x.title}])
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
        x.footnotes
      }
      return
    }
    for (i,x) in items.enumerate() {
      if i > 0 or mode not in ("tables","figures") {pagebreak(weak:true)}
      if x.raw {
        x.body
        continue
      }
      pdf.artifact([#metadata(none)#dest(k, x.n)])
      let caption = [#strong[#x.supplement #x.n.] #if x.title != none { x.title }]
      if k == table {
        block(width: 100%, below: 6pt, sticky: true, caption)
        x.body
      } else {
        align(center, x.body)
        block(width: 100%, above: 6pt, caption)
      }
      if x.translated != none { block(x.translated) }
      if x.note != none { block(x.note) }
      x.footnotes
    }
  }
  if mode=="supplement"{supplement();refs();return}
  let graphical()={
    set page(numbering:none)
    set figure(numbering:none)
    show figure:f=>{
      let p=oni-parts(f)
      if p==none{f.body}else{
        p.body
        if mode=="preview" and p.title!=none{block(p.title)}
        if mode=="preview" and p.translated!=none{block(p.translated)}
        if mode=="preview" and p.note!=none{block(p.note)}
        p.footnotes
      }
    }
    show image:set image(width:4.5in,height:3in,fit:"contain")
    s("graphical-abstract")
  }
  if mode=="graphical-abstract"{graphical();return}
  set footnote.entry(separator:none) if mode in ("tables","figures")
  show footnote.entry:e=>context if not query(<source-note>).any(m=>m.value==e.note.location()){e}
  let separate(k) = {
    {
    show figure.where(kind:image).or(figure.where(kind:table)): record
    show table: record-table
    show selector(text).or(heading, math.equation, raw, ref, list, enum, parbreak, quote, line, rect): none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
    pdf.artifact({s("body");appendix();s("tables");s("figures")})
    }
    counter(footnote).update(0)
    deferred(k)
  }
  if mode=="tables"{
    counter(figure.where(kind:table)).update(calc.max(0,g("tables_start_number",d:1) - 1))
    separate(table);return
  }
  if mode=="figures"{
    counter(figure.where(kind:image)).update(calc.max(0,g("figures_start_number",d:1) - 1))
    separate(image);return
  }
  title()
  if named{title-details()}
  let abstract-parts=(("abstract-background",[Introduction]),("abstract-methods",[Methods]),("abstract-key-results",[Results]),("abstract-conclusions",[Conclusion]))
  if has(s("abstract")) or abstract-parts.any(p=>has(s(p.first()))){
    heading(numbering:none)[Abstract]
    s("abstract")
    for (k,h) in abstract-parts{if has(s(k)){parbreak();[#strong(h): #s(k)]}}
  }
  if meta.keywords_list.len()>0{block(width:100%,above:4pt,below:8pt,[*Keywords:* #meta.keywords_list.join(", ")])}
  section("highlights",[Highlights])
  section("practitioner-points",[Practitioner points])
  {
    show figure.where(kind:image):f=>if mode=="revision"{record(f)}else{f}
    show figure.where(kind:table):f=>if mode=="revision"{record(f)}else{f}
    show table:f=>if mode=="revision"{record-table(f)}else{f}
    manuscript-body()
  }
  if named{
    section("acknowledgements",[Acknowledgments])
    section("funding",[Funding])
    section("author-contributions",[Author contributions])
    section("competing-interests",[Conflict of interest])
    section("data-availability",[Data availability statement])
    section("ethics-statement",[Ethics statement])
  }
  section("notation",[Notation])
  section("supporting-note",[Supporting information])
  if mode in ("main","revision") and has-si{notice([Supporting information is submitted separately.])}
  refs()
  {
    show figure.where(kind:image).or(figure.where(kind:table)):f=>if mode=="revision"{record(f)}else{f}
    show table:t=>if mode=="revision"{record-table(t)}else{t}
    appendix()
  }
  if mode=="revision"{
    if has(s("tables")){show figure.where(kind:table):record;show table:record-table;s("tables")}
    if has(s("figures")){show figure.where(kind:image):record;s("figures")}
    deferred(table)
    deferred(image)
  }else{
    section("tables",[Tables])
    section("figures",[Figures])
  }
  section("figure-legends",[Figure captions])
  if mode in ("main","revision") and has(s("graphical-abstract")){notice([Graphical abstract is submitted separately.])}
  if mode=="preview"{
    if has(s("graphical-abstract")){pagebreak(weak:true);graphical()}
    if has-si{pagebreak(weak:true);supplement()}
  }
}
