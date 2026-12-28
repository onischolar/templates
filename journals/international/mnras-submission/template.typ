#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let review-anonymous = meta.is_blind
  let slots = if review-anonymous {
    let result = slots
    for (original, safe) in (("data-availability", "data-availability-blind"),) {
      if original in result { let _ = result.remove(original) }
      if safe in result { result.insert(original, result.at(safe)) }
    }
    result
  } else { slots }
  let image-alt-values(c)=if c==none {()} else if c.func()==image {(c.at("alt",default:none),)} else {c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=number-text(title)).dedup()
  let alt-line(values)=block(width:100%,above:4pt,align(left,[*Alt text:* #if values.len()==0 {[Please add a description of this figure for readers who cannot see it.]} else {values.join("; ")}]))
  let alt-layout(p)=if p.kind!=image {oni-figure-layout(p)} else {
    oni-figure-layout((..p,note:none,footnotes:none))
    alt-line(meaningful-alt(p.body,p.title))
    if p.note!=none {block(above:0.35em,align(left,text(size:0.85em,p.note)))}
    p.footnotes
  }
  show: oni-academic-defaults
  show: oni-figures.with(layout:alt-layout)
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

  set page(width:595.28pt,height:782.36pt,margin:(x:42.1pt,top:60pt,bottom:51pt),columns:2,header-ascent:18pt,footer-descent:10pt,
    header:context {
      set text(size:8pt)
      if counter(page).get().first()==1 {[MNRAS preprint]}
      else {align(if calc.rem(counter(page).get().first(),2)==0{left}else{right},[#counter(page).display("1") #h(4pt) #g("running_title")])}
    },
    footer:context {align(left,text(size:8pt,[MNRAS manuscript #counter(page).display("1")]))})
  set columns(gutter:20pt)

  set text(font:latin-serif,size:9pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:true)
  set par(first-line-indent:(amount:10pt,all:true),leading:2pt,spacing:2pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(weight:"bold",size:9pt)
  show heading:set block(above:12pt,below:5pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:8pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(inset:(x:3pt,y:4pt))
  show table:set text(size:8pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)

  show heading.where(level:1):set text(weight:"bold",size:9pt)
  show heading.where(level:1):it=>upper(it)
  show heading.where(level:1):set block(above:12pt,below:5pt)
  let front = block(width:100%,{
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    if has(meta.title){block(above:0pt,below:8pt,text(size:16pt,weight:"bold",meta.title))}

  if authors.len()>0 {
    block(width:100%,above:5pt,below:4pt,align(left,text(size:12pt,authors.map(a=>[#a.name#if marks(a)!=""{super(marks(a))}#if a in contacts{super("*")}]).join(", "))))
    for (i,u) in units.enumerate(){
      block(width:100%,below:3pt,align(left,text(size:8pt,[#super(str(i+1)) #u])))
    }
    for a in contacts {
      let email=a.at("email",default:"")
      if email!=""{block(width:100%,below:3pt,align(left,text(size:8pt,[#text("*") Corresponding author: #a.name, #link("mailto:"+email,email)])))}
    }
  }

    if has(s("abstract")){
      block(above:15pt,below:3pt,text(size:9pt,weight:"bold",[ABSTRACT]))
      text(size:10pt,s("abstract"))
      parbreak()
    }
    if meta.keywords_list.len()>0 {block(above:4pt,below:2pt,text(size:9pt,[*Key words:* #meta.keywords_list.join(" – ")]))}
  })
  if has(meta.title) or authors.len()>0 or has(s("abstract")) {place(top,scope:"parent",float:true,clearance:9pt,front)}
  slots.body
  if not meta.is_blind {sec("acknowledgements",[ACKNOWLEDGEMENTS]);sec("funding",[FUNDING]);sec("author-contributions",[AUTHOR CONTRIBUTIONS]);sec("competing-interests",[CONFLICT OF INTEREST])}
  sec("data-availability",[DATA AVAILABILITY])
  bib(size:8pt,lead:3pt)
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A1.1")
    show heading.where(level:1):set heading(supplement:[Appendix])
    s("appendix")
  }
}
