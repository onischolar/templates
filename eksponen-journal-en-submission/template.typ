#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let ok(v) = v not in ("", none, [])
  let aa = if meta.is_blind { () } else { meta.authors }
  set document(title: meta.title, author: aa.map(a=>a.name))
  let title-words = meta.title.split(" ")
  let short-title = title-words.slice(0,calc.min(5,title-words.len())).join(" ")
  set page(paper: "a4", margin: 65.2pt,
    header: context if counter(page).get().first() > 1 {
      align(right, block(width:100%, {
        set text(font:latin-serif,size:10pt)
        set par(leading:1.5pt,first-line-indent:0pt,justify:false)
        if aa.len()>0 {[#aa.first().name#(if aa.len()>1{[ et al.]})];linebreak()}
        [#short-title#(if title-words.len()>5{[…]})]
      }))
    },
    footer: context align(right, text(font:latin-serif,size:10pt,
      if counter(page).get().first()==1 {[Jurnal Eksponen]} else{counter(page).display("1")}))
  )
  set text(font: latin-serif, size: 12pt, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: 1.8pt, spacing: 1.8pt, first-line-indent: (amount: 28.35pt, all: true))
  let r(v,n:12pt,a:left,above:0pt,below:0pt,keep:false,j:false,lead:1.8pt)=block(width:100%,above:above,below:below,sticky:keep,{
    set par(justify:j,first-line-indent:0pt,leading:lead,spacing:lead)
    align(a,text(size:n,v))
  })
  r(strong[EKSPONEN],n:19pt,a:center,below:4pt,keep:true)
  r([P-ISSN: 2085-966X | E-ISSN: 2657-1552],n:10pt,a:center,below:7pt,keep:true)
  r(link("https://jurnal.umko.ac.id/index.php/eksponen"),n:10pt,a:center,below:2pt,keep:true)
  line(length:100%,stroke:.7pt)
  r(strong(meta.title),n:15pt,a:center,above:18pt,below:10pt,keep:true)
  if aa.len()>0 {
    let unit(u)=if ok(u.at("name_en",default:"")){u.name_en}else{u.name}
    let each=aa.map(a=>a.affiliation_list.map(unit).filter(ok).dedup())
    let units=each.flatten().dedup()
    let markers(i)=each.at(i).map(u=>str(units.position(z=>z==u)+1)).join(",")
    let ca=g("corresponding_author")
    r(strong(aa.enumerate().map(((i,x))=>[#x.name#(if ok(markers(i)){super(markers(i))})#(if x.name==ca{super("*")})]).join(", ")),n:10pt,a:center,below:2pt,keep:true)
    let emails=aa.map(x=>x.at("email",default:"")).filter(ok)
    if emails.len()>0{r(emails.map(x=>link("mailto:"+x,x)).join(", "),n:10pt,a:center,below:2pt)}
    for (i,u) in units.enumerate(){r([#super(str(i+1))#u],n:10pt,a:center,below:2pt)}
    if ok(g("email")){r([*Correspondence:* #link("mailto:"+g("email"),g("email"))],n:10pt,a:center,below:3pt)}
  }
  if ok(s("abstract")) or ok(g("abstract_id")) or meta.keywords_list.len()>0 or ok(g("keywords_id")) {
    let left-panel={
      if ok(s("abstract")) {
        r(strong[Abstract],n:11pt,a:center,below:4pt,keep:true)
        r(s("abstract"),n:10pt,j:true,below:8pt)
      }
      if ok(g("abstract_id")) {
        r(strong[Abstrak],n:11pt,a:center,below:4pt,keep:true)
        r(text(lang:"id",g("abstract_id")),n:10pt,j:true)
      }
    }
    let right-panel={
      if meta.keywords_list.len()>0 {
        r(strong[Keywords:],n:10pt,below:3pt,keep:true)
        r(meta.keywords_list.join(", "),n:10pt,below:7pt)
      }
      if ok(g("keywords_id")){
        r(strong[Kata Kunci:],n:10pt,below:3pt,keep:true)
        r(text(lang:"id",g("keywords_id")),n:10pt)
      }
    }
    block(width:100%,above:11pt,below:13pt,{
      line(length:100%,stroke:.55pt)
      grid(columns:(2.2fr,1fr),gutter:9pt,align:left+top,inset:(x:6pt,y:5pt),left-panel,right-panel)
      line(length:100%,stroke:.55pt)
    })
  }
  set heading(numbering:none)
  show heading: h=>r(if h.level==1{strong(upper(h.body))}else if h.level==2{strong(h.body)}else{emph(h.body)},above:10pt,below:4pt,keep:true)
  set figure(numbering:"1")
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set block(above:12pt,below:12pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:c=>context r(strong([#c.supplement #c.counter.display(c.numbering). #c.body]),n:11pt,a:center,above:4pt,below:4pt,keep:c.kind==table)
  show table:set table(stroke:none,inset:(x:5pt,y:3pt))
  show table:t=>text(size:11pt,t)
  show table.cell:set align(left+top)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:1.8pt)
  show table.cell.where(y:0):set table.cell(stroke:(top:.55pt,bottom:.55pt))
  if ok(s("body")) {s("body")}
  if not meta.is_blind and ok(s("acknowledgements")){heading(level:1)[Acknowledgments];s("acknowledgements")}
  if ok(s("bibliography")){
    heading(level:1)[References]
    render-bib(s("bibliography"),size:12pt,leading:1.8pt,hanging-indent:28.35pt,entry-spacing:2pt)
  }
  if ok(s("appendix")){s("appendix")}
}
