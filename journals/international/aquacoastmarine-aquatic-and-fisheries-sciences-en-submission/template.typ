#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let ok(v)=v not in (none,"",[])
  let aa=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:aa.map(a=>a.name))
  set text(font:latin-serif,size:11pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:1.65pt,spacing:5.5pt,first-line-indent:(amount:12pt,all:false))
  let r(v,n:11pt,a:left,above:0pt,below:0pt,keep:false,j:false,lead:1.65pt)=block(width:100%,above:above,below:below,sticky:keep,{
    set par(justify:j,first-line-indent:0pt,leading:lead,spacing:lead)
    align(a,text(size:n,v))
  })
  set page(paper:"a4",margin:2cm,
    header:r([AQUACOASTMARINE: Journal of Aquatic and Fisheries Sciences],n:10.5pt,a:center),
    footer:context r(counter(page).display("1"),n:9pt,a:right))
  r(image("aquacoastmarine-masthead.png",width:100%,alt:"AQUACOASTMARINE: Journal of Aquatic and Fisheries Sciences"),a:center,below:9pt,keep:true)
  r(strong(meta.title),n:16pt,below:8pt,keep:true,j:true)
  if ok(g("title_id")){r(text(lang:"id",strong(g("title_id"))),n:16pt,below:8pt,keep:true,j:true)}
  if aa.len()>0{
    let unit(x)=if ok(x.at("name_en",default:"")){x.name_en}else{x.name}
    let each=aa.map(a=>a.affiliation_list.map(unit).filter(ok).dedup())
    let units=each.flatten().dedup()
    let ca=g("corresponding_author")
    r(strong(aa.enumerate().map(((i,x))=>{
      let marks=each.at(i).map(u=>str(units.position(z=>z==u)+1))
      if x.name==ca{marks.push("*")}
      [#x.name#(if marks.len()>0{super(marks.join(","))})]
    }).join(", ")),n:14pt,below:4pt,keep:true)
    for (i,u) in units.enumerate(){r([#super(str(i+1)) #u],n:10.5pt,below:2pt)}
    if ok(g("email")){r([*Corresponding Author:* #ca #link("mailto:"+g("email"),g("email"))],n:10pt,below:3pt)}
  }
  if ok(s("abstract")) or ok(g("abstract_id")) or meta.keywords_list.len()>0{
    let l={
      r(strong[ARTICLE INFO],n:9pt,below:7pt,keep:true)
      r([E-ISSN: 2829-1751],n:9pt,below:5pt)
    }
    let q={
      if ok(s("abstract")){r(strong[ABSTRACT],n:10pt,below:3pt,keep:true);r(s("abstract"),n:10pt,j:true,below:5pt)}
      if meta.keywords_list.len()>0{r([*Keywords:* #meta.keywords_list.join("; ")],n:10pt,below:7pt)}
      if ok(g("abstract_id")){r(strong[ABSTRAK],n:10pt,below:3pt,keep:true);r(text(lang:"id",g("abstract_id")),n:10pt,j:true,below:5pt)}
      if ok(g("keywords_id")){r([*Kata Kunci:* #g("keywords_id")],n:10pt)}
    }
    block(width:100%,above:10pt,below:11pt,{
      line(length:100%,stroke:.55pt)
      grid(columns:(136pt,1fr),gutter:7pt,inset:(x:5pt,y:6pt),align:left+top,l,q)
      line(length:100%,stroke:.55pt)
    })
  }
  set heading(numbering:"1.1.")
  show heading:h=>context {
    let t=if h.numbering==none {h.body}else{[#counter(heading).display(h.numbering) #h.body]}
    r(if h.level==1{strong(t)}else{emph(t)},above:11pt,below:4pt,keep:true)
  }
  set math.equation(numbering:"(1)")
  set figure(numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set block(above:12pt,below:12pt)
  show figure.caption:c=>context r([#strong([#c.supplement #c.counter.display(c.numbering).]) #c.body],a:if c.kind==table{left}else{center},above:4pt,below:4pt,keep:c.kind==table)
  show table:set table(inset:(x:4pt,y:3pt),stroke:none)
  show table.cell:set align(left+top)
  show table.cell:set par(justify:false,first-line-indent:0pt,leading:1.5pt)
  show table.cell.where(y:0):set table.cell(stroke:(top:.5pt,bottom:.5pt))
  if ok(s("body")){s("body")}
  if not meta.is_blind and ok(s("acknowledgements")){heading(level:1,numbering:none)[Acknowledgements];s("acknowledgements")}
  if ok(s("bibliography")){
    heading(level:1,numbering:none)[References]
    render-bib(s("bibliography"),size:11pt,leading:1.65pt,hanging-indent:.5in,entry-spacing:2pt)
  }
  if ok(s("appendix")){s("appendix")}
}
