#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k) = slots.at(k,default:[])
  let g(k,d:"") = meta.at(k,default:d)
  let has(x) = x not in (none,"",[],[ ])
  let authors = if meta.is_blind {()} else {meta.authors}
  let affiliations(a) = a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(u=>u!="").dedup()
  let units = authors.map(affiliations).flatten().dedup()
  let marks(a) = affiliations(a).map(u=>str(units.position(x=>x==u)+1)).join(",")
  let contacts = authors.filter(a=>a.at("corresponding",default:false))
  set document(title:if has(meta.title){meta.title}else{"Untitled manuscript"},author:authors.map(a=>a.name))
  let sec(k,title) = {
    if has(s(k)) {
      heading(level:1, numbering:none, outlined:false,title)
      s(k)
    }
  }
  let bib(size:10pt,lead:3pt) = {
    if has(s("bibliography")) {
      heading(level:1,numbering:none,outlined:false)[References]
      render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:1.5em)
    }
  }

  set page(paper:"a4",margin:(left:166.9pt,right:42.5pt,top:75pt,bottom:75pt),numbering:"1",number-align:bottom+right)

  set text(font:latin-sans,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:true)
  set par(first-line-indent:0pt,leading:2pt,spacing:9pt,justify:true)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:10pt)
  show heading:set block(above:12pt,below:5pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(inset:(x:3pt,y:4pt))
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)

  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:1):set block(above:16pt,below:9pt)
  if has(meta.title) {
    v(50pt)
    block(above:0pt,below:10pt,text(size:17.2pt,meta.title))
  }

  if authors.len()>0 {
    block(width:100%,above:5pt,below:4pt,align(left,text(size:11.5pt,authors.map(a=>[#a.name#if marks(a)!=""{super(marks(a))}#if a in contacts{super("*")}]).join(", "))))
    for (i,u) in units.enumerate(){
      block(width:100%,below:3pt,align(left,text(size:9pt,[#super(str(i+1)) #u])))
    }
    for a in contacts {
      let email=a.at("email",default:"")
      if email!=""{block(width:100%,below:3pt,align(left,text(size:9pt,[#text("*") Corresponding author: #a.name, #link("mailto:"+email,email)])))}
    }
  }

  if not meta.is_blind and (has(g("repository_url")) or has(g("archive_url"))) {
    block(above:5pt,below:8pt,text(size:9pt,{
      if has(g("repository_url")) {[Repository: #link(g("repository_url"),g("repository_url"))];parbreak()}
      if has(g("archive_url")) {[Archive: #link(g("archive_url"),g("archive_url"))]}
    }))
  }
  sec("abstract",[Summary])
  sec("statement-of-need",[Statement of need])
  sec("state-of-field",[State of the field])
  sec("software-design",[Software design])
  slots.body
  sec("research-impact",[Research impact statement])
  sec("ai-disclosure",[AI usage disclosure])
  if not meta.is_blind {sec("acknowledgements",[Acknowledgements]);sec("funding",[Funding])}
  sec("appendix",[Appendix])
  bib(size:10pt,lead:2pt)
}
