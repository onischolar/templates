#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:))={
  let named=not meta.is_blind
  let separate=meta.at("cell_final_files",default:false)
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
  set page(paper:"us-letter",margin:1in)
  set text(font:sans,size:10pt,lang:meta.lang_code,top-edge:.8em,bottom-edge:0pt,hyphenate:true)
  set par(justify:true,leading:3.5pt,spacing:9.5pt,first-line-indent:0pt)
  set par.line(numbering:"1",number-align:right,number-margin:left,number-clearance:14pt)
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
  show figure.where(kind:image): it=>{
    show regex("\\([a-z]\\)"): t=>upper(t.text)
    if separate {if it.caption!=none {align(left,it.caption)}} else {it}
  }
  show figure.caption: set par(first-line-indent:0pt,justify:false)
  show figure.caption: it=>context {
    let prefix=if it.numbering==none {[]} else {strong([#it.supplement #it.counter.display(it.numbering). ])}
    block(width:100%,sticky:it.kind==table,align(left,[#prefix#it.body]))
  }
  set table(inset:(x:4pt,y:3pt),stroke:(_,y)=>(top:if y==0 {.5pt},bottom:if y==0 {.5pt}))
  show table: set text(size:9pt)
  show table: set par(first-line-indent:0pt,leading:3.2pt,spacing:3.2pt)
  show table: it=>context {
    let s=here(); let c=counter("cell-table-note")
    block(breakable:true,stroke:(bottom:.5pt),{
      show footnote: f=>context {c.step();context {
        let k=numbering("a",c.get().first() - c.at(s).first())
        [#super(k)#metadata((table:s,key:k,body:f.body)) <cell-table-note>]
      }}
      it
    })
    for hit in query(<cell-table-note>).filter(x=>x.value.table==s) {block(text(size:8pt)[#super(hit.value.key)#h(.3em)#hit.value.body])}
  }
  show footnote: f=>context [ (#f.body)]
  show footnote.entry: _=>[]
  set footnote.entry(separator:[])
  show raw: set text(font:mono-stack,size:9pt)
  show raw.where(block:true): oni-raw-block
  let sub(k,t,allow:true,l:1)={
    if allow and k in slots {heading(level:l,t); slots.at(k)}
  }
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
      if "author-note" in slots {block(text(size:8pt,slots.at("author-note")))}
    }
  })
  sub("motivation",[MOTIVATION])
  sub("significance",[SIGNIFICANCE])
  if "abstract" in slots {
    heading(if meta.at("med_abstract",default:false) {[ABSTRACT]} else {[SUMMARY]})
    slots.abstract
  }
  if meta.keywords_list.len()>0 {heading[KEYWORDS]; meta.keywords_list.join(", ")}
  slots.body
  if (named and "lead-contact" in slots) or "materials-availability" in slots or "data-availability" in slots or (named and "resource-availability" in slots) {
    heading[RESOURCE AVAILABILITY]
    if named and "resource-availability" in slots {slots.at("resource-availability")}
    sub("lead-contact",[Lead contact],allow:named,l:2)
    sub("materials-availability",[Materials availability],l:2)
    sub("data-availability",[Data and code availability],l:2)
  }
  sub("acknowledgements",[ACKNOWLEDGMENTS],allow:named)
  sub("credit",[AUTHOR CONTRIBUTIONS],allow:named)
  sub("competing-interests",[DECLARATION OF INTERESTS],allow:named)
  sub("ai-declaration",[DECLARATION OF GENERATIVE AI AND AI-ASSISTED TECHNOLOGIES IN THE WRITING PROCESS])
  sub("supplementary-information",[SUPPLEMENTAL INFORMATION])
  sub("figure-legends",[FIGURE TITLES AND LEGENDS])
  sub("tables",[TABLES AND TEXT BOXES])
  if slots.bibliography!=none and slots.bibliography!=[] {
    heading[REFERENCES]
    render-bib(slots.bibliography,size:10pt,leading:3.5pt,entry-spacing:9.5pt,hanging-indent:13.5pt)
  }
  let methods=(("model-details",[EXPERIMENTAL MODEL AND STUDY PARTICIPANT DETAILS]),("method-details",[METHOD DETAILS]),("statistics",[QUANTIFICATION AND STATISTICAL ANALYSIS]),("additional-resources",[ADDITIONAL RESOURCES]))
  if "key-resources-table" in slots or "star-methods" in slots or methods.any(x=>x.first() in slots) {
    heading[STAR★METHODS]
    if "key-resources-table" in slots {
      heading[KEY RESOURCES TABLE]
      let widths=(5238fr,2250fr,2088fr)
      set text(size:8pt)
      show table: set table(stroke:(_,y)=>(top:if y<=1 {1.5pt} else {.25pt},left:.25pt,right:.25pt,bottom:.25pt),inset:(x:5.5pt,y:3pt))
      show table: set text(size:8pt)
      show table: it=>if it.columns==widths {it} else {table(columns:widths,..it.children)}
      pad(right:-10.8pt,slots.at("key-resources-table"))
    }
    if "star-methods" in slots {slots.at("star-methods")}
    for (key,label) in methods {sub(key,label)}
  }
  if "appendix" in slots {
    counter(heading).update(0)
    set heading(numbering:"A.1")
    slots.appendix
  }
}
