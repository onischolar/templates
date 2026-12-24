#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let ok(v)=v not in (none,"",[])
  let aa=if meta.is_blind{()}else{meta.authors}
  let front=not meta.is_blind and g("output")=="front-page"
  set document(title:meta.title,author:aa.map(a=>a.name))
  set text(font:latin-serif,lang:"en",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:2pt,spacing:2pt,first-line-indent:(amount:28.35pt,all:true))
  let r(v,n:12pt,a:left,above:0pt,below:0pt,keep:false,j:false,lead:2pt)=block(width:100%,above:above,below:below,sticky:keep,{
    set par(justify:j,first-line-indent:0pt,leading:lead,spacing:lead)
    align(a,text(size:n,v))
  })
  let margin=(top:99.36pt,bottom:99.36pt,x:76.32pt)
  let unit(u)=if ok(u.at("name_en",default:"")){u.name_en}else{u.name}
  let each=aa.map(a=>a.affiliation_list.map(unit).filter(ok).dedup())
  let units=each.flatten().dedup()
  if front{
    set page(paper:"a4",margin:margin)
    r(strong[FRONT PAGE],a:center,below:10pt,keep:true)
    r([1. This sheet is separate from the manuscript.],n:10pt,below:3pt)
    r([2. Upload this metadata in Supplementary Files.],n:10pt,below:7pt)
    let fields=(
      ([Academic Discipline / Sub-Disciplines],g("discipline")),
      ([Type / Method / approach / paradigm],g("research_approach")),
      ([Author's Institution],units.enumerate().map(((i,u))=>[#(i+1). #u]).join(linebreak()))
    )
    set text(size:10pt)
    show table.cell:set align(left+top)
    show table.cell:set par(first-line-indent:0pt,justify:false)
    table(columns:(2fr,3fr),fill:(x,y)=>if x==0{rgb("#ded4e8")}else{none},stroke:.5pt,inset:(x:6pt,y:5pt),..fields.flatten())
  }else{
    set page(paper:"a4",margin:margin,
      header:context {if counter(page).get().first()>1{r([JBTI : Jurnal Bisnis : Teori dan Implementasi],n:10pt,a:center)}},
      footer:context r(counter(page).display("1"),n:10pt,a:right))
    r(strong[JBTI : Jurnal Bisnis : Teori dan Implementasi],n:20pt,a:center,below:5pt,keep:true)
    r(link("https://journal.umy.ac.id/index.php/bti/index"),n:10pt,a:center,below:6pt,keep:true)
    line(length:100%,stroke:.6pt)
    r(strong(meta.title),n:16pt,j:true,above:14pt,below:9pt,keep:true)
    if aa.len()>0{
      let ca=g("corresponding_author")
      r(strong(aa.enumerate().map(((i,a))=>{
        let marks=each.at(i).map(u=>str(units.position(x=>x==u)+1))
        if a.name==ca{marks.push("*")}
        [#a.name#(if marks.len()>0{super(marks.join(","))})]
      }).join(", ")),n:11pt,below:4pt,keep:true)
      if ok(g("email")){r(emph([Correspondence Author: #link("mailto:"+g("email"),g("email"))]),n:10pt,below:4pt)}
      for (i,u) in units.enumerate(){r([#super(str(i+1)) #u],n:10pt,below:2pt)}
    }
    if ok(s("abstract")) or meta.keywords_list.len()>0{
      let a=r(strong[I N D E X I N G],n:8pt,keep:true)
      let b={
        r(strong[A B S T R A C T],n:8pt,below:5pt,keep:true)
        if ok(s("abstract")){r(s("abstract"),n:9pt,j:true,below:5pt)}
        if meta.keywords_list.len()>0{r([*Keywords:* #meta.keywords_list.join("; ")],n:9pt)}
      }
      block(width:100%,above:9pt,below:12pt,{
        line(length:100%,stroke:.55pt)
        grid(columns:(103.5pt,1fr),gutter:13.5pt,inset:(x:4pt,y:5pt),align:left+top,a,b)
        line(length:100%,stroke:.55pt)
      })
    }
    set heading(numbering:none)
    show heading:h=>r(if h.level==1{strong(upper(h.body))}else if h.level==2{strong(h.body)}else{emph(h.body)},above:10pt,below:4pt,keep:true)
    set math.equation(numbering:"(1)")
    set figure(numbering:"1")
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.where(kind:image):set block(above:12pt,below:12pt)
    show figure.caption:c=>context r(strong([#c.supplement #c.counter.display(c.numbering). #c.body]),n:11pt,a:center,above:6pt,below:6pt,keep:c.kind==table)
    show table:set table(stroke:none,inset:(x:4pt,y:3pt))
    show table.cell:set align(left+top)
    show table.cell:set par(justify:false,first-line-indent:0pt,leading:1.8pt)
    show table.cell.where(y:0):set table.cell(stroke:(top:.5pt,bottom:.5pt))
    if ok(s("body")){s("body")}
    if not meta.is_blind and ok(s("acknowledgements")){heading(level:1)[Acknowledgment];s("acknowledgements")}
    if ok(s("bibliography")){
      heading(level:1)[References]
      render-bib(s("bibliography"),size:12pt,leading:2pt,hanging-indent:.5in,entry-spacing:3pt)
    }
    if ok(s("appendix")){s("appendix")}
  }
}
