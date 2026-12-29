#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let author-name(n)={
    let parts=n.split(" ")
    if parts.len() < 2{n}else{parts.slice(0,-1).join(" ")+" "+upper(parts.last())}
  }
  let alt-plain(c)=if c==none {""} else if c.has("text"){c.text} else if c.func() in ([ ].func(),linebreak,parbreak){" "}else if c.has("children"){c.children.map(alt-plain).join("")}else if c.has("body"){alt-plain(c.body)}else{""}
  let image-alts(c)=if c==none {()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alts).flatten()+image-alts(c.at("body",default:none))}
  let layout(p)={
    let cap=if p.title!=none or p.number!=none{
      block(width:100%,sticky:p.above,above:6pt,below:6pt,align(left,[
        #if p.number!=none{strong(p.number)} #p.title
        #if p.translated!=none{linebreak();p.translated}
      ]))
    }
    if p.above {p.words;cap;p.body}else{p.body;cap}
    if p.kind==image {
      let vals=image-alts(p.body).filter(v=>v!=none and v!="" and v!=alt-plain(p.title)).dedup()
      block(width:100%,above:4pt,below:4pt,align(left,[*Alt text:* #if vals.len()==0{[Add a meaningful description of this image before submission.]}else{vals.join("; ")}]))
    }
    if p.note!=none{block(width:100%,above:5pt,align(left,p.note))}
    p.footnotes
  }
  show: oni-figures.with(layout:layout)
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:25mm)
  set text(font:("Arial",)+latin-sans,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:1.8pt,spacing:7.8pt,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading:set block(width:100%,above:13.8pt,below:6pt,sticky:true)
  show heading.where(level:1):upper
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:4):set text(weight:"regular")
  show heading.where(level:5):set heading(numbering:none)
  show heading.where(level:5):set text(weight:"regular")
  show heading.where(level:6):set heading(numbering:none)
  show heading.where(level:6):set text(weight:"regular")
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Tab.])
  set figure.caption(separator:[ ])
  set table(align:left+top,inset:4pt)
  show table:set text(size:12pt)
  show table:set par(justify:false,first-line-indent:0pt,leading:1.8pt)
  set math.equation(numbering:n=>[(#n)],supplement:[])
  show math.equation:set text(size:9pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt)
  let field(title,key,numbered:false)=if has(s(key)){heading(numbering:if numbered{"1.1"}else{none},title);s(key)}
  align(center,par(justify: false, first-line-indent: 0pt, strong(upper(meta.title))))
  if au.len()>0{
    let affs=au.map(a=>a.at("affiliation",default:"")).filter(x=>has(x)).dedup()
    block(width:100%,above:13.8pt,below:6pt,align(left,strong(au.map(a=>{
      let af=a.at("affiliation",default:"")
      [#author-name(a.name)#if has(af){super(str(affs.position(x=>x==af)+1))}#if a.at("corresponding",default:false){super[\*]}]
    }).join(", "))))
    for (i,af) in affs.enumerate(){block(width:100%,[#super(str(i+1)) #af])}
    for a in au.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:""))){block(width:100%,above:10pt,below:10pt,[#super[\*] Corresponding author: #a.email])}
  }
  {
    if has(s("abstract")){
      block(width:100%,sticky:true,above:13.8pt,below:6pt,strong[Abstract])
      emph(s("abstract"))
    }
    if meta.keywords_list.len()>0 {
      parbreak()
      emph([*Key words:* #meta.keywords_list.join("; ")])
    }
  }
  field([Introduction],"introduction",numbered:true)
  s("body")
  field([Conclusions],"conclusion",numbered:true)
  if named{field([Acknowledgments],"acknowledgements");field([Funding],"funding")}
  field([Conflict of interest],"competing-interests")
  if has(s("bib_manual")) or slots.at("bib_entries",default:()).len()>0{
    heading(numbering:none,[REFERENCES])
    show link: set text(fill:rgb("#0000FF"))
    show link: underline
    set par(justify:false,first-line-indent:0pt,leading:1.8pt,spacing:4pt)
    s("bib_manual")
    oni-bib-default(entries:slots.at("bib_entries",default:()),mode:"hanging",hanging-indent:0pt,leading:1.8pt,entry-spacing:4pt)
  }
  if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering:(..n)=>[Appendix #numbering("A.1",..n.pos())])
    show heading.where(level:1):it=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      it
    }
    let nr(n)=[#numbering("A",calc.max(counter(heading).get().first(),1)).#n]
    show figure.where(kind:image):set figure(numbering:nr)
    show figure.where(kind:table):set figure(numbering:nr)
    set math.equation(numbering:n=>[(#nr(n))])
    s("appendix")
  }
}
