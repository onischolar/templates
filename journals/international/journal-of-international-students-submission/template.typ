#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { tw }
    else if meta.at("lang_code", default: "en") == "zh" { cn }
    else { en }
  }
  show: oni-academic-defaults.with(quote-inset:(left:.5in))
  let g(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:none)
  let has(x) = x not in (none, [], [ ], "")
  let available(k) = has(s(k))
  let mode = g("document_part",d:"manuscript")
  let named = not meta.is_blind and mode in ("title","review-copy","cover","biography","manuscript")
  let authors = if named { meta.at("authors",default:()) } else { () }
  let title = g("title")
  let affiliations(a) = a.at("affiliation_list",default:()).map(u => if has(u.at("name_en",default:"")) {u.name_en} else { u.at("name",default:"") }).filter(has).dedup()
  let all-aff = authors.map(affiliations).flatten().dedup()
  set document(title: title, author: authors.map(a => a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:1.65pt,spacing:1.65pt,justify:true)
  show quote.where(block:true):set par(first-line-indent:(amount:.5in,all:false),leading:1.65pt,spacing:1.65pt)
  set heading(numbering:none)
  show heading.where(level:1):set par(first-line-indent:0pt, justify:true,leading:1.65pt)
  show heading.where(level:2):set par(first-line-indent:0pt, justify:true,leading:1.65pt)
  show heading.where(level:3):set par(first-line-indent:0pt, justify:true,leading:1.65pt)
  show heading.where(level:6):set par(first-line-indent:0pt, justify:true,leading:1.65pt)
  show heading.where(level:1):set block(width:100%,above:12.65pt,below:1.65pt,sticky:true)
  show heading.where(level:2):set block(width:100%,above:12.65pt,below:1.65pt,sticky:true)
  show heading.where(level:3):set block(width:100%,above:12.65pt,below:1.65pt,sticky:true)
  show heading.where(level:6):set block(width:100%,above:12.65pt,below:1.65pt,sticky:true)
  show heading: set text(size:11pt,weight:"regular")
  show heading:set text(weight:"bold",size:11pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>[#strong(h.body). ]
  show heading.where(level:5):h=>[#strong(emph(h.body)). ]
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:8pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt,justify:true)
  show figure.caption:c=>block(width:100%,sticky:true,align(left,{set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt);if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);linebreak()};emph(c.body)}))
  show figure.where(kind:table):set figure.caption(position:top)
  let table-body(body)=context{
    let owner=here();let nc=counter("jis-table-note");nc.update(0)
    {show footnote:f=>context{nc.step();context{let mark=numbering("a",nc.get().first());[#metadata((owner:owner,mark:mark,body:f.body))<jis-table-note>#super(mark)]}};body}
    context for e in query(<jis-table-note>).map(m=>m.value).filter(e=>e.owner==owner){block(width:100%,above:3pt,[#super(e.mark) #e.body])}
  }
  show: oni-figures.with(layout:p=>if p.kind==table{p.words;if p.above{p.captions;v(4pt,weak:true)};table-body(p.body);if not p.above{v(4pt,weak:true);p.captions};if p.note!=none{block(width:100%,above:3pt,p.note)};p.footnotes}else{oni-figure-layout(p)})
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell: set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt)
  show table: set text(size:11pt)
  show footnote.entry: set text(size:11pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt)
  show raw.where(block:true): oni-raw-block

  let first-title(t:title) = {
    if has(t) { block(width:100%,below:1.65pt,sticky:true,align(left,text(size:15pt,weight:"bold",t))) }
  }
  let front()={
    block(width:100%,below:6pt,g("article_type",d:"Article"));line(length:100%,stroke:.5pt)
    block(width:100%,above:6pt,[#emph[Journal of International Students]#linebreak()#if has(g("publication_details")){g("publication_details");linebreak()}ISSN: 2162-3104 (Print), 2166-3750 (Online)#linebreak()jistudents.org#if has(g("doi")){linebreak();[DOI: #g("doi")]}])
  }
  let section(t,k) = {
    if available(k) { heading(numbering:none,t); s(k); parbreak() }
  }
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry: it=>[]
  show footnote:it=>[(Note: #it.body)]
   let abstract()={
    if available("abstract"){{show heading:set text(size:12pt);heading(numbering:none)[ABSTRACT]};{set par(first-line-indent:0pt,justify:true);set text(style:"italic");s("abstract")}}
    if meta.keywords_list.len()>0{block(width:100%,above:8pt,[*Keywords:* #meta.keywords_list.sorted().join(", ")])}
  }
  let ident()=if named{
    set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt,justify:false)
    if authors.len()>0{block(width:100%,strong(authors.map(a=>[#a.name#if affiliations(a).len()>0{super(affiliations(a).map(u=>str(all-aff.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}]).join([, ])))}
    for (i,u) in all-aff.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
    for a in authors{
      let details=(a.at("email",default:""),a.at("orcid",default:""),a.at("address",default:""),a.at("phone",default:"")).filter(has)
      if details.len()>0{block([#a.name: #details.join("; ")])}
      if a.at("corresponding",default:false){block([*Correspondence:* #a.name#if has(a.at("email",default:"")){[; #a.email]}])}
      if has(a.at("present_address",default:"")){block([#a.name — Present address: #a.present_address])}
    }
    section("Contact details","contact-details");section("Present address details","present-address");section("Author note","author-note")
  }
  let refs() = {
    if available("bibliography") or available("bib_manual") {
      heading(numbering:none)[REFERENCES]
      if available("bibliography") {
        render-bib(s("bibliography"),size:11pt,leading:1.65pt,entry-spacing:1.65pt,hanging-indent:.5in)
      } else { s("bib_manual") }
    }
  }
  let flow(x,levels:()) = {
    if has(x) { if levels.len()>0 { oni-run-in-headings(x,levels:levels) } else {x} }
  }
  let body-flow()=flow(s("body"),levels:(4,5))
  let ai-key=if named{"ai-declaration"}else{"ai-declaration-blind"}
  let inline-statement(l,k)=if available(k){block(width:100%,above:6pt,[#strong[#l:] #s(k)])}
  let private()=if named{
    for (l,k) in (("Author Contributions","author-contributions"),("Funding","funding"),("Institutional Review Board Statement","ethics"),("Consent to participate","consent-participate"),("Consent for publication","consent-publication"),("Acknowledgments","acknowledgements"),("Conflicts of Interest","conflicts"),("Data availability","data-availability")){inline-statement(l,k)}
  }
  let suppl() = {
    first-title(t:[Supplementary material])
    first-title()
    s("supplement")
    
  }

  let appendix()=if available("appendix"){
    let material=s("appendix");let parts=material.at("children",default:(material,))
    let cuts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1);let start=if i==0{0}else{cuts.at(i)};let stop=cuts.at(i+1,default:parts.len())
      for c in (figure.where(kind:image),figure.where(kind:table),math.equation,heading){counter(c).update(0)}
      {set figure(numbering:n=>[#letter#n]);set math.equation(numbering:n=>[(#letter#n)])
      set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{[Appendix #letter]}else{letter+"."+n.pos().slice(1).map(str).join(".")})
      show heading.where(level:1):h=>block(width:100%,strong([Appendix #letter. #h.body]))
      if cuts.len()==0{heading([])};parts.slice(start,stop).join()}
    }
  }

  if mode=="title" {front();first-title();if named{ident();private();section("Author Bios","author-biography")}}
  else if mode=="supplement" {suppl();appendix();if available("supplement") or available("appendix"){refs()}}
  else if mode=="abstract" {abstract()}
  else if mode=="cover" {first-title(t:[Cover letter]);if named{ident();s("cover-letter")}}

  else {
    front();first-title()
    if named{ident()}
    abstract()
    body-flow()
    s("tables")
    s("figures")

    if named{private()}else{
      for (lab,k) in (("Institutional Review Board Statement","ethics-blind"),("Consent to participate","consent-blind"),("Consent for publication","consent-publication-blind"),("Conflicts of Interest","conflicts-blind"),("Funding","funding-blind"),("Data availability","data-availability-blind")){inline-statement(lab,k)}
    }
    inline-statement("AI use disclosure",ai-key)
    if available("notes"){section("Additional remarks","notes")}
    refs()
    if named{section("Author Bios","author-biography")}
    appendix()
    section("Figure legends","figure-legends");section("Table legends","table-legends")
    if mode=="review-copy" {section("Supplementary material","supplement")} else if mode == "manuscript" {
      if slots.at("supplement", default: none) not in (none, [], [ ], "") {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Supplementary material is supplied as a separate file.", "补充材料另行提交。", "補充材料另行提交。")))
    }
    }

  }
}
