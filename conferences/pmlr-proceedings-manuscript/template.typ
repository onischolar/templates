#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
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

  let double=g("column_layout",d:"single")=="double"
  let hdr=if g("proceedings_volume")!=""{[Proceedings of Machine Learning Research #g("proceedings_volume")]}else{[Proceedings of Machine Learning Research]}
  set page(paper:"us-letter",margin:(x:90pt,top:90pt,bottom:80pt),columns:if double{2}else{1},
    header:context if here().page()==1{block(width:100%,text(size:8pt,grid(columns:(1fr,1fr),hdr,align(right,g("event_name")))))}else{
      align(center,text(size:9pt,if calc.odd(here().page()){g("short_title",d:meta.title)}else{if authors.len()>0{authors.map(a=>a.name.split(" ").last()).join(" ")}else{[]}}))
    },
    footer:context if here().page()==1 and has(g("copyright_line")){text(size:8pt,g("copyright_line"))}else if here().page()>1{align(center,counter(page).display("1"))})
  set columns(gutter:10pt)

  set text(font:latin-serif,size:10.9pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:17pt,all:false),leading:2.7pt,spacing:2.7pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(weight:"bold",size:10.9pt)
  show heading:set block(above:10pt,below:4pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10.9pt)
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(inset:(x:2pt,y:3pt))
  show table:set text(size:10.9pt)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set math.equation(numbering:"(1)",number-align:right)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:2):set text(size:10.9pt)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)):set text(size:10.9pt,style:"italic")
  set figure.caption(separator:[: ])

  let front=block(width:100%,{
    set par(first-line-indent:0pt,leading:2.7pt,spacing:2.7pt)
    if has(meta.title){block(width:100%,below:12pt,align(center,text(meta.title,size:14.3pt,weight:"bold")))}
    for a in authors{
      block(width:100%,below:8pt,{
        grid(columns:(1fr,auto),column-gutter:8pt,align:left+top,strong(a.name),text(size:10pt,smallcaps(contact(a))))
        for u in affiliations(a){block(text(u,size:10pt,style:"italic"))}
      })
    }
    if g("editors")!=""{block(width:100%,above:8pt,[*Editor:* #g("editors")])}
  })
  if double{place(top,scope:"parent",float:true,clearance:8pt,front)}else{front}
  if has(s("abstract")){
    block(width:100%,above:8pt,below:10pt,{
      align(center,text(size:12pt,weight:"bold")[Abstract])
      block(inset:(x:if double{12pt}else{20pt}),{
        set text(size:10pt)
        set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
        s("abstract")
        if meta.keywords_list.len()>0{parbreak();[*Keywords:* #meta.keywords_list.join(", ")]}
      })
    })
  }
  slots.body
  if not meta.is_blind{sec([Acknowledgments],s("acknowledgements"))}
  bib(size:10.9pt,leading:2.7pt,hang:1.5em)
  if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering:"A.1")
    show heading.where(level:1):set heading(supplement:[Appendix])
    s("appendix")
  }

}
