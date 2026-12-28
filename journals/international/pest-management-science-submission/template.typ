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
  set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if g("line_numbers",d:true) and mode in ("main","revision","preview")
  show figure:set par.line(numbering:none)
  show raw:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:14pt,below:8pt,sticky:true)
  show heading.where(level:1): h => if h.numbering==none {h} else {context{
    block(width:100%,above:14pt,below:8pt,sticky:true,strong([#numbering(h.numbering,..counter(heading).at(h.location())) #upper(h.body)]))
  }}
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",size:11pt)
  show heading.where(level:5):set text(weight:"regular",style:"italic",size:11pt)
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(stroke:(x:none,y:.5pt),inset:(x:4pt,y:4pt),align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let has-note(v)=v.func()==footnote or v.fields().at("children",default:()).any(has-note) or (v.has("body") and has-note(v.body))
  show table:t=>if has-note(t){context{
    let first=counter(footnote).get().first()
    set footnote(numbering:n=>{
      let local=calc.max(1,n - first)
      ("†","‡","§","¶").at(calc.rem(local - 1,4))+if local>4{str(calc.floor((local - 1)/4)+1)}else{""}
    })
    t
    counter(footnote).update(first)
  }}else{t}
  let section(k,title)=if has(s(k)){
    let c=s(k)
    let nd=c.at("children",default:(c,))
    if not nd.any(x=>x.func()==heading and x.at("depth",default:1)==1){heading(numbering:none,title)}
    c
  }
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:18pt,weight:"bold",meta.title))}
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(size:10pt,style:"italic",t))
  let title-details()={
    if authors.len()>0{
      block(width:100%,below:8pt,authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(affiliations.position(x=>x==u)+1)).join(","))}#if corresponding!=none and a.name==corresponding.name{super("*")}]).join(", "))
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
    if has(g("corresponding_phone")){block([*Telephone:* #g("corresponding_phone")])}
    section("equal-contribution",[Equal contribution])
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:14.3pt,entry-spacing:14.3pt,hanging-indent:1.5em)}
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
  let fnum(f) = counter(figure.where(kind: f.kind)).at(f.location()).first()
  let shownum(f) = numbering(f.numbering, fnum(f))
  let dest(k, n) = label("submission-art-" + (if k == table {"table"} else {"image"}) + "-" + str(n))
  let record(f) = context {
    let p = oni-parts(f)
    if p == none or f.numbering == none { return f }
    pdf.artifact([#metadata((origin: f.location(), kind: f.kind, raw: false, n: shownum(f), supplement: f.supplement, body: p.body, title: p.title, translated: p.translated, note: p.note, footnotes: p.footnotes))<submission-deferred-art>])
    if f.kind==image and mode=="revision"{
      notice([Figure #shownum(f): submit the source artwork as a separate image file. Its caption follows the references.])
    }else if f.kind==table and mode=="revision"{
      notice([Table #shownum(f): submit the editable table separately. Select Separate tables under Document output.])
    }
  }
  let record-table(t) = context {
    pdf.artifact([#metadata((origin: t.location(), kind: table, raw: true, body: t))<submission-deferred-art>])
    if mode=="revision"{pdf.artifact(notice([Unnumbered table: select Separate tables under Document output or upload the editable original.]))}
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
        if x.raw{notice([Unnumbered table: select Separate tables under Document output or upload the editable original.]);continue}
        pdf.artifact([#metadata(none)#dest(k,x.n)])
        block(width:100%,above:6pt,[#strong[#x.supplement #x.n.] #if x.title!=none{x.title}])
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
        x.footnotes
      }
      return
    }
    for (i,x) in items.enumerate() {
      if i>0 or mode not in ("tables","figures"){pagebreak(weak:true)}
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
    show image:set image(width:50mm,height:60mm,fit:"contain")
    s("graphical-abstract")
  }
  if mode=="graphical-abstract"{graphical();return}
  if mode=="graphical-abstract-text"{title();if named and authors.len()>0{block(authors.map(a=>[#a.name#if corresponding!=none and a.name==corresponding.name{super("*")}]).join(", "))};section("graphical-abstract-text",[Graphical abstract]);return}
  show footnote.entry:f=>if mode in ("tables","figures"){context{
    if not query(<separate-hidden-note>).any(m=>m.value==f.note.location()){f}
  }}else{f}
  if mode in ("tables","figures"){
    set footnote.entry(separator:none)
    let k=if mode=="tables"{table}else{image}
    counter(figure.where(kind:k)).update(calc.max(0,g(if k==table{"tables_start_number"}else{"figures_start_number"},d:1) - 1))
    if has(s("body")){
      pdf.artifact(block(height:0pt,width:100%,above:0pt,below:0pt,clip:true,{
        show figure:f=>if f.kind==k{
          if f.numbering==none{[#metadata((kind:k,raw:true,body:f))<submission-deferred-art>]}
          else{record(f)}
        }
        show table:t=>if k==table{record-table(t)}
        show selector(text).or(image).or(heading).or(math.equation).or(list).or(enum).or(terms).or(raw).or(quote).or(ref).or(pagebreak):none
        show footnote:f=>context{[#metadata(f.location())<separate-hidden-note>]}
        s("body")
      }))
      counter(footnote).update(0)
      deferred(k)
    }
    if has(s(mode)){pagebreak(weak:true);s(mode)}
    return
  }
  title()
  if named{title-details()}
  let abstract-parts=(("abstract-background",[BACKGROUND]),("abstract-key-results",[RESULTS]),("abstract-conclusions",[CONCLUSION]))
  if has(s("abstract")) or abstract-parts.any(p=>has(s(p.first()))){
    heading(numbering:none)[Abstract]
    s("abstract")
    for (k,h) in abstract-parts{if has(s(k)){parbreak();[#strong(h): #s(k)]}}
  }
  let keywords=meta.keywords_list
  if keywords.len()>0{block(width:100%,above:4pt,below:8pt,[*Keywords:* #keywords.join(", ")])}
  {
    show figure.where(kind:image):f=>if mode=="revision"{record(f)}else{f}
    show figure.where(kind:table):f=>if mode=="revision"{record(f)}else{f}
    show table:f=>if mode=="revision"{record-table(f)}else{f}
    s("body")
  }
  if named{
    section("acknowledgements",[Acknowledgments])
    section("funding",[Funding])
    section("author-contributions",[Author contributions])
    section("competing-interests",[Conflict of interest])
    section("data-availability",[Data availability statement])
    section("ethics-statement",[Ethics statement])
  }
  section("ai-declaration",[Declaration of AI use])
  section("supporting-note",[Supporting information])
  if mode in ("main","revision") and has-si{notice([Supporting information: Export separately using Document output → Supporting material.])}
  refs()
  appendix()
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
  if mode in ("main","revision") and has(s("graphical-abstract")){notice([Graphical abstract: Export separately using Document output → Graphical abstract.])}
  if mode in ("main","revision") and has(s("graphical-abstract-text")){notice([Graphical TOC text: Export separately using Document output → Graphical TOC text.])}
  if mode=="preview"{
    if has(s("graphical-abstract")){pagebreak(weak:true);graphical()}
    if has(s("graphical-abstract-text")){pagebreak(weak:true);section("graphical-abstract-text",[Graphical TOC text])}
    if has-si{pagebreak(weak:true);supplement()}
  }
}
