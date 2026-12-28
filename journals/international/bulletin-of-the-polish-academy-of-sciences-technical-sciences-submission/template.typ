#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let au=if named {meta.authors}else{()}
  let doi=meta.at("doi",default:"")
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:(top:25mm,bottom:29mm,x:15.2mm),columns:2)
  set columns(gutter:17.6pt)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:2pt,spacing:2pt,first-line-indent:10pt)
  set heading(numbering:"1.1.")
  show heading:set block(above:12pt,below:4pt,sticky:true)
  show heading:set text(font:("Helvetica",)+latin-sans,size:9pt,weight:"bold")
  show heading.where(level:1):set text(fill:rgb("#002060"))
  show heading.where(level:1): h=>{show text: upper;h}
  show heading.where(level:2):set text(fill:rgb("#58595B"))
  show heading.where(level:3):set text(weight:"regular",style:"italic",fill:rgb("#58595B"))
  show heading.where(level:4):set text(weight:"regular",style:"italic",size:9pt)
  show figure:set block(above:7pt,below:7pt)
  show figure.where(kind:table):set block(breakable:true)
  show figure.caption:set align(center)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set text(size:8pt)
  show figure.where(kind:image): f=>{show figure.caption:set text(font:("Helvetica",)+latin-sans,size:7pt,weight:"bold"); f}
  show figure.where(kind:image):set figure(supplement:[Fig.])
  set figure.caption(separator:[. ])
  set figure(gap:5pt)
  set table(align:left+top,inset:3pt)
  show table:set text(size:8pt)
  set math.equation(numbering:"(1)",supplement:[Eq.])
  let field(label,content)=if has(content) {heading(numbering:none,label);content}
  let aff=au.map(a=>a.at("affiliation",default:"")).filter(a=>has(a)).dedup()
  place(top,scope:"parent",float:true,{
    set par(justify:false,first-line-indent:0pt,leading:2pt,spacing:4pt)
    block(width:100%,text(size:6pt,style:"italic",[BULLETIN OF THE POLISH ACADEMY OF SCIENCES\ TECHNICAL SCIENCES]))
    if has(doi) {block(width:100%,text(size:6pt,style:"italic",[DOI: #doi]))}
    block(width:100%,above:24pt,below:15pt,align(center,text(font:("Helvetica",)+latin-sans,size:22pt,weight:"bold",fill:rgb("#00386C"),hyphenate:false,meta.title)))
    if named and au.len()>0 {
      block(width:100%,align(center,text(font:("Helvetica",)+latin-sans,weight:"bold",size:10pt,au.map(a=>{
        let aa=a.at("affiliation",default:"")
        [#a.name#if has(aa){super(str(aff.position(x=>x==aa)+1))}#if a.at("corresponding",default:false){super("*")}]
      }).join(", "))))
      for (i,a) in aff.enumerate() {block(width:100%,align(center,text(font:("Helvetica",)+latin-sans,size:8pt,[#super(str(i+1)) #a])))}
    }
    if has(s("abstract")) {
      block(width:100%,above:12pt,below:6pt,{
        set text(size:8pt)
        set par(justify:true,leading:2pt)
        [*Abstract.* #s("abstract")]
      })
    }
    if meta.keywords_list.len()>0 {
      block(width:100%,below:14pt,text(size:10pt,[*Key words:* #meta.keywords_list.join("; ")]))
    }
  })
  // The correspondence annotation is outside the full-width float to preserve its text.
  if named {
    for a in au.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:""))) {
      block(width:100%,text(size:8pt,[Correspondence: #a.name#footnote(numbering:"*",[*e-mail:* #a.email])]))
    }
    s("author-note")
  }
  if has(s("introduction")) {heading([Introduction]);s("introduction")}
  s("body")
  if has(s("conclusion")) {heading([Conclusions]);s("conclusion")}
  if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering:(..ns)=>[Appendix #numbering("A.1",..ns.pos())])
    s("appendix")
  }
  s("tables");s("figures")
  field("Figure legends",s("figure-legends"))
  if named {field("Acknowledgements",s("acknowledgements"));field("Funding",s("funding"));field("Author contributions",s("author-contributions"))}
  field("Competing interests",s("competing-interests"))
  field("Ethical approval",s("ethics-statement"))
  field("AI declaration",s("ai-declaration"))
  if has(s("bibliography")) or has(s("bib_manual")) {
    heading(numbering:none,[References])
    set text(size:8pt)
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    s("bib_manual")
    oni-bib-default(mode:"grid",entries:s("bib_entries"),leading:2pt,entry-spacing:2pt)
  }
}
