#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let au=if named {meta.authors}else{()}
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:25mm)
  set text(font:("Times New Roman",)+latin-serif,size:11pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:1.65pt,spacing:7.65pt,first-line-indent:0pt)
  set heading(numbering:"1.1.")
  show heading:set block(above:14pt,below:13pt,sticky:true)
  show heading.where(level:1):set text(size:11pt,weight:"bold")
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(width:100%)
  show heading.where(level:2):set text(size:11pt,weight:"bold")
  show heading.where(level:3):set text(size:11pt,weight:"bold",style:"italic")
  show heading.where(level:4):set text(size:11pt,weight:"regular",style:"italic")
  show figure:set block(above:8pt,below:8pt)
  show figure.where(kind:table):set block(breakable:true)
  show figure.caption:set text(size:11pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set align(center)
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  set figure.caption(separator:[. ])
  set table(align:left+top,inset:4pt,stroke:0.5pt)
  show table:set text(size:11pt)
  let eq-number(n)=[(#calc.max(counter(heading).get().first(),1).#n)]
  set math.equation(numbering:eq-number)
  show heading.where(level:1):h=>{
    if h.numbering!=none {counter(math.equation).update(0)}
    h
  }
  let field(label,content)=if has(content) {heading(level:2,numbering:none,label);content}
  let authors()=if named and au.len()>0 {
    for a in au {
      block(width:100%,align(center,[*#a.name* #a.at("affiliation",default:"")]))
      if a.at("corresponding",default:false) and has(a.at("email",default:"")) {block(width:100%,align(center,a.email))}
      if has(a.at("orcid",default:"")) {
        let oid=if a.orcid.starts-with("http"){a.orcid}else{"https://orcid.org/"+a.orcid}
        block(width:100%,align(center,link(oid,oid)))
      }
    }
    s("author-note")
  }
  block(above:0pt,below:12pt,width:100%,align(center,par(justify: false, first-line-indent: 0pt, text(size:11pt,weight:"bold",hyphenate:false,upper(meta.title)))))
  authors()
  if has(s("abstract")) {block(width:100%,[*Abstract:* #s("abstract")])}
  if meta.keywords_list.len()>0 {block(width:100%,[*Keywords:* #meta.keywords_list.join(", ")])}
    if has(s("introduction")) {heading([Introduction]);s("introduction")}
    s("body")
    if has(s("conclusion")) {heading([Conclusions]);s("conclusion")}
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering:(..ns)=>[Appendix #numbering("A.1",..ns.pos())])
      set math.equation(numbering:n=>[(#numbering("A",calc.max(counter(heading).get().first(),1)).#n)])
      s("appendix")
    }
    s("tables");s("figures")
    field("Figure legends",s("figure-legends"))
    if named {field("Acknowledgements",s("acknowledgements"));field("Funding",s("funding"));field("Author contributions",s("author-contributions"))}
    field("Competing interests",s("competing-interests"))
    field("Ethical approval",s("ethics-statement"))
    field("AI declaration",s("ai-declaration"))
    if has(s("bibliography")) or has(s("bib_manual")) {
      heading(level:2,numbering:none,[References])
      set text(size:11pt)
      set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt)
      s("bib_manual")
      let langs=(pl:[Polish],de:[German],fr:[French],es:[Spanish],uk:[Ukrainian],ru:[Russian],zh:[Chinese],ja:[Japanese],cs:[Czech],ko:[Korean],it:[Italian],pt:[Portuguese])
      let entries=slots.at("bib_entries",default:()).enumerate().map(pair=>{
        let (i,e)=pair
        let lang=langs.at(e.lang,default:none)
        e+(label:[#str(i+1).],body:if lang==none{e.body}else{[#e.body (in #lang)]})
      })
      oni-bib-default(mode:"grid",entries:entries,leading:1.65pt,entry-spacing:1.65pt)
    }
}
