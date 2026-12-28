#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {
    let review-slots = slots
    for (original, anonymous) in (("data-availability", "anonymous-data-availability"), ("ethics", "anonymous-ethics")) {
      let _ = review-slots.remove(original, default: none)
      if anonymous in slots { review-slots.insert(original, slots.at(anonymous)) }
    }
    review-slots
  } else { slots }
  show: oni-academic-defaults
  let g(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:[])
  let has(x) = x not in (none, "", [], [ ])
  let authors = if meta.is_blind {()} else {meta.authors}
  let affiliations(a) = a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(u=>u!="").dedup()
  let units=authors.map(affiliations).flatten().dedup()
  let names = authors.map(a=>a.name)
  let contact(a) = a.at("email",default:"")
  set document(title:if has(meta.title){meta.title}else{"Untitled manuscript"},author:names)
  let sec(name,content) = {
    if has(content) {
      heading(level:1,numbering:none,name)
      content
    }
  }
  let bib(size:10pt,leading:2pt,hang:1.5em) = {
    if has(s("bibliography")){
      heading(level:1,numbering:none)[References]
      render-bib(s("bibliography"),size:size,leading:leading,entry-spacing:leading,hanging-indent:hang)
    }
  }
  let compact(content) = {
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    content
  }

  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)

  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:true)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading:set block(above:10pt,below:4pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(inset:(x:2pt,y:3pt))
  show table:set text(size:12pt)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set math.equation(numbering:"(1)",number-align:right)
  show figure.where(kind:table):set figure(numbering:"I")
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)):set text(weight:"regular",style:"italic")

  if has(meta.title){block(width:100%,below:12pt,strong(meta.title))}
  if authors.len()>0{
    let mk(a)=affiliations(a).map(u=>str(units.position(x=>x==u)+1)).join(",")
    block(width:100%,below:9pt,authors.map(a=>[#a.name#if mk(a)!=""{super(mk(a))}#if a.at("corresponding",default:false){super("z")}]).join(", "))
    for (i,u) in units.enumerate(){block([#super(str(i+1)) #u])}
    for a in authors.filter(a=>contact(a)!=""){block([#a.name: #contact(a)])}
  }
  sec([Abstract],s("abstract"))
  if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
  slots.body
  if not meta.is_blind{
    if ("acknowledgements","funding","author-contributions","competing-interests","ai-disclosure").any(k=>has(s(k))) {
      heading(numbering:none)[Acknowledgments]
      for (k, title) in (("acknowledgements", none), ("funding", [Funding]), ("author-contributions", [Author contributions]), ("competing-interests", [Conflicts of interest]), ("ai-disclosure", [AI disclosure])) {
        if has(s(k)) {
          if title != none {strong(title); [. ] }
          s(k)
          parbreak()
        }
      }
    }
  }
  sec([Data Availability],s("data-availability"))
  sec([Ethics Statement],s("ethics"))
  if has(s("appendix")){
    context {
    let saved-image=counter(figure.where(kind:image)).get()
    let saved-table=counter(figure.where(kind:table)).get()
    let saved-equation=counter(math.equation).get()
    let app=s("appendix")
    let children=if app.func()==[].func(){app.children}else{(app,)}
    let top=children.filter(x=>x.func()==heading and x.depth==1).len()
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:(..n)=>{
      let ns=n.pos()
      if ns.len()==1{if top<=1{[Appendix]}else{[Appendix #numbering("A",ns.first())]}}
      else{numbering("A.1",..ns)}
    },supplement:[Appendix])
    let letter()=numbering("A",counter(heading).get().at(0,default:1))
    set math.equation(numbering:n=>[(#letter()-#n)])
    show figure.where(kind:image):set figure(numbering:n=>[#letter()-#n])
    show figure.where(kind:table):set figure(numbering:n=>[#letter()-#numbering("I",n)])
    show heading.where(level:1):it=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      it
    }
    if top==0{heading(numbering:none)[Appendix];counter(heading).update(1)}
    app
    counter(figure.where(kind:image)).update(saved-image)
    counter(figure.where(kind:table)).update(saved-table)
    counter(math.equation).update(saved-equation)
    }
  }
  bib(size:12pt,leading:6pt)
  sec([Tables],s("main-tables"))
  sec([Figures],s("main-figures"))
  sec([Figure Captions],s("figure-captions"))
}
