#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  let named=not meta.is_blind
  let part=meta.at("document_part",default:"manuscript")
  let molecular=meta.at("molecular_cell",default:false)
  let separate=part=="final" or (part=="manuscript" and meta.at("cell_final_files",default:false))
  let has(x)=x not in (none,"",[],(),[ ])
  let s(k)=slots.at(k,default:[])
  let authors=if named {meta.authors} else {()}
  let names=authors.map(a=>a.name)
  let sans=latin-sans.slice(1)
  let accent=rgb("#ab4c4c")
  let linkblue=rgb("#0086bf")
  let aff(a)=a.at("affiliation_list",default:()).map(u=>{let n=u.at("name",default:"");
let x=authors.map(a=>a.at("affiliation_list",default:())).flatten().find(v=>v.at("name",default:"")==n and v.at("name_en",default:"") not in ("",none));
if x!=none{x.name_en}else{n}}).filter(s=>s not in ("",none)).dedup()
  let places=authors.map(aff).flatten().dedup()
  let assignees=authors.filter(a=>a.at("lead_contact",default:false))
  let corr=authors.filter(a=>a.at("corresponding",default:false))
  let moves=authors.filter(a=>a.at("present_address",default:"")!="")
  let equal=authors.filter(a=>a.at("equal_contribution",default:false))
  let senior=authors.filter(a=>a.at("senior_author",default:false))
  let address-n(a)=str(places.len()+moves.position(b=>a==b)+1)
  let eq-n=places.len()+moves.len()+1
  let senior-n=eq-n+if equal.len()>0 {1} else {0}
  let lead-n=senior-n+if senior.len()>0 {1} else {0}
  let mark(a)={
    let m=aff(a).map(s=>str(places.position(b=>b==s)+1))
    if a in moves {m.push(address-n(a))}
    if a in equal {m.push(str(eq-n))}
    if a in senior {m.push(str(senior-n))}
    if a in assignees {m.push(str(lead-n))}
    if a in corr {m.push("*" * (corr.position(b=>b==a)+1))}
    m.join(",")
  }
  set document(title:if meta.title == "" {"Untitled manuscript"} else {meta.title},author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:center)
  set text(font:sans,size:10pt,lang:meta.lang_code,top-edge:.8em,bottom-edge:0pt,hyphenate:true)
  set par(justify:true,leading:3.5pt,spacing:9.5pt,first-line-indent:0pt)
  set par.line(numbering:if part in ("manuscript","initial","final","complete") and meta.at("line_numbers",default:true){"1"}else{none},number-align:right,number-margin:left,number-clearance:14pt)
  show par.line: set text(size:11pt,weight:"regular",fill:black)
  show link: set text(fill:linkblue)
  show regex("\\S{39,}"): t=>t.text.clusters().chunks(7).map(s=>s.join("")).join(sym.zws)
  set heading(numbering:none)
  show heading: set text(font:sans,size:10pt,weight:"bold",fill:accent)
  show heading: set par(first-line-indent:0pt,justify:false)
  show heading: set block(above:19pt,below:9.5pt,sticky:true)
  show heading.where(level:1): upper
  show heading.where(level:2): set text(style:"italic")
  show heading.where(level:2): set block(above:12pt,below:3.5pt)
  show heading.where(level:3): set block(above:9pt,below:3.5pt)
  show heading.where(level:4): set text(style:"italic")
  set math.equation(numbering:"(1)",supplement:[Equation])
  show ref: it=>context {
    let e=it.element
    if e!=none and e.func()==math.equation {link(e.location(),[Equation #counter(math.equation).at(e.location()).first()])}
    else {it}
  }
  show figure: set par.line(numbering:none)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt,justify:false)
  show figure.caption: it=>context {
    let prefix=if it.numbering==none {[]} else {strong([#it.supplement #it.counter.display(it.numbering). ])}
    block(width:100%,sticky:it.kind==table,align(left,[#prefix#it.body]))
  }
  set table(inset:(x:4pt,y:3pt),stroke:(_,y)=>(top:if y==0 {.5pt},bottom:if y==0 {.5pt}))
  show table: set text(size:9pt)
  show table: set par(first-line-indent:0pt,leading:3.2pt,spacing:3.2pt)
  show table: it=>block(breakable:true,stroke:(bottom:.5pt),it)
  set footnote(numbering:"a")
  let source-art(content, main:false, tables:true) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      if f.kind==table and not tables{f;return}
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
        if main{block(width:100%,above:6pt,below:6pt,if n==none{[An item is supplied separately.]}else if f.kind==table{[#f.supplement #n appears at the end of the manuscript.]}else{[#f.supplement #n is supplied as a separate file.]})}
      }
    }
    show table:t=>if not tables{t}else{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>#if main{block(above:6pt,below:6pt,[An unnumbered table appears at the end of the manuscript.])}])}
    if main{content}else{
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      content
    }
  }
  show footnote.entry:f=>context {if not query(<cell-inline-footnote>).any(x=>x.value==f.note.location()) and not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let sym(n)=numbering("a",n)
  let table-body(body,after:[])=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=sym(counter("export-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    after
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body,after:if not p.above{v(6pt,weak:true);p.captions}else{[]})
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{table-body(oni-figure-layout(p))}
  })
  let separate-art(kind, legends:false, items: none)=context {
    let items=if items==none{query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)}else{items}
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      let captions={if caption!=none{block(width:100%,above:6pt,caption)};if x.translated!=none{block(x.translated)}}
      if not legends and kind==table{
        if caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
        if x.translated!=none{block(width:100%,below:4pt,x.translated)}
        table-body(x.body)
      }else if legends{
        captions
        if x.note!=none{block(x.note)}
      }else{
        table-body(align(center,x.body))
      }
      if kind==table and x.note!=none{block(x.note)}
      if kind==table or legends{x.footnotes}
    }
  }
  show raw: set text(font:mono-stack,size:9pt)
  show raw.where(block:true): oni-raw-block
  let sub(k,t,allow:true,l:1)={
    if allow and has(s(k)) {heading(level:l,t); s(k)}
  }
  let appendix()=if has(s("appendix")){counter(heading).update(0);set heading(numbering:"A.1",supplement:[Appendix]);s("appendix")}
  let krt()=if has(s("key-resources-table")){
    heading[KEY RESOURCES TABLE]
    set text(size:8pt)
    show table:set text(size:8pt)
    set table(stroke:(_,y)=>(top:if y<=1{1.5pt}else{.25pt},left:.25pt,right:.25pt,bottom:.25pt),inset:(x:5.5pt,y:3pt))
    s("key-resources-table")
  }
  let methods=(("model-details",[EXPERIMENTAL MODEL AND STUDY PARTICIPANT DETAILS]),("method-details",[METHOD DETAILS]),("statistics",[QUANTIFICATION AND STATISTICAL ANALYSIS]),("additional-resources",[ADDITIONAL RESOURCES]))
  let star(include-krt:true)=if (include-krt and has(s("key-resources-table"))) or has(s("star-methods")) or methods.any(x=>has(s(x.first()))){
    heading[STAR★METHODS]
    if include-krt{krt()}
    s("star-methods")
    for (key,label) in methods{sub(key,label,l:2)}
  }
  let bib()=if has(s("bibliography")) or has(s("bib_manual")){
    heading[REFERENCES]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:3.5pt,entry-spacing:9.5pt,hanging-indent:13.5pt)}else{s("bib_manual")}
  }
  let graphic()=if has(s("graphical-abstract")){set figure(numbering:none);s("graphical-abstract")}
  let highlights()={sub("highlights",[HIGHLIGHTS]);sub("in-brief",if molecular{[eTOC BLURB]}else{[IN BRIEF]})}
  let supp()=sub("supplementary",[SUPPLEMENTAL INFORMATION])
  if part in ("figures","tables","captions"){
    set page(numbering:none)
    set footnote.entry(separator:none)
    source-art(s("body"));source-art(s("tables"));source-art(s("figures"));source-art(appendix())
    if part=="captions"{sub("figure-legends",[FIGURE TITLES AND LEGENDS])}
    separate-art(if part=="tables"{table}else{image},legends:part=="captions")
    return
  }
  if part=="methods"{star(include-krt:false);return}
  if part=="key-resources"{krt();return}
  if part=="highlights"{highlights();return}
  if part=="graphical-abstract"{set page(width:15cm,height:auto,margin:1cm,numbering:none);graphic();return}
  if part=="supplement"{supp();return}
  if part=="cover"{if named{sub("cover-letter",[COVER LETTER])};return}
  if part=="response"{if named{sub("reviewer-response",[RESPONSE TO REVIEWERS])};return}
  block({
    set par(justify:false,first-line-indent:0pt,leading:7pt,spacing:5pt)
    block(sticky:named and names.len()>0,text(size:20pt,weight:"bold",meta.title))
    if named and names.len()>0 {
      v(5pt)
      block(text(size:11pt,authors.map(a=>[#a.name#if mark(a)!="" {super(mark(a))}]).join(", ",last:", and ")))
      set par(leading:2pt,spacing:2.5pt,first-line-indent:0pt,justify:false)
      for (i,a) in places.enumerate() {block(text(size:9pt)[#super(str(i+1))#a])}
      for a in moves {block(text(size:8pt)[#super(address-n(a))Present address: #a.present_address])}
      if equal.len()>0 {block(text(size:8pt)[#super(str(eq-n))These authors contributed equally])}
      if senior.len()>0 {block(text(size:8pt)[#super(str(senior-n))#if senior.len()==1 {[Senior author]} else {[Senior authors]}])}
      if assignees.len()>0 {block(text(size:8pt)[#super(str(lead-n))Lead contact])}
      for (i,a) in corr.enumerate() {
        let e=a.at("email",default:"")
        if e!="" {block(text(size:8pt)[#("*"*(i+1))Correspondence: #link("mailto:"+e,e)])}
      }
      for a in authors {if has(a.at("note",default:"")){block(text(size:8pt,[#a.name: #a.note]))}}
      if has(s("author-note")) {block(text(size:8pt,s("author-note")))}
    }
  })
  sub("motivation",[MOTIVATION])
  sub("significance",[SIGNIFICANCE])
  sub("context-and-significance",[CONTEXT AND SIGNIFICANCE])
  let med-summary=(("abstract-background",[Background]),("abstract-methods",[Methods]),("abstract-findings",[Findings]),("abstract-conclusions",[Conclusions]),("abstract-funding",[Funding]))
  if "abstract" in slots or med-summary.any(x=>has(s(x.first()))) or has(s("abstract-results")){
    heading(if meta.at("med_abstract",default:false) and not meta.at("med_summary",default:false) {[ABSTRACT]} else {[SUMMARY]})
    if has(s("abstract")){s("abstract")}
    for (k,label) in med-summary{if has(s(k)) or (k=="abstract-findings" and has(s("abstract-results"))){block(width:100%,above:4pt,[#strong(label): #s(k)#if k=="abstract-findings" and has(s("abstract-results")){if has(s(k)){parbreak()};s("abstract-results")}])}}
  }
  if meta.keywords_list.len()>0 {heading[KEYWORDS]; meta.keywords_list.join(", ")}
  let nodes=s("body").at("children",default:(s("body"),))
  let idx=if meta.at("limitations_before_discussion",default:false) and has(s("limitations")){nodes.position(x=>x.func()==heading and x.at("level",default:x.at("depth",default:1))==1 and x.body in ([Discussion],[DISCUSSION],[discussion]))}
  let body=if idx!=none{nodes.slice(0,idx).join()+sub("limitations",[Limitations of the study],l:2)+nodes.slice(idx).join()}else{s("body")}
  {
    if separate{source-art(body,main:true);source-art(s("tables"),main:true);source-art(s("figures"),main:true);source-art(appendix(),main:true)}else{{show footnote: f=>context [ (#f.body)#metadata(f.location())<cell-inline-footnote>];body};sub("tables",[TABLES AND TEXT BOXES]);sub("figures",[FIGURES]);appendix()}
  }
  if idx==none{sub("limitations",[Limitations of the study],l:2)}
  if (named and "lead-contact" in slots) or "materials-availability" in slots or "data-availability" in slots or (named and "resource-availability" in slots) {
    heading[RESOURCE AVAILABILITY]
    if named and "resource-availability" in slots {slots.at("resource-availability")}
    sub("lead-contact",[Lead contact],allow:named,l:2)
    sub("materials-availability",[Materials availability],l:2)
    sub("data-availability",[Data and code availability],l:2)
  }
  sub("acknowledgements",[ACKNOWLEDGMENTS],allow:named)
  if named and (has(s("credit")) or has(s("author-contributions"))){heading[AUTHOR CONTRIBUTIONS];s("credit");s("author-contributions")}
  if named and has(s("competing-interests")){sub("competing-interests",[DECLARATION OF INTERESTS])}else if named and meta.at("no_competing_interests",default:false){heading[DECLARATION OF INTERESTS];[The authors declare no competing interests.]}
  sub("ai-declaration",[DECLARATION OF GENERATIVE AI AND AI-ASSISTED TECHNOLOGIES IN THE WRITING PROCESS])
  if separate{
    if not molecular{sub("supplementary-information",[SUPPLEMENTAL INFORMATION]);sub("supplement-legend",[SUPPLEMENTAL ITEM TITLES AND LEGENDS])}
    context if query(<export-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){heading[FIGURE TITLES AND LEGENDS];separate-art(image,legends:true);s("figure-legends")}
    context if query(<export-art>).any(x=>x.value.kind==table){heading[TABLES AND TEXT BOXES];separate-art(table)}
  }else{sub("figure-legends",[FIGURE TITLES AND LEGENDS])}
  let split-methods=part=="final" and meta.at("separate_methods",default:false)
  let split-krt=part=="final" and (molecular or meta.at("separate_krt",default:false))
  if split-methods{
    if methods.any(x=>has(s(x.first()))) or has(s("star-methods")){block([STAR Methods are supplied separately.])}
    if not split-krt{krt()}
  }else{star(include-krt:not split-krt)}
  if split-krt and has(s("key-resources-table")){block([The key resources table is supplied separately.])}
  if not separate or molecular{sub("supplementary-information",[SUPPLEMENTAL INFORMATION]);sub("supplement-legend",[SUPPLEMENTAL ITEM TITLES AND LEGENDS])}
  if part!="complete" and named and has(s("cover-letter")){block([The cover letter is supplied separately.])}
  if part!="complete" and named and has(s("reviewer-response")){block([The response to reviewers is supplied separately.])}
  if separate{
    if has(s("supplementary")){block([Supplemental information is supplied separately.])}
    if has(s("highlights")) or has(s("in-brief")){block(if molecular{[Highlights and the eTOC blurb are supplied separately.]}else{[Highlights and In Brief are supplied separately.]})}
    if has(s("graphical-abstract")){block([The graphical abstract is supplied separately.])}
  }
  bib()
  if part in ("complete","initial","manuscript") and not separate{
    if has(s("supplementary")){pagebreak(weak:true);supp()}
    if has(s("highlights")) or has(s("in-brief")){pagebreak(weak:true);highlights()}
    if has(s("graphical-abstract")){pagebreak(weak:true);heading[GRAPHICAL ABSTRACT];graphic()}
    if part=="complete" and named{sub("cover-letter",[COVER LETTER]);sub("reviewer-response",[RESPONSE TO REVIEWERS])}
  }
}
