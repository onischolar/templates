#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let ok(v)=v not in (none,"",[])
  let id=g("manuscript_language")=="id"
  let aa=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:aa.map(a=>a.name))
  set page(paper:"a4",margin:1in,footer:context align(right,text(font:latin-serif,size:10pt,counter(page).display("1"))))
  set text(font:latin-serif,size:12pt,lang:if id{"id"}else{"en"},top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:30pt,all:true),leading:1.8pt,spacing:7.8pt)
  let r(v,n:12pt,a:left,above:0pt,below:0pt,keep:false,j:false,lead:1.8pt)=block(width:100%,above:above,below:below,sticky:keep,{
    set par(justify:j,first-line-indent:0pt,leading:lead,spacing:lead)
    align(a,text(size:n,v))
  })
  r(strong(meta.title),n:14pt,a:center,below:10pt,keep:true)
  if aa.len()>0{
    let unit(u)=if not id and ok(u.at("name_en",default:"")){u.name_en}else{u.name}
    let each=aa.map(a=>a.affiliation_list.map(unit).filter(ok).dedup())
    let units=each.flatten().dedup()
    r(strong(aa.enumerate().map(((i,a))=>{
      let n=if units.len()>1{each.at(i).map(u=>str(units.position(x=>x==u)+1)).join(",")}else{""}
      [#a.name#(if ok(n){super(n)})]
    }).join(", ")),a:center,below:4pt,keep:true)
    for (i,u) in units.enumerate(){r(if units.len()>1{[#super(str(i+1)) #u]}else{u},n:9pt,a:center,below:2pt)}
    if ok(g("email")){r(link("mailto:"+g("email"),g("email")),n:9pt,a:center,below:3pt)}
  }
  if ok(s("abstract")){
    r(strong(if id{[Abstrak]}else{emph[Abstract]}),n:11pt,a:center,above:8pt,below:5pt,keep:true)
    r(s("abstract"),n:11pt,j:true,below:4pt)
  }
  if meta.keywords_list.len()>0{
    r(emph([#strong(if id{[Kata kunci:]}else{[Keywords:]}) #meta.keywords_list.join("; ")]),n:11pt,below:7pt)
  }
  if id and ok(g("abstract_en")){
    r(strong(emph[Abstract]),n:11pt,a:center,above:8pt,below:5pt,keep:true)
    r(text(lang:"en",g("abstract_en")),n:11pt,j:true,below:4pt)
  }
  if id and ok(g("keywords_en")){
    r(emph([*Keywords:* #g("keywords_en")]),n:11pt,below:6pt)
  }
  set heading(numbering:none)
  show heading:h=>r(if h.level==1{strong(upper(h.body))}else{strong(h.body)},above:12pt,below:5pt,keep:true)
  set math.equation(numbering:"(1)")
  set figure(numbering:"1")
  show figure.where(kind:table):set figure(supplement:if id{[Tabel]}else{[Table]})
  show figure.where(kind:image):set figure(supplement:if id{[Figur]}else{[Figure]})
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:image):set block(above:12pt,below:12pt)
  show figure.caption:c=>context r(strong([#c.supplement #c.counter.display(c.numbering). #c.body]),n:11pt,a:center,above:5pt,below:5pt,keep:c.kind==table)
  show table:set table(stroke:none,inset:(x:4pt,y:3pt))
  show table:t=>text(size:11pt,t)
  show table.cell:set align(left+top)
  show table.cell:set par(justify:false,first-line-indent:0pt,leading:1.8pt)
  show table.cell.where(y:0):set align(center+top)
  show table.cell.where(y:0):set table.cell(stroke:(top:.5pt,bottom:.5pt))
  if ok(s("body")){s("body")}
  if not meta.is_blind and ok(s("acknowledgements")){heading(level:1,if id{[Ucapan Terima Kasih]}else{[Acknowledgements]});s("acknowledgements")}
  if ok(s("bibliography")){
    heading(level:1,if id{[Daftar Pustaka]}else{[References]})
    render-bib(s("bibliography"),size:12pt,leading:1.8pt,hanging-indent:.5in,entry-spacing:3pt)
  }
  if ok(s("appendix")){s("appendix")}
}
