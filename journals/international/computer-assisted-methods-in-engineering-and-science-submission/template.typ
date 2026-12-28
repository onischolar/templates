#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let g(k)=meta.at(k,default:"")
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let part=meta.at("export_part",default:"manuscript")
  let cover=part=="cover-letter"
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1")
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set par.line(numbering:"1",numbering-scope:"document") if not cover and meta.at("line_numbers",default:true)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:15.6pt)
  show heading:set block(width:100%,above:25pt,below:12pt,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  show heading.where(level:6):set text(weight:"regular",style:"italic")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt)
  show figure.caption:set block(width:100%,above:8pt,below:8pt,sticky:true)
  set table(align:left+top,inset:4pt,stroke:.5pt)
  show table:set text(size:12pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  set math.equation(numbering:n=>[(#n)],supplement:[])
  let section(label,key)=if has(s(key)){heading(numbering:none,label);s(key)}
  if cover{
    set par(leading:5pt,spacing:8pt)
    block(width:100%,below:15pt,text(size:16pt,weight:"bold",[Cover letter]))
    [*To the Editor-in-Chief, Computer Assisted Methods in Engineering and Science*]
    parbreak()
    [*Title:* #meta.title]
    parbreak()
    [*Article type:* #if g("article_type")=="review"{[Review paper]}else if g("article_type")=="technical-note"{[Technical note]}else{[Research paper]}]
    parbreak()
    if au.len()>0{[*Authors:* #au.map(a=>a.name).join(", ")];parbreak()}
    [Dear Editor,]
    s("cover-letter")
    if meta.at("confirm_originality",default:false){parbreak();[The manuscript is original, has not been published, and is not under consideration elsewhere.]}
    section([Highlights],"highlights")
    if named{section([Suggested reviewers],"suggested-reviewers");section([Author contributions],"author-contributions")}
    parbreak()
    [Sincerely,]
    if named{for a in au.filter(a=>a.at("corresponding",default:false)){parbreak();a.name;if has(a.at("email",default:"")){linebreak();a.email}}}
  }else{
    block(width:100%,below:18pt,align(center,text(size:14pt,weight:"bold",meta.title)))
    if au.len()>0{
      block(width:100%,above:8pt,below:8pt,align(center,au.map(a=>a.name).join(", ")))
      for a in au{if has(a.at("affiliation",default:"")){block(width:100%,align(center,a.affiliation))}}
      for a in au.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:""))){
        block(width:100%,above:8pt,align(center,[Corresponding author: #link("mailto:"+a.email,a.email)]))
      }
    }
    if has(s("abstract")){block(width:100%,sticky:true,strong[Abstract]);s("abstract")}
    if meta.keywords_list.len()>0{parbreak();[*Keywords:* #meta.keywords_list.join(", ")]}
    section([Nomenclature],"nomenclature")
    if has(s("introduction")){heading([Introduction]);s("introduction")}
    s("body")
    if has(s("conclusion")){heading([Conclusion]);s("conclusion")}
    if named{section([Acknowledgements],"acknowledgements");section([Funding],"funding")}
    section([Competing interests],"competing-interests")
    if has(s("bib_manual")) or slots.at("bib_entries",default:()).len()>0{
      heading(numbering:none,[References])
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      s("bib_manual")
      oni-bib-default(entries:slots.at("bib_entries",default:()),mode:"grid",leading:15.6pt,entry-spacing:15.6pt)
    }
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:(..n)=>[Appendix #numbering("A.1",..n.pos())])
      show heading.where(level:1):h=>{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        h
      }
      let nr(n)=[#numbering("A",calc.max(counter(heading).get().first(),1))#n]
      show figure.where(kind:image):set figure(numbering:nr)
      show figure.where(kind:table):set figure(numbering:nr)
      set math.equation(numbering:n=>[(#nr(n))])
      s("appendix")
    }
    if has(s("cover-letter")) or has(s("highlights")) or has(s("suggested-reviewers")) or has(s("author-contributions")){
      block(width:100%,above:12pt,[Cover-letter material is not part of the manuscript. Select Cover letter under Export part to view and export it.])
    }
  }
}
