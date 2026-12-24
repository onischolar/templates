#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let ok(v)=v not in ("",none,[])
  let aa=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:aa.map(a=>a.name))
  set text(font:latin-serif,lang:"en",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:28.35pt,all:true),leading:1.8pt,spacing:3pt)
  let r(v,n:12pt,a:left,above:0pt,below:0pt,keep:false,j:false,lead:1.8pt)=block(width:100%,above:above,below:below,sticky:keep,{
    set par(justify:j,first-line-indent:0pt,spacing:lead,leading:lead)
    align(a,text(size:n,v))
  })
  set page(paper:"a4",margin:2.5cm,
    header:context {if counter(page).get().first()>1{r([Dimensia: Jurnal Kajian Sosiologi #h(1fr) #counter(page).display("1")],n:10pt)}},
    footer:r(link("https://journal.uny.ac.id/index.php/dimensia/index","Laman Jurnal: Dimensia"),n:10pt))
  r(strong[Dimensia: Jurnal Kajian Sosiologi],below:3pt,keep:true)
  r([P-ISSN: 1978-192X | E-ISSN: 2654-9344],n:10pt,below:6pt,keep:true)
  line(length:100%,stroke:.6pt)
  r(strong(meta.title),n:14pt,a:center,above:18pt,below:9pt,keep:true)
  if aa.len()>0{
    let unit(u)=if ok(u.at("name_en",default:"")){u.name_en}else{u.name}
    let each=aa.map(a=>a.affiliation_list.map(unit).filter(ok).dedup())
    let units=each.flatten().dedup()
    let ca=g("corresponding_author")
    r(strong(aa.enumerate().map(((i,a))=>{
      let marks=each.at(i).map(u=>str(units.position(x=>x==u)+1))
      if a.name==ca{marks.push("*")}
      [#a.name#(if marks.len()>0{super(marks.join(","))})]
    }).join(", ")),a:center,below:3pt,keep:true)
    for (i,u) in units.enumerate(){r([#super(str(i+1)) #u],n:10pt,a:center,below:2pt)}
  }
  if ok(g("abstract_id")) or ok(s("abstract")) or meta.keywords_list.len()>0 {
    let l={
      r(strong[Article Information],below:7pt,keep:true)
      if ok(g("keywords_id")){r(strong[Kata kunci:],n:11pt,below:3pt,keep:true);r(g("keywords_id"),n:11pt,below:8pt)}
      if meta.keywords_list.len()>0{r(strong[Keywords:],n:11pt,below:3pt,keep:true);for k in meta.keywords_list {r(k,n:11pt)}}
      if aa.len()>0 and ok(g("email")) {
        r(strong[Corresponding Author],n:11pt,above:9pt,below:3pt,keep:true)
        if ok(g("corresponding_author")){r(g("corresponding_author"),n:10pt,below:1pt)}
        r(link("mailto:"+g("email"),g("email")),n:10pt,below:2pt)
      }
    }
    let q={
      if ok(g("abstract_id")){r(strong[Abstrak],n:11pt,below:4pt,keep:true);r(text(lang:"id",g("abstract_id")),n:10pt,j:true,below:7pt)}
      if ok(s("abstract")){r(strong[Abstract],n:11pt,below:4pt,keep:true);r(s("abstract"),n:10pt,j:true)}
    }
    block(width:100%,above:10pt,below:11pt,{
      line(length:100%,stroke:.5pt)
      grid(columns:(149pt,1fr),gutter:5pt,inset:(x:10pt,y:6pt),align:left+top,l,q)
      line(length:100%,stroke:.5pt)
    })
  }
  pad(x:14.17pt,{
    set heading(numbering:"1.1.")
    show heading:h=>context {
      let t=if h.numbering==none{h.body}else{[#counter(heading).display(h.numbering) #h.body]}
      r(if h.level==1{strong(upper(t))}else{strong(t)},above:9pt,below:4pt,keep:true)
    }
    set math.equation(numbering:"(1)")
    set figure(numbering:"1")
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.where(kind:image):set block(above:12pt,below:12pt)
    show figure.caption:c=>context r([#strong([#c.supplement #c.counter.display(c.numbering).]) #c.body],a:center,above:4pt,below:4pt,keep:c.kind==table)
    show table:set table(stroke:none,inset:(x:4pt,y:3pt))
    show table.cell:set align(left+top)
    show table.cell:set par(justify:false,first-line-indent:0pt,leading:1.8pt)
    show table.cell.where(y:0):set table.cell(stroke:(top:.5pt,bottom:.5pt))
    if ok(s("body")){s("body")}
    if not meta.is_blind and ok(s("acknowledgements")){heading(level:1,numbering:none)[Acknowledgements];s("acknowledgements")}
    if ok(s("bibliography")){
      heading(level:1,numbering:none)[References]
      render-bib(s("bibliography"),size:12pt,leading:1.8pt,hanging-indent:.5in,entry-spacing:3pt)
    }
    if ok(s("appendix")){s("appendix")}
  })
}
