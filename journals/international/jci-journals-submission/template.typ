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
  let journal=m("journal",default:"Journal of Clinical Investigation")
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
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading:set block(sticky:true,above:15.6pt,below:15.6pt)
  let major-break=m("article_type",default:"Research") not in ("Research Letter","Letter to the Editor")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,justify:false)
  show table:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set math.equation(numbering:"(1)")
  let field(label,value)=if has(value){block(width:100%,[#strong(label) #value])}
  if has(m("title")) or authors.len()>0{
    if has(m("title")){block(width:100%,below:15.6pt,strong(m("title")))}
    if not blind{
      if authors.len()>0{
        block(width:100%,below:15.6pt,authors.enumerate().map(((i,a))=>{
          let marks=units.at(i).map(u=>str(orgs.position(x=>x==u)+1))
          [#a.at("name",default:"")#if marks.len()>0{super(marks.join(","))}]
        }).join([, ]))
      }
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1))#u])}
      if has(s("equal-contribution")){s("equal-contribution")}
      field("Word count:",m("total_word_count"))
      field("Number of figures and tables:",m("figure_table_count"))
    }
  }
  let keys=("abstract-background","abstract-methods","abstract-results","abstract-conclusions","abstract-registration","abstract-funding")
  let labels=("Background.","Methods.","Results.","Conclusion.","Trial registration.","Funding.")
  let abs=has(s("abstract")) or keys.any(k=>has(s(k)))
  let kw=m("keywords_list",default:())
  if (has(m("title")) or authors.len()>0) and (abs or kw.len()>0 or has(s("body"))){pagebreak(weak:true)}
  if abs{
    block(sticky:true,strong([Abstract]))
    if has(s("abstract")){s("abstract")}
    for (i,k) in keys.enumerate(){if has(s(k)){field(labels.at(i),s(k))}}
  }
  if kw.len()>0{field("Keywords:",kw.join(", "))}
  if has(s("graphical-abstract")){
    block(sticky:true,strong([Graphical Abstract]))
    {
      show figure.where(kind:image):set figure(numbering:none)
      s("graphical-abstract")
    }
  }
  let body=s("body")
  let data=s("data-availability")
  let code=s("code-availability")
  let availability()={
    if has(s("statistics")){field("Statistics.",s("statistics"))}
    if has(s("ethical-statement")){field("Study approval.",s("ethical-statement"))}
    if has(data){field("Data availability.",data)}
    if has(code){field("Supporting analytic code.",code)}
  }
  // Preserve the body elements and their labels; insert availability after the Methods section.
  let plain(c)={
    if c.func()==text{c.text}
    else if c.has("children"){c.children.map(plain).join("")}
    else{""}
  }
  if has(body){
    set par(spacing: 24.6pt)
    show heading: set block(above: 31pt, below: 15.6pt)
    show heading.where(level:1): it=>{if major-break{pagebreak(weak:true)};it}
    if abs or kw.len()>0{v(15.6pt)}
    if has(data) or has(code) or has(s("statistics")) or has(s("ethical-statement")) or has(s("sex-as-variable")){
      let children=if body.has("children"){body.children}else{(body,)}
      let start=children.position(x=>x.func()==heading and x.at("depth",default:1)==1 and lower(plain(x.body)) in ("methods","materials and methods","patients and methods"))
      let stop=if start==none{children.len()}else{
        let next=children.enumerate().find(((i,x))=>i>start and x.func()==heading and x.at("depth",default:1)==1)
        if next==none{children.len()}else{next.first()}
      }
      for (i,c) in children.enumerate(){
        if i==stop{availability()}
        c
        if i==start and has(s("sex-as-variable")){field("Sex as a biological variable.",s("sex-as-variable"))}
      }
      if start==none and has(s("sex-as-variable")){field("Sex as a biological variable.",s("sex-as-variable"))}
      if stop==children.len(){availability()}
    }else{body}
  }else{availability()}
  if not blind and (has(s("author-contributions")) or has(s("ai-disclosure")) or has(s("conflict-of-interest")) or has(s("funding")) or has(s("acknowledgements")) or contacts.len()>0 or has(m("correspondence_address")) or has(m("correspondence_phone"))){
    if major-break{pagebreak(weak:true)}
    heading(numbering:none,[Manuscript Information])
    if has(s("author-contributions")){field("Author contributions.",s("author-contributions"))}
    if has(s("ai-disclosure")){field("AI disclosure.",s("ai-disclosure"))}
    if has(s("conflict-of-interest")){field("Conflict of interest.",s("conflict-of-interest"))}
    if has(s("funding")){field("Funding.",s("funding"))}
    if has(s("acknowledgements")){field("Acknowledgments.",s("acknowledgements"))}
    for a in contacts{
        let i=authors.position(x=>x==a)
        let addr=m("correspondence_address")
        let bits=(a.at("name",default:""),if has(addr){addr}else{units.at(i).join(", ")}).filter(has)
        field("Address for correspondence:",[#bits.join(", ")#if has(a.at("email",default:"")){[. Email: #a.email]}])
      }
      if contacts.len()==0{field("Address for correspondence:",m("correspondence_address"))}
      field("Corresponding telephone:",m("correspondence_phone"))
  }
  if has(s("bibliography")){
    if major-break{pagebreak(weak:true)}
    heading(numbering:none,[References])
    render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)
  }
  if has(s("tables")){
    show figure.where(kind:table): it=>{pagebreak(weak:true);it}
    s("tables")
  }
  if has(s("figure-legends")){if major-break{pagebreak(weak:true)};heading(numbering:none,[Figure Legends]);s("figure-legends")}
  if has(s("figures")){if major-break{pagebreak(weak:true)};heading(numbering:none,[Figures]);s("figures")}
  if has(s("appendix")){
    if major-break{pagebreak(weak:true)}
    heading(numbering:none,[Appendix])
    counter(heading).update(0)
    set heading(numbering:"A.1")
    s("appendix")
  }
  if has(s("supplementary")){
    pagebreak(weak:true)
    heading(numbering:none,[Supplemental Material])
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    show figure.where(kind:image):set figure(supplement:[Supplemental Figure],numbering:n=>[S#n])
    show figure.where(kind:table):set figure(supplement:[Supplemental Table],numbering:n=>[S#n])
    s("supplementary")
  }
}
