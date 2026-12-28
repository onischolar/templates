#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if meta.is_blind and k in ("data-availability",) {k+"-blind"} else {k},default:[])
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

  set page(paper:"a4",margin:(x:36.5pt,top:55pt,bottom:62pt),columns:2,header-ascent:12pt,footer-descent:22pt,
    header:context {
      set text(size:10pt)
      if counter(page).get().first()==1 {[#emph[Astronomy & Astrophysics] #if has(g("manuscript_number")){[manuscript no. #g("manuscript_number")]}]}
      else {align(center,g("running_title"))}
    },
    footer:context {align(right,text(size:9pt,[Article, page #counter(page).display("1")]))})
  set columns(gutter:10pt)

  set text(font:latin-serif,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:true)
  set par(first-line-indent:(amount:12pt,all:true),leading:2pt,spacing:2pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(weight:"bold",size:10pt)
  show heading:set block(above:12pt,below:5pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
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

  show heading:set text(font:latin-sans,size:10.9pt)
  show heading.where(level:3):set text(size:10pt)
  show heading.where(level:4):set text(size:10pt,style:"italic")
  let front=block(width:100%,{
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    if has(meta.title){block(above:45pt,below:8pt,width:100%,align(center,text(font:latin-sans,size:17.2pt,weight:"bold",meta.title)))}
    if has(g("subtitle")) {block(width:100%,below:8pt,align(center,text(font:latin-sans,size:13pt,g("subtitle"))))}

  if authors.len()>0 {
    block(width:100%,above:5pt,below:4pt,align(center,text(size:11pt,authors.map(a=>[#a.name#if marks(a)!=""{super(marks(a))}#if a in contacts{super("*")}]).join(", "))))
    for (i,u) in units.enumerate(){
      block(width:100%,below:3pt,align(center,text(size:9pt,[#super(str(i+1)) #u])))
    }
    for a in contacts {
      let email=a.at("email",default:"")
      if email!=""{block(width:100%,below:3pt,align(center,text(size:9pt,[#text("*") Corresponding author: #a.name, #link("mailto:"+email,email)])))}
    }
  }

    let parts = (("abstract-context","Context"),("abstract-aims","Aims"),("abstract-methods","Methods"),("abstract-results","Results"),("abstract-conclusions","Conclusions"))
    if has(s("abstract")) or parts.any(((k,l))=>has(s(k))) {
      pad(x:23pt,{
        block(width:100%,above:18pt,below:5pt,align(center,text(size:9pt,weight:"bold",[ABSTRACT])))
        set text(size:9pt)
        if has(s("abstract")){s("abstract");parbreak()}
        for (k,label) in parts {
          if has(s(k)) {[#emph(label+".") #s(k)];parbreak()}
        }
      })
    }
    if meta.keywords_list.len()>0 {pad(x:23pt,block(above:2pt,below:6pt,text(size:9pt,[*Key words.* #meta.keywords_list.join(" – ")])))}
  })
  if has(meta.title) or authors.len()>0 or has(s("abstract")) {place(top,scope:"parent",float:true,clearance:10pt,front)}
  slots.body
  if not meta.is_blind {sec("acknowledgements",[Acknowledgements]);sec("funding",[Funding]);sec("competing-interests",[Competing interests]);sec("author-contributions",[Author contributions])}
  sec("data-availability",[Data availability])
  sec("code-availability",[Code availability])
  bib(size:9pt,lead:2pt)
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A1.1")
    show heading.where(level:1):set heading(supplement:[Appendix])
    s("appendix")
  }
}
