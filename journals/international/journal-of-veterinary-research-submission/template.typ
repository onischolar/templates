#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(k,default:none)
  let has(x) = x not in (none,[],[ ],"")
  let named = not meta.is_blind
  let mode = meta.at("export_part",default:"Manuscript")
  let au = if named { meta.authors } else { () }
  let af = au.map(a=>a.at("affiliation",default:"")).filter(has).dedup()
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:("Calibri",)+latin-sans,size:11pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:4.18pt,spacing:6pt)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:12pt,below:6pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set block(breakable:true)
  show figure:set block(above:8pt,below:8pt)
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:11pt,weight:"regular")
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set align(left)
  set table(align:left+top)
  let get-alt(c)=if c==none {()} else if c.func()==image {(c.at("alt",default:none),)} else {c.at("children",default:()).map(get-alt).flatten()+get-alt(c.at("body",default:none))}
  let alt-line(body,title)= {
    let vals=get-alt(body).filter(a=>a not in (none,"") and a!=number-text(title)).dedup()
    block(width:100%,above:4pt,align(left,[*Alt text:* #if vals.len()>0 {vals.join("; ")} else {[Add a concise description of the figure, distinct from its caption.]}]))
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==image {
      oni-figure-layout((..p,note:none,footnotes:none))
      alt-line(p.body,p.title)
      if p.note!=none {block(width:100%,above:4pt,p.note)}
      p.footnotes
    } else {oni-figure-layout(p)}
  })
  let field(label,content)=if has(content){heading(numbering:none,label);content}
  let statement(label,content,choice,expected,fallback) = {
    heading(numbering:none,label)
    if has(content){content}
    else if meta.at(choice,default:"Unspecified")==expected {fallback}
  }
  let authors()=if au.len()>0 {
    block(width:100%,align(center,au.map(a=>{
      a.name
      let i=af.position(v=>v==a.at("affiliation",default:""))
      if i!=none {super(str(i+1))}
      if a.at("corresponding",default:false){super("*")}
    }).join(", ")))
    for (i,a) in af.enumerate(){block(width:100%,align(center,[#super(str(i+1)) #a]))}
    for a in au.filter(a=>has(a.at("email",default:""))){block(width:100%,align(center,a.email))}
    s("author-note")
  }
  block(width:100%,align(center,text(size:16pt,weight:"bold",meta.title)))
  authors()
  if mode=="Cover letter" {
    field("Cover letter",s("cover-letter"))
    if named {field("Author contributions",s("author-contributions"))}
    statement("Conflict of Interests Statement",s("competing-interests"),"conflict_status","No competing interests",[The authors declare no competing interests.])
  } else {
    let groups=(("Introduction","abstract-introduction"),("Material and Methods","abstract-methods"),("Results","abstract-results"),("Conclusion","abstract-conclusion"))
    if has(s("abstract")) or groups.any(a=>has(s(a.last()))) {
      heading(numbering:none)[Abstract]
      if has(s("abstract")) {s("abstract");parbreak()}
      for (label,key) in groups {if has(s(key)){block(width:100%,[*#label:* #s(key)])}}
    }
    if meta.keywords_list.len()>0 {block(width:100%,[*Keywords:* #meta.keywords_list.join(", ")])}
    field("Introduction",s("introduction"))
    s("body")
    field("Conclusion",s("conclusion"))
    if has(s("body")) or has(s("introduction")) or has(s("abstract")) {
      statement("Conflict of Interests Statement",s("competing-interests"),"conflict_status","No competing interests",[The authors declare no competing interests.])
      statement("Financial Disclosure Statement",if named{s("funding")}else{none},"funding_status","No funding",[The authors received no financial support.])
      statement("Animal Rights Statement",s("ethics-statement"),"animal_status","Not applicable",[Not applicable.])
      field("Informed Consent Statement",s("informed-consent"))
      if named {
        field("Acknowledgements",s("acknowledgements"))
        field("Author contributions",s("author-contributions"))
        if has(s("cover-letter")) {block(above:6pt)[The cover letter is available from Export part → Cover letter.]}
      }
    }
    if has(s("bibliography")) {
      heading(numbering:none)[References]
      render-bib(s("bibliography"),size:11pt,leading:4.18pt,entry-spacing:6pt)
    }
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:(..ns)=>[Appendix #numbering("A.1",..ns.pos())])
      s("appendix")
    }
    s("tables")
    s("figures")
    field("Figure captions",s("figure-legends"))
  }
}
