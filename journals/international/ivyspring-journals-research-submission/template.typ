#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(table-align:left)
  let has(x)=x not in (none,"",[],[ ])
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")={
    let x=meta.at(k,default:default)
    if x==none{default}else{x}
  }
  let journal=m("journal",default:"Theranostics")
  let art=m("article_type",default:"Research Paper")
  let structured=journal in ("Theranostics","Nanotheranostics") or (journal!="International Journal of Biological Sciences" and m("structured_abstract",default:false))
  let blind=m("is_blind",default:false)
  let authors=if blind{()}else{m("authors",default:())}
  let units=authors.map(a=>{
    let us=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
    if us.len()>0{us}else if has(a.at("affiliation",default:"")){(a.affiliation,)}else{()}
  })
  let orgs=units.flatten().dedup()
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  set document(title:m("title"),author:authors.map(a=>a.at("name",default:"")))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:center+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:8pt,spacing:8pt,first-line-indent:0pt,justify:false)
  let line-numbers = not m("accessible_reading_copy", default: false) and (journal == "International Journal of Biological Sciences" or m("line_numbers", default: false))
  set par.line(numbering: if line-numbers { "1" } else { none }, numbering-scope: "document", number-margin: left, number-align: right, number-clearance: 8pt)
  show figure: set par.line(numbering: none)
  show table: set par.line(numbering: none)
  show figure.caption: set par.line(numbering: none)
  show footnote.entry: set par.line(numbering: none)
  set heading(numbering:if art in ("Review","Mini-Review"){"1.1"}else{none})
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading:set block(sticky:true,above:12pt,below:8pt)
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt,leading:8pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:8pt)
  set math.equation(numbering:"(1)")
  let field(label,value)=if has(value){block(width:100%,[#strong(label) #value])}
  if has(m("title")){block(width:100%,below:12pt,strong(m("title")))}
  if authors.len()>0{
    block(width:100%,below:12pt,authors.enumerate().map(((i,a))=>{
      let marks=units.at(i).map(u=>str(orgs.position(x=>x==u)+1))
      [#a.at("name",default:"")#if marks.len()>0 or a.at("corresponding",default:false){super(marks.join(",")+if a.at("corresponding",default:false){"*"}else{""})}]
    }).join([, ]))
  }
  for (i,u) in orgs.enumerate(){block(width:100%,[#(i+1). #u])}
  if not blind{
    for a in contacts{
      let i=authors.position(x=>x==a)
      let addr=m("correspondence_address")
      let bits=(a.at("name",default:""),if has(addr){addr}else{units.at(i).join(", ")}).filter(has)
      field("Corresponding author:",[#bits.join(", ")#if has(m("correspondence_phone")){[. Tel: #m("correspondence_phone")]}#if has(m("correspondence_fax")){[. Fax: #m("correspondence_fax")]}#if has(a.at("email",default:"")){[. Email: #a.email]}])
    }
    if contacts.len()==0{field("Corresponding author:",m("correspondence_address"))}
    if has(s("equal-contribution")){s("equal-contribution")}
    for a in authors.filter(a=>has(a.at("orcid",default:""))){field("ORCID:",[#a.at("name",default:""): #a.orcid])}
  }
  let keys=("abstract-rationale","abstract-methods","abstract-results","abstract-conclusions")
  let labels=(if journal in ("Theranostics","Nanotheranostics"){"Rationale:"}else{"Background:"},"Methods:","Results:","Conclusions:")
  let abs=has(s("abstract")) or keys.any(k=>has(s(k)))
  if abs{
    block(sticky:true,strong([Abstract]))
    if has(s("abstract")){s("abstract")}
    if structured{
      for (i,k) in keys.enumerate(){if has(s(k)){field(labels.at(i),s(k))}}
    }else{
      let parts=keys.filter(k=>has(s(k))).map(k=>s(k))
      if parts.len()>0{parts.join([ ])}
    }
  }
  let kw=m("keywords_list",default:())
  if kw.len()>0{field("Keywords:",kw.join(", "))}
  if has(s("graphical-abstract")){
    heading(numbering:none,[Graphical Abstract])
    {
      show figure.where(kind:image):set figure(numbering:none)
      s("graphical-abstract")
    }
  }
  if has(s("body")){
    set par(spacing: 14pt)
    show heading: set block(above:20pt,below:8pt)
    s("body")
  }
  if has(s("abbreviations")){heading(numbering:none,[Abbreviations]);s("abbreviations")}
  if has(m("abbreviations")) and not has(s("abbreviations")){heading(numbering:none,[Abbreviations]);m("abbreviations")}
  if not blind{
    let notes=(("acknowledgements","Acknowledgements"),("funding","Funding"),("ethical-statement","Ethics approval and consent to participate"),("data-availability","Availability of data and materials"),("ai-disclosure","Declaration of AI-assisted language"),("author-contributions","Author contributions"),("conflict-of-interest","Competing Interests")).filter(((k,label))=>has(s(k)))
    for (k,label) in notes{heading(numbering:none,label);s(k)}
  }else if has(s("data-availability")){heading(numbering:none,[Availability of data and materials]);s("data-availability")}
  if has(s("bibliography")){
    heading(numbering:none,[References])
    render-bib(s("bibliography"),size:12pt,leading:8pt,entry-spacing:8pt)
  }
  if has(s("tables")){
    heading(numbering:none,[Tables])
    s("tables")
  }
  if has(s("figures")){
    heading(numbering:none,[Figures])
    s("figures")
  }
  if has(s("appendix")){
    heading(numbering:none,[Appendix])
    counter(heading).update(0)
    set heading(numbering:"A.1")
    s("appendix")
  }
  if has(s("supplementary")){
    heading(numbering:none,[Supplementary Material])
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    show figure.where(kind:image):set figure(numbering:n=>[S#n])
    show figure.where(kind:table):set figure(numbering:n=>[S#n])
    s("supplementary")
  }
  if not blind and has(s("author-biography")){
    heading(numbering:none,[Author Biography])
    s("author-biography")
  }
}
