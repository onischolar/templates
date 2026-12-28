#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let ok(v)=v not in ("",none,[])
  let aa=if meta.is_blind{()}else{meta.authors}
  let mode=g("output")
  let named=not meta.is_blind
  let cover=mode!="review"
  let main=mode!="title-page"
  let literal-title=meta.title
  set document(title:literal-title,author:aa.map(a=>a.name))
  let margins=(top:3.5cm,bottom:2.5cm,x:2cm)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:1.8pt,spacing:1.8pt,first-line-indent:(amount:1cm,all:true))
  let r(v,n:12pt,a:left,above:0pt,below:0pt,keep:false,j:false,lead:1.8pt)=block(width:100%,above:above,below:below,sticky:keep,{
    set par(justify:j,leading:lead,spacing:lead,first-line-indent:0pt)
    align(a,text(size:n,v))
  })
  let titles()={
    r(strong(literal-title),n:14pt,j:true,below:6pt,keep:true)
    if ok(g("title_id")) {r(text(lang:"id",g("title_id")),j:true,below:8pt,keep:true)}
  }
  let author-details()={
    let unit(u)=if ok(u.at("name_en",default:"")){u.name_en}else{u.name}
    let each=aa.map(a=>a.affiliation_list.map(unit).filter(ok).dedup())
    let units=each.flatten().dedup()
    let ca=g("corresponding_author")
    r(strong(aa.enumerate().map(((i,a))=>{
      let marks=if units.len()>1{each.at(i).map(u=>str(units.position(x=>x==u)+1))}else{()}
      if a.name==ca {marks.push("*")}
      [#a.name#(if marks.len()>0 {super(marks.join(","))})]
    }).join(", ")),above:5pt,below:5pt,keep:true)
    for (i,u) in units.enumerate(){r(if units.len()>1{[#super(str(i+1)) #u]}else{u},n:10pt,below:3pt)}
    if ok(ca) or ok(g("email")) or ok(g("phone")){
      r(strong[Correspondence:],n:10pt,above:12pt,below:3pt,keep:true)
      if ok(ca){r(ca,n:10pt,below:2pt)}
      if ok(g("email")){r(link("mailto:"+g("email"),g("email")),n:10pt,below:2pt)}
      if ok(g("phone")){r(g("phone"),n:10pt,below:2pt)}
    }
    if ok(g("word_count")){r([*Word count:* #g("word_count")],n:10pt,above:8pt)}
  }
  if cover{
    set page(paper:"a4",margin:margins)
    titles()
    if named{author-details()}
  }
  if main{
    if cover{pagebreak(weak:true)}
    set page(paper:"a4",margin:margins,columns:2,
      header:r([Jurnal Ecopsy #h(1fr) eISSN: 2354-7634],n:8pt),
      footer:context r(counter(page).display("1"),n:10pt,a:center))
    if cover{counter(page).update(1)}
    set columns(gutter:1cm)
    place(top+center,scope:"parent",float:true,clearance:6pt,block(width:100%,{
      titles()
      if named and not cover{author-details()}
      let body={
        if ok(s("abstract")){r(strong[ABSTRACT],n:10pt,below:3pt,keep:true);r(emph(s("abstract")),n:10pt,j:true,below:5pt)}
        if meta.keywords_list.len()>0{r([*Keywords:* #meta.keywords_list.join("; ")],n:10pt,below:6pt)}
        if ok(g("abstract_id")){r(strong[ABSTRAK],n:10pt,below:3pt,keep:true);r(emph(text(lang:"id",g("abstract_id"))),n:10pt,j:true,below:5pt)}
        if ok(g("keywords_id")){r([*Kata Kunci:* #g("keywords_id")],n:10pt)}
      }
      if body != [] {block(width:100%,above:4pt,below:8pt,pad(left:100pt,body))}
    }))
    set heading(numbering:none)
    show heading:h=>r(if h.level==1{strong(upper(h.body))}else{strong(h.body)},a:if h.level==1{center}else{left},above:8pt,below:4pt,keep:true)
    set math.equation(numbering:"(1)")
    show ref:r=>context {
      let e=r.element
      if e!=none and e.func()==math.equation and e.block {
        let loc=e.location()
        let n=counter(math.equation).at(loc).first()
        let supp=if r.supplement==auto{[Equation]}else{r.supplement}
        link(loc,[#supp~(#n)])
      }else{r}
    }
    set figure(numbering:"1")
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.where(kind:image):set block(above:12pt,below:12pt)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.caption:c=>context r([#strong([#c.supplement #c.counter.display(c.numbering).]) #c.body],a:if c.kind==table{left}else{center},above:4pt,below:4pt,keep:c.kind==table)
    show table:set table(stroke:none,inset:(x:3pt,y:2pt))
    show table:t=>text(size:10pt,t)
    show table.cell:set align(left+top)
    show table.cell:set par(justify:false,leading:1.6pt,first-line-indent:0pt)
    show table.cell.where(y:0):set table.cell(stroke:(top:.5pt,bottom:.5pt))
    if ok(s("body")){s("body")}
    if named and ok(s("acknowledgements")){heading(level:1)[Acknowledgement];s("acknowledgements")}
    if ok(g("blind_declarations")){heading(level:1)[Declarations];r(g("blind_declarations"),j:true)}
    if ok(s("bibliography")){
      heading(level:1)[References]
      render-bib(s("bibliography"),size:12pt,leading:1.8pt,hanging-indent:1cm,entry-spacing:1.8pt)
    }
    if ok(s("appendix")){s("appendix")}
  }
}
