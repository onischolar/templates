#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(k, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  let title = if has(meta.title) { meta.title } else { "Manuscript" }
  set document(title: title, author: a.map(x => x.name))
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let marks(x) = units(x).map(u=>str(orgs.position(v=>v.name==u.name)+1)).join(",")
  let enname(x) = x.at("name_en", default: "")
  let en-authors = a.filter(x => has(enname(x)))
  let enunit(x) = if has(x.at("name_en", default: "")) { x.name_en } else { x.name }
  let sec(k, label) = {
    if has(s(k)) {
      heading(numbering:none,outlined:false,level:1,label)
      s(k)
    }
  }
  let bib(label, size, lead) = {
    if has(s("bibliography")) {
      heading(numbering:none,outlined:false,level:1,label)
      render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:12pt)
    }
  }
  let contact() = {
    if not meta.is_blind {
      let val = g("correspondence")
      if has(val) { block(width:100%,val) }
      if has(s("contact-details")) { s("contact-details");parbreak() }
      for x in a {
        if has(x.at("email", default:"")) {
          block(width:100%,x.email)
        }
      }
    }
  }

  set page(paper:"a4",margin:(top:19mm,bottom:24mm,x:20mm),columns:2,numbering:"1",number-align:center)
  set columns(gutter:6mm)
  set text(font:zh-serif,size:10pt,lang:"ja",top-edge:1em,bottom-edge:0pt)
  set par(leading:5pt,spacing:5pt,first-line-indent:(amount:1em,all:true),justify:true)
  set heading(numbering:"1.1")
  show heading: set text(font:zh-strong,weight:"bold",size:10pt)
  show heading: set par(first-line-indent:0pt,justify:false,leading:3pt)
  show heading: set block(sticky:true,above:10pt,below:5pt)

  show heading.where(level:1):set text(size:11pt)
  show heading.where(level:1):set block(above:13pt,below:8pt)
  set heading(numbering: (..n)=>if n.pos().len()==1{numbering("1.",..n.pos())}else if n.pos().len()==2{numbering("(1)",n.pos().last())}else if n.pos().len()==3{numbering("a)",n.pos().last())}else{numbering("i)",n.pos().last())})
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption: set text(size:9pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:9pt)
  show table.cell: set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  set table(inset: (x:3pt,y:3pt))
  show footnote.entry: set text(size:8pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:2pt)

  show figure.where(kind:image):set figure(supplement:[図])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.caption: set align(left)
  if has(meta.title) or a.len()>0 or has(s("abstract")) {
    place(top,scope:"parent",float:true,{
      set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
      pad(x:10mm,{
        if has(meta.title) {block(width:100%,above:10mm,below:15mm,align(center,text(font:zh-strong,size:20pt,weight:"bold",meta.title)))}
        if a.len()>0 {
          block(width:100%,below:5mm,align(center,text(size:12pt,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}]).join([・]))))
          for (i,u) in orgs.enumerate() {block(width:100%,align(center,text(size:9pt,[#super(str(i+1)) #u.name])))}
          for x in a.filter(x=>has(x.at("email",default:""))) {block(width:100%,align(center,text(size:9pt,[E-mail: #x.email])))}
        }
        if not meta.is_blind and (has(g("correspondence")) or has(s("contact-details"))) {
          block(width:100%,align(center,text(size:9pt,{if has(g("correspondence")){g("correspondence");parbreak()};s("contact-details")})))
        }
        if has(s("abstract")) {block(width:100%,above:10mm,below:5mm,text(size:9pt,s("abstract")))}
        if meta.keywords_list.len()>0 {block(width:100%,below:10mm,text(size:10pt,style:"italic",[#strong[Key Words:] #meta.keywords_list.join(", ")]))}
      })
    })
  }
  s("body")
  sec("acknowledgements",[謝辞])
  if has(s("appendix")) {s("appendix")}
  bib([参考文献],9pt,3pt)
  if has(g("title_en")) or has(s("abstract-en")) or en-authors.len()>0 {
    place(bottom,scope:"parent",float:true,{
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
      if has(g("title_en")){block(width:100%,above:10mm,below:8pt,align(center,text(size:12pt,weight:"bold",upper(g("title_en")))))}
      if en-authors.len()>0{block(width:100%,above:6pt,below:6pt,align(center,text(size:11pt,en-authors.map(enname).join(", "))))}
      if has(s("abstract-en")) {block(width:100%,above:6pt,{set text(font:latin-serif,lang:"en");s("abstract-en")})}
    })
  }
}
