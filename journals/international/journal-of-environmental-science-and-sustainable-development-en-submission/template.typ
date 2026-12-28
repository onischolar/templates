#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let ok(v)=v not in (none,"",[])
  let aa=if meta.is_blind {()}else{meta.authors}
  let mode=g("output")
  let named=not meta.is_blind
  let cover=mode!="review"
  let main=mode!="title-page"
  set document(title:meta.title,author:aa.map(a=>a.name))
  set text(font:latin-serif,lang:"en",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:2pt,spacing:4pt,first-line-indent:0pt)
  let r(v,n:12pt,a:left,above:0pt,below:0pt,keep:false,j:false,lead:2pt)=block(width:100%,above:above,below:below,sticky:keep,{
    set par(justify:j,first-line-indent:0pt,leading:lead,spacing:lead)
    align(a,text(size:n,v))
  })
  if cover{
    set page(paper:"a4",margin:2cm)
    r(strong(meta.title),a:center,above:8pt,below:12pt,keep:true)
    if named{
    let ca=g("corresponding_author")
    let unit(u)=if ok(u.at("name_en",default:"")){u.name_en}else{u.name}
    let each=aa.map(a=>a.affiliation_list.map(unit).filter(ok).dedup())
    let units=each.flatten().dedup()
    r(strong(aa.enumerate().map(((i,a))=>{
      let marks=if units.len()>1{each.at(i).map(u=>str(units.position(x=>u==x)+1))}else{()}
      if ca==a.name {marks.push("*")}
      [#a.name#(if marks.len()>0{super(marks.join(","))})]
    }).join(", ")),a:center,below:6pt)
    for (i,u) in units.enumerate(){r(if units.len()>1{[#super(str(i+1)) #u]}else{u},a:center,below:3pt)}
    if ok(g("email")){r([*Corresponding author:* #link("mailto:"+g("email"),g("email"))],above:6pt)}
    if aa.len()>0{
      r(strong[Authors Information],above:8pt,below:4pt,keep:true)
      let metrics=g("author_metrics").split("\n").map(x=>x.split("|").map(y=>y.replace(regex("^\\s+|\\s+$"),""))).filter(x=>x.len()==3)
      let cells=aa.enumerate().map(((i,a))=>{
        let m=metrics.find(x=>x.first()==a.name)
        let mail=a.at("email",default:"")
        let sc=if m==none{""}else{m.at(1)}
        let hi=if m==none{""}else{m.at(2)}
        (str(i+1),a.name,if ok(mail){link("mailto:"+mail,mail)}else{[]},if ok(sc){link(sc,[Scopus profile])}else{[]},hi)
      }).flatten()
      set text(size:10pt)
      show table.cell:set align(left+top)
      show table.cell:set par(justify:false,first-line-indent:0pt)
      table(columns:(.42fr,1.3fr,1.5fr,1.08fr,.65fr),inset:(x:4pt,y:4pt),stroke:.45pt,table.header([No],[Author Name],[Email],[Link ID Scopus],[H-Index]),..cells)
    }
    if ok(s("acknowledgements")){r(strong[Acknowledgement],above:10pt,below:4pt,keep:true);r(s("acknowledgements"),j:true)}
    for (k,l) in (("contributions",[Author Contribution]),("funding",[Funding]),("ethics",[Ethical Clearance Number]),("consent",[Informed Consent Statement]),("data_availability",[Data Availability Statement]),("conflict",[Conflicts of Interest])){
      if ok(g(k)){r(strong(l),above:8pt,below:4pt,keep:true);r(g(k),j:true)}
    }
    }
  }
  if main{
    if cover{pagebreak(weak:true)}
    set page(paper:"a4",margin:2cm,header:r([Journal of Environmental Science and Sustainable Development],n:11pt))
    set par.line(numbering:n=>text(size:11pt,str(n)),number-clearance:12pt,number-margin:left,number-align:right)
    if cover{counter(par.line).update(0)}
    v(35pt,weak:false)
    r(strong(meta.title),a:center,below:10pt,keep:true)
    if named and not cover{
      r(strong(aa.map(a=>a.name).join(", ")),a:center,below:6pt)
      for u in aa.map(a=>a.affiliation_list.map(x=>if ok(x.at("name_en",default:"")){x.name_en}else{x.name})).flatten().filter(ok).dedup(){r(u,a:center,below:3pt)}
    }
    if ok(s("abstract")){r(strong[Abstract],below:4pt,keep:true);r(s("abstract"),j:true,below:4pt)}
    if meta.keywords_list.len()>0{r([*Keywords:* #meta.keywords_list.sorted(key: lower).join("; ")],below:6pt)}
    set heading(numbering:"1.1.")
    show heading:h=>context{
      let t=if h.numbering==none{h.body}else{[#counter(heading).display(h.numbering) #h.body]}
      r(if h.level==1{strong(t)}else{emph(t)},above:9pt,below:4pt,keep:true)
    }
    set math.equation(numbering:"(1)")
    set figure(numbering:"1")
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.where(kind:image):set block(above:12pt,below:12pt)
    show figure.caption:c=>context r([#strong([#c.supplement #c.counter.display(c.numbering).]) #c.body],a:if c.kind==table{left}else{center},above:4pt,below:4pt,keep:c.kind==table)
    show table:set table(stroke:none,inset:(x:4pt,y:3pt))
    show table.cell:set align(left+top)
    show table.cell:set par(justify:false,first-line-indent:0pt,leading:1.8pt)
    show table.cell.where(y:0):set table.cell(stroke:(top:.5pt,bottom:.5pt))
    if ok(s("body")){s("body")}
    if ok(s("bibliography")){
      heading(level:1,numbering:none)[References]
      render-bib(s("bibliography"),size:12pt,leading:2pt,hanging-indent:.5in,entry-spacing:3pt)
    }
    if ok(s("appendix")){s("appendix")}
  }
}
