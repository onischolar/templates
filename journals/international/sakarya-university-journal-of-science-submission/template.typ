#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(continued:(none,[(continue)],[(continue)]),repeat-caption:true)
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let combine(a,b)=if has(a) and has(b) and a!=b{a+parbreak()+b}else if has(a){a}else{b}
  let titlepage=g("export_part",d:"main")=="title"
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(left:16mm,right:15mm,top:20mm,bottom:20mm),numbering:none)
  set text(font:latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:1.8pt,spacing:13.8pt,justify:true)
  let authorinfo()=if authors.len()>0{
    block(width:100%,{
      set par(leading:1.8pt,spacing:3pt,first-line-indent:0pt)
      authors.enumerate().map(((i,a))=>[#a.name#super(str(i+1))]).join(", ")
      parbreak()
      for (i,a) in authors.enumerate(){
        let u=units(a)
        let e=a.at("email",default:"")
        let o=a.at("orcid",default:"")
        if u.len()>0 or has(e) or has(o){
          [#super(str(i+1)) #u.join("; ") #if has(o){[ORCID: #link(if o.starts-with("http"){o}else{"https://orcid.org/"+o},o)]} #if has(e){[; #e]}]
          parbreak()
        }
      }
      let co=authors.filter(a=>a.at("corresponding",default:false))
      if co.len()>0 or has(g("corresponding_phone")){
        [#strong[Corresponding Author:] #co.map(a=>a.name + if has(a.at("email",default:"")){", "+a.email}else{""}).join("; ") #if has(g("corresponding_phone")){[; #g("corresponding_phone")]}]
      }
    })
  }
  let statement(t,x,required:false)=if has(x) or required{
    block(width:100%,sticky:true,above:13.8pt,below:3pt,strong(t))
    if has(x){x}else{[Not provided.]}
    parbreak()
  }
  if titlepage{
    align(center,[
      #text(size:14pt,top-edge:14pt,weight:"bold")[Sakarya University Journal of Science]
      \ #text(fill:rgb("#3d4465"),weight:"bold")[e-ISSN: 2147-835X]
    ])
    v(20pt)
    align(center,text(size:14pt,top-edge:14pt,weight:"bold",[Title Page]))
    [#strong[Manuscript Title:] #meta.title]
    authorinfo()
    if named{
      statement([Acknowledgments],s("acknowledgements"))
      statement([Funding],s("funding"))
      statement([Authors' Contribution],s("author-contributions"))
      statement([The Declaration of Conflict of Interest/ Common Interest],s("conflicts-of-interest"))
      statement([The Declaration of Ethics Committee Approval],s("ethics"))
      statement([The Declaration of Research and Publication Ethics],g("publication_ethics"))
      statement([Artificial Intelligence Statement],s("ai-disclosure"))
      statement([Data Availability],s("data-availability"))
    }
    return
  }
  block(width:100%,sticky:true,below:13.8pt,strong(meta.title))
  authorinfo()
  let a=combine(combine(s("abstract"),s("abstract-en")),s("abstract-tr"))
  if has(a) or meta.keywords_list.len()>0{
    if has(a){block(width:100%,sticky:true,below:4pt,strong[Abstract]);a;parbreak()}
    if meta.keywords_list.len()>0{[#strong[Keywords:] #meta.keywords_list.join(", ")];parbreak()}
  }
  if has(s("highlights")){statement([Highlights],s("highlights"))}
  if has(s("contribution")){statement([Contribution to the field],s("contribution"))}
  set heading(numbering:"1.1.")
  show heading:it=>context block(width:100%,sticky:true,above:18pt,below:6pt,{
    set par(first-line-indent:0pt,justify:false)
    set text(size:12pt,top-edge:12pt,weight:if it.level==1{"bold"}else{"regular"},style:if it.level>=3{"italic"}else{"normal"})
    [#if it.numbering!=none{counter(heading).display(it.numbering);[ ]}#it.body]
  })
  set figure(numbering:"1",gap:5pt)
  show figure:set block(above:8pt,below:8pt)
  show figure.caption:set text(size:11pt,top-edge:11pt)
  show figure.caption:set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt)
  show figure.caption:it=>context block(width:100%,sticky:it.kind==table,align(center,[#strong([#it.supplement #it.counter.display(it.numbering).]) #it.body]))
  set table(align:left+top,inset:4pt,stroke:none)
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  set math.equation(numbering:"(1)")
  show math.equation:set block(above:8pt,below:8pt)
  set footnote.entry(separator:line(length:25mm,stroke:.5pt))
  show footnote.entry:set text(size:10pt,top-edge:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:11.5pt)
  s("body");s("figures");s("tables")
  if has(s("appendix")){
    counter(heading).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"A.1.",supplement:[Appendix])
    set figure(numbering:n=>[S#n])
    set math.equation(numbering:n=>[(S#n)])
    show heading.where(level:1):it=>context block(width:100%,sticky:true,above:12pt,below:5pt,strong([Appendix #counter(heading).display("A"): #it.body]))
    s("appendix")
  }
  let full=has(s("body"))
  if named{statement([Acknowledgments],s("acknowledgements"))}
  statement([Funding],if named{s("funding")}else{g("blind_funding_statement")},required:full)
  statement([The Declaration of Conflict of Interest/ Common Interest],if named{s("conflicts-of-interest")}else{g("blind_conflict_statement")},required:full)
  statement([Authors' Contribution],if named{s("author-contributions")}else{g("blind_contribution_statement")},required:full)
  statement([The Declaration of Ethics Committee Approval],if named{s("ethics")}else{g("blind_ethics_statement")},required:full)
  statement([The Declaration of Research and Publication Ethics],if named{g("publication_ethics")}else{g("blind_publication_ethics")},required:full)
  statement([Artificial Intelligence Statement],if named{s("ai-disclosure")}else{g("blind_ai_statement")},required:full)
  statement([Data Availability],if named{s("data-availability")}else{g("blind_data_statement")})
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:1.8pt,hanging-indent:8.8mm)}else{s("bib_manual")}
  }
}
