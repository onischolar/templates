#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let mode=meta.at("export_part",default:"Manuscript")
  let named=not meta.is_blind
  let au=if named {meta.authors}else{()}
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:3.87pt,spacing:9.87pt,first-line-indent:0pt)
  set par.line(numbering:"1",numbering-scope:"document") if mode=="Manuscript" and meta.at("line_numbers",default:true)
  set heading(numbering:"1.1.")
  show heading:set block(above:16pt,below:9.87pt,sticky:true)
  show heading.where(level:1):set text(size:12pt,weight:"bold")
  show heading.where(level:1):set block(width:100%)
  show heading.where(level:2):set text(size:12pt,weight:"bold")
  show heading.where(level:3):set text(size:12pt,weight:"bold",style:"italic")
  show heading.where(level:4):set text(size:12pt,weight:"regular",style:"italic")
  show figure:set block(above:8pt,below:8pt)
  show figure.where(kind:table):set block(breakable:true)
  show figure.caption:set text(size:12pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set align(left)
  show figure:set align(left)
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  set figure.caption(separator:[. ])
  set table(align:left+top,inset:4pt,stroke:none)
  show table:set text(size:12pt)
  set math.equation(numbering:"(1)")
  let field(label,content)=if has(content) {heading(level:1,numbering:none,label);content}
  let authors()=if named and au.len()>0 {
    let af=au.map(a=>a.at("affiliation",default:"")).filter(a=>has(a)).dedup()
    block(width:100%,align(center,strong(au.map(a=>{
      let aaf=a.at("affiliation",default:"")
      [#a.name#if a.at("corresponding",default:false){super("*")}#if has(aaf){super(str(af.position(z=>z==aaf)+1))}]
    }).join(", "))))
    for (i,a) in af.enumerate() {block(width:100%,align(center,emph([#super(str(i+1)) #a])))}
    for a in au {
      if a.at("corresponding",default:false) and has(a.at("email",default:"")) {block(width:100%,align(center,[*Corresponding author:* #a.email]))}
      if has(a.at("orcid",default:"")) {
        let oid=if a.orcid.starts-with("http"){a.orcid}else{"https://orcid.org/"+a.orcid}
        block(width:100%,align(left,[#a.name: #link(oid,oid)]))
      }
    }
    s("author-note")
  }
  let title()=block(above:0pt,below:14pt,width:100%,align(center,text(size:12pt,weight:"bold",hyphenate:false,meta.title)))
  let appendices()=if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering:(..ns)=>[Appendix #numbering("A.1",..ns.pos())])
    s("appendix")
  }
  if mode in ("Graphical abstract","Statement of novelty","Suggested reviewers","Supplementary material") {
    if mode!="Graphical abstract" {title();authors()}
    if mode=="Graphical abstract" {s("graphical-abstract")}
    if mode=="Statement of novelty" {field("Statement of novelty",s("novelty"))}
    if mode=="Suggested reviewers" {field("Suggested reviewers",s("suggested-reviewers"))}
    if mode=="Supplementary material" {appendices()}
  } else {
    title()
    authors()
    if has(s("abstract")) {block(width:100%,strong[Abstract]);s("abstract");parbreak()}
    if meta.keywords_list.len()>0 {block(width:100%,[*Keywords:* #meta.keywords_list.join("; ")])}
    if has(s("introduction")) {heading([Introduction]);s("introduction")}
    s("body")
    if has(s("conclusion")) {heading([Conclusions]);s("conclusion")}
    if has(s("appendix")) {
      if mode=="Complete" {appendices()} else {block[Appendices are available from Export part → Supplementary material.]}
    }
    if has(s("graphical-abstract")) {block[Graphical abstract is available from Export part → Graphical abstract.]}
    if named and has(s("novelty")) {block[Statement of novelty is available from Export part → Statement of novelty.]}
    if named and has(s("suggested-reviewers")) {block[Suggested reviewers are available from Export part → Suggested reviewers.]}
    s("tables");s("figures")
    field("Figure legends",s("figure-legends"))
    if named {field("Acknowledgements",s("acknowledgements"));field("Funding",s("funding"));field("Author contributions",s("author-contributions"))}
    field("Competing interests",s("competing-interests"))
    field("Ethical approval",s("ethics-statement"))
    field("AI declaration",s("ai-declaration"))
    if has(s("bibliography")) or has(s("bib_manual")) {
      heading(level:2,numbering:none,[References])
      set text(size:12pt)
      set par(first-line-indent:0pt,leading:3.87pt,spacing:3.87pt)
      s("bib_manual")
      oni-bib-default(mode:"grid",entries:s("bib_entries"),leading:3.87pt,entry-spacing:3.87pt)
    }
  }
}
