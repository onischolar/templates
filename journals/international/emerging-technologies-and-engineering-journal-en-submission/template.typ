#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let ok(v)=v not in (none,"",[])
  let aa=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:aa.map(a=>a.name))
  set text(font:latin-serif,lang:"en",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:28.35pt,all:false),leading:1.8pt,spacing:5pt)
  let r(v,n:12pt,a:left,above:0pt,below:0pt,sticky:false,j:false,lead:1.8pt)=block(width:100%,above:above,below:below,sticky:sticky,{
    set par(justify:j,first-line-indent:0pt,leading:lead,spacing:lead)
    align(a,text(size:n,v))
  })
  set page(paper:"a4",margin:(top:70.9pt,bottom:56.7pt,x:42.55pt),
    footer:context r([Emerging Technologies and Engineering Journal. #link("https://engiscience.com/index.php/etej") #h(1fr) #counter(page).display("1")],n:8pt)
  )
  r(strong[Emerging Technologies and Engineering Journal],n:13pt,a:center,below:6pt,sticky:true)
  line(length:100%,stroke:.7pt)
  r([Research Article],above:16pt,below:5pt,sticky:true)
  r(strong(meta.title),n:14pt,a:center,below:9pt,sticky:true)
  if aa.len()>0{
    let unit(x)=if ok(x.at("name_en",default:"")){x.name_en}else{x.name}
    let each=aa.map(a=>a.affiliation_list.map(unit).filter(ok).dedup())
    let units=each.flatten().dedup()
    let ca=g("corresponding_author")
    r(strong(aa.enumerate().map(((i,a))=>{
      let marks=each.at(i).map(u=>str(units.position(x=>x==u)+1))
      if a.name==ca { marks.push("*") }
      [#a.name#(if marks.len()>0 {super(marks.join(","))})]
    }).join(", ")),a:center,below:5pt,sticky:true)
    for (i,x) in units.enumerate(){r([#super(str(i+1)) #x],n:10pt,below:2pt)}
    if ok(g("email")){r([*Corresponding Author:* #ca, #link("mailto:"+g("email"),g("email"))],n:10pt,above:4pt,below:3pt)}
  }
  if ok(s("abstract")) or meta.keywords_list.len()>0{
    let l={
      if meta.keywords_list.len()>0 {
        r(strong[Article Info],below:4pt,sticky:true)
        r(strong[Keywords],n:10pt,below:3pt,sticky:true)
        for k in meta.keywords_list { r(k,n:10pt,below:2pt) }
      }
    }
    let q={
      if ok(s("abstract")){r(strong[Abstract],below:4pt,sticky:true);r(s("abstract"),n:10pt,j:true,lead:3pt)}
    }
    block(width:100%,above:10pt,below:13pt,{
      line(length:100%,stroke:.55pt)
      grid(columns:(105pt,1fr),gutter:7pt,inset:(x:5pt,y:5pt),align:left+top,l,q)
      line(length:100%,stroke:.55pt)
    })
  }
  set heading(numbering:"1.1.")
  show heading:h=>context {
    let body=if h.numbering==none {h.body}else{[#counter(heading).display(h.numbering) #h.body]}
    r(if h.level < 3{strong(body)}else{emph(body)},above:9pt,below:4pt,sticky:true)
  }
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true):set block(above:6pt,below:6pt)
  set figure(numbering:"1")
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set block(above:12pt,below:12pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:c=>context {
    let cc=[#strong([#c.supplement #c.counter.display(c.numbering).]) #c.body]
    if c.kind==table {
      r(pad(left:21.25pt,right:21.25pt,cc),above:4pt,below:5pt,sticky:true)
    }else{r(cc,a:center,above:4pt,below:4pt)}
  }
  show table:set table(inset:(x:5pt,y:3pt),stroke:none)
  show table.cell:set align(left+top)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:1.8pt)
  show table.cell.where(y:0):set table.cell(stroke:(top:.5pt,bottom:.5pt))
  if ok(s("body")){s("body")}
  if not meta.is_blind and ok(s("acknowledgements")){r([*Acknowledgement:* #s("acknowledgements")],above:8pt,j:true)}
  if not meta.is_blind and ok(g("funding")){r([*Funding:* #g("funding")],above:6pt,j:true)}
  let dec=(("conflict",[Declaration of Competing Interest]),("ethics",[Research involving human/animal participants]))
  if not meta.is_blind{
    for (k,l) in dec{if ok(g(k)){r([#strong(l): #g(k)],above:6pt,j:true)}}
  }
  if ok(s("bibliography")){
    heading(level:1,numbering:none)[References]
    render-bib(s("bibliography"),size:10pt,leading:1.6pt,hanging-indent:20pt,entry-spacing:2pt)
  }
  if ok(s("appendix")){s("appendix")}
}
